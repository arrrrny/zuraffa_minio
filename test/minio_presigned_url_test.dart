import 'package:test/test.dart';
import 'package:zuraffa_minio/minio.dart';
import 'package:zuraffa_minio/models.dart';

// The presigned-URL tests build a URL and sign it; they never touch the
// network, so they use package:test's own `test` rather than the
// server-aware wrapper in helpers.dart, and they run without a server.
import 'helpers.dart' hide setUpAll, tearDownAll, test;

void main() {
  test('MinioUpstream.presignedGetObject() works', () async {
    final minio = getMinioClient();
    await minio.presignedGetObject('bucket', 'object');
  });

  test(
    'MinioUpstream.presignedGetObject() throws when [expires] < 0',
    () async {
      final minio = getMinioClient();
      expect(
        () => minio.presignedGetObject('bucket', 'object', expires: -1),
        throwsA(isA<MinioError>()),
      );
    },
  );

  test('MinioUpstream.presignedPutObject() works', () async {
    final minio = getMinioClient();
    await minio.presignedPutObject('bucket', 'object');
  });

  test(
    'MinioUpstream.presignedPutObject() throws when [expires] < 0',
    () async {
      final minio = getMinioClient();
      expect(
        () => minio.presignedPutObject('bucket', 'object', expires: -1),
        throwsA(isA<MinioError>()),
      );
    },
  );

  // Regression for issue #65: when PostPolicy carries no explicit
  // expiration, presignedPostPolicy must default it to ~7 days out, not
  // set it to "now" (the immutable-DateTime discard bug).
  test('MinioUpstream.presignedPostPolicy() defaults the expiration to ~7 days out', () async {
    final minio = getMinioClient();
    final postPolicy = PostPolicy()
      ..setBucket('bucket')
      ..setKey('object');
    await minio.presignedPostPolicy(postPolicy);

    // setExpires stores an ISO-8601 string in the policy map.
    final expiration = DateTime.parse(
      postPolicy.policy['expiration'] as String,
    );
    final after = DateTime.now().toUtc();

    // Must be in the future and ~7 days out — not ~now (the bug) and not
    // some other offset.
    expect(
      expiration.isAfter(after.add(const Duration(days: 6))),
      isTrue,
      reason:
          'default expiration should be ~7 days out (got $expiration), '
          'not ~now',
    );
    expect(
      expiration.isBefore(after.add(const Duration(days: 8))),
      isTrue,
      reason: 'default expiration should be ~7 days out (got $expiration)',
    );
  });
}
