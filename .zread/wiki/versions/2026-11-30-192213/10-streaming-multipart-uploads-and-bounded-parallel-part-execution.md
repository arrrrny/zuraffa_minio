This page dissects how the client turns an arbitrary `Stream<Uint8List>` into a completed S3/MinIO object. It traces the full lifecycle from the public `putObject` facade through the `MinioUploader` stream consumer, and it explains the two execution strategies the uploader supports: the upstream-faithful **sequential** path and the **bounded parallel** path that caps the number of in-flight part requests. The central architectural insight is that parallelism is applied to *transport* while ordering is preserved at *completion*, so the object the server assembles is byte-for-byte identical regardless of the concurrency chosen. All claims below are grounded in the source; the concurrent-range download counterpart is documented separately in [Parallel Range Downloads: Sliding-Window Backpressure and Ordered Stream Reassembly](11-parallel-range-downloads-sliding-window-backpressure-and-ordered-stream-reassembly).

## The Multipart Pipeline at a Glance
A multipart upload in this library is a three-stage pipeline: a **chunker** that re-frames the incoming byte stream into fixed-size parts, a **consumer** (`MinioUploader`) that drives the S3 multipart protocol, and the set of **lifecycle calls** (`initiateNewMultipartUpload`, `uploadPart`/`_uploadChunk`, `completeMultipartUpload`) that bracket the transfer. `putObject` wires these together by transforming the caller's stream through `MinChunkSize(partSize)` and piping the result into the uploader, returning the final ETag as a `Future<String>`. The part size is either supplied explicitly via `chunkSize` (validated to be at least 5 MB, the S3 minimum) or derived from the object size by `_calculatePartSize`, which grows the default 64 MB part in 16 MB steps until `partSize * 10000` exceeds the object size — guaranteeing the 10,000-part ceiling is never breached.

```mermaid
flowchart LR
    A["putObject(bucket, object, data)"] --> B["MinChunkSize(partSize)\nre-frames stream"]
    B --> C["MinioUploader\nStreamConsumer"]
    C --> D{"maxParallelUploads > 1?"}
    D -- "no (default)" --> E["addStream\nsequential"]
    D -- "yes" --> F["_addStreamParallel\nbounded in-flight"]
    E --> G["completeMultipartUpload\nordered by partNumber"]
    F --> G
    G --> H["ETag of assembled object"]
```

