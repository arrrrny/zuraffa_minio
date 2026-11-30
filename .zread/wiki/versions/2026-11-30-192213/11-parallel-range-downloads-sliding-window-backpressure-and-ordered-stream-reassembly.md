A parallel download has to solve a deceptively simple problem: fetch an object over many concurrent HTTP range requests, yet hand the caller a byte stream that is indistinguishable from a sequential `GET`. The concurrency is a throughput optimization; the ordering is a correctness contract. This page dissects how `zuraffa_minio` keeps those two concerns in separate mechanisms — a **FIFO counting semaphore** that bounds in-flight requests, and a **broadcast condition variable** that bounds how far any range may run ahead of the object's head — and how a small contiguous-run buffer stitches the out-of-order arrivals back into the original byte sequence. The scope is the download path only: `getObject(..., parallelism: n)`, its private driver, and the standalone planner/executor in `lib/src/minio_parallel.dart`. Upload-side parallelism and the raw request pipeline are covered elsewhere.

Sources: [minio_parallel.dart](lib/src/minio_parallel.dart#L108-L125), [minio.dart](lib/src/minio.dart#L579-L596)

## Position in the Call Stack

`fetchInParallel` is an **internal** module. The public barrel file exports the client, cancellation, errors, poller, and stream primitives, but deliberately not `minio_parallel.dart`, so `CountingSemaphore`, `planRanges`, and `fetchInParallel` are reachable from application code only through `getObject`. The test suite imports the internal path directly, which is what makes the semaphore's handover observable.

Sources: [minio.dart](lib/minio.dart#L1-L7), [minio_parallel_test.dart](test/minio_parallel_test.dart#L1-L5)

```mermaid
flowchart TD
    A["getObject(bucket, object,<br/>parallelism, chunkSize, onProgress)"] -->|"parallelism <= 1"| B["getPartialObject<br/>(single 200 / 206 response)"]
    A -->|"parallelism > 1"| C["_getObjectInParallel"]
    C --> D["statObject → totalBytes"]
    D -->|"size null or 0"| B
    D --> E["fetchInParallel<br/>(fetch, totalBytes, chunkSize,<br/>parallelism, onProgress)"]
    E --> F["planRanges → List of [offset, length]"]
    E --> G["run(): one future per range"]
    G --> H["_Window.wait<br/>(range may not outrun the head)"]
    H --> I["CountingSemaphore.acquire<br/>(in-flight HTTP bound)"]
    I --> J["fetch(offset, length)<br/>= getPartialObject + drain"]
    J --> K["received[index] = bytes"]
    K --> L["emitReady(): drain contiguous run<br/>→ controller.add → onProgress"]
    L --> M["MinioByteStream<br/>(ordered, contentLength)"]
```

The `fetch` callback handed to the executor is where the S3 protocol lives: it calls `getPartialObject`, which builds the `bytes=<offset>-<offset+length-1>` header, expects HTTP **206**, and returns a `MinioByteStream`. The callback then drains that stream into a `Uint8List`, converting a streaming range response into the materialized buffer the reassembly loop needs.

Sources: [minio.dart](lib/src/minio.dart#L604-L651), [minio.dart](lib/src/minio.dart#L683-L726)

## Range Planning as a Pure Function

Before any concurrency exists, the object is cut into a deterministic list of `[offset, length]` pairs. `planRanges` is pure and total: it rejects a non-positive `chunkSize` with `ArgumentError.value` (a zero chunk would never advance the offset and the loop would not terminate), and it emits a final short range when the object size is not a multiple of the chunk size. An object of zero bytes yields an empty plan, which is the branch that later needs special handling.

Sources: [minio_parallel.dart](lib/src/minio_parallel.dart#L57-L74)

| `totalBytes` | `chunkSize` | Plan | Note |
|---|---|---|---|
| 10 | 4 | `[0,4] [4,4] [8,2]` | trailing short range |
| 0 | 4 | `[]` | empty-stream branch, not a zero-length range |
| 10 | 0 | *throws* | guarded in both `planRanges` and `getObject` |

The same guard is duplicated one layer up, in `getObject`, and the comment states the reason precisely: validating only inside the planner would reject a bad `chunkSize` **after** a `HEAD` round trip had already been paid for. This is a deliberate fail-cheap ordering, not redundancy.

Sources: [minio.dart](lib/src/minio.dart#L596-L602), [minio_parallel.dart](lib/src/minio_parallel.dart#L62-L65)

## Two Gates, Two Different Jobs

The executor holds two independent limiters, both sized `limit = max(parallelism, 1)`. Conflating them is the most common design error in this pattern, so it is worth stating the division of labor explicitly.

| Mechanism | Type | Predicate / policy | Bounds | Wake policy |
|---|---|---|---|---|
| `CountingSemaphore` | FIFO queue of `Completer`s | `_inFlight < max` | concurrent `fetch` calls (sockets, server load) | handover to `waiters.removeAt(0)` |
| `_Window` | broadcast condition variable | `index - nextIndex < limit` | how far ahead of the head bytes may be **buffered** | `signal()` completes every waiter, each re-checks |

The **semaphore** is a resource gate. The **window** is a memory gate. They happen to share a limit, but the window is what actually keeps the buffer bounded, because it prevents range `index` from even *starting* its request until the head of the object has advanced to within `limit` of it.

Sources: [minio_parallel.dart](lib/src/minio_parallel.dart#L17-L55), [minio_parallel.dart](lib/src/minio_parallel.dart#L76-L106), [minio_parallel.dart](lib/src/minio_parallel.dart#L141-L143)

### The Handover Invariant

`CountingSemaphore.release` does **not** decrement and then wake. It completes the first waiter directly and returns, leaving `_inFlight` untouched — the slot is *handed over*, never returned to the pool. A caller that arrives in the middle of that handover therefore still observes `_inFlight == max` and queues instead of slipping through. The naive "decrement, then complete a waiter" formulation opens exactly that window, and the test suite pins the regression by injecting a newcomer at that precise moment.

Sources: [minio_parallel.dart](lib/src/minio_parallel.dart#L47-L54), [minio_parallel_test.dart](test/minio_parallel_test.dart#L46-L70)

`_Window`, by contrast, is a classic condition variable: `wait(isTrue)` loops, so a spurious or over-broad wake is harmless, and `signal()` copies and clears the waiter list before completing, so a waiter that re-waits inside the same turn is not re-completed by the same signal. This is a thundering-herd design chosen for simplicity over the strictness of the semaphore — the cost is O(waiters) wakeups per head advance, the benefit is that the predicate can reference mutable state (`nextIndex`, `failed`) without any bookkeeping.

Sources: [minio_parallel.dart](lib/src/minio_parallel.dart#L80-L106)

## Ordered Reassembly

Reassembly state is four variables: `received` (a sparse `Map<int, Uint8List>` keyed by range index), `nextIndex` (the next index the caller should see), `bytesRead`, and the `failed`/`failure` pair. `emitReady` is the only function that mutates the first three, and it is the entire ordering contract:

```mermaid
flowchart LR
    subgraph Arrival["Out-of-order arrival"]
        R0["range 0 ✓"] --> BUF
        R2["range 2 ✓"] --> BUF
        R1["range 1 pending"] -.-> BUF
        BUF["received map<br/>{0: bytes, 2: bytes}"]
    end
    BUF --> EM{"emitReady()"}
    EM -->|"nextIndex = 0 present"| E0["add(chunk 0)<br/>nextIndex = 1"]
    E0 -->|"1 absent → stop"| WAIT["window.signal()<br/>unblock the next ranges"]
    WAIT --> R1
    R1 -->|"1 arrives"| EM
```

Because `emitReady` drains only the **contiguous** run starting at `nextIndex` and then unconditionally calls `window.signal()`, a completed range that is not yet at the head simply sits in the map, and the head's advance is what releases the ranges behind it. The observable stream is therefore byte-identical to a sequential download, which is exactly what both the unit test and the integration test assert.

Sources: [minio_parallel.dart](lib/src/minio_parallel.dart#L144-L161), [minio_parallel_test.dart](test/minio_parallel_test.dart#L87-L105), [minio_features_test.dart](test/minio_features_test.dart#L253-L280)

Note the placement of `onProgress` inside `emitReady` rather than in the fetch callback: progress is reported against **emitted** bytes, not received ones, so the callback is monotonic and its final value equals `totalBytes` by construction. The tests assert both properties — monotonicity and `progress.last == data.length`.

Sources: [minio_parallel.dart](lib/src/minio_parallel.dart#L150-L157), [minio_parallel_test.dart](test/minio_parallel_test.dart#L139-L161)

## The Bounded-Memory Argument

The whole design exists to answer one question: if range 0 is slow, does the download buffer the entire object? With `W` the window limit and `C` the chunk size, the answer is no. A range may only pass the window when `index - nextIndex < W`, so at most `W` ranges — the head plus `W-1` successors — can ever be in the `received` map at once. Peak buffered memory is therefore **O(W × C)**, independent of object size, and the semaphore's O(W) request bound is a strictly separate socket-level guarantee.

Two consequences follow. First, the defaults are coupled on purpose: `_defaultChunkSize` computes `ceil(totalBytes / parallelism)` with a floor of 8 MiB, so the buffer is roughly one object's worth divided by the worker count, never less than 8 MiB per worker. Second, all range futures are constructed eagerly in the loop — the count of live `Future` objects is the number of ranges, not the number of workers — but each one blocks on the window before touching the network, so the *request* concurrency, not the future count, is what stays bounded.

Sources: [minio_parallel.dart](lib/src/minio_parallel.dart#L163-L182), [minio.dart](lib/src/minio.dart#L653-L658)

## Failure Must Not Look Like Success

The catch block in `run()` encodes a non-obvious but essential invariant. When any range throws, the executor sets `failed`/`failure`, pushes the error into the controller with `addError`, and then signals the window so that every range still parked on `index - nextIndex < limit` wakes up, observes `failed`, and rethrows the recorded failure. Without the broadcast, those ranges would wait forever for a head that will never advance; without the `addError`, the stream would close normally and the caller could not distinguish a truncated download from a complete one.

Sources: [minio_parallel.dart](lib/src/minio_parallel.dart#L184-L202)

The terminal branch is symmetric and deliberately explicit: `failed` closes the controller without a final `emitReady`, while the success path runs `emitReady()` once more before closing to flush any tail run that arrived after the last head advance. Because `run()` is launched with `unawaited`, the executor never blocks the caller — `fetchInParallel` returns the stream immediately, and `controller.close()` completing only after the consumer listens is harmless since nothing awaits it.

Sources: [minio_parallel.dart](lib/src/minio_parallel.dart#L197-L211)

## The Empty-Object Special Case

`planRanges(0, C)` returns `[]`, and the naive executor would still create a single-subscription `StreamController`, close it, and hand it back. The code short-circuits instead, returning `Stream.empty()` through `MinioByteStream.fromStream` with `contentLength: 0`, and the source comment attributes this to a real deadlock report: closing a single-subscription controller before anyone has listened to it does not complete, so the empty case needs a stream that is already terminated. The same fallback is applied one layer up whenever `statObject` yields a null or zero size, since an object of unknown size cannot be split.

Sources: [minio_parallel.dart](lib/src/minio_parallel.dart#L128-L137), [minio.dart](lib/src/minio.dart#L629-L635), [minio_stream.dart](lib/src/minio_stream.dart#L3-L10)

The size itself comes from `statObject`, which parses `content-length` **null-safely** — a `HEAD` response is not required to carry it, and a missing header yields `size: null` rather than a null-check crash. That nullability is precisely why the parallel path needs the fallback branch at all.

Sources: [minio.dart](lib/src/minio.dart#L1669-L1681)

## Verification Surface

| Test | File | Property guarded |
|---|---|---|
| `cuts the object into chunks of at most chunkSize` | `minio_parallel_test.dart` | planner arithmetic, trailing short range |
| `an empty object has no range` | `minio_parallel_test.dart` | empty plan, not a zero-length range |
| `never lets more callers hold a slot than its limit` | `minio_parallel_test.dart` | handover under mid-flight arrival |
| `reassembles the bytes in the original order` | `minio_parallel_test.dart` | ordering contract, 10 ranges / 4 workers |
| `runs several requests at the same time` | `minio_parallel_test.dart` | `1 < maxInFlight <= parallelism` |
| `never runs more requests than the limit under contention` | `minio_parallel_test.dart` | 50 ranges, 3 workers, `maxInFlight <= 3` |
| `reports the progress up to the total size` | `minio_parallel_test.dart` | monotonic progress, correct total |
| `a parallel download returns the same bytes` | `minio_features_test.dart` | end-to-end against a live MinIO server |

The unit tests use a `_FakeServer` that records every requested range and the observed concurrency high-water mark, which is what turns "bounded" from a claim into an assertion. The integration pair exercises the same contract over real HTTP with 206 responses, and the surrounding suite skips with a reason when no local MinIO server answers.

Sources: [minio_parallel_test.dart](test/minio_parallel_test.dart#L7-L28), [minio_parallel_test.dart](test/minio_parallel_test.dart#L163-L191), [minio_features_test.dart](test/minio_features_test.dart#L282-L309)

## Where to Go Next

The parallel downloader is the mirror image of the bounded multipart uploader, and reading the two side by side makes the shared design vocabulary — semaphores, ordered completion, per-part progress — obvious: [Streaming Multipart Uploads and Bounded Parallel Part Execution](10-streaming-multipart-uploads-and-bounded-parallel-part-execution). For the single-range primitive that every worker here depends on, including the `bytes=` header construction and the 206 expectation, see [Bucket and Object Lifecycle APIs: CRUD, Pagination, Copying, and Policy Management](9-bucket-and-object-lifecycle-apis-crud-pagination-copying-and-policy-management). The `MinioByteStream` wrapper that carries `contentLength` through this path is described in [S3 Domain Models and XML Serialization Helpers](16-s3-domain-models-and-xml-serialization-helpers). Cancellation of an in-flight parallel download, and the client-closing semantics that terminate it, are covered in [Request Cancellation, Client Lifecycle Cleanup, and Custom TLS Clients](14-request-cancellation-client-lifecycle-cleanup-and-custom-tls-clients). Finally, the provenance of `parallelism` as a remediation for an upstream feature request is traced in [Upstream Issue Remediation and Behavioral Compatibility Guarantees](22-upstream-issue-remediation-and-behavioral-compatibility-guarantees).