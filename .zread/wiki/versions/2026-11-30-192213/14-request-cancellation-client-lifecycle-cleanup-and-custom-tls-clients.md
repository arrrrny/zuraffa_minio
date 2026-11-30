Long-running object transfers raise three practical questions that the standard request pipeline does not answer on its own: how do I abort an upload that is already in flight, how do I release the sockets and connection pool a client holds, and how do I talk to a server whose TLS certificate I control or need to bypass? This page documents the three cooperating mechanisms the library provides for exactly those situations — a **cancellation token** that fails requests fast and tears down the transport, an **ownership-aware `close()`** that only disposes of resources the client created, and an **injectable HTTP client** with a ready-made TLS helper for self-signed certificates. Together they close upstream issues #85, #45, #93 (cancellation) and #80 (custom certificates) of the `minio` package. The mechanisms are deliberately layered so that cancellation, lifecycle, and transport configuration compose rather than conflict, and the discussion here stays strictly on those three concerns — the surrounding request pipeline is covered in [Request Pipeline, Bucket Region Caching, and AuthorizationHeaderMalformed Recovery](7-request-pipeline-bucket-region-caching-and-authorizationheadermalformed-recovery).

## The Three Mechanisms at a Glance

Before diving into the implementation, it helps to see how the three concerns relate. Cancellation is a *signal*, lifecycle cleanup is an *effect*, and the custom TLS client is a *substitution* of the transport. The signal triggers the effect, and the substitution changes what the effect operates on. The diagram below shows the wiring established in the `Minio` constructor and the request path.

```mermaid
graph TD
    Token["MinioCancellationToken"] -->|whenCancelled| Close["Minio.close()"]
    Token -->|isCancelled| Guard["throwIfCancelled()"]
    Guard -->|throws| Err["MinioRequestCancelledError"]
    Close -->|if owned| Dispose["httpClient.close()"]
    Inject["Injected http.Client"] -.->|never closed| Close
    Helper["createTlsHttpClient()"] -->|IOClient| Inject
    Dispose --> Send["httpClient.send(request)"]
    Inject --> Send
```

The token is the source of truth for cancellation state; the constructor subscribes to it and calls `close()` when it fires; the request path polls it before signing; and the injected client (optionally produced by the TLS helper) is the object that actually carries bytes and is either disposed or preserved depending on ownership.