Sources: [minio.dart](lib/src/minio.dart#L1382-L1432), [utils.dart](lib/src/utils.dart#L92-L118), [minio.dart](lib/src/minio.dart#L376-L395)

## Entry Point: `putObject` and Part-Size Planning
`putObject` is the single public entry point for multipart uploads, and it performs all validation up front before any network activity begins. It rejects negative sizes, enforces the 5 MB minimum chunk size, and guards `maxParallelUploads` against values below 1, throwing `MinioInvalidArgumentError` in each case. Metadata is normalized through `prependXAMZMeta`, the part size is resolved, and a `MinioUploader` is constructed with the caller's `onProgress` callback and parallelism setting. The `MinChunkSize` transformer is the mechanism that converts a stream of arbitrary chunk boundaries into a stream of exactly-`partSize` chunks (with a final short chunk), which is what allows the uploader to treat each `await for` iteration as one logical part.

| Parameter | Default | Constraint | Role |
|---|---|---|---|
| `size` | `null` | `>= 0` | Feeds part-size planning when `chunkSize` is absent |
| `chunkSize` | `null` | `>= 5 MB` | Explicit part size; overrides planning |
| `maxParallelUploads` | `1` | `>= 1` | Number of part requests allowed in flight |
| `onProgress` | `null` | — | Callback receiving cumulative bytes uploaded |
| `metadata` | `null` | — | Normalized with `x-amz-meta` prefix |

Sources: [minio.dart](lib/src/minio.dart#L1397-L1432), [utils.dart](lib/src/utils.dart#L99-L117)

## The Sequential Path: Upstream-Faithful Streaming
When `maxParallelUploads` is left at its default of `1`, `addStream` runs the classic single-part-at-a-time loop that mirrors the upstream `minio-dart` client. The first chunk is special-cased: if `_partNumber == 1` and the chunk is smaller than `partSize`, the entire object fits in a single request, so the uploader performs one plain PUT (no `uploadId`) and stores the resulting ETag in `_etag`, returning early without ever initializing a multipart upload. Otherwise it lazily calls `_initMultipartUpload`, allocates a monotonically increasing `partNumber`, and uploads each chunk with `partNumber` and `uploadId` query parameters. Each successful part is recorded in the `_parts` map as a `CompletedPart → length` entry, which becomes the manifest for completion.

A subtle resilience feature lives in the `_oldParts` branch: when an upload is being driven manually and the uploader finds a previously uploaded part with a matching MD5/ETag, it reuses that part instead of re-uploading, skipping the network round-trip entirely. This makes the sequential path idempotent with respect to already-present parts.

Sources: [minio_uploader.dart](lib/src/minio_uploader.dart#L60-L109), [minio_uploader.dart](lib/src/minio_uploader.dart#L251-L271)

## Bounded Parallel Part Execution
The parallel path, `_addStreamParallel`, is the answer to upstream issue #98 and is the architectural focus of this page. It preserves the same streaming and single-request fast path as the sequential loop, but instead of awaiting each part inline it wraps the upload in a `Future` and accumulates these futures in an `inFlight` list. The bound is enforced by a simple but correct rule: once `inFlight.length` reaches `maxParallelUploads`, the oldest future (`removeAt(0)`) is awaited, which both frees a slot and surfaces failures in the order the parts were *started* rather than the order they finished. After the stream is exhausted, `Future.wait(inFlight)` drains the remaining requests and any deferred failure is rethrown.

The most important correctness detail is **failure containment**. Because `Object` and `Error` are shadowed by model classes in this library, the failure is stored in a `dynamic` and captured inside a `try/catch` within each part future rather than being thrown. This prevents a failing part from becoming an unhandled async error while sibling parts are still in flight; the first captured failure is rethrown only at a safe await point via `rethrowFailure`.

```mermaid
sequenceDiagram
    participant S as Stream
    participant U as MinioUploader
    participant P as Part Futures
    participant R as S3/MinIO
    S->>U: chunk (part N)
    U->>U: init uploadId (once)
    U->>P: spawn upload future
    alt inFlight >= max
        U->>P: await oldest (removeAt 0)
        U->>U: rethrowFailure if any
    end
    P->>R: PUT partNumber, uploadId
    R-->>P: ETag
    Note over P: failure captured, not thrown
    S-->>U: stream ends
    U->>P: Future.wait(inFlight)
    U->>U: rethrowFailure
```

Sources: [minio_uploader.dart](lib/src/minio_uploader.dart#L111-L182), [minio_uploader.dart](lib/src/minio_uploader.dart#L35-L40)

## Progress Accounting Under Concurrency
Parallelism complicates progress reporting because multiple parts advance simultaneously, so the uploader tracks a dedicated `_inflightBytes` counter. In `_uploadPart`, each progress callback computes the delta between the newly reported bytes and the bytes already counted for that part (`bytes - uploaded`), adds it to `_inflightBytes`, and then subtracts the part's final `uploaded` count once the part completes and its length is committed to `_parts`. `_reportUploadProgress` sums `_inflightBytes` with the lengths of all completed parts to produce a monotonically increasing cumulative total, which is what the caller's `onProgress` receives. The sequential path reuses the same reporting machinery through `_updateProgress`, which sets `_inflightBytes` directly.

| Counter | Updated by | Meaning |
|---|---|---|
| `_parts[part]` | both paths, on part completion | Committed length of a finished part |
| `_inflightBytes` | parallel path, per progress tick | Bytes of parts still uploading |
| `bytesUploaded` | `_reportUploadProgress` | Cumulative total surfaced to caller |

Sources: [minio_uploader.dart](lib/src/minio_uploader.dart#L184-L202), [minio_uploader.dart](lib/src/minio_uploader.dart#L273-L292)

## Completion: Ordering Is Preserved Regardless of Finish Order
The `close` method is where the parallel and sequential strategies reconverge. If no multipart upload was ever started (single-request object), it simply returns the stored `_etag`. Otherwise it sorts the accumulated `_parts` keys by `partNumber` ascending and hands the ordered list to `completeMultipartUpload`. This sort is the linchpin of the whole design: parts may have *finished* in any order under concurrency, but the completion manifest is always in the canonical order the server requires. `completeMultipartUpload` serializes the parts to XML, POSTs with the `uploadId`, checks for an embedded S3 `Error` node (throwing `MinioS3Error` if present), and returns the final object ETag.

Sources: [minio_uploader.dart](lib/src/minio_uploader.dart#L204-L214), [minio.dart](lib/src/minio.dart#L399-L429)

## Driving Multipart by Hand and Cleaning Up
For callers that need full control — for example to parallelize at the application level (upstream issue #102) — the client exposes the raw protocol as first-class methods rather than hiding it behind `putObject`. `initiateNewMultipartUpload` issues a POST to the `uploads` resource and parses the `UploadId`; `uploadPart` PUTs a single numbered part with an optional `Content-MD5`; and `completeMultipartUpload` finalizes the object. When a transfer is abandoned, `removeIncompleteUpload` locates the pending upload via `findUploadId` and DELETEs it so no orphaned parts linger, which is exactly the cleanup pattern the multipart example performs in its `catch` block.

| Method | HTTP | Purpose |
|---|---|---|
| `initiateNewMultipartUpload` | POST `?uploads` | Obtain an `uploadId` |
| `uploadPart` | PUT `?partNumber&uploadId` | Upload one part, return its ETag |
| `listParts` | GET `?uploadId` | Paginate already-uploaded parts |
| `completeMultipartUpload` | POST `?uploadId` | Assemble the object, return ETag |
| `removeIncompleteUpload` | DELETE `?uploadId` | Abort a pending upload |

Sources: [minio.dart](lib/src/minio.dart#L729-L749), [minio.dart](lib/src/minio.dart#L1442-L1470), [minio.dart](lib/src/minio.dart#L1497-L1510), [multipart_upload_example.dart](example/multipart_upload_example.dart#L44-L84)

## Behavioral Guarantees and Test Coverage
The correctness contract is verified by a hermetic, MinIO-backed suite. The feature test `the parts of a parallel upload land in the right order` uploads 12 MiB with `chunkSize: 5 MB` and `maxParallelUploads: 4`, then downloads the object and asserts the reassembled bytes equal the original — proving that concurrency does not corrupt ordering. The hand-driven test for issue #102 walks the manual initiate/upload/complete cycle and confirms the final object size. The core `putObject()` group covers the single-request fast path, empty and zero-byte streams, arbitrary chunk boundaries via `MaxChunkSize`, and the classic multipart path, ensuring the sequential behavior remains intact regardless of the parallel option.

Sources: [minio_features_test.dart](test/minio_features_test.dart#L311-L387), [minio_test.dart](test/minio_test.dart#L380-L475), [readme_test.dart](test/readme_test.dart#L127-L135)

## Where to Go Next
Having followed a single object from stream to completion, the natural companion is the inverse operation: [Parallel Range Downloads: Sliding-Window Backpressure and Ordered Stream Reassembly](11-parallel-range-downloads-sliding-window-backpressure-and-ordered-stream-reassembly), which applies a counting semaphore and a sliding window to bound concurrent *downloads* while emitting bytes in order. To understand how each part request is authenticated and routed, continue to [AWS Signature V4, Payload Hashing, and Canonical Request Construction](6-aws-signature-v4-payload-hashing-and-canonical-request-construction) and [Request Pipeline, Bucket Region Caching, and AuthorizationHeaderMalformed Recovery](7-request-pipeline-bucket-region-caching-and-authorizationheadermalformed-recovery). For the chunking and validation utilities that feed the uploader, see [Input Validation, Metadata Normalization, and Stream Chunking Utilities](18-input-validation-metadata-normalization-and-stream-chunking-utilities), and for the provenance of the parallel-upload and manual-multipart features, consult [Upstream Issue Remediation and Behavioral Compatibility Guarantees](22-upstream-issue-remediation-and-behavioral-compatibility-guarantees).