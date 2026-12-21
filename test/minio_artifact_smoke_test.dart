import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:zuraffa_minio/artifacts.dart';
import 'package:zuraffa_minio/minio.dart';

/// Real, opt-in MinIO smoke for the [MinioArtifactStore] adapter (MIN-V8-000).
///
/// This is **not** a unit-test requirement: it is skipped unless
/// `MINIO_ARTIFACT_SMOKE=1` is set, and it needs a reachable MinIO / S3
/// server. It verifies the hosted [MinioBackend] end to end — a real put, a
/// real round-trip, a real delete — which the in-memory contract tests cannot.
///
/// ```sh
/// MINIO_ARTIFACT_SMOKE=1 \
/// MINIO_ENDPOINT=127.0.0.1 MINIO_PORT=9000 \
/// MINIO_ACCESS_KEY=minioadmin MINIO_SECRET_KEY=minioadmin \
/// dart test test/minio_artifact_smoke_test.dart
/// ```
void main() {
  const enabled = bool.fromEnvironment(
    'MINIO_ARTIFACT_SMOKE',
    defaultValue: false,
  );

  group('MinioArtifactStore — hosted smoke', () {
    test('a real put/get/delete round-trips through MinIO', () async {
      final endpoint = Platform.environment['MINIO_ENDPOINT'] ?? '127.0.0.1';
      final port =
          int.tryParse(Platform.environment['MINIO_PORT'] ?? '') ?? 9000;
      final useSSL =
          (Platform.environment['MINIO_USE_SSL'] ?? 'false').toLowerCase() ==
          'true';
      final accessKey =
          Platform.environment['MINIO_ACCESS_KEY'] ?? 'minioadmin';
      final secretKey =
          Platform.environment['MINIO_SECRET_KEY'] ?? 'minioadmin';
      final region = Platform.environment['MINIO_REGION'] ?? 'us-east-1';
      final bucket =
          Platform.environment['MINIO_ARTIFACT_BUCKET'] ?? 'artifact-smoke';

      final minio = Minio.create(
        endPoint: endpoint,
        port: port,
        useSSL: useSSL,
        accessKey: accessKey,
        secretKey: secretKey,
        region: region,
      ).getOrElse(() => fail('invalid endpoint'));

      if (!(await minio.bucketExists(bucket)).getOrElse(() => false)) {
        await minio.makeBucket(bucket);
      }

      final store = MinioArtifactStore(
        backend: MinioBackend(minio),
        bucket: bucket,
      );

      final payload = Uint8List.fromList(
        List<int>.generate(1024, (i) => i & 0xFF),
      );
      final key = ArtifactStore.contentAddressedKey('smoke', payload);

      final ref = (await store.putBytes(
        key,
        payload,
        contentType: 'application/octet-stream',
      )).getOrElse(() => fail('putBytes failed'));
      expect(ref.sha256, isNotEmpty);
      expect(ref.size, payload.length);

      final roundTripped = (await store.getBytes(key))
          .getOrElse(() => fail('getBytes failed'));
      expect(roundTripped, equals(payload));

      final deleted = await store.delete(key);
      expect(deleted.isOk, isTrue, reason: '${deleted.errorOrNull}');
      expect((await store.exists(key)).getOrElse(() => true), isFalse);
    }, skip: enabled ? false : 'set MINIO_ARTIFACT_SMOKE=1 to run');
  });
}
