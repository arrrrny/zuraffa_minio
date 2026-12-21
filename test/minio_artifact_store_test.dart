import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:test/test.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_minio/artifacts.dart';
import 'package:zuraffa_minio/minio.dart';
import 'package:zuraffa_minio/models.dart';
// `MinioResponse` is not part of the public surface; the package's own test
// imports the internal path to build a 404-shaped `MinioS3Error` the way the
// real client throws one for a missing key.
import 'package:zuraffa_minio/src/minio_client.dart';

/// A deterministic, in-memory [MinioArtifactBackend] with fault injection.
///
/// It stands in for a real MinIO server so the [MinioArtifactStore] contract
/// — hashing, retries, partial-failure recovery, cancellation and idempotent
/// identity — is exercised without a network. The knobs drive one behaviour
/// each, the way a MockScenarioPolicy would.
class _FakeBackend implements MinioArtifactBackend {
  _FakeBackend();

  final Map<String, Uint8List> _objects = <String, Uint8List>{};
  final Map<String, Map<String, String>> _metadata =
      <String, Map<String, String>>{};

  /// How many times [putObject] should throw a transient error before it
  /// succeeds. Decremented on each failure.
  int failNextPuts = 0;

  /// When set, [putObject] throws after streaming [failAfterChunks] chunks —
  /// a partial upload that never completes (recovered by a fresh stream).
  int? failAfterChunks;

  /// Counts how many times [putObject] was invoked (attempts, not successes).
  int putAttempts = 0;

  /// When true, [getObject] throws a transient error [failGets] times.
  int failGets = 0;
  int getAttempts = 0;

  /// When true, a missing key throws the typed 404 [AppFailure] the result
  /// boundary produces (`NotFoundFailure`, code `s3.404`) instead of a
  /// `MinioS3Error`; both shapes must be detected as "no such key".
  bool typedNotFound = false;

  int _chunksInCurrentPut = 0;

  Never _missingKeyError() => throw (typedNotFound
      ? AppFailure.notFound(
          message: 'The specified key does not exist.',
          code: 's3.404',
        )
      : MinioS3Error(
          'The specified key does not exist.',
          null,
          MinioResponse.bytes(Uint8List(0), 404),
        ));

  @override
  Future<String> putObject(
    String bucket,
    String object,
    Stream<Uint8List> data, {
    int? size,
    Map<String, String>? metadata,
  }) async {
    putAttempts++;
    if (failNextPuts > 0) {
      failNextPuts--;
      throw const ArtifactRetryableException('injected transient put failure');
    }
    _chunksInCurrentPut = 0;
    final buffer = BytesBuilder(copy: false);
    try {
      await data.forEach((chunk) {
        _chunksInCurrentPut++;
        if (failAfterChunks != null && _chunksInCurrentPut > failAfterChunks!) {
          throw const ArtifactRetryableException(
            'injected partial upload failure',
          );
        }
        buffer.add(chunk);
      });
    } finally {
      // Fire the partial-failure injection only once, so a retry can complete.
      failAfterChunks = null;
    }
    final bytes = buffer.takeBytes();
    _objects[object] = bytes;
    if (metadata != null) {
      _metadata[object] = Map<String, String>.from(metadata);
    }
    return 'etag-${bytes.length}';
  }

  @override
  Stream<Uint8List> getObject(String bucket, String object) async* {
    getAttempts++;
    if (failGets > 0) {
      failGets--;
      throw const ArtifactRetryableException('injected transient get failure');
    }
    final bytes = _objects[object];
    if (bytes == null) {
      // Mirror the real client: a missing key arrives as a 404 (the typed
      // `Minio` answers `NotFoundFailure`, the upstream `MinioUpstream` a
      // `MinioS3Error`). The store's `_normalize` must keep that identity so
      // `getBytes` can answer null; a fake throwing
      // `ArtifactNotFoundException` here would hide it.
      throw _missingKeyError();
    }
    const chunk = 7;
    for (var i = 0; i < bytes.length; i += chunk) {
      yield Uint8List.fromList(
        bytes.sublist(i, (i + chunk).clamp(0, bytes.length)),
      );
    }
  }

