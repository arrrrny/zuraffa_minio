import 'dart:async';

import 'package:http/http.dart';
import 'package:test/test.dart';
import 'package:zuraffa_minio/minio.dart';
import 'package:zuraffa_minio/src/minio_client.dart';
import 'package:zuraffa_minio/src/minio.dart';

/// A client that is never asked to make a request: the tests below exercise
/// the poller's own lifecycle, not the notification protocol.
MinioClient _client() => MinioClient(
  MinioUpstream(
    endPoint: '127.0.0.1',
    accessKey: 'accesskey',
    secretKey: 'secretkey',
    useSSL: false,
  ),
);

/// A client whose notification request stays open until the test ends it,
/// the way the server's long poll does.
class _FakeClient extends MinioClient {
  _FakeClient()
    : super(
        MinioUpstream(
          endPoint: '127.0.0.1',
          accessKey: 'accesskey',
          secretKey: 'secretkey',
          useSSL: false,
        ),
      );

  final List<StreamController<List<int>>> requests = [];
  final Completer<void> _opened = Completer<void>();

  StreamController<List<int>> get lastRequest => requests.last;

  Future<void> get requestOpened => _opened.future;

  @override
  Future<StreamedResponse> requestStream({
    required String method,
    String? bucket,
    String? object,
    String? region,
    String? resource,
    dynamic payload = '',
    Map<String, dynamic>? queries,
    Map<String, String>? headers,
  }) async {
    final controller = StreamController<List<int>>(
      onListen: () {
        if (!_opened.isCompleted) _opened.complete();
      },
    );
    requests.add(controller);
    return StreamedResponse(controller.stream, 200);
  }
}

void main() {
  group('NotificationPoller', () {
    test('a fresh poller is not started', () async {
      final poller = NotificationPoller(_client(), 'bucket', null, null, null);
      addTearDown(poller.dispose);
      expect(poller.isStarted, isFalse);
    });

    test('stop ends the loop instead of requesting again', () async {
      final client = _FakeClient();
      final poller = NotificationPoller(client, 'bucket', null, null, null);
      addTearDown(poller.dispose);

      final loop = poller.start();
      await client.requestOpened;
      expect(poller.isStarted, isTrue);

      poller.stop();
      expect(poller.isStarted, isFalse);

      // The server ends the long poll: the loop must observe the stop and
      // return instead of opening another request.
      await client.lastRequest.close();
      await loop;

      expect(client.requests, hasLength(1));
    });

    test('dispose cancels the request in flight and ends the loop', () async {
      final client = _FakeClient();
      final poller = NotificationPoller(client, 'bucket', null, null, null);

      final loop = poller.start();
      await client.requestOpened;
      expect(client.lastRequest.hasListener, isTrue);

      await poller.dispose();

      // The held HTTP request is cancelled, not left open until the server
      // sends the next chunk or closes the stream.
      expect(client.lastRequest.hasListener, isFalse);
      await loop;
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
