MinIO exposes a **listen-style notification API** that streams bucket events over a long-lived HTTP response instead of requiring a pre-registered notification target. This page documents how `zuraffa_minio` consumes that stream: how the poller is started and stopped, how a single chunk of bytes is turned into event records across the two wire formats found in the wild (JSON and XML), and how the poller suppresses the duplicate events a server replays when a listener re-opens the stream. The scope is deliberately narrow — the poller, its parser, and its deduplication key — while the surrounding request pipeline, signing, and client lifecycle are covered on their own pages.

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L1-L23), [minio.dart](lib/src/minio.dart#L837-L854)

## The Wire Contract: A Streaming GET on the Bucket

`Minio.listenBucketNotification` is a **synchronous factory** that validates the bucket name, constructs a `NotificationPoller`, kicks off its loop without awaiting it, and returns the poller immediately. Because the call is not a `Future`, `poller.isStarted` is already `true` on the line after the call returns, and the caller's only handle on the event flow is `poller.stream`. The API is a MinIO extension: no bucket notification configuration has to exist beforehand, because the server registers and unregisters the listener identity implicitly from the incoming request.

Sources: [minio.dart](lib/src/minio.dart#L837-L854), [minio_errors.dart](lib/src/minio_errors.dart#L32-L39)

The request itself is a plain `GET` on the bucket resource, issued through `MinioClient.requestStream` so the response body is consumed incrementally rather than buffered. The three optional filters are assembled into a query map only when they are non-null, and the `events` list is encoded as a **repeated query parameter** — one `events=` pair per entry — by the shared query encoder.

| Query parameter | Type | Emitted when | Encoding |
|---|---|---|---|
| `prefix` | `String?` | non-null | single `prefix=<value>` pair |
| `suffix` | `String?` | non-null | single `suffix=<value>` pair |
| `events` | `List<String>?` | non-null | one `events=<value>` pair per list entry |

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L58-L72), [utils.dart](lib/src/utils.dart#L41-L64), [minio_client.dart](lib/src/minio_client.dart#L252-L275)

```mermaid
sequenceDiagram
    participant App
    participant Minio
    participant Poller as NotificationPoller
    participant Client as MinioClient
    participant Server as MinIO Server

    App->>Minio: listenBucketNotification(bucket, prefix, suffix, events)
    Minio->>Minio: MinioInvalidBucketNameError.check(bucket)
    Minio->>Poller: NotificationPoller(_client, bucket, prefix, suffix, events)
    Minio->>Poller: start()  (fire and forget)
    Minio-->>App: poller
    Poller->>Client: requestStream(GET, bucket, queries)
    Client->>Server: GET /bucket?prefix=..&suffix=..&events=..
    Server-->>Client: 200 + streamed body
    Client-->>Poller: StreamedResponse
    loop for every received chunk
        Poller->>Poller: utf8.decode(chunk)
        Poller->>Poller: parseNotificationRecords(chunk)
        Poller->>Poller: eventKey(record) + dedupe
        Poller-->>App: event via broadcast stream
    end
```

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L45-L91), [minio.dart](lib/src/minio.dart#L841-L854)

## Poller Lifecycle and Cooperative Cancellation

The poller is a **loop around a streaming request**, not a scheduler. `start()` flips an internal `_stop` flag to `false` and repeatedly awaits `_checkForChanges()`; each iteration opens a fresh notification stream, drains it to completion, and — when the server closes the connection — immediately reconnects. `stop()` only sets `_stop = true`; it does not cancel the in-flight HTTP request. The flag is observed at two points: at the top of `_checkForChanges` (so a stop issued between iterations prevents the next request) and inside the `await for` body (so a stop issued while chunks are arriving breaks the drain on the next chunk).

The consequence is that **stop latency is bounded by the server's chunk cadence, not by the caller's intent**. If the server holds the connection open and sends nothing, `stop()` returns but the loop stays parked inside `await for` until the next chunk or until the connection is torn down from the outside — for example by closing the owning `Minio` client, which closes the underlying `http.Client` and aborts the response. The stream exposed by the poller is a **broadcast controller**, so several listeners may attach and all of them see every record in order; the controller itself is never closed, and the poller exposes no `close()` of its own, which makes cancelling the *subscription* the caller's responsibility.

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L22-L56), [minio.dart](lib/src/minio.dart#L325-L335)

| Concern | Behaviour | Practical implication |
|---|---|---|
| Start | `start()` is async and called unawaited by the factory | `isStarted` is `true` immediately; a failure inside the loop surfaces as an unhandled async error, not as a stream error |
| Stop | `stop()` sets a flag only | Pair it with `subscription.cancel()`; use `minio.close()` to abort a parked request |
| Restart | `start()` may be called again after `stop()` | Buffered events replayed by the server are suppressed by the dedupe set, as long as they fall inside the memory window |
| Fan-out | Broadcast `Stream<Map<String, dynamic>>` | Multiple listeners are supported; each receives every record |
| Errors | No `addError` anywhere in the loop | `onError` on the subscription will not observe transport failures |

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L22-L56), [minio.dart](lib/src/minio.dart#L841-L854)

## Multi-Format Parsing: One Chunk, Two Grammars

The parser exists because of a concrete incompatibility: upstream called `json.decode` on the payload and died with `FormatException: Unexpected character (at character 1)` when an older MinIO server answered with XML. `parseNotificationRecords` therefore treats the payload as **self-describing** — it sniffs the first non-whitespace character and only then commits to a grammar. A payload starting with `{` or `[` is attempted as JSON; anything else is attempted as XML; a JSON attempt that fails to decode falls through to the XML branch, and an XML parse failure yields an empty list rather than an exception. This is why a malformed payload is *inert* instead of fatal: the poller keeps polling.

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L94-L121), [CHANGELOG.md](CHANGELOG.md#L168-L172)

```mermaid
flowchart TD
    A[chunk payload] --> B{trim empty?}
    B -- yes --> Z[return empty list]
    B -- no --> C{starts with '{' or '['}
    C -- yes --> D{json.decode succeeds?}
    D -- yes --> E[_recordsFrom decoded]
    D -- no --> F[xml.XmlDocument.parse]
    C -- no --> F
    F -- XmlException --> Z
    F -- document --> G[for each outermost Event element]
    G --> H{innerText decodes as JSON?}
    H -- yes --> E
    H -- no --> I{nested Event holds JSON?}
    I -- yes --> E
    I -- no --> J[_elementToMap event]
    J --> K[record]
    E --> L[records]
    K --> L
```

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L107-L154)

The XML branch is where the real subtlety lives, because the XML flavour carries the event in **three different shapes**. The loop iterates `findAllElements('Event')` and skips any element whose parent is itself an `Event`, so only the *outermost* event element is interpreted and nested ones are not processed twice. For each surviving element the parser tries, in order: the element's own inner text as JSON; then any nested `Event` child whose text is JSON; and finally a structural conversion of the element's children into a map. The second strategy is what makes the "configuration wrapper" payload work — the outer `Event` contains `EventConfiguration` siblings plus one nested `Event`, so the outer inner text is a concatenation of several JSON documents and fails to decode, while the nested `Event` yields exactly one record.

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L123-L151), [minio_poller.dart](lib/src/minio_poller.dart#L202-L215)

| Flavour | Shape | Extraction path | Records |
|---|---|---|---|
| JSON (current servers) | `{"Records":[ ... ]}` | `_recordsFrom` on the decoded map | one per `Records` entry |
| JSON (bare) | a single event object or a list of them | `_recordsFrom` fallback branches | one per map entry |
| XML with JSON event | `<Notification><Event>…<Event>{json}</Event></Event></Notification>` | nested `Event` inner text | one |
| XML with plain elements | `<Event><key>…</key><eventName>…</eventName></Event>` | `_elementToMap` | one |
| Neither | arbitrary text | `XmlException` → empty | zero |

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L184-L200), [minio_poller.dart](lib/src/minio_poller.dart#L202-L215), [minio_regressions_test.dart](test/minio_regressions_test.dart#L235-L283)

Two normalisation details are worth internalising. First, every decoded map is passed through `_asStringKeys`, so a decoded JSON object with non-string keys is coerced to `Map<String, dynamic>` before it reaches the listener — the poller's public contract is `Map<String, dynamic>`, never `Map<dynamic, dynamic>`. Second, `_elementToMap` recurses only through *element* children and trims text, which is what keeps the plain-element flavour free of the whitespace text nodes that plague other XML readers in this codebase.

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L184-L215)

