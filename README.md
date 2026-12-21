<!-- ZURAFFA-LAUNCH-PROMO (valid until Dec 1, 2026) -->
## 🦒 [Zuraffa Browser](https://zuraffa.com) — now live

<div align="center">
  <a href="https://zuraffa.com"><img src="https://zuraffa.com/img/zuraffa-browser-home.jpg" alt="Zuraffa Browser — 10 Browsers. One window." width="800"></a>
</div>

**[Zuraffa Browser](https://zuraffa.com)** — the multi-tasking browser for AI agents & humans — is live on the [Mac App Store](https://apps.apple.com/app/id6811352058).

🎁 **Launch offer: 6 months free with code `ZURAFFA`** — no credit card, no subscription, no payment. Redeem in-app until **Dec 1, 2026**.

---

<p align="center">
  <h1 align="center">zuraffa_minio</h1>
</p>

A maintained fork of the [`minio`](https://pub.dev/packages/minio) package — the
pure Dart client for MinIO and Amazon S3 compatible object storage.

<p align="center">
  <a href="https://github.com/arrrrny/zuraffa_minio/actions/workflows/test.yml">
    <img src="https://github.com/arrrrny/zuraffa_minio/workflows/test/badge.svg">
  </a>
  <a href="https://pub.dev/packages/zuraffa_minio">
    <img src="https://img.shields.io/pub/v/zuraffa_minio">
  </a>
</p>

## Why a fork?

The upstream `minio` package has been unmaintained since August 2025. Its
issue tracker grew to 36 open issues, most of them unanswered, and its test
suite pointed at a public demo server that no longer exists — so the suite was
red for everyone, not just for the maintainer.

`zuraffa_minio` speaks the v8 contract: every operation of its client returns
the kernel's `Result<T, AppFailure>` and accepts the ambient `ZfaContext`, so a
call can be cancelled or time-boxed and a failure is a value, not a throw.
Migrating from `minio` is an import swap plus the typed unwrapping:

```dart
// before
final etag = await minio.putObject(...);
// after
final etag = (await minio.putObject(...))
    .getOrElse(() => throw StateError('upload failed'));
```

The class keeps its name, `Minio`, the methods keep their names and their
parameters, and the models keep their fields; what changed is the return type
of every operation. The upstream-shaped implementation the fork maintains is
internal.

The default library, `package:zuraffa_minio/zuraffa_minio.dart` (web safe),
is that typed surface: `Minio` returns the kernel's `Result` and takes the
ambient `ZfaContext` on every operation. `minio.dart` is the same client
without the model re-exports.

The models live in their own library, exactly as they did upstream:

```dart
import 'package:zuraffa_minio/models.dart';
```

They are deliberately not exported from the default library: one of them is
the S3 `<Object>` payload, hidden there under its role name `S3Object` so the
default library's surface is unchanged by the rename.

What the fork adds on top:

| | |
|---|---|
| **Dependencies** | `xml` 7 (upstream was pinned to 6.4.2), and every other pin moved to its current release |
| **Tests** | A hermetic suite that runs against a real MinIO server in CI — the upstream suite could not run at all |
| **Bug fixes** | Six reported bugs fixed, plus four more found on the way (see [What was fixed](#what-was-fixed)) |
| **Features** | The feature requests from the issue tracker: cancellation, credential renewal, presigned URL overrides, progress callbacks, parallel transfer, `objectUrl`, `removeObjectsByPrefix` |

## Usage

### Upgrading to v8

The client is created through a `Result`-returning factory, because an
invalid endpoint or port is a failure, not a throw:

```dart
final minio = Minio.create(
  endPoint: '127.0.0.1',
  accessKey: 'minioadmin',
  secretKey: 'minioadmin',
).getOrElse(() => throw StateError('invalid endpoint'));
```

Every operation then returns `Result<T, AppFailure>` and accepts a
`ZfaContext`. A client that resolves its own credentials uses
`Minio.withCredentialsProvider(...)`, which needs no placeholder keys.

### Initialize the client

**A local MinIO server**

```dart
final minio = Minio.create(
  endPoint: '127.0.0.1',
  port: 9000,
  accessKey: 'minioadmin',
  secretKey: 'minioadmin',
  useSSL: false,
).getOrElse(() => throw StateError('invalid endpoint'));
```

**Amazon S3**

```dart
final minio = Minio.create(
  endPoint: 's3.amazonaws.com',
  accessKey: 'YOUR-ACCESSKEYID',
  secretKey: 'YOUR-SECRETACCESSKEY',
  region: 'eu-central-1',
).getOrElse(() => throw StateError('invalid endpoint'));
```

### The typed v8 client

`Minio` is the typed client: every operation returns `Result<T, AppFailure>`
and accepts a `ZfaContext`, so a call can be cancelled or time-boxed and a
failure is a value, not a throw.

```dart
final minio = Minio.create(
  endPoint: '127.0.0.1',
  port: 9000,
  accessKey: 'minioadmin',
  secretKey: 'minioadmin',
  useSSL: false,
).getOrElse(() => throw StateError('invalid endpoint'));

final buckets = await minio.listBuckets();   // Result<List<Bucket>, AppFailure>
for (final bucket in buckets.getOrElse(() => const <Bucket>[])) {
  print(bucket.name);
}

minio.close();
```

### Upload and download

```dart
import 'dart:typed_data';

import 'package:zuraffa_minio/minio.dart';

Future<void> main() async {
  final minio = Minio.create(
    endPoint: '127.0.0.1',
    port: 9000,
    accessKey: 'minioadmin',
    secretKey: 'minioadmin',
    useSSL: false,
  ).getOrElse(() => throw StateError('invalid endpoint'));

  final bytes = Uint8List.fromList('hello world'.codeUnits);

  final etag = (await minio.putObject(
    'my-bucket',
    'greeting.txt',
    Stream<Uint8List>.value(bytes),
    size: bytes.length,
    onProgress: (written) => print('uploaded $written bytes'),
  )).getOrElse(() => throw StateError('upload failed'));
  print('etag: $etag');

  final data = (await minio.getObject('my-bucket', 'greeting.txt'))
      .getOrElse(() => throw StateError('download failed'));
  final buffer = BytesBuilder();
  await for (final chunk in data) {
    buffer.add(chunk);
  }
  print(String.fromCharCodes(buffer.takeBytes()));

  minio.close();
}
```

### Files

`package:zuraffa_minio/io.dart` adds the `dart:io` helpers. It is a separate
library on purpose: the default library stays web safe.

```dart
import 'package:zuraffa_minio/io.dart';

final etag = (await minio.fPutObject(
  'my-bucket',
  'picture.png',
  '/tmp/picture.png',
)).getOrElse(() => throw StateError('upload failed'));

(await minio.fGetObject(
  'my-bucket',
  'picture.png',
  '/tmp/picture-copy.png',
)).getOrElse(() => throw StateError('download failed'));
```

### Presigned URLs

```dart
// expires is a number of seconds
final url = (await minio.presignedGetObject(
  'my-bucket',
  'greeting.txt',
  expires: 3600,
)).getOrElse(() => throw StateError('presign failed'));
```

When the server the client talks to is not the host the browser reaches — a
proxy, a CDN, an internal and an external address — the presigned URL can be
generated for the public host while the client keeps talking to the internal
one:

```dart
final url = (await minio.presignedUrl(
  'GET',
  'my-bucket',
  'greeting.txt',
  expires: 3600,
  host: 'objects.example.com',
  port: 443,
  useSSL: true,
)).getOrElse(() => throw StateError('presign failed'));
```

The override is used in the url **and** in the signature, so the two can never
disagree.

### Temporary credentials

STS credentials expire. Instead of recreating the client, hand it a provider
that returns fresh credentials when they are needed:

```dart
final minio = Minio.withCredentialsProvider(
  endPoint: 's3.amazonaws.com',
  region: 'eu-central-1',
  credentialsProvider: () async {
    final session = await assumeRoleWithWebIdentity();
    return MinioCredentials(
      accessKey: session.accessKey,
      secretKey: session.secretKey,
      sessionToken: session.sessionToken,
    );
  },
).getOrElse(() => throw StateError('invalid endpoint'));
```

The provider is called before the first request is signed, and again whenever
the credentials it returned are older than `credentialsTtl` (five minutes by
default). `refreshCredentials()` forces a new resolution right away. The
`accessKey`, `secretKey` and `sessionToken` getters always report the
credentials the next request will be signed with.

### Cancelling

```dart
final token = MinioCancellationToken();
final minio = Minio.create(
  endPoint: '127.0.0.1',
  port: 9000,
  accessKey: 'minioadmin',
  secretKey: 'minioadmin',
  useSSL: false,
  cancellationToken: token,
).getOrElse(() => throw StateError('invalid endpoint'));

final upload = minio.putObject(
  'my-bucket',
  'big.bin',
  Stream<Uint8List>.value(data),
);
token.cancel();     // aborts the request that is in flight
final result = await upload;   // result is an Err<..., AppFailure>
```

Cancelling closes the underlying HTTP client, so the request that is in flight
is aborted. A request that has not been sent yet fails with a
`MinioRequestCancelledError`.

`minio.close()` aborts everything that is running as well.

### Your own HTTP client

The client is injectable, which is the escape hatch for proxies, custom
certificates and retry policies:

```dart
import 'package:http/io_client.dart';

final minio = Minio.create(
  endPoint: 'example.com',
  accessKey: '...',
  secretKey: '...',
  httpClient: IOClient(HttpClient()..badCertificateCallback = (_, _, _) => true),
).getOrElse(() => throw StateError('invalid endpoint'));
```

`package:zuraffa_minio/io.dart` has a shortcut for the certificate case:

```dart
final minio = Minio.create(
  endPoint: 'example.com',
  accessKey: '...',
  secretKey: '...',
  httpClient: createTlsHttpClient(allowInvalidCertificates: true),
).getOrElse(() => throw StateError('invalid endpoint'));
```

### Parallel transfers

```dart
// upload the parts of a multipart upload concurrently
await minio.putObject(
  'my-bucket',
  'big.bin',
  Stream<Uint8List>.value(data),
  size: data.length,
  maxParallelUploads: 4,
);

// download the object as concurrent byte ranges
final stream = (await minio.getObject(
  'my-bucket',
  'big.bin',
  parallelism: 8,
  chunkSize: 4 << 20,
)).getOrElse(() => throw StateError('download failed'));
```

### Typed artifact store (v8)

Large raw payloads — HTML dumps, screenshots, diagnostic PDFs — belong in blob
storage, not inside normalized listing documents, serialized UI, telemetry or
exception messages. The `artifacts.dart` library (v8, MIN-V8-000) implements a
typed `ArtifactStore` port on a MinIO client and hands back an
`ArtifactReference` (key + size + content hash + content type + retention)
that is safe to persist in a document store because it never embeds the
payload:

```dart
import 'package:zuraffa_minio/artifacts.dart';

final store = MinioArtifactStore(
  backend: MinioBackend(minio), // the client from "Initialize the client"
  bucket: 'artifacts',
);

// content-addressed, idempotent identity: the same bytes -> the same key
final key = ArtifactStore.contentAddressedKey('raw', pageBytes);
final ref = await store.putBytes(key, pageBytes, contentType: 'text/html');

// persist `ref` (metadata only); the bytes come back with store.get(ref.key)
final bytes = await store.getBytes(ref.key);
```

The store hashes on the way in, retries only transient failures (typed
`defaultArtifactRetryClassifier`: 5xx/429 transient, 4xx fatal, cancellation
none), honours a `MinioCancellationToken`, and never leaks payload bytes into
errors. Contract tests run without a server; a hosted smoke runs with
`MINIO_ARTIFACT_SMOKE=1`.

## Regions

The region decides two things: the AWS host the request goes to and the scope
the request is signed with. The client keeps both in sync, and it asks the
server for the region of a bucket when it does not know it yet.

If the server rejects a request because the region is wrong, it answers with
`AuthorizationHeaderMalformed` and names the region the bucket really lives
in. The client then signs and addresses the request again with that region
and remembers it for the bucket.

## What was fixed

Every fix has a regression test whose name carries the number of the upstream
issue it reproduces.

| Issue | What was wrong |
|---|---|
| [#6](https://github.com/xtyxtyx/minio-dart/issues/6) | The notification poller called `json.decode` on the XML payload MinIO sends |
| [#24](https://github.com/xtyxtyx/minio-dart/issues/24) | A negative object size failed an `assert`, which only exists in debug builds |
| [#38](https://github.com/xtyxtyx/minio-dart/issues/38) | An unknown region fell back to the global endpoint, which only accepts `us-east-1` signatures |
| [#43](https://github.com/xtyxtyx/minio-dart/issues/43) | `getRequestUrl` read the region without a null check and threw "Unexpected null value" |
| [#49](https://github.com/xtyxtyx/minio-dart/issues/49) | `listBuckets` cast the whitespace text nodes between the buckets to `XmlElement` |
| [#108](https://github.com/xtyxtyx/minio-dart/issues/108) | `statObject` read `content-length` and `last-modified` with a bang operator |

Four more bugs were found while writing those tests:

- `listIncompleteUploads` sent the `uploads` parameter twice, which broke the
  signature of every request it made.
- `listParts` and `listIncompleteUploads` read the wrong XML elements and
  therefore always reported an empty, untruncated page.
- `listParts` cast the document node to `XmlElement`, which is a `TypeError`.
- `listIncompleteUploads` failed as a whole when a single upload could not be
  inspected any more.

## Running the tests

The suite needs an S3 compatible server. By default it talks to
`127.0.0.1:9000` with the `minioadmin` credentials:

```sh
minio server /tmp/minio-data --address 127.0.0.1:9000
dart test -j 2
```

Without a server the integration tests are skipped and the offline tests still
run. The server can be pointed somewhere else:

| Variable | Default | Meaning |
|---|---|---|
| `MINIO_ENDPOINT` | `127.0.0.1` | The host of the server |
| `MINIO_PORT` | `9000` | The port of the server |
| `MINIO_USE_SSL` | `false` | Whether the server speaks TLS |
| `MINIO_ACCESS_KEY` | `minioadmin` | The access key |
| `MINIO_SECRET_KEY` | `minioadmin` | The secret key |
| `MINIO_REGION` | `us-east-1` | The region to sign for |

> MinIO's open source server is archived: the docker images are gone and
> `dl.min.io` answers `410 Gone`. The CI workflow downloads the last release
> that ships a binary and runs that.

Contributing needs Dart 3.13 or newer: the mutation gate
(`zuraffa_mutation_gate`) is a dev dependency that declares `sdk: ^3.13.0`, so
`dart pub get` fails on Dart 3.11 and 3.12 even though the package itself
supports `^3.11.0` for consumers.

The mutation gate judges the files `mutation-scope.xml` names, with the slice of
the suite that manifest declares:

```sh
# Full sweep (deliberate)
dart run zuraffa_mutation_gate:zmutation_gate --config mutation-scope.xml \
  --run mutation-scope.xml --allow-local-full

# Fast path: only the changed slice
dart run zuraffa_mutation_gate:zmutation_gate --config mutation-scope.xml \
  --run mutation-scope.xml --changed-since origin/master
```

Since 0.18.x a local sweep is changed-scope by default: it is refused unless it
proves a changed slice (`--changed-since <ref>`) or explicitly opts in to the
full scope (`--allow-local-full`).

CI runs it on a pull request's diff (`.github/workflows/mutation.yml`), and a
file joins the scope only once its sweep is 100% killed.

## API

| Bucket operations | Object operations | Presigned operations | Bucket policy & notification |
|---|---|---|---|
| `makeBucket` | `getObject` | `presignedUrl` | `getBucketNotification` |
| `listBuckets` | `getPartialObject` | `presignedGetObject` | `setBucketNotification` |
| `bucketExists` | `putObject` | `presignedPutObject` | `removeAllBucketNotification` |
| `removeBucket` | `statObject` | `presignedPostPolicy` | `listenBucketNotification` |
| `listObjects` | `copyObject` | | `getBucketPolicy` |
| `listObjectsV2` | `removeObject` | | `setBucketPolicy` |
| `listIncompleteUploads` | `removeObjects` | | |
| `listAllObjects` | `removeObjectsByPrefix` | | |
| `listAllObjectsV2` | `objectUrl` | | |
| | `initiateNewMultipartUpload` | | |
| | `uploadPart` | | |
| | `completeMultipartUpload` | | |
| | `removeIncompleteUpload` | | |

## What was added

Every addition answers an open issue of the upstream package, so the issue
tracker and the API stay traceable:

| Issue | What was added |
|---|---|
| [#4](https://github.com/xtyxtyx/minio-dart/issues/4), [#20](https://github.com/xtyxtyx/minio-dart/issues/20) | `onProgress` on `getObject` and `getPartialObject` |
| [#12](https://github.com/xtyxtyx/minio-dart/issues/12) | `objectUrl` |
| [#35](https://github.com/xtyxtyx/minio-dart/issues/35), [#98](https://github.com/xtyxtyx/minio-dart/issues/98) | `putObject(maxParallelUploads:)` |
| [#45](https://github.com/xtyxtyx/minio-dart/issues/45), [#85](https://github.com/xtyxtyx/minio-dart/issues/85), [#93](https://github.com/xtyxtyx/minio-dart/issues/93) | `MinioCancellationToken` and `MinioRequestCancelledError` |
| [#80](https://github.com/xtyxtyx/minio-dart/issues/80) | `createTlsHttpClient` |
| [#94](https://github.com/xtyxtyx/minio-dart/issues/94) | `MinioCredentials`, `credentialsProvider`, `refreshCredentials` |
| [#99](https://github.com/xtyxtyx/minio-dart/issues/99) | `removeObjectsByPrefix` |
| [#101](https://github.com/xtyxtyx/minio-dart/issues/101) | `host`, `port` and `useSSL` on the presigned calls |
| [#102](https://github.com/xtyxtyx/minio-dart/issues/102) | `uploadPart` and the multipart example |
| [#112](https://github.com/xtyxtyx/minio-dart/issues/112) | `getObject(parallelism:)` |

## License

MIT — see [LICENSE](LICENSE). The original package is MIT licensed as well;
the copyright of `xuty` is kept.
