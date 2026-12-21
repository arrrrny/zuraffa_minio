import 'package:zuraffa_minio/minio.dart';

/// Unwraps a typed result, throwing its failure when it is an error.
T unwrap<T>(Result<T, AppFailure> result) =>
    result.getOrElse(() => throw StateError('${result.errorOrNull}'));

void main() async {
  final minio = unwrap(
    Minio.create(
      endPoint: 's3.filebase.com',
      accessKey: '<YOUR_ACCESS_KEY>',
      secretKey: '<YOUR_SECRET_KEY>',
      useSSL: true,
    ),
  );

  final buckets = unwrap(await minio.listBuckets());
  print('buckets: $buckets');

  await for (final result in minio.listObjects(buckets.first.name)) {
    print('objects: ${unwrap(result)}');
  }
}
