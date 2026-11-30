The `example/` directory ships five small, self-contained programs that double as executable documentation. Each one targets a different environment — a local MinIO server, a public playground, an S3-compatible provider, and the browser — and each one isolates a single capability so you can see a working call before wiring it into your own code. This page walks you through what every program does, how to run it, and the exact API calls it exercises, so you can pick the one that matches your goal and adapt it. It assumes you have already initialized a client; for that foundation see [Quick Start: Client Initialization, Credentials, and Your First Object Transfer](2-quick-start-client-initialization-credentials-and-your-first-object-transfer).

## The Five Programs at a Glance

Before running anything, it helps to know which program talks to which server and what it proves. Four of the five examples use the same local `minioadmin` credentials against `127.0.0.1:9000`, while two of them (`miniox_example.dart` and `filebase_example.dart`) point at remote, S3-compatible hosts instead. The table below is your map; the diagram that follows shows the decision you make when choosing what to run.

| Example file | Target server | Demonstrates | Requires local server? |
|---|---|---|---|
| `minio_example.dart` | `127.0.0.1:9000` | A full tour: buckets, upload, copy, list, stat, presign, notifications | Yes |
| `multipart_upload_example.dart` | `127.0.0.1:9000` | Driving a multipart upload by hand, part by part | Yes |
| `web_upload_example.dart` | `127.0.0.1:9000` | A web-safe streaming `putObject` from raw bytes | Yes |
| `miniox_example.dart` | `play.min.io` | A minimal round-trip against the public MinIO playground | No |
| `filebase_example.dart` | `s3.filebase.com` | Listing buckets and objects on an S3-compatible provider | No |

