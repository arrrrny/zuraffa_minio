import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_minio/minio.dart';
// `MinioResponse` is not part of the public surface; the package's own test
// imports the internal path to build a real S3 error the way the client does.
import 'package:zuraffa_minio/src/minio_client.dart';
import 'package:zuraffa_minio/src/minio_result.dart';
import 'package:zuraffa_minio/src/minio.dart';

MinioS3Error _s3Error(int status) =>
    MinioS3Error('s3 error', null, MinioResponse.bytes(Uint8List(0), status));

MinioUpstream _client() => MinioUpstream(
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

    test('an abandoned byte stream is cancelled, not leaked', () async {
      final token = CancellationToken();
      final cancelled = Completer<void>();
      final body = StreamController<List<int>>(
        onCancel: () {
          if (!cancelled.isCompleted) cancelled.complete();
        },
      );
      final client = MinioUpstream(
        endPoint: '127.0.0.1',
        port: 1,
        accessKey: 'key',
        secretKey: 'secret',
        useSSL: false,
        region: 'us-east-1',
        httpClient: MockClient.streaming((request, bodyStream) async {
          // Cancellation lands after the operation started but before it
          // returns: the opened stream must be cancelled, not dropped.
          token.cancel();
          return http.StreamedResponse(body.stream, 200);
        }),
      );
      final context = ZfaContext.root(cancellation: token);

      final result = await client.getObjectResult(
        'bucket',
        'object',
        context: context,
      );

      expect(result.errorOrNull, isA<CancelledFailure>());
      await cancelled.future.timeout(const Duration(seconds: 5));
    });

    test('a streamed operation yields its failure as a final Err', () async {
      final events = await _client().listObjectsResult('bucket').toList();

      expect(events, hasLength(1));
      expect(events.single.isErr, isTrue);
      expect(events.single.errorOrNull, isA<AppFailure>());
    });
  });

  group('MinioResultClient', () {
    test('an invalid endpoint is a typed failure, not a throw', () {
      final created = MinioResultClient.create(
        endPoint: 'not a valid host!',
        accessKey: 'key',
        secretKey: 'secret',
      );

      expect(created.isErr, isTrue);
      expect(created.errorOrNull, isA<AppFailure>());
    });

    test('an unreachable endpoint is a typed failure, not a throw', () async {
      final client = MinioResultClient.create(
        endPoint: '127.0.0.1',
        port: 1,
        accessKey: 'key',
        secretKey: 'secret',
        useSSL: false,
      ).getOrElse(() => throw StateError('client creation failed'));

      final result = await client.bucketExists('bucket');

      expect(result.isErr, isTrue);
      expect(result.errorOrNull, isA<AppFailure>());
      client.close();
    });

    test('a cancelled context aborts before any request is sent', () async {
      final client = MinioResultClient.create(
        endPoint: '127.0.0.1',
        port: 1,
        accessKey: 'key',
        secretKey: 'secret',
        useSSL: false,
      ).getOrElse(() => throw StateError('client creation failed'));
      final context = ZfaContext.root(
        cancellation: CancellationToken()..cancel(),
      );

      final result = await client.getBucketRegion('bucket', context: context);

      expect(result.errorOrNull, isA<CancelledFailure>());
      client.close();
    });
  });
}
