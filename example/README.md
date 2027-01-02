# zuraffa_minio Example

Offline, deterministic, self-verifying runnable example covering every public
barrel and requirement in [`../EXAMPLE_PLAN.md`](../EXAMPLE_PLAN.md)
(`REQ-01` .. `REQ-11`).

It uses an in-process loopback S3-compatible `HttpServer` bound to
`127.0.0.1:0` and temporary directories (`Directory.systemTemp`), so it runs
with zero live cloud credentials, zero external network access, and exits `0`
with `ALL CHECKS PASSED`.

## Setup & Run

```sh
cd example
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart run
```

## Layout

- `bin/zuraffa_minio_example.dart` — main self-verifying runner (`REQ-01` .. `REQ-11`).
- `lib/mock_s3_server.dart` — in-process loopback S3 HTTP server.
- `lib/model_checks.dart` — S3 model XML round-trips, Zorphy companions, `S3Object`, and XML helper checks (`REQ-07` .. `REQ-10`).
- `lib/barrel_parity_check.dart` — single-import `package:zuraffa_minio/zuraffa_minio.dart` parity & `S3Object` hide-rule probe (`REQ-11`).
- `lib/runner.dart` — lightweight assertion & reporting helpers.

The legacy scripts (`minio_example.dart`, `multipart_upload_example.dart`,
`web_upload_example.dart`, `miniox_example.dart`, `filebase_example.dart`) are
retained as reference snippets for live servers / browser uploads; they are not
part of the offline verification runner.

## Feature × Public Surface × Assertion Matrix

| ID | Feature Area | Public Surface | Core Assertions | Status |
| -- | ------------ | -------------- | --------------- | ------ |
| REQ-01 | Client Factory, Credentials & Validation Errors | `Minio`, `MinioResultClient`, `MinioCredentials`, `MinioCredentialsProvider`, 12 error types | Valid `Minio.create`, rotating credential renewal updates signing headers, invalid args return `Err(AppFailure)` | `PASS` |
| REQ-02 | Buckets, Objects, Streams & Cancellation | `Minio`, `MinioByteStream`, `MinioCancellationToken`, `MinioError` subtypes, `ListObjects*`, `StatObjectResult`, `CopyConditions`, `PostPolicy*` | Loopback bucket/object CRUD, partial GET, progress callbacks, copy conditions, presigned URLs/POST policy, `ZfaContext` deadline & token cancellation, error XML probes | `WORKAROUND(#64, #65, #66)` |
| REQ-03 | Multipart Upload & Batch Delete | `CompleteMultipartUpload`, `CompletedMultipartUpload`, `CompletedPart`, `ListMultipartUploadsOutput`, `ListPartsOutput`, `IncompleteUpload`, `CopyObjectResult`, `CopyPartResult`, `Initiator`, `Owner`, `Delete*`, `ObjectIdentifier` | Initiate/upload-part/list-parts/complete/abort flow, assembled bytes, XML round-trips, HTTP batch delete | `WORKAROUND(#67, #68)` |
| REQ-04 | Notification Polling & Event Parsing | `NotificationPoller`, `parseNotificationRecords`, `eventKey`, notification config models & `*Xml` | Chunked JSON & keep-alive handling, `dispose()`, `setBucketNotification`/`getBucketNotification`/`removeAllBucketNotification`, deprecated config XML round-trip | `PASS` |
| REQ-05 | `dart:io` Helpers & Custom TLS | `MinioX`, `createTlsHttpClient` | Temp-dir `fPutObject` / `fGetObject` byte parity, progress, cancelled `ZfaContext` writes nothing, `createTlsHttpClient` default & insecure creation/close | `PASS` |
| REQ-06 | Typed v8 Artifact Store & Retry | `ArtifactStore`, `MinioArtifactStore`, `MinioBackend`, `MinioArtifactBackend`, `ArtifactReference`, `ArtifactRetention`, `ArtifactRetryClass`, exceptions, helpers | Content-addressed `putBytes`/`getBytes`, metadata-only wire round-trip, strict decode rejection, retention metadata, classifier, flaky retry backend | `PASS` |
| REQ-07 | S3 Models: Buckets, ACL, CORS, Website & Logging | Bucket/ACL/CORS/website/logging/accelerate/payment/public-access/policy models + `*Xml` | XML round-trips, Zorphy `copyWith(null)` clearing & equality, empty `CORSConfiguration` probe | `WORKAROUND(#69)` |
| REQ-08 | S3 Models: Versioning, Lifecycle & Replication | Versioning/lifecycle/transition/replication/`ObjectVersion` models + `*Xml` | Nested `And` operators, noncurrent transitions, replication times, `ObjectVersion` round-trips | `PASS` |
| REQ-09 | S3 Models: Encryption, Object Lock, Tagging & Analytics | Encryption/KMS/Object Lock/retention/legal hold/tags/analytics/inventory/metrics models + `*Xml` | SSE/KMS, governance/compliance lock, XML escaping in `Tagging`, analytics/inventory/metrics round-trips | `PASS` |
| REQ-10 | S3 Models: Select, Restore, Events & XML Helpers | Select/CSV/JSON/Parquet/event-stream/restore/error/`S3Object` + `getProp`, `listFromXml`, `eventsFromXml`, `configurationsFromXml` | Select & event-stream round-trips, direct `models.dart` `S3Object` import, all 4 XML helpers | `PASS` |
| REQ-11 | Default Barrel Parity & `S3Object` Hide Rule | `package:zuraffa_minio/zuraffa_minio.dart` | Single-import consumer works standalone; verifies `S3ObjectFields`, `S3ObjectCopyWith`, `S3ObjectLenses`, `S3ObjectMockData` visibility alongside open PRs #62/#63 | `PASS` |

