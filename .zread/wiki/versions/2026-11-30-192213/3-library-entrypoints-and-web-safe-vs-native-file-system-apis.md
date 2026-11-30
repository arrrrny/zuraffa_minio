This page explains how `zuraffa_minio` is organized into multiple Dart library entrypoints, why that split exists, and how the package keeps a **web-safe core** while offering opt-in `dart:io` file helpers. Understanding this split is the key to using the client correctly on both servers (Dart VM / Flutter mobile / desktop) and in the browser. By the end you will know which import to reach for, what each entrypoint exposes, and how file-based convenience methods (`fPutObject` / `fGetObject`) relate to the stream-based primitives that work everywhere.

Sources: [zuraffa_minio.dart](lib/zuraffa_minio.dart#L1-L26), [pubspec.yaml](pubspec.yaml#L1-L10)

## The Four Entrypoints at a Glance

The package ships four public libraries under `lib/`. Each is a thin facade that re-exports a slice of the internal `lib/src/` implementation. The design goal is **isolation of platform-specific code**: anything that touches `dart:io` lives in exactly one file, so the rest of the package compiles and runs on the web.

| Import URI | Web-safe? | What it gives you |
|---|---|---|
| `package:zuraffa_minio/zuraffa_minio.dart` | Yes | Default entrypoint; re-exports `minio.dart` |
| `package:zuraffa_minio/minio.dart` | Yes | The `Minio` client, cancellation, errors, poller, stream |
| `package:zuraffa_minio/models.dart` | Yes | S3 domain models (kept separate on purpose) |
| `package:zuraffa_minio/io.dart` | **No** (`dart:io`) | `MinioX` extension: `fPutObject`, `fGetObject`, `createTlsHttpClient` |

Sources: [minio.dart](lib/minio.dart#L1-L8), [models.dart](lib/models.dart#L1-L3), [zuraffa_minio.dart](lib/zuraffa_minio.dart#L1-L26), [io.dart](lib/io.dart#L1-L44)

The diagram below shows how the public facades sit on top of the shared internal implementation, and where the `dart:io` boundary is drawn.

```mermaid
graph TD
    A["zuraffa_minio.dart<br/>(default, web-safe)"] --> B["minio.dart"]
    B --> C["src/minio.dart<br/>Minio client"]
    B --> D["src/minio_cancellation.dart"]
    B --> E["src/minio_errors.dart"]
    B --> F["src/minio_poller.dart"]
    B --> G["src/minio_stream.dart<br/>MinioByteStream"]
    H["models.dart"] --> I["src/minio_models.dart<br/>+ generated"]
    J["io.dart<br/>(dart:io ONLY)"] --> C
    J --> K["dart:io File / Directory / HttpClient"]
    C --> L["http.Client (injectable)"]
```

Sources: [minio.dart](lib/minio.dart#L1-L8), [io.dart](lib/io.dart#L1-L9), [minio_stream.dart](lib/src/minio_stream.dart#L1-L10)

## Why the Default Library Is Web-Safe

The default library (`zuraffa_minio.dart`) deliberately re-exports only `minio.dart`, and `minio.dart` in turn re-exports the client, cancellation, errors, poller, and stream libraries — **none of which import `dart:io`**. The core `Minio` class is written against `package:http`'s `http.Client` abstraction and `Stream<Uint8List>`, both of which exist on every Dart platform. This is what lets the exact same client code run in a browser and on a server.

The library doc comment states the contract explicitly: the default entry point is web-safe, and the `dart:io`-only helpers live in `package:zuraffa_minio/io.dart`. Migrating from the abandoned upstream `minio` package is therefore an import swap — the class is still `Minio` and method names are unchanged.

Sources: [zuraffa_minio.dart](lib/zuraffa_minio.dart#L1-L23), [minio.dart](lib/minio.dart#L3-L7)

## The `dart:io` Boundary: `io.dart`

`io.dart` is the **only** file in the package that imports `dart:io`. It provides two things that cannot exist on the web:

- **`createTlsHttpClient(...)`** — a factory that builds an `http.Client` backed by `dart:io`'s `HttpClient`/`IOClient`, optionally trusting a custom `SecurityContext` or skipping certificate verification (the self-signed-certificate case from upstream issue #80).
- **`extension MinioX on Minio`** — adds `fPutObject` and `fGetObject`, which read from and write to the local file system using `File` and `Directory`.

Because this file is never imported by the default library, a web build never pulls in `dart:io`. You opt into it explicitly with `import 'package:zuraffa_minio/io.dart';`.

Sources: [io.dart](lib/io.dart#L1-L44), [zuraffa_minio.dart](lib/zuraffa_minio.dart#L3-L5)

## Native File Helpers vs. Stream Primitives

The file helpers are **convenience wrappers** over the stream-based primitives. `fPutObject` validates the bucket/object name, guesses a content type from the file path via `insertContentType`, checks the 5 TB ceiling, then delegates to `putObject` with `file.openRead()` as the stream. `fGetObject` calls `statObject` and `getPartialObject`, writing to a temporary `.part.minio` file and resuming from a byte offset if a partial file already exists.

The table below contrasts the two layers so you can choose the right one for your platform.

| Concern | Native (`io.dart`) | Web-safe core (`minio.dart`) |
|---|---|---|
| Input source | `File` path on disk | `Stream<Uint8List>` |
| Output sink | `File` path on disk | `MinioByteStream` (a `StreamView<List<int>>`) |
| Content-type | Auto-probed from path (`insertContentType`) | Caller supplies `metadata['Content-Type']` |
| Resume support | Yes, via `.part.minio` + offset | Caller manages ranges via `getPartialObject` |
| Platforms | Dart VM, mobile, desktop | Every platform incl. browser |

Sources: [io.dart](lib/io.dart#L46-L115), [minio_helpers.dart](lib/src/minio_helpers.dart#L196-L214), [minio.dart](lib/src/minio.dart#L1382-L1417), [minio_stream.dart](lib/src/minio_stream.dart#L1-L10)

## Injecting Your Own HTTP Client

The `Minio` constructor accepts an optional `httpClient`. When you pass one, the client belongs to you and is **never closed** by `Minio.close()`; when you omit it, the client is created lazily and owned (and closed) by the `Minio` instance. This injection point is the escape hatch for proxies, custom TLS, and retry policies — and on the web you can supply a browser-appropriate `http.Client` (such as `BrowserClient`) while on the server you can supply `createTlsHttpClient(...)` from `io.dart`.

Sources: [minio.dart](lib/src/minio.dart#L61-L89), [minio.dart](lib/src/minio.dart#L303-L335), [io.dart](lib/io.dart#L32-L44)

## Choosing the Right Import

Use this decision flow to pick an entrypoint for your target platform.

```mermaid
flowchart TD
    Start["What are you building?"] --> Q1{"Browser / web?"}
    Q1 -->|Yes| Web["import 'package:zuraffa_minio/minio.dart'<br/>Use putObject with Stream<Uint8List>"]
    Q1 -->|No| Q2{"Reading/writing local files?"}
    Q2 -->|Yes| Native["import 'package:zuraffa_minio/io.dart'<br/>Use fPutObject / fGetObject"]
    Q2 -->|No| Core["import 'package:zuraffa_minio/minio.dart'<br/>Use stream primitives"]
    Web --> Models["Add import 'package:zuraffa_minio/models.dart'<br/>when you need model types"]
    Native --> Models
    Core --> Models
```

Sources: [zuraffa_minio.dart](lib/zuraffa_minio.dart#L10-L22), [web_upload_example.dart](example/web_upload_example.dart#L1-L31), [miniox_example.dart](example/miniox_example.dart#L1-L17)

## A Note on the `models.dart` Split

The S3 models are kept in their own library and are **deliberately not exported** from the default library. The reason is concrete: one of the generated models is named `Object`, and re-exporting it would shadow `dart:core`'s `Object` in every file that imports the package. Import `package:zuraffa_minio/models.dart` only when you actually reference model types such as `CompletedPart` or `Object`.

Sources: [zuraffa_minio.dart](lib/zuraffa_minio.dart#L19-L22), [models.dart](lib/models.dart#L1-L3)

## Where to Go Next

Now that you understand the entrypoint split and the web-safe vs. native boundary, continue with these pages:

- [Running the Example Applications: Local Tours, Multipart Drives, and Web Uploads](4-running-the-example-applications-local-tours-multipart-drives-and-web-uploads) — see the entrypoints in action through the bundled examples.
- [High-Level Architecture: From Public Facade to HTTP Transport and S3 Routing](5-high-level-architecture-from-public-facade-to-http-transport-and-s3-routing) — trace how the facade you imported flows down to the HTTP transport.
- [Streaming Multipart Uploads and Bounded Parallel Part Execution](10-streaming-multipart-uploads-and-bounded-parallel-part-execution) — understand the `putObject` stream pipeline that `fPutObject` wraps.
- [Request Cancellation, Client Lifecycle Cleanup, and Custom TLS Clients](14-request-cancellation-client-lifecycle-cleanup-and-custom-tls-clients) — deeper coverage of `close()`, cancellation, and `createTlsHttpClient`.