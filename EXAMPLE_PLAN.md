---
schema_version: 1
repo: arrrrny/zuraffa_minio
layout: single-dart
primary_package: zuraffa_minio@8.0.0-dev.66
generated_from_commit: b7bb00b
existing_example_status: non-pubdev
packages:
  - name: zuraffa_minio
    path: .
    kind: dart
    example_dir: example
    entrypoint: example/bin/zuraffa_minio_example.dart
total_requirements: 11
---

# Example Plan — zuraffa_minio

## 1. Package Mission, Ecosystem Role & Repo Rules

- **Mission**: A maintained pure-Dart fork of the abandoned `minio` package for MinIO and Amazon S3 compatible object storage, modernized onto `xml` 7 and the Zuraffa v8 typed contract (`Result<T, AppFailure>` + `ZfaContext` cancellation/deadlines on every operation), plus a typed content-addressed `MinioArtifactStore`.
- **Ecosystem role**: Storage driver companion package built over `zuraffa_core` (`^8.0.0-dev.58`), `zorphy_annotation`, `http`, `xml` 7, and `path`. Consumed by `zuraffa_storage` (`MinioClient`, artifact upload hooks) and downstream Zuraffa apps.
- **Package & barrel inventory**:
  - Package name (`pubspec.yaml`): `zuraffa_minio` (`8.0.0-dev.66`, Dart SDK `^3.14.0`).
  - Public barrels (5 total):
    - `lib/zuraffa_minio.dart` (`package:zuraffa_minio/zuraffa_minio.dart`) — 788 total symbols (296 primary, 125 Zorphy companion parents / 492 companions); web-safe default entry point re-exporting `minio.dart`, `models.dart hide S3Object`, and `src/minio_core.dart`, plus 3 `package:zuraffa_core/runtime.dart` symbols.
    - `lib/minio.dart` (`package:zuraffa_minio/minio.dart`) — 26 total symbols (26 primary), plus 3 `package:zuraffa_core/runtime.dart` symbols.
    - `lib/models.dart` (`package:zuraffa_minio/models.dart`) — 763 total symbols (267 primary: 137 base models + 126 `*Xml` companion classes + 4 XML helper functions; 126 Zorphy companion parents / 496 companions).
    - `lib/io.dart` (`package:zuraffa_minio/io.dart`) — `dart:io` helpers: `MinioX`, `MinioUpstreamX` (2 extension symbols in scan JSON) **plus** top-level function `createTlsHttpClient` (present directly in `lib/io.dart`).
    - `lib/artifacts.dart` (`package:zuraffa_minio/artifacts.dart`) — 30 total symbols (22 primary, 2 Zorphy companion parents / 8 companions).
  - CLI executables: none.
- **Mandatory repo rules** (from `AGENTS.md` and `~/.agents/AGENTS.md`):
  - Zorphy/zfa CLI generation rule: never hand-write `$Entity` specs or hand-edit `*.zorphy.dart` files; regenerate via `zorphy` / `build_runner`.
  - Typed failures only: `Minio.create` and every client/artifact operation returns `Result<T, AppFailure>` instead of throwing raw exceptions.
  - Web-safety boundary: `dart:io` lives strictly in `package:zuraffa_minio/io.dart`; default `zuraffa_minio.dart`, `minio.dart`, `models.dart`, and `artifacts.dart` remain web-safe.
  - Misfire rule: stop on the first misfire, report it to the owning repo, apply a minimal isolated workaround with a link comment, and log it in Section 6.
  - Spelling rule: GitHub owner is `arrrrny` (exactly four `r`s).

## 2. Current Example Audit & Pub.dev Compliance Gap

**CRITICAL non-pubdev finding**: `example/` currently contains **5 legacy Dart files** (335 lines total, plus `custed.png` and a stub `example/README.md`) with **NO `example/pubspec.yaml`**:
- `example/minio_example.dart` (109 lines) — requires a live MinIO server at `127.0.0.1:9000`.
- `example/multipart_upload_example.dart` (98 lines) — requires a live MinIO server at `127.0.0.1:9000`.
- `example/web_upload_example.dart` (80 lines) — demonstrates `Stream<Uint8List>` upload (no `pubspec.yaml`, non-runnable standalone).
- `example/miniox_example.dart` (25 lines) — points at external `play.min.io` with hardcoded public demo credentials (`Q3AM3UQ867SPQQA43P2F` / redacted secret).
- `example/filebase_example.dart` (23 lines) — points at external `s3.filebase.com` with placeholder `<YOUR_ACCESS_KEY>` / `<YOUR_SECRET_KEY>`.