  @override
  Future<StatObjectResult> statObject(String bucket, String object) async {
    final bytes = _objects[object];
    if (bytes == null) {
      // Mirror the real client: a missing key arrives as a 404 (typed
      // `NotFoundFailure` on `Minio`, `MinioS3Error` on `MinioUpstream`). The
      // store's `stat()`/`exists()` must translate it to null/false; a fake
      // that threw `ArtifactNotFoundException` here would hide that.
      throw _missingKeyError();
    }
    return StatObjectResult(
      size: bytes.length,
      etag: 'etag-${bytes.length}',
      metaData: _metadata[object],
    );
  }

  @override
  Future<void> removeObject(String bucket, String object) async {
    _objects.remove(object);
    _metadata.remove(object);
  }

  @override
  Future<List<String>> listObjects(String bucket, {String? prefix}) async {
    return _objects.keys
        .where((k) => prefix == null || k.startsWith(prefix))
        .toList()
      ..sort();
  }
}

Uint8List _bytes(String s) => Uint8List.fromList(utf8.encode(s));

Stream<Uint8List> _streamOf(Uint8List bytes, {int chunk = 5}) async* {
  for (var i = 0; i < bytes.length; i += chunk) {
    yield Uint8List.fromList(
      bytes.sublist(i, (i + chunk).clamp(0, bytes.length)),
    );
  }
}

/// Unwraps a typed port result, failing the test on an error.
Future<T> _ok<T>(Future<Result<T, AppFailure>> future) async {
  final result = await future;
  return result.fold(
    (value) => value,
    (failure) => fail('unexpected artifact failure: $failure'),
  );
}