## Known Gaps & Workarounds

| Req ID | Issue | Summary | Workaround |
| ------ | ----- | ------- | ---------- |
| REQ-02 | [arrrrny/zuraffa_minio#64](https://github.com/arrrrny/zuraffa_minio/issues/64) | `listAllObjectsV2` delegates to `listObjects` (V1) instead of `listObjectsV2`, omitting `list-type=2` | `.workarounds/list-all-objects-v2-calls-v1/workaround.md` |
| REQ-02 | [arrrrny/zuraffa_minio#65](https://github.com/arrrrny/zuraffa_minio/issues/65) | `presignedPostPolicy` discards `expires.add(Duration(days: 7))`, expiring immediately | `.workarounds/post-policy-default-expiration/workaround.md` |
| REQ-02 | [arrrrny/zuraffa_minio#66](https://github.com/arrrrny/zuraffa_minio/issues/66) | `validate()` skips S3 `<Error>` XML when `<?xml` prolog is absent | `.workarounds/validate-xml-without-prolog/workaround.md` |
| REQ-03 | [arrrrny/zuraffa_minio#67](https://github.com/arrrrny/zuraffa_minio/issues/67) | `completeMultipartUpload` sends unsorted `CompletedPart` entries | `.workarounds/complete-multipart-unsorted-parts/workaround.md` |
| REQ-03 | [arrrrny/zuraffa_minio#68](https://github.com/arrrrny/zuraffa_minio/issues/68) | `CompletedMultipartUploadXml.toXml()` throws `TypeError` casting `XmlElement` to `XmlDocument` | `.workarounds/completed-multipart-upload-to-xml-cast/workaround.md` |
| REQ-07 | [arrrrny/zuraffa_minio#69](https://github.com/arrrrny/zuraffa_minio/issues/69) | 76 generated `*Xml.fromXml(getProp(...))` sites turn missing optional child elements into non-null all-null objects | `.workarounds/optional-xml-child-from-xml-null/workaround.md` |
