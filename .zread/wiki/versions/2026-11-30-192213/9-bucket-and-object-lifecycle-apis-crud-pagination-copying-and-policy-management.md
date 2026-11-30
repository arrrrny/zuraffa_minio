This page documents the **lifecycle surface** of the `Minio` client: the methods that create and destroy buckets, list their contents page by page, copy and stat objects, and read or write bucket policies and object ACLs. Everything here is a thin, strongly typed layer over S3's REST API — each method validates its arguments locally, issues one HTTP request through `MinioClient`, validates the response status, and maps the XML body onto a generated model. Multipart mechanics, parallel transfer internals, presigning, and notification polling are covered on their own pages and only referenced here.

## The Shape of a Lifecycle Call

Every lifecycle method follows the same five-step path, which is why the layer is predictable once you have read one method. Local validation runs first and throws before any network activity; the request is then built (URL, region, sub-resource, query), signed, sent, and finally the response is checked and decoded.

```mermaid
flowchart TD
    A["Lifecycle method<br/>(bucket, object, ...)"] --> B["MinioInvalidBucketNameError.check<br/>MinioInvalidObjectNameError.check"]
    B --> C["_client.request(method, bucket,<br/>object, resource, queries, payload)"]
    C --> D["resolveCredentials + getBucketRegion<br/>(cached per bucket)"]
    D --> E["getBaseRequest → getRequestUrl<br/>+ signV4"]
    E --> F["HTTP send"]
    F --> G{"validate(resp, expect: ...)"}
    G -->|"status >= 400"| H["throw MinioS3Error<br/>(parsed S3 Error body)"]
    G -->|"unexpected status"| H
    G -->|"expected status"| I["XML → generated model<br/>or JSON / header map"]
```

