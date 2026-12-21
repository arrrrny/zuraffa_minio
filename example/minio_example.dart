import 'package:zuraffa_minio/io.dart';
import 'package:zuraffa_minio/minio.dart';

/// Unwraps a typed result, throwing its failure when it is an error.
T unwrap<T>(Result<T, AppFailure> result) =>
    result.getOrElse(() => throw StateError('${result.errorOrNull}'));

/// A tour of the API against a local MinIO server.
///
/// ```sh
/// minio server /tmp/minio-data --address 127.0.0.1:9000
/// dart run example/minio_example.dart
/// ```
void main() async {
  final minio = unwrap(
    Minio.create(
      endPoint: '127.0.0.1',
      port: 9000,
      accessKey: 'minioadmin',
      secretKey: 'minioadmin',
      useSSL: false,
      // enableTrace: true,
    ),
  );

  final bucket = '00test';
  final object = 'custed.png';
  final copy1 = 'custed.copy1.png';
  final copy2 = 'custed.copy2.png';

  if (!unwrap(await minio.bucketExists(bucket))) {
    unwrap(await minio.makeBucket(bucket));
    print('bucket $bucket created');
  } else {
    print('bucket $bucket already exists');
  }

  final poller = unwrap(
    await minio.listenBucketNotification(
      bucket,
      events: ['s3:ObjectCreated:*'],
    ),
  );
  poller.stream.listen((event) {
    print('--- event: ${event['eventName']}');
  });

  final region = unwrap(await minio.getBucketRegion('00test'));
  print('--- object region:');
  print(region);

  final etag = unwrap(
    await minio.fPutObject(bucket, object, 'example/$object'),
  );
  print('--- etag:');
  print(etag);

  final url = unwrap(
    await minio.presignedGetObject(bucket, object, expires: 1000),
  );
  print('--- presigned url:');
  print(url);

  final copyResult1 = unwrap(
    await minio.copyObject(bucket, copy1, '$bucket/$object'),
  );
  final copyResult2 = unwrap(
    await minio.copyObject(bucket, copy2, '$bucket/$object'),
  );
  print('--- copy1 etag:');
  print(copyResult1.eTag);
  print('--- copy2 etag:');
  print(copyResult2.eTag);

  unwrap(await minio.fGetObject(bucket, object, 'example/$copy1'));
  print('--- copy1 downloaded');

  await for (final result in minio.listObjects(bucket)) {
    print('--- objects:');
    for (final o in unwrap(result).objects) {
      print(o.key);
    }
  }

  await for (final result in minio.listObjectsV2(bucket)) {
    print('--- objects(v2):');
    for (final o in unwrap(result).objects) {
      print(o.key);
    }
  }

  final stat = unwrap(await minio.statObject(bucket, object));
  print('--- object stat:');
  print(stat.etag);
  print(stat.size);
  print(stat.lastModified);
  print(stat.metaData);

  unwrap(await minio.removeObject(bucket, object));
  print('--- object removed');

  unwrap(await minio.removeObjects(bucket, [copy1, copy2]));
  print('--- copy1, copy2 removed');

  unwrap(await minio.removeBucket(bucket));
  print('--- bucket removed');

  poller.stop();
}