A structural caveat follows directly from the loop shape: each HTTP chunk is decoded and parsed **independently**. There is no cross-chunk buffering, so a record that the server splits across two chunks is not reassembled, and a multi-byte UTF-8 sequence straddling a chunk boundary is not carried over. In practice MinIO writes whole event documents per chunk, but a proxy that re-frames the body can break that assumption.

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L74-L90)

## Replay Deduplication: The Sequencer as Identity

The deduplication layer exists because of how the listen API behaves on reconnect: when a listener re-requests the stream, the server **replays the whole batch it still has buffered, not just the last event of it**. Without a guard, every event of a replayed batch is delivered twice. The poller's answer is a bounded set of event keys, checked before an event is emitted: `_deliveredEventKeys.add(key)` returns `false` when the key is already present, and the record is dropped with `continue`.

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L27-L39), [minio_poller.dart](lib/src/minio_poller.dart#L80-L89)

The key is derived, not opaque. `eventKey` prefers the S3 **sequencer** — `eventName` plus `s3.object.sequencer` — because the sequencer is the server's monotonic per-object version marker and is stable across replays of the same event. When no sequencer is present the key degrades to `eventName` plus `eventTime`, and when neither is available the function returns `null`, which means **the record is always delivered** and is never deduplicated. Deduplication is therefore best-effort by construction: it is exact for MinIO's own events and silently absent for foreign or synthetic payloads that carry neither field.

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L156-L174)

