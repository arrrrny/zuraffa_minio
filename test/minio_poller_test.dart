import 'dart:async';

import 'package:test/test.dart';
import 'package:zuraffa_minio/minio.dart';
import 'package:zuraffa_minio/src/minio_client.dart';

/// A client that is never asked to make a request: the tests below exercise
/// the poller's own lifecycle, not the notification protocol.
MinioClient _client() => MinioClient(
  Minio(
    endPoint: '127.0.0.1',
    accessKey: 'accesskey',
    secretKey: 'secretkey',
    useSSL: false,
  ),
);

void main() {
  group('NotificationPoller', () {
    test('stop stops the polling loop', () {
      final poller = NotificationPoller(_client(), 'bucket', null, null, null);
      expect(poller.isStarted, isFalse);
    });

    test('dispose closes the event stream', () async {
      final poller = NotificationPoller(_client(), 'bucket', null, null, null);

      final done = Completer<void>();
      poller.stream.listen((_) {}, onDone: done.complete);

      await poller.dispose();

      // The stream is a broadcast controller: without the close, a listener
      // waits for the end forever and the controller (with its buffered
      // events) is never released.
      await done.future;
      expect(poller.isStarted, isFalse);
    });
  });
}
