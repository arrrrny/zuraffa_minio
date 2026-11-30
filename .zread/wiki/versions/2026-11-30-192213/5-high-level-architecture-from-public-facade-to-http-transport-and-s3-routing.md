This page maps the vertical structure of `zuraffa_minio`: how a call to a public method such as `bucketExists` or `getObject` travels through a thin public facade, into a dedicated transport client that signs and dispatches HTTP requests, and finally out onto the wire against a correctly routed S3 endpoint. The goal is architectural orientation — you should finish this page understanding **which layer owns which responsibility** and where to look next for the mechanics of signing, region recovery, endpoint resolution, and streaming. The package is deliberately layered so that the public surface stays a drop-in replacement for the upstream `minio` API while the transport and routing concerns live in isolated files.

## The Layered Structure at a Glance

The codebase follows a strict downward dependency flow. Public entrypoint libraries re-export a single facade class, the facade delegates every network operation to one transport client, and that client alone knows how to build a URL, sign it, send it, and interpret the reply. Routing knowledge (which host serves which region, and whether a bucket goes in the path or the hostname) is factored into small, pure helper functions so it can be reasoned about and tested in isolation.

```mermaid
graph TD
    subgraph Entrypoints["Public Entrypoint Libraries"]
        Z["zuraffa_minio.dart / minio.dart"]
        IO["io.dart (dart:io helpers)"]
        M["models.dart"]
    end
    subgraph Facade["Facade Layer — src/minio.dart"]
        MINIO["Minio class<br/>public API, credentials, region cache, cancellation"]
    end
    subgraph Transport["Transport Layer — src/minio_client.dart"]
        CLIENT["MinioClient<br/>_request pipeline, sign, retry"]
        REQ["MinioRequest / MinioResponse"]
    end
    subgraph Routing["Routing & Signing Helpers"]
        S3["minio_s3.dart<br/>endpoint table"]
        HELP["minio_helpers.dart<br/>validation, URL parts"]
        SIGN["minio_sign.dart<br/>SigV4"]
    end
    HTTP["http.Client (package:http)"]

    Z --> MINIO
    IO --> MINIO
    M -. models .-> MINIO
    MINIO --> CLIENT
    CLIENT --> REQ
    CLIENT --> S3
    CLIENT --> HELP
    CLIENT --> SIGN
    CLIENT --> HTTP
```