None of these 5 files are offline, deterministic, or self-verifying, and without `example/pubspec.yaml` the package fails pub.dev example discovery. They should be preserved/replaced cleanly or superseded by `example/bin/zuraffa_minio_example.dart` while documenting legacy snippets in `example/README.md`.

| Check | Current State | Required Target | Gap? |
| ----- | ------------- | --------------- | ---- |
| Example directory location | `example/` exists at package root | Pub.dev-discoverable `example/` inside `zuraffa_minio` | No |
| `example/pubspec.yaml` | **Missing** | `publish_to: none` + `zuraffa_minio: { path: ../ }` dependency | Yes |
| `example/README.md` | Stub snippet only | Full feature × surface × assertion table + run commands | Yes |
| Entrypoint (`example/bin/zuraffa_minio_example.dart`) | 5 legacy non-offline scripts (335 lines), no self-verifying runner | Self-verifying runnable demo exiting non-zero on failure | Yes |
| Headless verification test | Not required (pure Dart package; CLI entrypoint self-verifies) | Optional parity or `dart run` self-verifying exit code 0 | No |
| Primary API coverage | `2 / 296` in `zuraffa_minio.dart`; `1 / 26` in `minio.dart`; `1 / 267` in `models.dart`; `0 / 2` in `io.dart`; `0 / 22` in `artifacts.dart` | 100% of primary symbols across all 5 barrels offline | Yes |

## 3. Execution & Verification Harness

Exact commands `package-example-build` must run offline and deterministically:

```bash
cd example
# 1. Resolve local path dependencies
dart pub get

# 2. Code generation (only if example adds its own Zorphy types)
# zorphy build

# 3. Format & static analysis
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos

# 4. Run self-verifying example
dart run
```

- **Exit-code & output contract**: Prints `[PASS] REQ-XX: <title>` for each requirement, `[WORKAROUND arrrrny/<repo>#N]` or `[BLOCKED arrrrny/<repo>#N]` if an issue was filed, and ends with `ALL CHECKS PASSED` (exit 0). Any unexpected assertion failure exits non-zero.
- **Offline determinism strategy**: Spin up an in-process loopback S3-compatible `HttpServer.bind(InternetAddress.loopbackIPv4, 0)` that serves deterministic XML responses (buckets, ListObjectsV1/V2, multipart upload initiation/part/complete/list, StatObject HEAD headers, copy object, delete objects, S3 error XML, notification chunked JSON streams). Use `Directory.systemTemp.createTempSync()` for `io.dart` (`fPutObject` / `fGetObject`) and clean it up in `finally`. Never connect to `play.min.io`, `s3.filebase.com`, or an external port `9000` server.

## 4. Exhaustive Requirements Matrix

