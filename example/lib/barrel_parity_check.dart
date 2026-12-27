/// REQ-11: Default barrel (`package:zuraffa_minio/zuraffa_minio.dart`) parity
/// check and `S3Object` hide-rule probe.
///
/// Intentionally imports ONLY the default barrel — no `minio.dart`,
/// `models.dart`, or `zuraffa_core`.
library;

import 'package:zuraffa_minio/zuraffa_minio.dart';

/// Exercises the single-import default barrel and checks the `S3Object` hide
/// rule plus leaked Zorphy companion symbols (`S3ObjectCopyWith`, etc.).
void verifyDefaultBarrelParity() {
  final Result<Minio, AppFailure> created = Minio.create(
    endPoint: '127.0.0.1',
    port: 9000,
    accessKey: 'demo',
    secretKey: 'demo',
    useSSL: false,
  );
  final client = created.getOrElse(() => throw StateError('unexpected err'));
  client.close();

  final ctx = ZfaContext.root();
  ctx.throwIfCancelled();

  final bucket = Bucket.fromTrusted(name: 'single-import', creationDate: null);
  final stat = StatObjectResult(size: 10, etag: 'abc');
  if (bucket.name != 'single-import' || stat.size != 10) {
    throw StateError('default barrel model instantiation failed');
  }

  // Probe: `S3Object` is hidden by `export 'models.dart' hide S3Object;`,
  // while its Zorphy companion symbols remain visible from the default barrel.
  // Note: open PRs arrrrny/zuraffa_minio#62 and #63 address exporting S3Object
  // from the primary barrel so `api_summary --check` passes.
  final String companionType = S3ObjectFields.key.name;
  if (companionType != 'key') {
    throw StateError('S3ObjectFields probe unexpected value: $companionType');
  }
  final S3ObjectCopyWith? _ = null;
  final S3ObjectLenses? _ = null;
  final _ = S3ObjectMockData;
}
