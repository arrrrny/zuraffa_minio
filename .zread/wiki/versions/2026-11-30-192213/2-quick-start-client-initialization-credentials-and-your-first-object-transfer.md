This page takes you from zero to a working object transfer in a handful of lines. It covers the three things every `zuraffa_minio` program needs — a constructed `Minio` client, a set of credentials, and one upload followed by one download — and it deliberately stops there. The internal request pipeline, signing mathematics, multipart internals, and dynamic credential renewal each have their own pages in the catalog, linked at the end. Everything shown here is drawn directly from the package's public entrypoints and its runnable `example/` programs, so you can copy any snippet and run it.

Sources: [minio.dart](lib/minio.dart#L1-L8), [zuraffa_minio.dart](lib/zuraffa_minio.dart#L1-L26), [minio_example.dart](example/minio_example.dart#L1-L18)

## What You Need Before You Start
A quick-start program has exactly two external requirements: the Dart SDK on your machine, and an S3-compatible endpoint to talk to. That endpoint can be a **local MinIO server** running on `127.0.0.1:9000`, a hosted S3-compatible provider such as Filebase, the public MinIO playground at `play.min.io`, or **Amazon S3** itself. The client is pure Dart and web-safe, so the same code runs on the server, in a Flutter app, and in the browser — only the source of the bytes changes. The examples in this repository each target one of these backends, which makes them a reliable reference for what a minimal working program looks like.

Sources: [minio_example.dart](example/minio_example.dart#L4-L18), [filebase_example.dart](example/filebase_example.dart#L1-L9), [miniox_example.dart](example/miniox_example.dart#L1-L11), [web_upload_example.dart](example/web_upload_example.dart#L5-L32)

## Step 1 — Import the Library
You import one of two interchangeable entrypoints. `package:zuraffa_minio/minio.dart` is the classic library name and exports the client, the cancellation token, the error types, the notification poller, and the byte-stream type. `package:zuraffa_minio/zuraffa_minio.dart` is the package default and simply re-exports `minio.dart`; it exists so that `import 'package:zuraffa_minio/zuraffa_minio.dart';` reads naturally. If you also want the `dart:io` file helpers (`fPutObject`, `fGetObject`), you add `package:zuraffa_minio/io.dart` — that library is kept separate precisely so the default import stays web-safe. The S3 data models live in their own library, `package:zuraffa_minio/models.dart`, and are intentionally not re-exported because one of them is named `Object` and would shadow `dart:core`'s `Object`.

Sources: [minio.dart](lib/minio.dart#L1-L8), [zuraffa_minio.dart](lib/zuraffa_minio.dart#L1-L26), [io.dart](lib/io.dart#L1-L9), [README.md](README.md#L53-L61)

## Step 2 — Initialize the Client
Construction is a single call to the `Minio` constructor. Three parameters are **required on purpose** — `endPoint`, `accessKey`, and `secretKey` — so that a client whose keys were forgotten fails to compile instead of silently signing every request as anonymous. Everything else has a sensible default: `useSSL` is `true`, and `port` is inferred from it (`443` for HTTPS, `80` for HTTP) when you omit it. The constructor validates the endpoint and the port immediately and throws `MinioInvalidEndpointError` or `MinioInvalidPortError` if either is malformed, so configuration mistakes surface at startup rather than on the first request.

Sources: [minio.dart](lib/src/minio.dart#L54-L159), [minio_helpers.dart](lib/src/minio_helpers.dart#L75-L121)

The three most common initializations differ only in their endpoint and TLS settings, as the table below shows. Each is a complete, working client.

| Target | endPoint | port | useSSL | Notes |
|---|---|---|---|---|
| Local MinIO | `127.0.0.1` | `9000` | `false` | The default dev setup |
| MinIO playground | `play.min.io` | *(inferred)* | `true` (default) | Public demo credentials |
| Amazon S3 | `s3.amazonaws.com` | *(inferred)* | `true` (default) | Add `region:` for non-default regions |

Sources: [minio_example.dart](example/minio_example.dart#L10-L18), [miniox_example.dart](example/miniox_example.dart#L6-L11), [filebase_example.dart](example/filebase_example.dart#L3-L9), [README.md](README.md#L88-L111)

### Constructor Parameters at a Glance
The full parameter surface is small, and every optional field maps to a single well-defined behavior. Use this table as your reference when a snippet needs more than the three required keys.

| Parameter | Type | Default | Purpose |
|---|---|---|---|
| `endPoint` | `String` *(required)* | — | Host name or IPv4 address of the server |
| `accessKey` | `String` *(required)* | — | Access key (like a user id) |
| `secretKey` | `String` *(required)* | — | Secret key (like a password) |
| `port` | `int?` | `443` if `useSSL`, else `80` | TCP port |
| `useSSL` | `bool` | `true` | Use HTTPS instead of HTTP |
| `sessionToken` | `String?` | `null` | `x-amz-security-token` for temporary credentials |
| `region` | `String?` | `null` | Override the bucket-region cache |
| `pathStyle` | `bool?` | `null` | Force path-style addressing for non-AWS endpoints |
| `enableTrace` | `bool` | `false` | Print request tracing |
| `httpClient` | `http.Client?` | `null` | Inject your own HTTP client (proxies, TLS) |
| `credentialsProvider` | `MinioCredentialsProvider?` | `null` | Resolve short-lived credentials dynamically |
| `credentialsTtl` | `Duration` | `5 min` | How long resolved credentials stay fresh |
| `cancellationToken` | `MinioCancellationToken?` | `null` | Cancel in-flight and future requests |

Sources: [minio.dart](lib/src/minio.dart#L61-L89), [minio.dart](lib/src/minio.dart#L170-L239), [minio.dart](lib/src/minio.dart#L291-L298)

## Step 3 — Understand Your Credentials
For a static setup, the `accessKey` and `secretKey` you passed to the constructor are the credentials every request is signed with, and the getters `minio.accessKey`, `minio.secretKey`, and `minio.sessionToken` report exactly those values. When you are working with **temporary STS credentials**, you pass a `sessionToken` alongside the keys; the client then attaches it as the `x-amz-security-token` header. If your credentials expire and refresh themselves — the common case with short-lived STS tokens — you do not rebuild the client: you construct it with `Minio.withCredentialsProvider(...)` and hand it a function that returns fresh `MinioCredentials`. That dynamic path, its caching, and its `refreshCredentials()` escape hatch are covered in depth on the credential-provider page; for a first transfer, static keys (or keys plus a session token) are all you need.

Sources: [minio.dart](lib/src/minio.dart#L24-L52), [minio.dart](lib/src/minio.dart#L183-L220), [minio.dart](lib/src/minio.dart#L245-L278), [README.md](README.md#L194-L218)

## Step 4 — Make Your First Transfer
An upload followed by a download is the shortest complete round-trip. The web-safe path uses `putObject` with a `Stream<Uint8List>` and `getObject`, which returns a `MinioByteStream` you consume chunk by chunk. `putObject` returns the object's **ETag** as a `String`, accepts an optional `size` and an `onProgress` callback, and rejects a chunk size below 5 MB. `getObject` streams the bytes back in order and, by default, downloads sequentially; a `parallelism` argument exists but belongs to the parallel-download page. The diagram below traces the exact lifecycle from construction to cleanup.

Sources: [minio.dart](lib/src/minio.dart#L1388-L1432), [minio.dart](lib/src/minio.dart#L590-L615), [README.md](README.md#L113-L149)

```mermaid
flowchart TD
    A[Construct Minio client] --> B[Validate endpoint and port]
    B --> C{Do you have a bucket?}
    C -- No --> D[bucketExists / makeBucket]
    C -- Yes --> E[putObject: Stream of bytes]
    D --> E
    E --> F[Server returns ETag]
    F --> G[getObject: MinioByteStream]
    G --> H[Consume chunks in order]
    H --> I[minio.close releases resources]
```

Here is that round-trip as runnable code. It builds the client, uploads an in-memory buffer, reads it back, and closes the client — the same shape as the package's own README example.

```dart
import 'dart:typed_data';
import 'package:zuraffa_minio/minio.dart';

Future<void> main() async {
  final minio = Minio(
    endPoint: '127.0.0.1',
    port: 9000,
    accessKey: 'minioadmin',
    secretKey: 'minioadmin',
    useSSL: false,
  );

  final bytes = Uint8List.fromList('hello world'.codeUnits);

  final etag = await minio.putObject(
    'my-bucket',
    'greeting.txt',
    Stream<Uint8List>.value(bytes),
    size: bytes.length,
    onProgress: (written) => print('uploaded $written bytes'),
  );
  print('etag: $etag');

  final data = await minio.getObject('my-bucket', 'greeting.txt');
  final buffer = BytesBuilder();
  await for (final chunk in data) {
    buffer.add(chunk);
  }
  print(String.fromCharCodes(buffer.takeBytes()));

  minio.close();
}
```

Sources: [README.md](README.md#L115-L148), [web_upload_example.dart](example/web_upload_example.dart#L32-L69)

### When You Have Real Files
If your bytes already live on disk and you are on a platform with `dart:io` (a server, a CLI, or a Flutter mobile/desktop app — not the browser), the `io.dart` extension `MinioX` gives you two file helpers. `fPutObject` reads a file, infers its content type, and uploads it; `fGetObject` downloads to a path, resuming from a partial `.part.minio` file if one is already present. Both validate the bucket and object name first, so an invalid name fails before any network call. The two transfer styles are compared below.

Sources: [io.dart](lib/io.dart#L46-L115), [minio_example.dart](example/minio_example.dart#L44-L59), [README.md](README.md#L151-L161)

| Aspect | `putObject` / `getObject` | `fPutObject` / `fGetObject` |
|---|---|---|
| Library | `minio.dart` (web-safe) | `io.dart` (needs `dart:io`) |
| Input | `Stream<Uint8List>` | A local file path |
| Output | `MinioByteStream` | Writes to a local file path |
| Content type | You set it in `metadata` | Inferred from the file |
| Resume support | No | Yes, via a `.part.minio` file |

```dart
import 'package:zuraffa_minio/io.dart';
import 'package:zuraffa_minio/minio.dart';

// Reuse the same `minio` client from Step 2.
await minio.fPutObject('my-bucket', 'picture.png', '/tmp/picture.png');
await minio.fGetObject('my-bucket', 'picture.png', '/tmp/picture-copy.png');
```

Sources: [io.dart](lib/io.dart#L46-L114), [README.md](README.md#L156-L161), [minio_example.dart](example/minio_example.dart#L44-L59)

## A Minimal Project Layout
A starter project that uses the package looks like any Dart project: the dependency in `pubspec.yaml`, your program under `lib/` or `example/`, and — only if you use the file helpers — the extra `io.dart` import. The layout below mirrors how this repository organizes its own examples.

```text
my_app/
├── pubspec.yaml          # depends on: zuraffa_minio
├── lib/
│   └── main.dart         # import 'package:zuraffa_minio/minio.dart';
└── example/
    └── first_transfer.dart
```

Sources: [pubspec.yaml](pubspec.yaml#L1-L20), [minio_example.dart](example/minio_example.dart#L1-L18), [web_upload_example.dart](example/web_upload_example.dart#L1-L4)

## Troubleshooting Common First-Run Errors
Because the constructor validates eagerly and every transfer method validates its bucket and object names, most first-run failures are configuration problems that fail fast with a specific error type. The table below maps the symptom to the error and the fix.

| Symptom | Error type | Fix |
|---|---|---|
| Endpoint is not a domain or IP | `MinioInvalidEndpointError` | Pass a bare host or IPv4 (no scheme, no path) |
| Port outside `0–65535` | `MinioInvalidPortError` | Omit `port` to infer it, or pass a valid port |
| Bucket name rejected | `MinioInvalidBucketNameError` | Use a valid S3 bucket name |
| Object name rejected | `MinioInvalidObjectNameError` | Use a valid object key |
| Server refused the request | `MinioS3Error` | Check keys, region, and bucket permissions |
| Keys were required but missing | *(compile error)* | Supply `accessKey` and `secretKey`, or use `withCredentialsProvider` |

Sources: [minio_errors.dart](lib/src/minio_errors.dart#L5-L99), [minio.dart](lib/src/minio.dart#L144-L159), [io.dart](lib/io.dart#L55-L56), [README.md](README.md#L74-L86)

## Cleaning Up
The client owns the HTTP connection pool it creates lazily, and `close()` releases it. A client that was handed your own `httpClient` is never closed by `close()`, because that client remains your responsibility. Closing also aborts anything still in flight, so call it when you are finished — as every example in this repository does at the end of `main`.

Sources: [minio.dart](lib/src/minio.dart#L303-L335), [web_upload_example.dart](example/web_upload_example.dart#L69-L69), [README.md](README.md#L246-L246)

## Where to Go Next
You now have a constructed client, credentials, and a working round-trip. The natural next steps, in catalog order, are: understand the two library entrypoints and the web-safe versus native split in [Library Entrypoints and Web-Safe vs. Native File System APIs](3-library-entrypoints-and-web-safe-vs-native-file-system-apis); run the bundled programs in [Running the Example Applications: Local Tours, Multipart Drives, and Web Uploads](4-running-the-example-applications-local-tours-multipart-drives-and-web-uploads); and then descend into the architecture with [High-Level Architecture: From Public Facade to HTTP Transport and S3 Routing](5-high-level-architecture-from-public-facade-to-http-transport-and-s3-routing). When you need short-lived credentials, continue to [Dynamic Credential Providers and Temporary STS Token Refresh](13-dynamic-credential-providers-and-temporary-sts-token-refresh); for large-object throughput, see [Streaming Multipart Uploads and Bounded Parallel Part Execution](10-streaming-multipart-uploads-and-bounded-parallel-part-execution) and [Parallel Range Downloads: Sliding-Window Backpressure and Ordered Stream Reassembly](11-parallel-range-downloads-sliding-window-backpressure-and-ordered-stream-reassembly).