| ID | Package / Barrel | Feature Area | Public Surface | Core Assertions | Status |
| -- | ---------------- | ------------ | -------------- | --------------- | ------ |
| REQ-01 | `zuraffa_minio` / `minio.dart` | Client Factory, Credentials & Validation Errors | `Minio`, `MinioResultClient`, `MinioCredentials`, `MinioCredentialsProvider`, 12 validation error types | Valid `Minio.create`, dynamic credential renewal, invalid endpoint/port/bucket/object/key/policy/date/prefix/expires mapped to typed `AppFailure` | PASS |
| REQ-02 | `zuraffa_minio` / `minio.dart` + `models.dart` | Buckets, Objects, Streams & Cancellation | `Minio`, `MinioByteStream`, `MinioCancellationToken`, `MinioError`, `MinioIncorrectSizeError`, `MinioInvalidXMLError`, `MinioS3Error`, `MinioRequestCancelledError`, `ListObjectsResult`, `ListObjectsOutput`, `ListObjectsV2Output`, `StatObjectResult`, `CopyConditions`, `PostPolicy`, `PostPolicyResult` | Loopback make/list/stat/put/get/copy/remove/presigned/objectUrl/removeObjectsByPrefix, cancellation & S3 XML error mapping | WORKAROUND(#64, #65, #66) |
| REQ-03 | `zuraffa_minio` / `minio.dart` + `models.dart` | Multipart Upload & Batch Delete | `CompleteMultipartUpload`, `CompletedMultipartUpload`, `CompletedPart`, `ListMultipartUploadsOutput`, `ListPartsOutput`, `IncompleteUpload`, `MultipartUpload`, `Part`, `CopyObjectResult`, `CopyPartResult`, `Initiator`, `Owner`, `Delete`, `DeletedObject`, `DeleteMarkerEntry`, `ObjectIdentifier` | Initiate/upload-part/list-parts/complete/abort multipart flow over loopback server + XML round-trips + batch delete | WORKAROUND(#67, #68) |
| REQ-04 | `zuraffa_minio` / `minio.dart` + `models.dart` | Notification Polling & Event Models | `NotificationPoller`, `parseNotificationRecords`, `eventKey`, notification configuration models & `*Xml` | Poller receives event records from loopback server, `parseNotificationRecords` + `eventKey` extract keys, config XML round-trips | PASS |
| REQ-05 | `zuraffa_minio` / `io.dart` | `dart:io` Helpers & Custom TLS | `MinioX`, `MinioUpstreamX`, `createTlsHttpClient` | `fPutObject` / `fGetObject` temp-dir byte parity, cancellation, `createTlsHttpClient` instantiation & close | PASS |
| REQ-06 | `zuraffa_minio` / `artifacts.dart` | Typed v8 Artifact Store & Retry | All 22 primary symbols (`ArtifactReference`, `ArtifactRetention`, `ArtifactRetryClass`, exceptions, `ArtifactStore`, `MinioArtifactBackend`, `MinioBackend`, `MinioArtifactStore`, helpers) | Content-addressed `putBytes`/`get`, metadata-only `ArtifactReference` wire round-trip, retention parsing, retry classification | PASS |
| REQ-07 | `zuraffa_minio` / `models.dart` | S3 Models: Buckets, ACL, CORS, Website & Logging | Bucket/ACL/CORS/website/logging/accelerate/payment/public-access/policy models + `*Xml` | XML round-trips and Zorphy companion equality/`copyWith` checks on representative cluster models | WORKAROUND(#69) |
| REQ-08 | `zuraffa_minio` / `models.dart` | S3 Models: Versioning, Lifecycle & Replication | Versioning/lifecycle/transition/replication/version models + `*Xml` | XML round-trips and Zorphy companion checks on lifecycle rules, noncurrent transitions, replication filters | PASS |
| REQ-09 | `zuraffa_minio` / `models.dart` | S3 Models: Encryption, Object Lock, Tagging & Analytics | Encryption/KMS/Object Lock/retention/legal hold/tags/analytics/inventory/metrics models + `*Xml` | XML round-trips and Zorphy companion checks on SSE rules, lock retention, tags, analytics/inventory/metrics | PASS |
| REQ-10 | `zuraffa_minio` / `models.dart` | S3 Models: Select, Restore, Events & XML Helpers | Select/CSV/JSON/Parquet/event-stream/restore/error/`S3Object` models + `*Xml` + `getProp`, `listFromXml`, `eventsFromXml`, `configurationsFromXml` | Event-stream & select XML round-trips, `S3Object` direct import from `models.dart`, all 4 XML helper functions | PASS |
| REQ-11 | `zuraffa_minio` / `zuraffa_minio.dart` | Default Barrel Parity & `S3Object` Hide Rule | `zuraffa_minio.dart` re-export surface (`minio.dart` + `models.dart hide S3Object` + `Result`/`AppFailure`/`ZfaContext`) | Default barrel works standalone without importing `models.dart`; probes `S3Object` hide vs leaked companion suffixes (see open PRs #62/#63) | PASS |

### REQ-01: Client Factory, Credential Renewal & Validation Errors

- **Package & Barrel(s)**: `zuraffa_minio` — `package:zuraffa_minio/minio.dart`
- **Target Example File(s)**: `example/bin/zuraffa_minio_example.dart`
- **Public Surface Covered**: `Minio`, `MinioResultClient`, `MinioCredentials`, `MinioCredentialsProvider`, `MinioAnonymousRequestError`, `MinioInvalidArgumentError`, `MinioInvalidPortError`, `MinioInvalidEndpointError`, `MinioInvalidBucketNameError`, `MinioInvalidObjectNameError`, `MinioAccessKeyRequiredError`, `MinioSecretKeyRequiredError`, `MinioExpiresParamError`, `MinioInvalidDateError`, `MinioInvalidPrefixError`, `MinioInvalidBucketPolicyError`
- **Scenario to Implement**: Construct `Minio` via `Minio.create(...)` with static credentials and with a rotating `MinioCredentialsProvider` returning updated `MinioCredentials`. Trigger validation error paths (bad endpoint, invalid port, bad bucket/object name, missing access/secret key, invalid expiry/date/prefix/bucket policy, anonymous restricted request) and verify each error class and `Result` failure mapping.
- **Assertions Required**:
  - Valid `Minio.create` returns `Ok<Minio, AppFailure>`.
  - Credential provider callback is invoked on renewal and updates request signing.
  - All 12 validation/config error types construct cleanly and invalid inputs yield `Err(AppFailure)` rather than uncaught throws.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Probe `Minio.create` with IPv6/empty endpoint and port `0` / `70000`.
  - Confirm `MinioResultClient` never exposes raw exceptions from invalid arguments.

### REQ-02: Bucket/Object Operations, Streams, Cancellation & Error Mapping

- **Package & Barrel(s)**: `zuraffa_minio` — `package:zuraffa_minio/minio.dart`, `package:zuraffa_minio/models.dart`
- **Target Example File(s)**: `example/bin/zuraffa_minio_example.dart`
- **Public Surface Covered**: `Minio`, `MinioByteStream`, `MinioCancellationToken`, `MinioError`, `MinioIncorrectSizeError`, `MinioInvalidXMLError`, `MinioS3Error`, `MinioRequestCancelledError`, `ListObjectsResult`, `ListObjectsOutput`, `ListObjectsV2Output`, `StatObjectResult`, `CopyConditions`, `PostPolicy`, `PostPolicyResult`
- **Scenario to Implement**: Run a full bucket & object lifecycle against the loopback S3 `HttpServer`: `makeBucket`, `bucketExists`, `listBuckets`, `putObject` (with `onProgress`), `statObject`, `getObject` (`MinioByteStream`), `listObjects` / `listObjectsV2`, `copyObject` with `CopyConditions`, `presignedGetObject` / `objectUrl`, `postPolicy` (`PostPolicy` → `PostPolicyResult`), `removeObject`, and `removeObjectsByPrefix`. Cancel an in-flight call via `MinioCancellationToken` and `ZfaContext`; simulate S3 XML error, malformed XML, and wrong content-length.
- **Assertions Required**:
  - Uploaded bytes match downloaded `MinioByteStream` bytes; progress callbacks fire monotonically.
  - `ListObjectsOutput`, `ListObjectsV2Output`, `ListObjectsResult`, and `StatObjectResult` populate keys, sizes, and ETags accurately.
  - Cancellation yields `Err` carrying cancellation failure (and `MinioRequestCancelledError` / `MinioS3Error` / `MinioInvalidXMLError` / `MinioIncorrectSizeError` / `MinioError` behave consistently).
  - `PostPolicy` generates signed `PostPolicyResult` fields without network access.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Verify `putObject` with stream size mismatch produces typed failure (`MinioIncorrectSizeError` mapped to `AppFailure`).
  - Verify malformed XML body returns `MinioInvalidXMLError` mapped to `AppFailure`, not `XmlParserException`.

### REQ-03: Multipart Upload, Copy Parts & Batch Delete

- **Package & Barrel(s)**: `zuraffa_minio` — `package:zuraffa_minio/minio.dart`, `package:zuraffa_minio/models.dart`
- **Target Example File(s)**: `example/bin/zuraffa_minio_example.dart`
- **Public Surface Covered**: `CompleteMultipartUpload`, `CompletedMultipartUpload`, `CompletedPart`, `ListMultipartUploadsOutput`, `ListPartsOutput`, `IncompleteUpload`, `MultipartUpload`, `Part`, `CopyObjectResult`, `CopyPartResult`, `Initiator`, `Owner`, `Delete`, `DeletedObject`, `DeleteMarkerEntry`, `ObjectIdentifier`
- **Scenario to Implement**: Drive a multi-part upload against the loopback S3 server (initiate upload, upload 2 parts, list active multipart uploads, list parts, complete multipart upload; plus abort path for an incomplete upload). Exercise copy-object/copy-part result models and batch delete request/response models (`Delete`, `ObjectIdentifier`, `DeletedObject`, `DeleteMarkerEntry`).
- **Assertions Required**:
  - Multipart XML sent to loopback server contains sorted `CompletedPart` numbers and ETags.
  - `ListMultipartUploadsOutput`, `ListPartsOutput`, `IncompleteUpload`, `CopyObjectResult`, `CopyPartResult`, `Initiator`, and `Owner` round-trip accurately.
  - Batch delete serializes `<Delete>` XML and parses deleted/delete-marker responses.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Probe out-of-order part completion and empty ETag quoting in `CompletedPart`.

### REQ-04: Notification Polling & Event Parsing

- **Package & Barrel(s)**: `zuraffa_minio` — `package:zuraffa_minio/minio.dart`, `package:zuraffa_minio/models.dart`
- **Target Example File(s)**: `example/bin/zuraffa_minio_example.dart`
- **Public Surface Covered**: `NotificationPoller`, `parseNotificationRecords`, `eventKey`, `NotificationConfiguration`, `NotificationConfigurationDeprecated`, `NotificationConfigurationFilter`, `CloudFunctionConfiguration`, `LambdaFunctionConfiguration`, `QueueConfiguration`, `QueueConfigurationDeprecated`, `TopicConfiguration`, `TopicConfigurationDeprecated`, `S3KeyFilter`, `FilterRule` (plus matching `*Xml` classes)
- **Scenario to Implement**: Feed chunked S3 notification JSON records from the loopback server into `NotificationPoller`, cancel polling cleanly after receiving expected records, call `parseNotificationRecords` and `eventKey` directly, and round-trip bucket notification configuration models through XML.
- **Assertions Required**:
  - `NotificationPoller` emits parsed event records and stops cleanly on `stop()` / cancel without hanging sockets.
  - `parseNotificationRecords` extracts all records and `eventKey` extracts the expected object key (including URL-encoded characters).
  - Notification configuration models round-trip cleanly with `*Xml` codecs.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Probe empty keep-alive newline chunks and URL-encoded object keys (`+` / `%20`) in `eventKey`.

### REQ-05: `dart:io` File Transfer Extensions & Custom TLS Client

- **Package & Barrel(s)**: `zuraffa_minio` — `package:zuraffa_minio/io.dart`
- **Target Example File(s)**: `example/bin/zuraffa_minio_example.dart`
- **Public Surface Covered**: `MinioX`, `MinioUpstreamX`, `createTlsHttpClient`
- **Scenario to Implement**: Write a fixture file in `Directory.systemTemp.createTempSync()`, upload it to the loopback S3 server via `MinioX.fPutObject`, download it to a second temp path via `MinioX.fGetObject`, verify byte equality and progress callbacks, cancel a call via `ZfaContext`, and verify `MinioUpstreamX` (if testable via extension interface) and `createTlsHttpClient` with default and `allowInvalidCertificates: true` options (closing the created client in `finally`).
- **Assertions Required**:
  - Round-tripped file bytes match the original temp file byte-for-byte.
  - Cancelled `ZfaContext` returns `Err(AppFailure)` without overwriting target file.
  - `createTlsHttpClient` returns a usable `http.Client` that closes cleanly.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Note: `createTlsHttpClient` is a top-level function exported directly from `lib/io.dart` (missed by class/extension-only scanners); confirm it is callable from `package:zuraffa_minio/io.dart`.

### REQ-06: Typed v8 Artifact Store, Retention & Retry Classification

- **Package & Barrel(s)**: `zuraffa_minio` — `package:zuraffa_minio/artifacts.dart`
- **Target Example File(s)**: `example/bin/zuraffa_minio_example.dart`
- **Public Surface Covered**: `ArtifactReference`, `ArtifactRetention`, `ArtifactRetryClass`, `ArtifactException`, `ArtifactCancelledException`, `ArtifactNotFoundException`, `ArtifactRetryableException`, `ArtifactFatalException`, `ArtifactRetryClassifier`, `ArtifactFailureException`, `ArtifactStore`, `ArtifactRetentionMetadata`, `ArtifactReferenceWire`, `defaultArtifactRetryClassifier`, `artifactRetentionFromMetadata`, `artifactFailure`, `zorphyResult`, `artifactReferenceFromWire`, `artifactReferenceToJsonString`, `MinioArtifactBackend`, `MinioBackend`, `MinioArtifactStore`
- **Scenario to Implement**: Wrap the loopback-backed `Minio` client in `MinioBackend` and `MinioArtifactStore` (plus a custom fake `MinioArtifactBackend` to force not-found/retryable/fatal/cancelled branches). Store raw HTML/binary bytes via `ArtifactStore.contentAddressedKey` and `putBytes`, re-fetch via `get`, serialize `ArtifactReference` via `artifactReferenceToJsonString` / `artifactReferenceFromWire` / `ArtifactReferenceWire`, test `artifactRetentionFromMetadata` / `ArtifactRetentionMetadata`, and classify every `ArtifactException` subtype through `defaultArtifactRetryClassifier`, `artifactFailure`, and `zorphyResult`.
- **Assertions Required**:
  - Stored payload bytes match fetched bytes; `ArtifactReference` carries key, size, hash, content type, and retention without embedding raw payload bytes.
  - JSON/wire round-trip of `ArtifactReference` (including Zorphy companions) is lossless.
  - `defaultArtifactRetryClassifier` maps cancelled, not-found, retryable, fatal, and `ArtifactFailureException` to expected `ArtifactRetryClass` values.
  - `artifactFailure` and `zorphyResult` convert exceptions/boundary results cleanly into `Result` / `AppFailure`.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Probe `artifactRetentionFromMetadata` on missing/unknown retention metadata headers.
  - Verify `MinioArtifactStore` never embeds raw bytes inside `ArtifactReference`.

### REQ-07: S3 Models — Buckets, ACL, CORS, Website, Logging & Access Control

- **Package & Barrel(s)**: `zuraffa_minio` — `package:zuraffa_minio/models.dart`
- **Target Example File(s)**: `example/bin/zuraffa_minio_example.dart`
- **Public Surface Covered**: `Bucket`, `CreateBucketConfiguration`, `AccessControlPolicy`, `Grant`, `Grantee`, `TargetGrant`, `CORSConfiguration`, `CORSRule`, `WebsiteConfiguration`, `IndexDocument`, `ErrorDocument`, `Redirect`, `RedirectAllRequestsTo`, `RoutingRule`, `Condition`, `BucketLoggingStatus`, `LoggingEnabled`, `AccelerateConfiguration`, `RequestPaymentConfiguration`, `PublicAccessBlockConfiguration`, `PolicyStatus` (plus matching `*Xml` classes)
- **Scenario to Implement**: Construct representative instances across bucket metadata, ACLs, CORS rules, website routing rules, logging, acceleration, requester-pays, public access block, and policy status; round-trip XML via `*Xml` helpers and exercise Zorphy companions (`copyWith` null-clearing, value equality).
- **Assertions Required**:
  - Representative models serialize/deserialize cleanly with matching `*Xml` companions.
  - `copyWith` clears nullable fields explicitly and value equality matches reconstructed objects.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Probe empty optional lists/elements in `CORSConfigurationXml` and `WebsiteConfigurationXml`.

### REQ-08: S3 Models — Versioning, Lifecycle, Transitions & Replication

- **Package & Barrel(s)**: `zuraffa_minio` — `package:zuraffa_minio/models.dart`
- **Target Example File(s)**: `example/bin/zuraffa_minio_example.dart`
- **Public Surface Covered**: `VersioningConfiguration`, `LifecycleConfiguration`, `BucketLifecycleConfiguration`, `LifecycleRule`, `LifecycleRuleFilter`, `LifecycleRuleAndOperator`, `LifecycleExpiration`, `AbortIncompleteMultipartUpload`, `NoncurrentVersionExpiration`, `NoncurrentVersionTransition`, `Transition`, `Rule`, `ReplicationConfiguration`, `ReplicationRule`, `ReplicationRuleFilter`, `ReplicationRuleAndOperator`, `ReplicationTime`, `ReplicationTimeValue`, `DeleteMarkerReplication`, `ExistingObjectReplication`, `Destination`, `AccessControlTranslation`, `SourceSelectionCriteria`, `ObjectVersion` (plus matching `*Xml` classes)
- **Scenario to Implement**: Build versioning, lifecycle (expiration, abort-incomplete-multipart, noncurrent transitions), replication (destination, time, delete-marker, existing-object filters), and `ObjectVersion` instances; round-trip through `*Xml` codecs and assert Zorphy companion behavior.
- **Assertions Required**:
  - Lifecycle and replication XML round-trips preserve nested filter `And` operators, day counts, and status flags.
  - `ObjectVersion` retains version ID, `isLatest`, and ETag across round-trips.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Probe `LifecycleRuleFilter` with prefix-only vs tag/and-operator shapes under `xml` 7.

### REQ-09: S3 Models — Encryption, Object Lock, Tagging, Analytics, Inventory & Metrics

- **Package & Barrel(s)**: `zuraffa_minio` — `package:zuraffa_minio/models.dart`
- **Target Example File(s)**: `example/bin/zuraffa_minio_example.dart`
- **Public Surface Covered**: `ServerSideEncryptionConfiguration`, `ServerSideEncryptionRule`, `ServerSideEncryptionByDefault`, `EncryptionConfiguration`, `Encryption`, `SSEKMS`, `SseKmsEncryptedObjects`, `S3ManagedEncryption`, `ObjectLockConfiguration`, `ObjectLockRule`, `ObjectLockRetention`, `ObjectLockLegalHold`, `DefaultRetention`, `Tag`, `Tagging`, `AnalyticsConfiguration`, `AnalyticsFilter`, `AnalyticsAndOperator`, `AnalyticsExportDestination`, `AnalyticsS3BucketDestination`, `StorageClassAnalysis`, `StorageClassAnalysisDataExport`, `InventoryConfiguration`, `InventoryDestination`, `InventoryEncryption`, `InventoryFilter`, `InventoryS3BucketDestination`, `InventorySchedule`, `Metrics`, `MetricsConfiguration`, `MetricsFilter`, `MetricsAndOperator` (plus matching `*Xml` classes)
- **Scenario to Implement**: Build encryption/KMS, object-lock retention/legal-hold, tagging, analytics, inventory, and metrics configurations; round-trip representative instances through `*Xml` codecs and verify Zorphy companions.
- **Assertions Required**:
  - Encryption (`SSEKMS` / `S3ManagedEncryption`), Object Lock (`DefaultRetention`, `ObjectLockLegalHold`), `Tagging`, and analytics/inventory/metrics configs round-trip losslessly.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Probe `TaggingXml` with empty tag sets and special XML characters (`&`, `<`, `>`) in tag values.

### REQ-10: S3 Models — Select, Restore, Event Streams, `S3Object` & XML Helpers

- **Package & Barrel(s)**: `zuraffa_minio` — `package:zuraffa_minio/models.dart`
- **Target Example File(s)**: `example/bin/zuraffa_minio_example.dart`
- **Public Surface Covered**: `SelectParameters`, `InputSerialization`, `OutputSerialization`, `CSVInput`, `CSVOutput`, `JSONInput`, `JSONOutput`, `ParquetInput`, `ScanRange`, `RequestProgress`, `SelectObjectContentEventStream`, `ContinuationEvent`, `EndEvent`, `Progress`, `ProgressEvent`, `RecordsEvent`, `Stats`, `StatsEvent`, `RestoreRequest`, `GlacierJobParameters`, `OutputLocation`, `S3Location`, `MetadataEntry`, `CommonPrefix`, `Error`, `S3Object`, `getProp`, `listFromXml`, `eventsFromXml`, `configurationsFromXml` (plus matching `*Xml` classes)
- **Scenario to Implement**: Import `S3Object` explicitly from `package:zuraffa_minio/models.dart`; round-trip S3 Select parameters/serialization (CSV, JSON, Parquet), event-stream records, restore requests, `Error`, `CommonPrefix`, and `MetadataEntry`; invoke all 4 XML helper functions (`getProp`, `listFromXml`, `eventsFromXml`, `configurationsFromXml`) on parsed `xml` 7 elements.
- **Assertions Required**:
  - `S3Object` instantiates and round-trips through `S3ObjectXml` when imported from `models.dart`.
  - All 4 XML helper functions extract expected properties, lists, events, and configurations cleanly.
- **Battle-Test Probes (Likely Real Gaps)**:
  - Probe `getProp` on missing element (returns null/default instead of throwing `StateError`).

### REQ-11: Default Barrel Parity & `S3Object` Hide Rule

- **Package & Barrel(s)**: `zuraffa_minio` — `package:zuraffa_minio/zuraffa_minio.dart`
- **Target Example File(s)**: `example/bin/zuraffa_minio_example.dart`
- **Public Surface Covered**: `zuraffa_minio.dart` (`minio.dart` + `models.dart hide S3Object` + `Result`/`AppFailure`/`ZfaContext` re-export)
- **Scenario to Implement**: Verify in a dedicated import/section that `package:zuraffa_minio/zuraffa_minio.dart` provides `Minio`, `Result`, `AppFailure`, `ZfaContext`, and S3 models without requiring separate `minio.dart`, `models.dart`, or `zuraffa_core` imports. Explicitly verify the documented `hide S3Object` rule vs the observed Zorphy companion export anomaly (`S3ObjectCopyWith`, `S3ObjectMockData`, `S3ObjectLenses`, `S3ObjectFields` appearing in the scan JSON while `S3Object` itself is hidden).
- **Assertions Required**:
  - Single-import consumer of `package:zuraffa_minio/zuraffa_minio.dart` can instantiate `Minio`, unwrap `Result`/`AppFailure`, and use `Bucket`/`StatObjectResult`.
  - Confirms `S3Object` is intentionally hidden from `zuraffa_minio.dart` (available via `models.dart`).
- **Battle-Test Probes (Likely Real Gaps)**:
  - **Observed export mismatch to probe**: `lib/zuraffa_minio.dart` writes `export 'models.dart' hide S3Object;`, yet the scan JSON shows companion symbols `S3ObjectCopyWith`, `S3ObjectMockData`, `S3ObjectLenses`, and `S3ObjectFields` leaking out of `zuraffa_minio.dart` — verify whether referencing them compiles cleanly or should be hidden upstream.

## 5. Public API Coverage Accounting

| Package | Barrel | Total Symbols | Primary Symbols | Zorphy Companions (Parents) | Covered by REQs | Unaccounted |
| ------- | ------ | ------------- | --------------- | --------------------------- | --------------- | ----------- |
| `zuraffa_minio` | `minio.dart` | `26` | `26` | `0 (0)` | `REQ-01..REQ-04` | `0` |
| `zuraffa_minio` | `io.dart` | `2` *(+1 top-level fn)* | `2` *(+`createTlsHttpClient`)* | `0 (0)` | `REQ-05` | `0` |
| `zuraffa_minio` | `artifacts.dart` | `30` | `22` | `8 (2)` | `REQ-06` | `0` |
| `zuraffa_minio` | `models.dart` | `763` | `267` | `496 (126)` | `REQ-02..REQ-04`, `REQ-07..REQ-10` | `0` |
| `zuraffa_minio` | `zuraffa_minio.dart` | `788` | `296` | `492 (125)` | `REQ-01..REQ-04`, `REQ-07..REQ-11` | `0` |

*Notes: `models.dart` contains 137 base S3 model types, 126 matching `*Xml` companion classes, and 4 XML helper functions (`getProp`, `listFromXml`, `eventsFromXml`, `configurationsFromXml`) = 267 primary symbols. `zuraffa_minio.dart` re-exports `minio.dart` + `models.dart hide S3Object` + `src/minio_core.dart` (plus 3 `package:zuraffa_core/runtime.dart` symbols); note the 4 `S3Object*` companion suffixes observed in the scan JSON (probed in `REQ-11`). `io.dart` declares 2 extensions (`MinioX`, `MinioUpstreamX`) plus top-level function `createTlsHttpClient`.*

## 6. Gap & Workaround Log

Appended in real time by `package-example-build` whenever a real package or ecosystem misfire is discovered and filed via `/oracle-create-issue`.

| Req ID | Owning Repo | Misfire Summary | Issue (`/oracle-create-issue`) | Workaround / Status |
| ------ | ----------- | --------------- | ------------------------------ | ------------------- |
| REQ-02 | `arrrrny/zuraffa_minio` | `listAllObjectsV2` calls `listObjects` (V1) instead of `listObjectsV2`, omitting `list-type=2` | https://github.com/arrrrny/zuraffa_minio/issues/64 | `.workarounds/list-all-objects-v2-calls-v1/workaround.md` (`WORKAROUND(#64)`) |
| REQ-02 | `arrrrny/zuraffa_minio` | `presignedPostPolicy` discards `expires.add(Duration(days: 7))` result so default policy expires immediately | https://github.com/arrrrny/zuraffa_minio/issues/65 | `.workarounds/post-policy-default-expiration/workaround.md` (`WORKAROUND(#65)`) |
| REQ-02 | `arrrrny/zuraffa_minio` | `validate()` skips S3 `<Error>` XML when `<?xml` prolog is absent, losing `<Code>`/`<Message>` | https://github.com/arrrrny/zuraffa_minio/issues/66 | `.workarounds/validate-xml-without-prolog/workaround.md` (`WORKAROUND(#66)`) |
| REQ-03 | `arrrrny/zuraffa_minio` | `completeMultipartUpload` sends unsorted `CompletedPart` entries instead of sorting by `partNumber` | https://github.com/arrrrny/zuraffa_minio/issues/67 | `.workarounds/complete-multipart-unsorted-parts/workaround.md` (`WORKAROUND(#67)`) |
| REQ-03 | `arrrrny/zuraffa_minio` | `CompletedMultipartUploadXml.toXml()` throws `TypeError` casting `CompletedPart`'s `XmlElement` to `XmlDocument` | https://github.com/arrrrny/zuraffa_minio/issues/68 | `.workarounds/completed-multipart-upload-to-xml-cast/workaround.md` (`WORKAROUND(#68)`) |
| REQ-07 | `arrrrny/zuraffa_minio` | 76 generated `*Xml.fromXml(getProp(...))` call sites turn missing optional child elements into non-null all-null objects | https://github.com/arrrrny/zuraffa_minio/issues/69 | `.workarounds/optional-xml-child-from-xml-null/workaround.md` (`WORKAROUND(#69)`) |