void main() {
  group('MinioArtifactStore — content hashes and identity', () {
    test(
      'put returns a reference carrying the sha256 and size, no bytes',
      () async {
        final backend = _FakeBackend();
        final store = MinioArtifactStore(backend: backend, bucket: 'artifacts');

        final payload = _bytes('<html>raw page</html>');
        final ref = await _ok(store.put('page-1', _streamOf(payload)));

        expect(ref.key, 'page-1');
        expect(ref.size, payload.length);
        expect(ref.sha256, sha256.convert(payload).toString());
        expect(ref.contentType, isNull);

        // The reference is safe to persist in ZfaStore: it never embeds payload
        // bytes or a base64 blob of them.
        final json = jsonEncode(ref.toWire());
        expect(json, isNot(contains(base64Encode(payload))));
        expect(json, isNot(contains('<html>')));
      },
    );

    test(
      'a content type and retention metadata round-trip through the ref',
      () async {
        final backend = _FakeBackend();
        final store = MinioArtifactStore(backend: backend, bucket: 'artifacts');
        final until = DateTime.utc(2030, 1, 2, 3, 4, 5);

        final ref = await _ok(
          store.put(
            'shot-1',
            _streamOf(_bytes('PNGDATA')),
            contentType: 'image/png',
            retention: ArtifactRetention.fromTrusted(
              retainUntil: until,
              policy: 'audit',
            ),
          ),
        );

        expect(ref.contentType, 'image/png');
        expect(ref.retention?.retainUntil, until);
        expect(ref.retention?.policy, 'audit');

        final fromJson = ArtifactReference.fromWire(ref.toWire()).getOrThrow();
        expect(fromJson.sha256, ref.sha256);
        expect(fromJson.retention?.retainUntil, until);
      },
    );

    test(
      'repeated puts of the same key are idempotent (one listed key)',
      () async {
        final backend = _FakeBackend();
        final store = MinioArtifactStore(backend: backend, bucket: 'artifacts');
        final payload = _bytes('same');

        final first = await _ok(store.put('dup', _streamOf(payload)));
        final second = await _ok(store.put('dup', _streamOf(payload)));

        expect(second.sha256, first.sha256);
        expect(await backend.listObjects('artifacts'), hasLength(1));
      },
    );

    test('content-addressed keys are stable for identical bytes', () {
      final a = ArtifactStore.contentAddressedKey('raw', _bytes('hello'));
      final b = ArtifactStore.contentAddressedKey('raw', _bytes('hello'));
      final c = ArtifactStore.contentAddressedKey('raw', _bytes('world'));
      expect(a, b);
      expect(a, isNot(c));
      expect(a, startsWith('raw/'));
    });
  });

  group('MinioArtifactStore — large streams', () {
    test('a multi-megabyte stream hashes and round-trips intact', () async {
      final backend = _FakeBackend();
      final store = MinioArtifactStore(backend: backend, bucket: 'artifacts');
      final big = Uint8List(3 * 1024 * 1024);
      for (var i = 0; i < big.length; i++) {
        big[i] = i & 0xFF;
      }

      final ref = await _ok(store.put('big', _streamOf(big, chunk: 64 * 1024)));
      expect(ref.size, big.length);
      expect(ref.sha256, sha256.convert(big).toString());

      final downloaded = await _ok(store.getBytes('big'));
      expect(downloaded, equals(big));
    });
  });

  group('MinioArtifactStore — retries and partial failures', () {
    test('a transient put failure is retried and then succeeds', () async {
      final backend = _FakeBackend()..failNextPuts = 2;
      final store = MinioArtifactStore(
        backend: backend,
        bucket: 'artifacts',
        retryDelay: Duration.zero,
      );

      final ref = await _ok(store.put('k', _streamOf(_bytes('payload'))));
      expect(ref.sha256, sha256.convert(_bytes('payload')).toString());
      expect(backend.putAttempts, 3); // two failures + one success
    });

    test('a partial upload failure is retried from a fresh stream', () async {
      final backend = _FakeBackend()..failAfterChunks = 0;
      final store = MinioArtifactStore(
        backend: backend,
        bucket: 'artifacts',
        retryDelay: Duration.zero,
      );

      final ref = await _ok(store.put('k', _streamOf(_bytes('0123456789'))));
      expect(ref.size, 10);
      expect(backend.putAttempts, 2);
    });

    test('attempts are bounded and then a retryable error is thrown', () async {
      final backend = _FakeBackend()..failNextPuts = 99;
      final store = MinioArtifactStore(
        backend: backend,
        bucket: 'artifacts',
        maxAttempts: 3,
        retryDelay: Duration.zero,
      );

      final result = await store.put('k', _streamOf(_bytes('x')));
      expect(result.errorOrNull, isA<StorageFailure>());
      expect(backend.putAttempts, 3);
    });

    test('a fatal error is not retried', () async {
      final failing = _FatalOnceBackend(_FakeBackend());
      final store = MinioArtifactStore(
        backend: failing,
        bucket: 'artifacts',
        retryDelay: Duration.zero,
      );
      final result = await store.put('k', _streamOf(_bytes('x')));
      expect(result.errorOrNull, isA<StorageFailure>());
      expect(failing.attempts, 1);
    });

    test('a transient get failure is retried', () async {
      final backend = _FakeBackend()..failGets = 1;
      final store = MinioArtifactStore(
        backend: backend,
        bucket: 'artifacts',
        retryDelay: Duration.zero,
      );
      await _ok(store.put('k', _streamOf(_bytes('abc'))));

      final bytes = await _ok(store.getBytes('k'));
      expect(bytes, isNotNull);
      expect(backend.getAttempts, 2);
    });
  });

  group('MinioArtifactStore — cancellation', () {
    test('a cancelled token aborts the put without retrying', () async {
      final backend = _FakeBackend();
      final token = MinioCancellationToken()..cancel();
      final store = MinioArtifactStore(
        backend: backend,
        bucket: 'artifacts',
        retryDelay: Duration.zero,
        cancellationToken: token,
      );

      final result = await store.put('k', _streamOf(_bytes('x')));
      expect(result.errorOrNull, isA<CancelledFailure>());
      expect(backend.putAttempts, 0);
    });

    test('a cancelled ZfaContext aborts with the kernel failure', () async {
      final backend = _FakeBackend();
      final store = MinioArtifactStore(backend: backend, bucket: 'artifacts');
      final context = ZfaContext.root(
        cancellation: CancellationToken()..cancel(),
      );

      final result = await store.put(
        'k',
        _streamOf(_bytes('x')),
        context: context,
      );

      expect(result.errorOrNull, isA<CancelledFailure>());
      expect(backend.putAttempts, 0);
    });
  });

  group('MinioArtifactStore — no payload leaks into errors', () {
    test('a not-found get carries the key but never the bytes', () async {
      final backend = _FakeBackend();
      final store = MinioArtifactStore(backend: backend, bucket: 'artifacts');
      try {
        await store.get('missing').drain<void>();
        fail('expected a throw');
      } on ArtifactFailureException catch (e) {
        expect(e.failure, isA<NotFoundFailure>());
        expect(e.toString(), contains('missing'));
        expect(e.toString(), isNot(contains('base64')));
      }
      // getBytes maps not-found to null by contract.
      expect(await _ok(store.getBytes('missing')), isNull);
    });
  });

  group('MinioArtifactStore — stat and exists', () {
    test('exists() is false (never throws) for a missing key', () async {
      final backend = _FakeBackend();
      final store = MinioArtifactStore(backend: backend, bucket: 'artifacts');
      // The fake throws a 404-shaped MinioS3Error; exists() must answer false.
      expect(await _ok(store.exists('missing')), isFalse);
    });

    test('stat() returns null (never throws) for a missing key', () async {
      final backend = _FakeBackend();
      final store = MinioArtifactStore(backend: backend, bucket: 'artifacts');
      expect(await _ok(store.stat('missing')), isNull);
    });

    test(
      'stat() leaves sha256 null and keeps size/etag for a present key',
      () async {
        final backend = _FakeBackend();
        final store = MinioArtifactStore(backend: backend, bucket: 'artifacts');
        final payload = _bytes('present-bytes');
        await _ok(store.put('present', _streamOf(payload)));

        final ref = await _ok(store.stat('present'));
        expect(ref, isNotNull);
        // S3 stores no content hash: stat must not mislabel the ETag as sha256.
        expect(ref!.sha256, isNull);
        expect(ref.etag, 'etag-${payload.length}');
        expect(ref.size, payload.length);
        expect(await _ok(store.exists('present')), isTrue);
      },
    );
  });

  group('MinioArtifactStore — typed not-found from the production backend', () {
    test('exists()/stat()/getBytes() treat a typed 404 as absent', () async {
      final backend = _FakeBackend()..typedNotFound = true;
      final store = MinioArtifactStore(backend: backend, bucket: 'artifacts');
      expect(await _ok(store.exists('missing')), isFalse);
      expect(await _ok(store.stat('missing')), isNull);
      expect(await _ok(store.getBytes('missing')), isNull);
    });
  });

  group('DefaultArtifactRetryClassifier', () {
    test('classifies typed AppFailure statuses like their S3 errors', () {
      final cases = <(AppFailure, ArtifactRetryClass)>[
        (
          AppFailure.notFound(message: 'missing', code: 's3.404'),
          ArtifactRetryClass.fatal,
        ),
        (
          AppFailure.storage(message: 'unavailable', code: 's3.503'),
          ArtifactRetryClass.transient,
        ),
        (
          AppFailure.rateLimit(message: 'slow down', code: 's3.429'),
          ArtifactRetryClass.transient,
        ),
      ];
      for (final (failure, expected) in cases) {
        expect(
          defaultArtifactRetryClassifier(failure),
          expected,
          reason: '$failure',
        );
      }
    });

    test('classifies 5xx and 429 S3 errors as transient', () {
      expect(
        defaultArtifactRetryClassifier(_s3Error(503)),
        ArtifactRetryClass.transient,
      );
      expect(
        defaultArtifactRetryClassifier(_s3Error(429)),
        ArtifactRetryClass.transient,
      );
    });

    test('classifies a 404 S3 error as fatal', () {
      expect(
        defaultArtifactRetryClassifier(_s3Error(404)),
        ArtifactRetryClass.fatal,
      );
    });

    test('classifies cancellation as none', () {
      expect(
        defaultArtifactRetryClassifier(const ArtifactCancelledException('k')),
        ArtifactRetryClass.none,
      );
    });
  });
}

/// A stand-in for an S3 error: the classifier reads `response.statusCode`.

/// A backend that throws a fatal error on the first put and counts attempts.
class _FatalOnceBackend implements MinioArtifactBackend {
  _FatalOnceBackend(this._inner);

  final _FakeBackend _inner;
  int attempts = 0;

  @override
  Future<String> putObject(
    String bucket,
    String object,
    Stream<Uint8List> data, {
    int? size,
    Map<String, String>? metadata,
  }) async {
    attempts++;
    throw const ArtifactFatalException('injected fatal failure');
  }

  @override
  Stream<Uint8List> getObject(String bucket, String object) =>
      _inner.getObject(bucket, object);

  @override
  Future<StatObjectResult> statObject(String bucket, String object) =>
      _inner.statObject(bucket, object);

  @override
  Future<void> removeObject(String bucket, String object) =>
      _inner.removeObject(bucket, object);

  @override
  Future<List<String>> listObjects(String bucket, {String? prefix}) =>
      _inner.listObjects(bucket, prefix: prefix);
}

/// A real S3 error carrying [status] on its HTTP response.
MinioS3Error _s3Error(int status) =>
    MinioS3Error('s3 error', null, MinioResponse.bytes(Uint8List(0), status));