The arrows are all one-directional: the facade never touches `http.Client` directly, and the transport client never exposes itself to library consumers. This isolation is what makes the public API stable even though the transport contains a fair amount of recovery logic. Sources: [zuraffa_minio.dart](lib/zuraffa_minio.dart#L1-L26), [minio.dart](lib/minio.dart#L1-L8), [models.dart](lib/models.dart#L1-L3)

## The Public Facade: One Class, Many Operations

The `Minio` class in `src/minio.dart` is the entire public surface. It exposes two named constructors — a static-credential constructor and a `Minio.withCredentialsProvider` constructor for short-lived STS tokens — and both funnel into a single private `Minio._` initializer that validates the endpoint and port, stores static credentials, and instantiates the transport client via `_client = MinioClient(this)`. Every public operation method (`bucketExists`, `completeMultipartUpload`, `getBucketRegion`, and the rest) follows the same shape: validate inputs, call `_client.request(...)` or `_client.requestStream(...)`, then pass the response to `validate` for error translation. The facade also owns cross-cutting state that the transport reads back through the `minio` reference: the region cache (`_regionMap`), credential resolution (`resolveCredentials`), and cancellation (`throwIfCancelled`). Sources: [minio.dart](lib/src/minio.dart#L54-L159), [minio.dart](lib/src/minio.dart#L329-L374)

| Facade Responsibility | Mechanism | Consumed By Transport |
| --- | --- | --- |
| Input validation | `MinioInvalidBucketNameError.check`, `isValidObjectName` | No — enforced before dispatch |
| Credential resolution | `resolveCredentials()` with TTL cache | Yes — awaited in `_request` |
| Region caching | `cacheRegion` / `getBucketRegion` on `_regionMap` | Yes — read to pick signing region |
| Cancellation | `throwIfCancelled()` + token wiring | Yes — checked before signing |
| Response validation | `validate` / `validateStreamed` | No — applied after return |

A representative operation makes the delegation pattern concrete. `bucketExists` validates the name, issues a `HEAD` through the transport client, validates the response, and translates a `NoSuchBucket`/`NotFound` S3 error into a plain `false` return — all without any knowledge of URLs, signatures, or hosts. Sources: [minio.dart](lib/src/minio.dart#L350-L374), [minio.dart](lib/src/minio.dart#L399-L420)

## The Transport Client: The Single Request Pipeline

`MinioClient` is the heart of the outbound path. Its private `_request` method is the one place where a request is assembled, signed, and sent, and its public `request` / `requestStream` methods wrap it. The pipeline inside `_request` runs in a fixed order: check cancellation, resolve fresh credentials, resolve the bucket region (if a bucket is involved), build the base request and URL, stamp the date and payload hash headers, compute the SigV4 authorization header, log, and finally hand the request to `minio.httpClient.send`. The public `request` wrapper adds one retry: if the server replies with an `AuthorizationHeaderMalformed` error naming a different region, it caches that region for the bucket and re-signs once against the correct region. Sources: [minio_client.dart](lib/src/minio_client.dart#L129-L186), [minio_client.dart](lib/src/minio_client.dart#L188-L250)

```mermaid
sequenceDiagram
    participant Caller
    participant Minio as Minio (facade)
    participant Client as MinioClient
    participant Sign as signV4
    participant HTTP as http.Client
    participant S3 as S3 endpoint

    Caller->>Minio: bucketExists("photos")
    Minio->>Minio: validate bucket name
    Minio->>Client: request(method: HEAD, bucket)
    Client->>Minio: throwIfCancelled()
    Client->>Minio: resolveCredentials()
    Client->>Minio: getBucketRegion(bucket)
    Client->>Client: getBaseRequest / getRequestUrl
    Client->>Client: set x-amz-date, x-amz-content-sha256
    Client->>Sign: signV4(minio, request, date, region)
    Sign-->>Client: authorization header
    Client->>HTTP: send(request)
    HTTP->>S3: HEAD /bucket
    S3-->>HTTP: 200 / 404
    HTTP-->>Client: StreamedResponse
    Client-->>Minio: MinioResponse
    Minio->>Minio: validate + map errors
    Minio-->>Caller: true / false
```

Two transport-level value types support this flow. `MinioRequest` extends `StreamedRequest` and, in its `finalize`, normalizes the body — a `String` or `Uint8List` becomes a byte stream with a computed `content-length`, while a `Stream<Uint8List>` passes through untouched and can be tapped for progress via `MaxChunkSize`. `MinioResponse` extends `BaseResponse` and buffers the whole body into `bodyBytes`, exposing a UTF-8 `body` getter, because S3 error and XML payloads are always read in full. Sources: [minio_client.dart](lib/src/minio_client.dart#L12-L107)

## S3 Routing: Turning a Region and Bucket into a URL

Routing is where the transport decides the actual host and path. `getRequestUrl` computes the effective scheme, host, port, and path from the client configuration plus the resolved region. It regionalizes the global Amazon endpoint via `getS3Endpoint`, then applies either path-style (`/bucket/object`) or virtual-host-style (`bucket.host/object`) addressing. The signed `host` header is derived from this same URL in `getBaseRequest`, which guarantees the signature and the address can never disagree. The endpoint table and partition logic live in `minio_s3.dart`, where unknown regions get their canonical regional host rather than a misleading global fallback. Sources: [minio_client.dart](lib/src/minio_client.dart#L277-L384), [minio_s3.dart](lib/src/minio_s3.dart#L36-L62)

| Routing Concern | Owner | Key Function |
| --- | --- | --- |
| Region → host | `minio_s3.dart` | `getS3Endpoint`, `isChinaRegion` |
| Amazon endpoint detection | `minio_helpers.dart` | `isAmazonEndpoint`, `isGlobalAmazonEndpoint` |
| Path vs virtual-host layout | `MinioClient` | `getRequestUrl` (reads `pathStyle`) |
| Host header consistency | `MinioClient` | `getBaseRequest` (derives from URL) |

Because these are pure functions of `(bucket, object, region, pathStyle, host/port overrides)`, routing is fully deterministic and side-effect free — a property the test suite leans on heavily. The deeper mechanics of partitions, virtual-host vs path trade-offs, and override precedence are covered in [Endpoint Resolution, Virtual-Host vs. Path-Style Addressing, and AWS Partitions](8-endpoint-resolution-virtual-host-vs-path-style-addressing-and-aws-partitions). Sources: [minio_helpers.dart](lib/src/minio_helpers.dart#L41-L73)

## The HTTP Boundary and Error Translation

The actual transport is `package:http`, reached through the `httpClient` getter on the facade. When no client is injected, one is created lazily and owned by the instance (`_ownsHttpClient`), so `close()` only closes what it created — an injected client belongs to the caller. This is the seam through which custom TLS, proxies, and connection pooling are introduced (see `io.dart`'s `createTlsHttpClient`). On the return path, `validate` and `validateStreamed` convert any status ≥ 400 into a typed `MinioS3Error`, parsing the XML error body when present and falling back to the reason phrase otherwise, so callers see domain errors rather than raw HTTP. Sources: [minio.dart](lib/src/minio.dart#L303-L335), [io.dart](lib/io.dart#L11-L40), [minio_helpers.dart](lib/src/minio_helpers.dart#L216-L265)

## Where to Go Next

Having established the vertical structure, follow the pipeline downward for the mechanics of each stage. The signing stage that `_request` invokes is dissected in [AWS Signature V4, Payload Hashing, and Canonical Request Construction](6-aws-signature-v4-payload-hashing-and-canonical-request-construction). The full `_request`/`request` sequence — region caching and the `AuthorizationHeaderMalformed` retry — is traced in [Request Pipeline, Bucket Region Caching, and AuthorizationHeaderMalformed Recovery](7-request-pipeline-bucket-region-caching-and-authorizationheadermalformed-recovery). For how a region and bucket become a concrete host and path, see [Endpoint Resolution, Virtual-Host vs. Path-Style Addressing, and AWS Partitions](8-endpoint-resolution-virtual-host-vs-path-style-addressing-and-aws-partitions). To see the facade's operation methods in full breadth, continue to [Bucket and Object Lifecycle APIs: CRUD, Pagination, Copying, and Policy Management](9-bucket-and-object-lifecycle-apis-crud-pagination-copying-and-policy-management), and for the entrypoint split between web-safe and native file APIs, revisit [Library Entrypoints and Web-Safe vs. Native File System APIs](3-library-entrypoints-and-web-safe-vs-native-file-system-apis).