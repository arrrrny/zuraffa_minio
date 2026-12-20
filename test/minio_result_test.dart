import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_minio/minio.dart';
// `MinioResponse` is not part of the public surface; the package's own test
// imports the internal path to build a real S3 error the way the client does.
import 'package:zuraffa_minio/src/minio_client.dart';

MinioS3Error _s3Error(int status) =>
    MinioS3Error('s3 error', null, MinioResponse.bytes(Uint8List(0), status));

Minio _client() => Minio(
  endPoint: '127.0.0.1',
  port: 1,
  accessKey: 'key',
  secretKey: 'secret',
  useSSL: false,
);

void main() {
  group('minioFailure', () {
    test('maps the S3 status onto the kernel variant', () {
      expect(minioFailure(_s3Error(503)), isA<StorageFailure>());
      expect(minioFailure(_s3Error(404)), isA<NotFoundFailure>());
      expect(minioFailure(_s3Error(429)), isA<RateLimitFailure>());
      expect(minioFailure(_s3Error(403)), isA<UnauthenticatedFailure>());
    });

    test('keeps a kernel failure as-is', () {
      const failure = CancelledFailure(
        message: 'cancelled',
        isRetryable: false,
      );
      expect(minioFailure(failure), same(failure));
    });
  });

  group('MinioResultBoundary', () {
    test('a cancelled context aborts before any request is sent', () async {
      final context = ZfaContext.root(
        cancellation: CancellationToken()..cancel(),
      );

      final result = await _client().bucketExistsResult(
        'bucket',
        context: context,
      );

      expect(result.errorOrNull, isA<CancelledFailure>());
    });

    test('an unreachable endpoint is a typed failure, not a throw', () async {
      final result = await _client().bucketExistsResult('bucket');

      expect(result.isErr, isTrue);
      expect(result.errorOrNull, isA<AppFailure>());
    });
  });
}