Sources: [minio_example.dart](example/minio_example.dart#L10-L18), [multipart_upload_example.dart](example/multipart_upload_example.dart#L19-L32), [web_upload_example.dart](example/web_upload_example.dart#L32-L39), [miniox_example.dart](example/miniox_example.dart#L6-L11), [filebase_example.dart](example/filebase_example.dart#L3-L9)

```mermaid
flowchart TD
    A[Pick an example] --> B{What do you want to see?}
    B -->|Full API tour| C[minio_example.dart]
    B -->|Manual multipart| D[multipart_upload_example.dart]
    B -->|Browser / raw bytes| E[web_upload_example.dart]
    B -->|No local server| F{Which remote?}
    F -->|Public playground| G[miniox_example.dart]
    F -->|S3-compatible provider| H[filebase_example.dart]
    C --> I[Start local MinIO on 127.0.0.1:9000]
    D --> I
    E --> I
    G --> J[dart run example/...]
    H --> J
    I --> J
```

## Prerequisites: Starting a Local MinIO Server

Three of the examples expect a server already listening on `127.0.0.1:9000` with the default `minioadmin` / `minioadmin` credentials. You start one with a single command, pointing it at any writable data directory. The same server and credentials are used by the test suite, so if you have run the tests you already have this set up; see [Hermetic Test Suite Architecture and MinIO Server Integration](19-hermetic-test-suite-architecture-and-minio-server-integration) for the broader picture.

```sh
minio server /tmp/minio-data --address 127.0.0.1:9000
```

Once the server is up, every local example is launched with `dart run` from the repository root. There is no build step and no extra configuration — the endpoints and keys are baked into each file as constants. Sources: [README.md](README.md#L331-L339), [minio_example.dart](example/minio_example.dart#L6-L9)

## The Local Tour: `minio_example.dart`

This is the canonical first run. It creates a bucket if it does not exist, subscribes to creation events, uploads `example/custed.png`, and then exercises the read, copy, list, and delete paths before tearing everything down again. Reading the program top to bottom is the fastest way to understand the shape of the API, because it is deliberately linear: every call feeds the narrative of one object's lifecycle. The `fPutObject` and `fGetObject` helpers it uses are the file-system convenience wrappers, which read and write local files for you. Sources: [minio_example.dart](example/minio_example.dart#L20-L46), [io.dart](lib/io.dart#L46-L76)

```mermaid
flowchart LR
    A[Create bucket] --> B[Listen for events]
    B --> C[Upload custed.png]
    C --> D[Presign a GET url]
    D --> E[Copy object twice]
    E --> F[Download copy1]
    F --> G[List objects v1 and v2]
    G --> H[Stat object]
    H --> I[Remove objects and bucket]
    I --> J[Stop poller]
```

The order of operations matters for beginners, so the table below pairs each printed section of output with the call that produced it. When you run the program you will see these `--- ...` markers scroll by, which gives you a live checklist that the tour is progressing correctly.

| Output marker | API call | What it proves |
|---|---|---|
| `bucket ... created` | `bucketExists` / `makeBucket` | Idempotent bucket creation |
| `--- event: ...` | `listenBucketNotification` | Live event stream |
| `--- object region:` | `getBucketRegion` | Region resolution |
| `--- etag:` | `fPutObject` | File upload |
| `--- presigned url:` | `presignedGetObject` | Time-limited download link |
| `--- copy1 / copy2 etag:` | `copyObject` | Server-side copy |
| `--- objects:` / `(v2)` | `listObjects` / `listObjectsV2` | Pagination |
| `--- object stat:` | `statObject` | Metadata and size |

Sources: [minio_example.dart](example/minio_example.dart#L25-L90), [minio.dart](lib/src/minio.dart#L432-L437), [minio.dart](lib/src/minio.dart#L1155-L1179)

Two details are worth internalizing. First, the notification poller is started before the upload so it can observe the `s3:ObjectCreated:*` event, and it is explicitly stopped with `poller.stop()` at the very end — an unstopped poller keeps listening. Second, the copy source is addressed as `'$bucket/$object'`, the `bucket/object` form the copy API expects. Sources: [minio_example.dart](example/minio_example.dart#L32-L38), [minio.dart](lib/src/minio.dart#L841-L854)

## Uploading by Hand: `multipart_upload_example.dart`

Where the tour uploads through a single high-level call, this example exposes the three underlying steps of a multipart upload so you can see the mechanism. It builds two 5 MiB parts in memory — 5 MiB is the smallest part S3 accepts — asks the server for an upload id, uploads each part, and then completes the upload by listing the parts in order. The header comment ties this directly to the upstream feature request it satisfies. Sources: [multipart_upload_example.dart](example/multipart_upload_example.dart#L1-L13), [multipart_upload_example.dart](example/multipart_upload_example.dart#L38-L48)

```mermaid
flowchart TD
    A[initiateNewMultipartUpload] --> B[uploadPart 1]
    B --> C[uploadPart 2]
    C --> D[completeMultipartUpload]
    D --> E[statObject to confirm size]
    E --> F{Error?}
    F -->|No| G[removeObject cleanup]
    F -->|Yes| H[removeIncompleteUpload]
    H --> I[rethrow]
```

The three calls map cleanly onto the S3 multipart protocol, and each returns a value the next step needs. `initiateNewMultipartUpload` returns the `uploadId`; each `uploadPart` returns that part's ETag; and `completeMultipartUpload` takes a list of `CompletedPart` objects pairing each ETag with its part number. The `try`/`catch` is not optional in real code: if anything fails, `removeIncompleteUpload` clears the half-finished upload so you do not leave orphaned parts behind. Sources: [multipart_upload_example.dart](example/multipart_upload_example.dart#L44-L84), [minio.dart](lib/src/minio.dart#L729-L749), [minio.dart](lib/src/minio_models_generated.dart#L635-L665)

| Call | Input | Returns |
|---|---|---|
| `initiateNewMultipartUpload` | bucket, object, metadata | `uploadId` |
| `uploadPart` | bucket, object, uploadId, partNumber, bytes | part ETag |
| `completeMultipartUpload` | bucket, object, uploadId, `List<CompletedPart>` | final ETag |
| `removeIncompleteUpload` | bucket, object | (cleanup on failure) |

Sources: [minio.dart](lib/src/minio.dart#L399-L429), [minio.dart](lib/src/minio.dart#L1442-L1476), [minio.dart](lib/src/minio.dart#L1497-L1512)

If your goal is simply to upload a large file without managing parts yourself, you do not need this ceremony — the high-level `putObject` does the same thing internally and even lets you raise `maxParallelUploads` to run parts concurrently. The comparison below makes the tradeoff explicit; the concurrent behavior is covered in depth in [Streaming Multipart Uploads and Bounded Parallel Part Execution](10-streaming-multipart-uploads-and-bounded-parallel-part-execution). Sources: [minio.dart](lib/src/minio.dart#L1382-L1432)

| Approach | You manage parts? | Best when |
|---|---|---|
| `putObject` (high-level) | No | You just want bytes uploaded |
| Manual `initiate`/`uploadPart`/`complete` | Yes | You need custom part control or parallelism |

## Uploading from the Browser: `web_upload_example.dart`

This example is web-safe: it uses no `dart:io`, so the same code compiles for the browser and the server. Instead of a `File`, the bytes arrive as a `Stream<Uint8List>`, which is exactly what `putObject` consumes. The program fills a buffer, streams it up with a progress callback, and then mints a presigned GET link the browser can use without holding credentials. Sources: [web_upload_example.dart](example/web_upload_example.dart#L5-L31), [web_upload_example.dart](example/web_upload_example.dart#L48-L67)

The documentation embedded in the file flags two browser-only hazards that every web developer must respect. First, signing happens **in the browser**, so the access key is visible to anyone using the page — use a presigned URL for anything sensitive. Second, the bucket must allow your page's origin through **CORS**, or the browser blocks the request before it ever leaves. Both concerns disappear when the identical code runs server-side, because the client itself is pure Dart. Sources: [web_upload_example.dart](example/web_upload_example.dart#L23-L31)

| Parameter to `putObject` | Value in the example | Purpose |
|---|---|---|
| `data` | `Stream<Uint8List>.value(bytes)` | The payload, streamed |
| `size` | `bytes.length` | Total size for progress and part sizing |
| `metadata` | `{'Content-Type': 'image/png'}` | Object content type |
| `onProgress` | callback | Reports bytes written so far |

Sources: [web_upload_example.dart](example/web_upload_example.dart#L51-L60), [minio.dart](lib/src/minio.dart#L1388-L1397)

## Remote Playground and S3-Compatible Providers

Not every example needs a local server. `miniox_example.dart` is the smallest possible round-trip against MinIO's public playground at `play.min.io`: it uploads one image and asserts the reported size matches the local file. It is handy for confirming your toolchain works end to end without standing up a server, but remember the playground is shared and public — never put anything private there. Sources: [miniox_example.dart](example/miniox_example.dart#L1-L17)

`filebase_example.dart` shows the client talking to a different S3-compatible provider, `s3.filebase.com`, over SSL. It lists buckets and then the objects in the first one. The credentials are placeholders (`<YOUR_ACCESS_KEY>`), so you must substitute your own before it will run — this file is a template for pointing the client at any S3-compatible endpoint, not a copy-and-run program. Sources: [filebase_example.dart](example/filebase_example.dart#L3-L16)

## Running and Troubleshooting

Because the local examples hard-code their endpoints, most first-run failures come from the server not being up or the credentials not matching. The table below maps the symptoms you are likely to hit to their cause and fix, so a failed run becomes a quick diagnosis rather than a mystery.

| Symptom | Likely cause | Fix |
|---|---|---|
| Connection refused on `127.0.0.1:9000` | No local server running | Start `minio server` as shown above |
| Access denied / signature errors | Keys are not `minioadmin` | Use the default credentials or edit the file |
| Browser request blocked | Missing CORS on the bucket | Configure the bucket CORS to allow your origin |
| `filebase` example fails to authenticate | Placeholder keys left in place | Replace `<YOUR_ACCESS_KEY>` / `<YOUR_SECRET_KEY>` |
| Half-finished upload left behind | A part step threw | `removeIncompleteUpload` runs automatically in the example |

Sources: [minio_example.dart](example/minio_example.dart#L11-L18), [web_upload_example.dart](example/web_upload_example.dart#L27-L28), [filebase_example.dart](example/filebase_example.dart#L5-L8), [multipart_upload_example.dart](example/multipart_upload_example.dart#L77-L81)

## Where to Go Next

Now that you have seen the examples run, you can connect each one to the deeper mechanics behind it. To understand why the file-system helpers exist and when to prefer the web-safe entrypoints, read [Library Entrypoints and Web-Safe vs. Native File System APIs](3-library-entrypoints-and-web-safe-vs-native-file-system-apis). To go beneath the multipart example, continue to [Streaming Multipart Uploads and Bounded Parallel Part Execution](10-streaming-multipart-uploads-and-bounded-parallel-part-execution), and for the presigned links you generated in both the tour and the web example, see [Presigned URLs, POST Policies, and Custom Host/Port Overrides](12-presigned-urls-post-policies-and-custom-host-port-overrides). Finally, the event stream from the tour is explained fully in [Bucket Event Notification Polling: Multi-Format Parsing and Replay Deduplication](15-bucket-event-notification-polling-multi-format-parsing-and-replay-deduplication).