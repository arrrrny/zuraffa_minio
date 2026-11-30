`zuraffa_minio` is a **pure Dart client for MinIO and Amazon S3 compatible object storage** — a maintained fork of the once-popular `minio` package. Its defining promise is that it is a **drop-in replacement**: the public API is unchanged, so migrating is nothing more than swapping an import line. This overview explains what the package is, why the fork exists, how its four public libraries and layered internals fit together, and how to navigate the rest of this wiki. It is written for developers who are new to the package and want a mental model before diving into any single subsystem.

Sources: [pubspec.yaml](pubspec.yaml#L1-L9), [README.md](README.md#L18-L51)

## What This Package Is

At its core, the package speaks the **plain S3 wire protocol**, which means it works not only against AWS S3 but against any S3-compatible server — MinIO, Backblaze, Filebase, and others. Because it is written entirely in Dart with no native FFI, the same source runs on the Dart VM, in Flutter mobile apps, on desktop, and in the browser (as long as the browser-facing code avoids `dart:io`). The maintained fork keeps the original `Minio` class, its methods, its parameters, and its model fields exactly as they were, so existing code compiles unchanged after the import swap.

Sources: [pubspec.yaml](pubspec.yaml#L1-L3), [specs/002-upstream-fork/spec.md](specs/002-upstream-fork/spec.md#L8-L31)

## Why a Fork Exists

The upstream `minio` package has been **unmaintained since August 2025**: its issue tracker accumulated 36 open issues, and its test suite pointed at a public demo server that no longer exists, so the suite was red for everyone. Two concrete problems motivated the fork. First, upstream pinned `xml` to `6.4.2`, a version past its support window; the fork moves to the `xml` 7.x line (while relaxing the floor to `6.6.1` so it co-resolves with `vector_graphics_compiler`). Second, the abandoned test suite could not run at all, so the fork ships a **hermetic suite** that runs against a real MinIO server in CI. The table below summarizes what the fork adds on top of the unchanged API.

| Area | Upstream state | Fork adds |
|---|---|---|
| Dependencies | `xml` pinned to 6.4.2 | `xml` 7.x (floor `>=6.6.1 <8.0.0`), all pins current |
| Tests | Pointed at a dead demo server | Hermetic suite against a real MinIO server |
| Bug fixes | 36 open issues | Six reported bugs fixed, plus four found along the way |
| Features | Requests unanswered | Cancellation, credential renewal, presigned overrides, progress callbacks, parallel transfer, `objectUrl`, `removeObjectsByPrefix` |

Sources: [README.md](README.md#L30-L70), [pubspec.yaml](pubspec.yaml#L20-L43)

## The Public Surface: Four Libraries

The package deliberately exposes **four separate libraries** rather than one. The default library is web-safe; the `dart:io`-dependent helpers live in their own library so that importing the package never drags native file-system code into a browser build. The models live in a third library on purpose — one of them is named `Object`, and re-exporting it would shadow `dart:core`'s `Object` in every file that imports the package.

| Import | Purpose | Web-safe? |
|---|---|---|
| `package:zuraffa_minio/zuraffa_minio.dart` | Default entry point; re-exports `minio.dart` | Yes |
| `package:zuraffa_minio/minio.dart` | Core client, cancellation, errors, poller, stream | Yes |
| `package:zuraffa_minio/io.dart` | `dart:io` helpers: `fPutObject`, `fGetObject`, `createTlsHttpClient` | No (native only) |
| `package:zuraffa_minio/models.dart` | S3 domain models and generated XML types | Yes |

Sources: [lib/zuraffa_minio.dart](lib/zuraffa_minio.dart#L1-L26), [lib/minio.dart](lib/minio.dart#L1-L8), [lib/io.dart](lib/io.dart#L1-L46), [lib/models.dart](lib/models.dart#L1-L3)

## Architecture at a Glance

Before reading the diagram, one prerequisite: the package is organized as **layers**, where each layer only knows about the one beneath it. Your application code calls the public `Minio` facade; the facade delegates every request to an internal `MinioClient` that owns the request pipeline (region resolution, signing, retry); that client builds a URL and signs it, then hands the request to an injectable `http.Client` that performs the actual network I/O. Specialized transfer modules (multipart upload, parallel download, notification polling) sit beside the facade and reuse the same client. The diagram below shows this flow from your code down to the S3/MinIO server.

```mermaid
flowchart TD
    App["Your application code"] --> Facade["Minio facade<br/>lib/src/minio.dart"]
    Facade --> Client["MinioClient<br/>request pipeline + region cache"]
    Facade --> Uploader["MinioUploader<br/>multipart parts"]
    Facade --> Parallel["Parallel range download<br/>CountingSemaphore"]
    Facade --> Poller["NotificationPoller<br/>event stream"]
    Client --> URL["getRequestUrl<br/>endpoint + path-style"]
    Client --> Sign["signV4<br/>AWS SigV4"]
    Client --> Http["http.Client<br/>(injectable)"]
    Uploader --> Client
    Parallel --> Client
    Poller --> Client
    Http --> Server[("S3 / MinIO server")]
```

The layers map to concrete source files as follows. The `Minio` facade holds configuration, credentials, and the region cache; `MinioClient` executes the pipeline and retries once on a region mismatch; `getRequestUrl` and `signV4` are pure functions; and the three specialized modules implement bounded-concurrency transfers and event streaming.

| Layer | File | Responsibility |
|---|---|---|
| Public facade | `lib/src/minio.dart` | Config, credentials, region cache, high-level API |
| Request pipeline | `lib/src/minio_client.dart` | Sign, send, retry on `AuthorizationHeaderMalformed` |
| Endpoint resolution | `lib/src/minio_client.dart`, `lib/src/minio_s3.dart` | Virtual-host vs. path-style, AWS partitions |
| Signing | `lib/src/minio_sign.dart` | AWS Signature V4 |
| Multipart upload | `lib/src/minio_uploader.dart` | Part-by-part and parallel part upload |
| Parallel download | `lib/src/minio_parallel.dart` | Bounded range fetches, ordered reassembly |
| Notifications | `lib/src/minio_poller.dart` | Multi-format parsing, replay dedup |
| Errors | `lib/src/minio_errors.dart` | Typed exception hierarchy |

Sources: [lib/src/minio.dart](lib/src/minio.dart#L54-L159), [lib/src/minio_client.dart](lib/src/minio_client.dart#L129-L250), [lib/src/minio_client.dart](lib/src/minio_client.dart#L310-L384), [lib/src/minio_sign.dart](lib/src/minio_sign.dart#L8-L30), [lib/src/minio_s3.dart](lib/src/minio_s3.dart#L45-L63)

## Project Layout

The repository separates the **public libraries** (`lib/`), the **runnable examples** (`example/`), the **test suite** (`test/`), and the **spec-driven-development tooling** (`.specify/`, `specs/`). The `lib/src/` directory holds the implementation modules summarized above, while `lib/*.dart` are thin re-export files that define the public surface.

```
.
├── lib/
│   ├── zuraffa_minio.dart      # default, web-safe entry point
│   ├── minio.dart              # core client library
│   ├── io.dart                 # dart:io helpers (native only)
│   ├── models.dart             # S3 domain models
│   └── src/                    # implementation modules
│       ├── minio.dart          # Minio facade
│       ├── minio_client.dart   # request pipeline
│       ├── minio_s3.dart       # AWS endpoint table
│       ├── minio_sign.dart     # AWS SigV4
│       ├── minio_uploader.dart # multipart upload
│       ├── minio_parallel.dart # parallel range download
│       ├── minio_poller.dart   # notification polling
│       └── minio_models_generated.dart
├── example/                    # runnable tours
│   ├── minio_example.dart
│   ├── multipart_upload_example.dart
│   ├── web_upload_example.dart
│   ├── miniox_example.dart
│   └── filebase_example.dart
├── test/                       # hermetic + offline tests
├── specs/002-upstream-fork/    # the fork specification
└── pubspec.yaml
```

Sources: [lib/zuraffa_minio.dart](lib/zuraffa_minio.dart#L1-L26), [lib/minio.dart](lib/minio.dart#L1-L8), [example/minio_example.dart](example/minio_example.dart#L1-L20), [specs/002-upstream-fork/spec.md](specs/002-upstream-fork/spec.md#L1-L6)

## Feature and API Summary

Every feature the fork adds traces back to an open upstream issue, which keeps the issue tracker and the API mutually legible. The table below lists the headline additions and the issue each one answers; the API surface itself is organized into bucket, object, presigned, and notification groups.

| Feature | What it does | Upstream issue |
|---|---|---|
| `MinioCancellationToken` | Aborts in-flight and future requests; `close()` tears everything down | #85, #45, #93 |
| `credentialsProvider` | Resolves fresh STS credentials before each signature, cached for a TTL | #94 |
| Presigned overrides | `host`, `port`, `useSSL` on presigned calls for proxies/CDNs | #101 |
| `onProgress` | Byte-level progress on `getObject` and `getPartialObject` | #4, #20 |
| Parallel transfer | `putObject(maxParallelUploads:)` and `getObject(parallelism:, chunkSize:)` | #98, #112, #35 |
| `objectUrl` | Builds the URL of an object | #12 |
| `removeObjectsByPrefix` | Removes a "folder" and everything under it | #99 |
| `createTlsHttpClient` | Shortcut for self-signed / invalid certificates | #80 |

| Group | Representative methods |
|---|---|
| Bucket | `makeBucket`, `listBuckets`, `bucketExists`, `removeBucket`, `listObjects`, `listObjectsV2`, `listAllObjects` |
| Object | `getObject`, `getPartialObject`, `putObject`, `statObject`, `copyObject`, `removeObject`, `removeObjects` |
| Presigned | `presignedUrl`, `presignedGetObject`, `presignedPutObject`, `presignedPostPolicy` |
| Notification & policy | `getBucketNotification`, `setBucketNotification`, `listenBucketNotification`, `getBucketPolicy`, `setBucketPolicy` |

Sources: [README.md](README.md#L375-L391), [README.md](README.md#L357-L373), [lib/src/minio_errors.dart](lib/src/minio_errors.dart#L95-L99)

## How to Read This Wiki

If you are brand new, follow the **Get Started** pages in order: begin with the quick start to initialize a client and move your first object, then read how the four entry points differ so you pick the right import for web versus native, and finally run the bundled examples to see the API in motion. From there, the **Deep Dive** section opens with the high-level architecture page, which expands the layered diagram above into the full request lifecycle.

1. [Quick Start: Client Initialization, Credentials, and Your First Object Transfer](2-quick-start-client-initialization-credentials-and-your-first-object-transfer) — build a client and transfer bytes.
2. [Library Entrypoints and Web-Safe vs. Native File System APIs](3-library-entrypoints-and-web-safe-vs-native-file-system-apis) — choose the correct import.
3. [Running the Example Applications: Local Tours, Multipart Drives, and Web Uploads](4-running-the-example-applications-local-tours-multipart-drives-and-web-uploads) — see the API exercised end to end.
4. [High-Level Architecture: From Public Facade to HTTP Transport and S3 Routing](5-high-level-architecture-from-public-facade-to-http-transport-and-s3-routing) — go beneath the facade.