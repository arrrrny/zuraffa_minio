import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:zuraffa_minio/minio.dart';

/// Captures the raw payload MinIO sends to a bucket notification listener.
///
/// Not part of the published package - it is a development aid used to pin
/// the wire format the poller has to understand.
Future<void> main() async {
  final minio = Minio.create(
    endPoint: '127.0.0.1',
    port: 9000,
    accessKey: 'minioadmin',
    secretKey: 'minioadmin',
    useSSL: false,
    region: 'us-east-1',
  ).getOrElse(() => throw StateError('invalid endpoint'));

  const bucket = 'notification-capture';
  // A failed create means the bucket is already there.
  await minio.makeBucket(bucket);

  final poller = (await minio.listenBucketNotification(
    bucket,
    prefix: 'capture/',
    events: ['s3:ObjectCreated:*'],
  )).getOrElse(() => throw StateError('notification listener failed'));
  final subscription = poller.stream.listen(
    (event) => print('EVENT: $event'),
    onError: (Object error) => print('ERROR: $error'),
  );
  unawaited(poller.start());

  await Future<void>.delayed(const Duration(seconds: 2));
  await minio.putObject(
    bucket,
    'capture/object.txt',
    Stream<Uint8List>.value(Uint8List.fromList('hello'.codeUnits)),
  );
  await Future<void>.delayed(const Duration(seconds: 3));

  poller.stop();
  await subscription.cancel();
  minio.close();
  exit(0);
}
