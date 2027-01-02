import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:xml/xml.dart' as xml;
import 'package:zuraffa_minio/models.dart';
import 'package:zuraffa_minio/src/minio.dart';

/// An in-process loopback server that answers the complete-multipart POST with
/// a success XML and records the raw request body, so the serialized parts can
/// be inspected without a real S3 server.
class _CompleteCapture {
  _CompleteCapture(this._server);

  final HttpServer _server;
  final List<String> bodies = [];

  int get port => _server.port;

  static Future<_CompleteCapture> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final capture = _CompleteCapture(server);
    server.listen((request) async {
      if (request.method == 'POST' &&
          request.uri.queryParameters.containsKey('uploadId')) {
        final builder = BytesBuilder(copy: false);
        await for (final chunk in request) {
          builder.add(chunk);
        }
        capture.bodies.add(utf8.decode(builder.takeBytes()));
        request.response
          ..statusCode = 200
          ..headers.set('content-type', 'application/xml')
          ..write(
            '<CompleteMultipartUploadResult>'
            '<ETag>"etag-1"</ETag>'
            '</CompleteMultipartUploadResult>',
          );
        await request.response.close();
        return;
      }
      request.response.statusCode = 404;
      await request.response.close();
    });
    return capture;
  }

  Future<void> close() => _server.close(force: true);

  /// The PartNumber values in the order the client sent them.
  List<int> sentPartNumbers() {
    final doc = xml.XmlDocument.parse(bodies.single);
    return doc
        .findAllElements('PartNumber')
        .map((e) => int.parse(e.innerText))
        .toList();
  }
}

MinioUpstream _client(int port) => MinioUpstream(
  endPoint: '127.0.0.1',
  port: port,
  accessKey: 'demo-key',
  secretKey: 'demo-secret',
  sessionToken: '',
  useSSL: false,
  region: 'us-east-1',
  pathStyle: true,
);

void main() {
  group('completeMultipartUpload part order', () {
    test('sends out-of-order parts in ascending PartNumber order and does not mutate the caller list', () async {
      final capture = await _CompleteCapture.start();
      addTearDown(capture.close);

      final minio = _client(capture.port);
      final parts = [
        CompletedPart.fromTrusted(partNumber: 2, eTag: 'e2'),
        CompletedPart.fromTrusted(partNumber: 1, eTag: 'e1'),
      ];
      await minio.completeMultipartUpload('bucket', 'key', 'upload-1', parts);

      // The caller's list must be left untouched.
      expect(parts.map((p) => p.partNumber).toList(), [
        2,
        1,
      ], reason: 'completeMultipartUpload must not mutate the caller list');

      expect(capture.bodies, hasLength(1));
      expect(capture.sentPartNumbers(), [
        1,
        2,
      ], reason: 'parts must be serialized in ascending PartNumber order');
    });

    test(
      'sends three out-of-order parts in ascending PartNumber order',
      () async {
        final capture = await _CompleteCapture.start();
        addTearDown(capture.close);

        final minio = _client(capture.port);
        final parts = [
          CompletedPart.fromTrusted(partNumber: 3, eTag: 'e3'),
          CompletedPart.fromTrusted(partNumber: 1, eTag: 'e1'),
          CompletedPart.fromTrusted(partNumber: 2, eTag: 'e2'),
        ];
        await minio.completeMultipartUpload('bucket', 'key', 'upload-1', parts);

        expect(parts.map((p) => p.partNumber).toList(), [
          3,
          1,
          2,
        ], reason: 'completeMultipartUpload must not mutate the caller list');

        expect(capture.sentPartNumbers(), [
          1,
          2,
          3,
        ], reason: 'parts must be serialized in ascending PartNumber order');
      },
    );
  });
}