The `resource` argument is what turns a plain bucket URL into a sub-resource URL: `?policy`, `?acl=`, `?uploads`, `?delete`, `?notification`. It is written into the query string before the regular query parameters, and the signature is computed from that same parsed query, so resource and signature can never disagree. Sources: [minio_client.dart](lib/src/minio_client.dart#L129-L186), [minio_client.dart](lib/src/minio_client.dart#L310-L386)

Validation is deliberately local and cheap. Bucket names must be 3–63 characters, lowercase alphanumeric with dots or hyphens, no `..`, and not an IPv4 literal; object names must be non-empty and at most 1024 characters; prefixes share the 1024-character limit. A failed check raises `MinioInvalidBucketNameError`, `MinioInvalidObjectNameError` or `MinioInvalidPrefixError` — all subclasses of `MinioError` — and nothing is sent. Sources: [minio_helpers.dart](lib/src/minio_helpers.dart#L11-L39), [minio_errors.dart](lib/src/minio_errors.dart#L32-L73)

## Bucket CRUD

| Method | HTTP | Sub-resource | Expected status | Returns |
|---|---|---|---|---|
| `makeBucket(bucket, [region])` | `PUT` | — | 200 (via `validate`) | `void` |
| `bucketExists(bucket)` | `HEAD` | — | 200 → `true` | `bool` |
| `listBuckets()` | `GET` | — | 200 | `List<Bucket>` |
| `removeBucket(bucket)` | `DELETE` | — | **204** | `void`, evicts region cache |

`makeBucket` refuses a region that contradicts the client's configured region with `MinioInvalidArgumentError`, then defaults to the configured region or `us-east-1`. The `CreateBucketConfiguration` XML body is sent **only** for non-`us-east-1` regions, because `us-east-1` is the S3 default and an explicit constraint for it is rejected. `removeBucket` is the only lifecycle method that mutates client state: it drops the bucket's entry from the region map, so a later bucket of the same name re-resolves its region. Sources: [minio.dart](lib/src/minio.dart#L1121-L1144), [minio.dart](lib/src/minio.dart#L1486-L1494), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L883-L905)

`bucketExists` is the one method that deliberately converts errors into values. It returns `false` for `NoSuchBucket`, `NotFound` and `Not Found` S3 error codes, and also for the `StateError` Dart's HTTP stack raises when S3 answers a missing bucket with a `301` that has no `Location` header. Any other error — including `Forbidden` from wrong credentials — propagates, which is exactly what the test suite asserts. Sources: [minio.dart](lib/src/minio.dart#L345-L374), [minio_test.dart](test/minio_test.dart#L123-L167)

`listBuckets` parses `<Buckets>` defensively: it keeps only `XmlElement` children, so a server that indents its XML no longer crashes the cast (upstream issue #49). Sources: [minio.dart](lib/src/minio.dart#L856-L873), [minio_regressions_test.dart](test/minio_regressions_test.dart#L48-L80)

## Object CRUD

`putObject` accepts a `Stream<Uint8List>` and returns the ETag; `getObject` returns a `MinioByteStream`; `statObject` issues a `HEAD` and returns a `StatObjectResult`; `removeObject` expects `204`. The full transfer mechanics belong to [Streaming Multipart Uploads and Bounded Parallel Part Execution](10-streaming-multipart-uploads-and-bounded-parallel-part-execution), [Parallel Range Downloads: Sliding-Window Backpressure and Ordered Stream Reassembly](11-parallel-range-downloads-sliding-window-backpressure-and-ordered-stream-reassembly) and [Library Entrypoints and Web-Safe vs. Native File System APIs](3-library-entrypoints-and-web-safe-vs-native-file-system-apis); what matters for the lifecycle view is the contract each one keeps.

`statObject` defaults to `retrieveAcls: true`, which means one `HEAD` **plus** one `GET ?acl` per call — pass `false` when you only need size, ETag, modification time or metadata. Its fields are all nullable and stay null when the server omits `content-length` or `last-modified`; reading them with a bang operator was the cause of upstream issue #108. The ETag is stripped of its surrounding quotes, and metadata is normalized by `extractMetadata`. Sources: [minio.dart](lib/src/minio.dart#L1647-L1686), [minio_regressions_test.dart](test/minio_regressions_test.dart#L83-L130)

Metadata is asymmetric on purpose. On write, `prependXAMZMeta` prefixes any key that is not already an `x-amz-*` header, a supported header (`content-type`, `cache-control`, `content-encoding`, `content-disposition`, `content-language`, `x-amz-website-redirect-location`) or `x-amz-storage-class`. On read, `extractMetadata` keeps only those same categories and strips the 11-character `x-amz-meta-` prefix, so a round trip returns the key you wrote. Sources: [minio_helpers.dart](lib/src/minio_helpers.dart#L143-L194), [minio_test.dart](test/minio_test.dart#L196-L247)

Bulk deletion has three variants with different cost profiles. `removeObject` is one `DELETE` per key. `removeObjects` batches keys into groups of 1000 and issues one `POST ?delete` per group with a `Content-MD5` of the payload and `<Quiet>TRUE</Quiet>`, so the response carries no per-key report. `removeObjectsByPrefix` lists recursively with `recursive: true`, collects the keys, returns early when there are none, and then delegates to `removeObjects` — this is how a "folder" is deleted on a server that has no folders (upstream issue #99). Note that `removeObjects` does not call `validate` on the response, so a rejected batch is not surfaced as a `MinioS3Error`; check the keys you care about with `statObject` if you need certainty. Sources: [minio.dart](lib/src/minio.dart#L1514-L1574), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L1098-L1125), [minio_features_test.dart](test/minio_features_test.dart#L389-L430)

## Pagination: One Query Method per Stream

The client never returns a "page 2" token to the caller. Each listing API exists twice: a `*Query` method that fetches exactly one batch and exposes the raw continuation state, and a `Stream` wrapper that loops on the truncation flag until the bucket is exhausted. `listAllObjects` / `listAllObjectsV2` then drain the stream into a single `ListObjectsResult`.

```mermaid
sequenceDiagram
    participant App
    participant Minio
    participant S3
    App->>Minio: listObjects(bucket, prefix, recursive)
    Minio->>Minio: delimiter = recursive ? '' : '/'
    loop while IsTruncated
        Minio->>S3: GET /bucket?prefix&delimiter&marker&max-keys=1000
        S3-->>Minio: ListBucketResult (IsTruncated, NextMarker)
        Minio-->>App: ListObjectsResult(objects, prefixes)
    end
```

| Stream | Batch method | Continuation state | Page cap |
|---|---|---|---|
| `listObjects` | `listObjectsQuery` | `marker` ← `NextMarker` | 1000 |
| `listObjectsV2` | `listObjectsV2Query` | `continuationToken` ← `NextContinuationToken` | 1000 |
| `listParts` | `listPartsQuery` | `marker` ← `NextPartNumberMarker` | server-defined |
| `listIncompleteUploads` | `listIncompleteUploadsQuery` | `keyMarker` + `uploadIdMarker` | server-defined |

Both object listings clamp `maxKeys` to 1000 and always request 1000 from the stream wrappers, and both translate `recursive: false` into `delimiter: '/'`, which is what produces the `CommonPrefixes` entries that the wrappers surface as `ListObjectsResult.prefixes`. `listObjectsV2Query` additionally sends `list-type=2` and supports `startAfter`. Sources: [minio.dart](lib/src/minio.dart#L875-L968), [minio.dart](lib/src/minio.dart#L970-L1078), [minio_models.dart](lib/src/minio_models.dart#L8-L35)

Two precision points worth knowing before you rely on the listing layer. First, `listAllObjectsV2` delegates to `listObjects`, not to `listObjectsV2` — despite its name it walks the **v1** listing, so it does not benefit from `list-type=2` or `startAfter`; use `listObjectsV2` directly when you need v2 semantics. Second, the multipart listing parsers were repaired in this fork: `ListMultipartUploadsOutput` now reads `IsTruncated` (upstream read a nonexistent `IsLatest` element, so only the first page ever came back) and `ListPartsOutput` reads `IsTruncated` plus `Part` elements (upstream read `Upload`, yielding a single empty page). Sources: [minio.dart](lib/src/minio.dart#L1005-L1022), [minio_models.dart](lib/src/minio_models.dart#L53-L87)

`listIncompleteUploads` goes one step further and sums the size of each upload by draining `listParts`; an upload that can no longer be inspected — expired, completed elsewhere, or a leftover in a deleted bucket — is yielded with `size: null` instead of failing the whole listing. `findUploadId` is the marker-based special case: it pages through `listIncompleteUploadsQuery` and returns the most recently initiated upload for one exact key, or `null`. Sources: [minio.dart](lib/src/minio.dart#L751-L835), [minio.dart](lib/src/minio.dart#L477-L508)

## Copying Objects and Conditional Copy

`copyObject` is a server-side `PUT` with an `x-amz-copy-source` header, so no bytes cross the client. The source is written verbatim into the header, which means **you** must qualify it as `bucket/object` — the example passes `'$bucket/$object'`. The optional `CopyConditions` argument maps onto the four `x-amz-copy-source-if-*` headers, and its `setModified` / `setUnmodified` helpers format the date as RFC 7231 for you. The result is a `CopyObjectResult` whose ETag is unquoted, matching the source object's ETag on success. Sources: [minio.dart](lib/src/minio.dart#L431-L475), [minio_models.dart](lib/src/minio_models.dart#L96-L117), [example/minio_example.dart](example/minio_example.dart#L52-L59)

| `CopyConditions` field | Header |
|---|---|
| `modified` | `x-amz-copy-source-if-modified-since` |
| `unmodified` | `x-amz-copy-source-if-unmodified-since` |
| `matchETag` | `x-amz-copy-source-if-match` |
| `matchETagExcept` | `x-amz-copy-source-if-none-match` |

## Policy and ACL Management

Bucket policy is stored as a JSON document, not XML: `getBucketPolicy` returns `json.decode(resp.body)` and `setBucketPolicy` sends `json.encode(policy)`. The single method covers both write and clear — passing a non-null policy issues `PUT ?policy`, passing `null` issues `DELETE ?policy` with an empty body — and both expect `204`. Object ACLs are the XML variant: `setObjectACL` sends `PUT ?acl=<policy>` (the canned ACL name travels as the query value) and `getObjectACL` sends `GET ?acl=` and parses an `AccessControlPolicy`. Sources: [minio.dart](lib/src/minio.dart#L527-L542), [minio.dart](lib/src/minio.dart#L1593-L1645)

```mermaid
flowchart LR
    subgraph Policy["Bucket policy (JSON)"]
        P1["getBucketPolicy → GET ?policy"] --> P2["Map&lt;String, dynamic&gt;"]
        P3["setBucketPolicy(bucket, policy) → PUT ?policy → 204"]
        P4["setBucketPolicy(bucket) → DELETE ?policy → 204"]
    end
    subgraph ACL["Object ACL (XML)"]
        A1["getObjectACL → GET ?acl="] --> A2["AccessControlPolicy"]
        A3["setObjectACL → PUT ?acl=canned-acl"]
        A4["statObject(retrieveAcls: true)"] --> A1
    end
```

Bucket notification configuration is the third policy-shaped surface: `getBucketNotification` / `setBucketNotification` exchange a `NotificationConfiguration` XML document via `?notification`, and `removeAllBucketNotification` is sugar for setting an empty configuration. The event *stream* side (`listenBucketNotification`) is documented in [Bucket Event Notification Polling: Multi-Format Parsing and Replay Deduplication](15-bucket-event-notification-polling-multi-format-parsing-and-replay-deduplication). Sources: [minio.dart](lib/src/minio.dart#L510-L525), [minio.dart](lib/src/minio.dart#L1478-L1484), [minio.dart](lib/src/minio.dart#L1576-L1591)

## Error Behaviour and Response Validation

`validate` is the single gate for buffered responses and comes in a streamed twin, `validateStreamed`, for `getPartialObject`. Both throw `MinioS3Error` carrying the parsed `Error` model and the `MinioResponse` when the status is `>= 400`, and also when the status differs from an explicit `expect`. The buffered version tolerates an empty or non-XML body by falling back to the HTTP reason phrase, so a proxy error page produces a `MinioS3Error` rather than an XML parse exception. Sources: [minio_helpers.dart](lib/src/minio_helpers.dart#L216-L265), [minio_errors.dart](lib/src/minio_errors.dart#L87-L93)

| Situation | Result |
|---|---|
| Invalid bucket / object / prefix | `MinioInvalidBucketNameError` / `MinioInvalidObjectNameError` / `MinioInvalidPrefixError`, nothing sent |
| S3 error body (`>= 400`) | `MinioS3Error` with `error` and `response` populated |
| Unexpected success status | `MinioS3Error` with message `"<expect> expected, got <status>"` |
| `bucketExists` on a missing bucket | `false` (also for the `301`-without-`Location` case) |
| Wrong credentials on `bucketExists` | `MinioS3Error` with message `Forbidden` |
| `makeBucket` region conflict | `MinioInvalidArgumentError` |
| `statObject` without `content-length` | `size: null`, no crash |

Region resolution sits underneath all of this and is cached per bucket, which is why the first lifecycle call against a new bucket can cost an extra `GET ?location`; the mechanics, including `AuthorizationHeaderMalformed` recovery, are in [Request Pipeline, Bucket Region Caching, and AuthorizationHeaderMalformed Recovery](7-request-pipeline-bucket-region-caching-and-authorizationheadermalformed-recovery). The models these methods decode are generated and shared with the rest of the client — see [S3 Domain Models and XML Serialization Helpers](16-s3-domain-models-and-xml-serialization-helpers) and [Automated S3 Model Generation from AWS API Documentation](17-automated-s3-model-generation-from-aws-api-documentation). For behavioral guarantees and the upstream issues each fix answers, continue with [Upstream Issue Remediation and Behavioral Compatibility Guarantees](22-upstream-issue-remediation-and-behavioral-compatibility-guarantees).