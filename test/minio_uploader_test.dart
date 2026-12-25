import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:zuraffa_minio/src/minio.dart';
import 'package:zuraffa_minio/src/minio_client.dart';
import 'package:zuraffa_minio/src/minio_uploader.dart';

/// A fake S3 endpoint that records every request and answers the multipart
/// upload sequence with canned responses.
///
/// The buggy `findUploadId` path (upstream minio-dart #7 — the dead block at
/// `lib/src/minio_uploader.dart:260-262`) issues a `ListMultipartUploads`
/// discovery call (GET `?uploads`) before creating the upload. The fake turns
/// that into a loud failure so a regression that re-enables the dead block
/// cannot pass quietly.
class _FakeS3 {
  final List<({String method, String query})> requests = [];

  Future<http.Response> handle(http.Request request) async {
    final query = request.url.query;
    requests.add((method: request.method, query: query));

    // CreateMultipartUpload: POST ?uploads (no uploadId).
    if (request.method == 'POST' && query == 'uploads') {
      return http.Response(
        '<?xml version="1.0"?>'
        '<InitiateMultipartUploadResult>'
        '<Bucket>bucket</Bucket><Key>object</Key>'
        '<UploadId>upload-id-1</UploadId>'
        '</InitiateMultipartUploadResult>',
        200,
      );
    }

    // UploadPart: PUT ?partNumber=N&uploadId=...
    if (request.method == 'PUT' &&
        query.contains('partNumber') &&
        query.contains('uploadId')) {
      return http.Response('', 200, headers: {'etag': '"part-etag"'});
    }

    // CompleteMultipartUpload: POST ?uploadId=... (no partNumber).
    if (request.method == 'POST' &&
        query.contains('uploadId') &&
        !query.contains('partNumber')) {
      return http.Response(
        '<?xml version="1.0"?>'
        '<CompleteMultipartUploadResult>'
        '<ETag>"final-etag"</ETag>'
        '</CompleteMultipartUploadResult>',
        200,
      );
    }

    // The buggy discovery call (ListMultipartUploads) — must never happen.
    if (request.method == 'GET' && query.contains('uploads')) {
      throw StateError(
        'unexpected ListMultipartUploads (findUploadId) call: $query '
        '— the dead findUploadId block is back on the active path',
      );
    }

    return http.Response('', 500);
  }
}

MinioUpstream _fakeUpstream(_FakeS3 fake) => MinioUpstream(
  endPoint: '127.0.0.1',
  port: 9000,
  useSSL: false,
  accessKey: 'accesskey',
  secretKey: 'secretkey',
  region: 'us-east-1',
  httpClient: MockClient(fake.handle),
);

void main() {
  group('issue #40 — multipart upload active path (no findUploadId)', () {
    test('MinioUploader creates, parts and completes via initiateNewMultipartUpload', () async {
      final fake = _FakeS3();
      final minio = _fakeUpstream(fake);
      // MinioClient shares the upstream's httpClient, so one fake drives
      // both the control calls and the part uploads.
      final client = MinioClient(minio);
      final uploader = MinioUploader(
        minio,
        client,
        'bucket',
        'object',
        5, // partSize: two 10-byte chunks force a multipart upload
        const <String, String>{},
        null,
      );

      await uploader.addStream(
        Stream<Uint8List>.fromIterable([
          Uint8List.fromList('0123456789'.codeUnits),
          Uint8List.fromList('abcdefghij'.codeUnits),
        ]),
      );
      final etag = await uploader.close();

      expect(etag, isNotNull);
      expect(etag, contains('final-etag'));

      // The first upload operation is CreateMultipartUpload (POST ?uploads),
      // never the buggy findUploadId discovery (GET ?uploads).
      expect(fake.requests.first.method, 'POST');
      expect(fake.requests.first.query, 'uploads');

      // Both parts were uploaded and the upload completed.
      final partCalls = fake.requests.where(
        (r) =>
            r.method == 'PUT' &&
            r.query.contains('partNumber') &&
            r.query.contains('uploadId'),
      );
      expect(partCalls, hasLength(2));

      final completeCalls = fake.requests.where(
        (r) =>
            r.method == 'POST' &&
            r.query.contains('uploadId') &&
            !r.query.contains('partNumber'),
      );
      expect(completeCalls, hasLength(1));

      // The buggy discovery path was never touched.
      expect(
        fake.requests.where(
          (r) => r.method == 'GET' && r.query.contains('uploads'),
        ),
        isEmpty,
        reason:
            'the active path must not call findUploadId/ListMultipartUploads',
      );
    });
  });
}