Sources: [minio.dart](lib/src/minio.dart#L154-L159), [minio_cancellation.dart](lib/src/minio_cancellation.dart#L14-L38), [io.dart](lib/io.dart#L11-L41)

## Request Cancellation with MinioCancellationToken

Cancellation is modeled as a **one-shot signal** rather than a per-request handle. The `MinioCancellationToken` wraps a `Completer<void>` and exposes three members: `isCancelled` reports whether the token has fired, `whenCancelled` is a `Future<void>` that completes the moment cancellation happens, and `cancel()` completes that future exactly once — subsequent calls are no-ops because the completer is guarded. This design means a single token governs the whole client, and awaiting `whenCancelled` is the idiomatic way to pause a coroutine until the abort occurs.

Sources: [minio_cancellation.dart](lib/src/minio_cancellation.dart#L14-L38)

Cancellation is enforced at two distinct points, and understanding the split is the key to reasoning about behavior. The first point is a **pre-flight guard**: at the very top of `MinioClient._request`, before any credentials are resolved and before anything is signed, the client calls `minio.throwIfCancelled()`. If the token has fired, this throws a `MinioRequestCancelledError` and no socket is ever opened. The second point is a **transport teardown** wired up in the `Minio` constructor: `unawaited(cancellationToken?.whenCancelled.then((_) => close()))` subscribes to the token so that the instant it fires, the underlying HTTP client is closed, which aborts whatever request is currently in flight. The result is a clean two-case contract — a request that has not yet been sent fails fast with `MinioRequestCancelledError`, while a request already on the wire is aborted by the socket teardown.

Sources: [minio_client.dart](lib/src/minio_client.dart#L140-L143), [minio.dart](lib/src/minio.dart#L156-L159), [minio.dart](lib/src/minio.dart#L280-L289)

The `throwIfCancelled` method itself is intentionally minimal: it reads `cancellationToken?.isCancelled` (treating a null token as "not cancelled") and throws `MinioRequestCancelledError`, a subclass of `MinioError`, with a fixed message. Because the guard sits ahead of signing, a cancelled client never resolves credentials and never leaks a signed request — a property the regression test asserts by cancelling the token and then expecting `listBuckets()` to throw `MinioRequestCancelledError`.

Sources: [minio.dart](lib/src/minio.dart#L280-L289), [minio_errors.dart](lib/src/minio_errors.dart#L95-L98), [minio_features_test.dart](test/minio_features_test.dart#L219-L243)

| Member | Type | Behavior |
| --- | --- | --- |
| `isCancelled` | `bool` getter | Whether `cancel()` has already been called |
| `whenCancelled` | `Future<void>` | Completes as soon as `cancel()` is called; await to pause until abort |
| `cancel()` | `void` | Completes the signal once; further calls have no effect |

Sources: [minio_cancellation.dart](lib/src/minio_cancellation.dart#L17-L37)

## Client Lifecycle Cleanup and Ownership

Lifecycle cleanup hinges on a single question the client answers for itself: **did I create this HTTP client, or did the caller hand it to me?** The `httpClient` getter lazily creates a default `http.Client()` the first time it is needed and flips `_ownsHttpClient` to `true` when it does so. A client supplied through the constructor is stored directly in `_httpClient` and leaves `_ownsHttpClient` at its default `false`. This ownership flag is the entire basis for safe disposal.

Sources: [minio.dart](lib/src/minio.dart#L303-L323)

`close()` uses that flag to decide what to release. When the instance owns the client, it calls `close()` on it, nulls the reference, and resets the ownership flag — releasing the connection pool and any open sockets. When the client was injected, `close()` does nothing, because closing a caller-owned client would violate encapsulation and break any other code sharing that client. This is why cancellation aborts an injected-client request only if the caller also disposes of it; the library will not do it for them.

Sources: [minio.dart](lib/src/minio.dart#L325-L335)

The two teardown paths — token-driven and manual — converge on the same `close()` method, which is what makes them compose predictably. Whether the caller invokes `minio.close()` explicitly (as the README's quick-start does at the end of `main`) or the cancellation token triggers it automatically, the same ownership check runs and the same resources are freed.

Sources: [minio.dart](lib/src/minio.dart#L156-L159), [minio.dart](lib/src/minio.dart#L329-L335), [README.md](README.md#L147-L147)

| Scenario | `_ownsHttpClient` | `close()` effect |
| --- | --- | --- |
| No client injected, default created lazily | `true` | Closes and nulls the client, resets flag |
| Client injected via constructor | `false` | No-op; caller retains ownership |
| After `close()` on an owned client | `false` | Idempotent; nothing left to close |

Sources: [minio.dart](lib/src/minio.dart#L303-L335)

## Custom and TLS HTTP Clients

The transport is fully **injectable** through the `httpClient` constructor parameter, which is the escape hatch for proxies, retry policies, connection pooling, and TLS configuration. Because the injected client flows straight into `minio.httpClient.send(request)` on the request path, anything that satisfies `http.Client` participates transparently — including `MockClient` in tests and `IOClient` on native platforms.

Sources: [minio.dart](lib/src/minio.dart#L311-L323), [minio_client.dart](lib/src/minio_client.dart#L184-L185), [minio_regressions_test.dart](test/minio_regressions_test.dart#L29-L43)

For the common TLS case — a self-signed or host-mismatched certificate — the `io.dart` library ships a helper, `createTlsHttpClient`, that builds an `IOClient` around a native `HttpClient`. It accepts an optional `SecurityContext` (defaulting to one with trusted roots) and an `allowInvalidCertificates` flag; when that flag is set it installs a `badCertificateCallback` that accepts every certificate. The helper's documentation is explicit that skipping verification removes man-in-the-middle protection and should be reserved for trusted servers, which is the correct security posture for a convenience that exists to answer upstream issue #80.

Sources: [io.dart](lib/io.dart#L11-L41)

The helper is a thin convenience over a pattern callers can also express directly, and both forms are documented side by side. The library's own feature test simply asserts that `createTlsHttpClient(allowInvalidCertificates: true)` returns an `http.Client` and closes cleanly, confirming the helper integrates with the same lifecycle contract described above.

Sources: [README.md](README.md#L248-L273), [minio_features_test.dart](test/minio_features_test.dart#L245-L251)

```mermaid
sequenceDiagram
    participant App
    participant Helper as createTlsHttpClient
    participant IO as IOClient(HttpClient)
    participant Minio
    App->>Helper: allowInvalidCertificates: true
    Helper->>IO: badCertificateCallback = () => true
    Helper-->>App: http.Client
    App->>Minio: Minio(httpClient: client)
    Note over Minio: _ownsHttpClient = false
    Minio->>IO: send(request)
    Note over Minio,IO: close() is a no-op — caller owns client
```

Sources: [io.dart](lib/io.dart#L28-L41), [minio.dart](lib/src/minio.dart#L133-L138), [minio.dart](lib/src/minio.dart#L329-L335)

| Approach | Import | When to use |
| --- | --- | --- |
| `createTlsHttpClient(allowInvalidCertificates: true)` | `package:zuraffa_minio/io.dart` | Native apps needing to accept a self-signed cert quickly |
| `IOClient(HttpClient()..badCertificateCallback = ...)` | `package:http/io_client.dart` | Full manual control over the native client |
| `MockClient(handler)` | `package:http/testing.dart` | Hermetic tests with no real socket |

Sources: [README.md](README.md#L248-L273), [minio_regressions_test.dart](test/minio_regressions_test.dart#L1-L6)

## Putting It Together

The three mechanisms are designed to be combined without special cases. A typical resilient setup injects a custom TLS client, keeps a cancellation token to abort a stalled transfer, and relies on ownership rules so that closing the `Minio` instance does not close a client the application still shares elsewhere. The table below summarizes the intended usage.

| Goal | API | Notes |
| --- | --- | --- |
| Abort in-flight and future requests | `MinioCancellationToken` + `cancellationToken:` | In-flight aborted by transport teardown; future fail with `MinioRequestCancelledError` |
| Release owned resources | `minio.close()` | Only closes a client the instance created |
| Accept a custom certificate | `createTlsHttpClient(...)` or `IOClient` | Injected client is never auto-closed |
| Pause until abort | `await token.whenCancelled` | Completes once when `cancel()` fires |

Sources: [minio_cancellation.dart](lib/src/minio_cancellation.dart#L20-L37), [minio.dart](lib/src/minio.dart#L156-L159), [minio.dart](lib/src/minio.dart#L329-L335), [io.dart](lib/io.dart#L28-L41)

## Where to Go Next

Cancellation and lifecycle cleanup sit at the edge of the request lifecycle, so the natural next reads are the internals they wrap and the features that reuse the same injectable transport. Continue with [Request Pipeline, Bucket Region Caching, and AuthorizationHeaderMalformed Recovery](7-request-pipeline-bucket-region-caching-and-authorizationheadermalformed-recovery) to see the full path a request takes before `send`, [Dynamic Credential Providers and Temporary STS Token Refresh](13-dynamic-credential-providers-and-temporary-sts-token-refresh) for the credential resolution that the pre-flight guard precedes, and [Streaming Multipart Uploads and Bounded Parallel Part Execution](10-streaming-multipart-uploads-and-bounded-parallel-part-execution) for the long-running transfers that most often need to be cancelled.