```mermaid
flowchart LR
    A[record] --> B{eventKey}
    B -- null --> E[emit]
    B -- key --> C{set.add key}
    C -- false --> D[drop as replay]
    C -- true --> F{size over 1000?}
    F -- yes --> G[remove first inserted key]
    F -- no --> E
    G --> E
```

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L80-L89)

The bound is `deliveredEventMemory = 1000`, exposed as a `static const` so callers can reason about the window without being able to resize it. Eviction is **insertion-ordered FIFO**, not LRU: the set is a Dart `Set` (insertion-ordered), re-adding an existing key does not move it, and the eviction path removes `_deliveredEventKeys.first`. The practical contract is that the poller remembers the keys of the last 1000 *distinct* events; a replay batch larger than that window can still produce duplicates at the tail. Since the set survives `stop()`/`start()` cycles on the same poller instance, a short restart is covered for free, while a long outage that overflows the window is not.

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L34-L39), [minio_poller.dart](lib/src/minio_poller.dart#L83-L86)

## Using the Poller in Practice

The canonical wiring is: create the poller through the client, attach a listener to `poller.stream`, and keep the `StreamSubscription` so it can be cancelled. The development aid in `tool/` demonstrates the full cycle — make a bucket, listen with a prefix and an event filter, put an object, wait, then `stop()`, cancel, and close the client. Note that the tool wraps `poller.start()` in `unawaited` even though the factory already started the loop; calling `start()` a second time is harmless because the loop simply re-enters, but it is redundant.

Sources: [capture_notification.dart](tool/capture_notification.dart#L7-L51), [minio.dart](lib/src/minio.dart#L841-L854)

| Symptom | Likely cause | Action |
|---|---|---|
| No events ever arrive | Filter mismatch, or the listener is attached after the events happened | Widen `prefix`/`suffix`/`events`; attach the listener before writing |
| Every event arrives twice | Dedupe key is `null` (no sequencer, no `eventTime`) | Use a server that stamps sequencers; treat payloads without them as non-deduplicable |
| Duplicates after a long outage | More than 1000 distinct events overflowed the window | Restart the poller and accept a bounded replay, or reconcile downstream |
| `stop()` seems to hang | Loop parked in `await for` with no incoming chunk | Call `minio.close()` to abort the connection, then cancel the subscription |
| A record is truncated or split | Chunk boundary inside a document; no cross-chunk buffering | Avoid re-framing proxies between client and server |
| `MinioInvalidBucketNameError` | Bucket name rejected before the poller exists | Fix the bucket name; the check runs synchronously in the factory |

Sources: [minio_poller.dart](lib/src/minio_poller.dart#L58-L91), [minio.dart](lib/src/minio.dart#L841-L854), [minio_errors.dart](lib/src/minio_errors.dart#L32-L39)

## Regression Coverage and Traceability

The behaviour above is pinned by a dedicated regression group whose test names carry the upstream issue number, so the fix stays traceable to the report. Four cases cover the contract: the JSON payload of a current MinIO server, the XML payload with a nested JSON `Event`, the XML payload with plain child elements, and a payload that is neither JSON nor XML (which must yield no records rather than throw). The live-server test only asserts that the poller starts and stops, and the end-to-end "can receive notification" case remains commented out with a timing caveat — the parsing and dedupe guarantees are verified hermetically, while delivery over a real server is not asserted in CI.

Sources: [minio_regressions_test.dart](test/minio_regressions_test.dart#L235-L283), [minio_test.dart](test/minio_test.dart#L539-L578), [README.md](README.md#L307-L319), [spec.md](specs/002-upstream-fork/spec.md#L157-L159)

## Where to Go Next

The poller is a thin consumer of the request pipeline, so the natural next reads are the transport and lifecycle layers it depends on: [Request Pipeline, Bucket Region Caching, and AuthorizationHeaderMalformed Recovery](7-request-pipeline-bucket-region-caching-and-authorizationheadermalformed-recovery) for how the streaming GET is signed and retried, [Request Cancellation, Client Lifecycle Cleanup, and Custom TLS Clients](14-request-cancellation-client-lifecycle-cleanup-and-custom-tls-clients) for the `close()` semantics that abort a parked poll, and [S3 Domain Models and XML Serialization Helpers](16-s3-domain-models-and-xml-serialization-helpers) for the XML conventions the parser deliberately avoids. For the upstream bug context behind the multi-format requirement, see [Upstream Issue Remediation and Behavioral Compatibility Guarantees](22-upstream-issue-remediation-and-behavioral-compatibility-guarantees), and for the hermetic harness that runs these tests, [Hermetic Test Suite Architecture and MinIO Server Integration](19-hermetic-test-suite-architecture-and-minio-server-integration).