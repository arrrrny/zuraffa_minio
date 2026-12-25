/// The MinIO-backed [ArtifactStore] adapter (v8, MIN-V8-000).
///
/// [MinioArtifactStore] implements the typed artifact-store port on top of a
/// [MinioArtifactBackend] — a thin seam over the typed `Minio` client's object
/// operations. The seam is what the contract tests fake, so hashing, typed
/// retries, cancellation and idempotent identity are verified without a
/// server; [MinioBackend] is a stateless wrapper that signs and sends the
/// real requests.
///
/// Credentials stay in the existing secure configuration boundary: the store
/// never sees an access or secret key — it holds a backend the caller already
/// configured around a `Minio` client.
///
/// [put] collects the source stream once — hashing and buffering as it goes —
/// so a retry can replay every byte from a fresh stream; [get] streams the
/// download straight through. The buffer is what makes a mid-stream failure
/// recoverable without re-reading a single-subscription source.
library;

import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_minio/minio.dart';
// `models.dart` exports a class named `Object` (the S3 object); hide it so the
// `Object` in this file stays `dart:core`'s.
import 'package:zuraffa_minio/models.dart' hide S3Object;

import 'package:zuraffa_minio/src/artifacts/artifact_reference/artifact_reference.dart';
import 'package:zuraffa_minio/src/artifacts/artifact_retention/artifact_retention.dart';
import 'package:zuraffa_minio/src/artifacts/artifact_store.dart';

/// The object-storage operations a [MinioArtifactStore] needs.
///
/// It is the seam the store drives; a real implementation wraps a `Minio`
/// client ([MinioBackend]) and a test passes a deterministic fake. Every
/// method maps one-to-one onto a `Minio` call so the production backend is a
/// stateless adapter.
abstract class MinioArtifactBackend {
  /// Uploads [data] to [bucket]/[object], returning the ETag.
  Future<String> putObject(
    String bucket,
    String object,
    Stream<Uint8List> data, {
    int? size,
    Map<String, String>? metadata,
  });

  /// Streams the bytes of [bucket]/[object].
  Stream<Uint8List> getObject(String bucket, String object);

  /// The metadata of [bucket]/[object].
  Future<StatObjectResult> statObject(String bucket, String object);

  /// Deletes [bucket]/[object].
  Future<void> removeObject(String bucket, String object);

  /// Every object key in [bucket] starting with [prefix], sorted.
  Future<List<String>> listObjects(String bucket, {String? prefix});
}

/// The production [MinioArtifactBackend]: a stateless wrapper over a [Minio].
class MinioBackend implements MinioArtifactBackend {
  /// Wraps [client]; the store passes the bucket per call.
  MinioBackend(this.client);

  /// The configured client. Credentials live here, never in the store.
  final Minio client;

  /// The value of [result], or the failure it carries thrown.
  static T _unwrap<T>(Result<T, AppFailure> result) => switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };

  @override
  Future<String> putObject(
    String bucket,
    String object,
    Stream<Uint8List> data, {
    int? size,
    Map<String, String>? metadata,
  }) async {
    return _unwrap(
      await client.putObject(
        bucket,
        object,
        data,
        size: size,
        metadata: metadata,
      ),
    );
  }

  @override
  Stream<Uint8List> getObject(String bucket, String object) async* {
    final stream = _unwrap(await client.getObject(bucket, object));
    yield* stream.map((chunk) => Uint8List.fromList(chunk));
  }

  @override
  Future<StatObjectResult> statObject(String bucket, String object) async {
    return _unwrap(
      await client.statObject(bucket, object, retrieveAcls: false),
    );
  }

  @override
  Future<void> removeObject(String bucket, String object) async {
    _unwrap(await client.removeObject(bucket, object));
  }

  @override
  Future<List<String>> listObjects(String bucket, {String? prefix}) async {
    final result = _unwrap(
      await client.listAllObjects(bucket, prefix: prefix ?? ''),
    );
    return result.objects
        .map((object) => object.key)
        .whereType<String>()
        .toList()
      ..sort();
  }
}

/// A typed [ArtifactStore] backed by MinIO / S3.
///
/// The store hashes on the way in (so a [put] returns the content identity),
/// retries only failures the [classifier] calls
/// [ArtifactRetryClass.transient], aborts on a cancelled [cancellationToken]
/// or [ZfaContext], and returns [ArtifactReference] values that carry no
/// payload bytes.
class MinioArtifactStore extends ArtifactStore {
  /// Creates a store over [backend] for [bucket].
  ///
  /// [maxAttempts] bounds the retry loop per operation (the first try counts);
  /// [retryDelay] is the backoff between attempts; [classifier] decides what
  /// is retryable; [cancellationToken] aborts in-flight and future operations
  /// when cancelled, and a per-call [ZfaContext] does the same with the
  /// kernel's typed abort.
  MinioArtifactStore({
    required this._backend,
    required this.bucket,
    this.maxAttempts = 3,
    this.retryDelay = const Duration(milliseconds: 200),
    this.classifier = defaultArtifactRetryClassifier,
    this.cancellationToken,
  });

  final MinioArtifactBackend _backend;

  /// The bucket every operation targets.
  final String bucket;

  /// The maximum number of attempts per operation (the first try counts).
  final int maxAttempts;

  /// The backoff between attempts.
  final Duration retryDelay;

  /// Decides whether an error is worth retrying.
  final ArtifactRetryClassifier classifier;

  /// Aborts operations when cancelled; `null` means none.
  final MinioCancellationToken? cancellationToken;

  bool get _cancelled => cancellationToken?.isCancelled ?? false;

  void _throwIfCancelled(String key, [ZfaContext? context]) {
    if (_cancelled) throw ArtifactCancelledException(key);
    context?.throwIfCancelled();
  }

  @override
  Future<Result<ArtifactReference, AppFailure>> put(
    String key,
    Stream<Uint8List> data, {
    String? contentType,
    ArtifactRetention? retention,
    Map<String, String>? metadata,
    int? size,
    ZfaContext? context,
  }) {
    return _guard(context, () async {
      _throwIfCancelled(key, context);

      // Collect once: hash and buffer so a retry can replay every byte from a
      // fresh stream (the source is single-subscription).
      final buffer = BytesBuilder(copy: false);
      await data.forEach((chunk) {
        _throwIfCancelled(key, context);
        buffer.add(chunk);
      });
      final collected = buffer.takeBytes();

      final merged = <String, String>{...?metadata};
      if (contentType != null) merged['content-type'] = contentType;
      merged.addAll(retention?.toMetadata() ?? const <String, String>{});

      final etag = await _withRetries<String>(key, context, () {
        return _backend.putObject(
          bucket,
          key,
          _freshStream(collected),
          size: size ?? collected.length,
          metadata: merged,
        );
      });

      return ArtifactReference.fromTrusted(
        key: key,
        size: collected.length,
        sha256: sha256.convert(collected).toString(),
        contentType: contentType,
        etag: etag.isEmpty ? null : etag,
        retention: retention,
      );
    });
  }

  @override
  Stream<Uint8List> get(String key, {ZfaContext? context}) async* {
    try {
      _throwIfCancelled(key, context);
      await for (final chunk in _withRetriesStream(
        key,
        context,
        () => _backend.getObject(bucket, key),
      )) {
        _throwIfCancelled(key, context);
        yield chunk;
      }
    } on ZfaContextAbortedException {
      rethrow;
    } on Object catch (error) {
      throw ArtifactFailureException(artifactFailure(error));
    }
  }

  @override
  Future<Result<String?, AppFailure>> contentType(
    String key, {
    ZfaContext? context,
  }) async {
    final result = await stat(key, context: context);
    return result.map((ref) => ref?.contentType);
  }

  @override
  Future<Result<ArtifactReference?, AppFailure>> stat(
    String key, {
    ZfaContext? context,
  }) {
    return _guard(context, () async {
      _throwIfCancelled(key, context);
      // A missing key is not an error here: the typed backend answers it as a
      // 404 `AppFailure` (`NotFoundFailure`, code `s3.404`), and the upstream
      // `MinioS3Error` keeps the same shape, so detect every form inside the
      // retried op and return `null` — otherwise `exists()` would throw
      // against a real backend instead of answering `false`. Returning null
      // short-circuits the retry loop; a transient error still rethrows and
      // retries, a fatal one still normalizes and propagates.
      final stat = await _withRetries<StatObjectResult?>(
        key,
        context,
        () async {
          try {
            return await _backend.statObject(bucket, key);
          } on Object catch (error) {
            if (_isNotFound(error)) return null;
            rethrow;
          }
        },
      );
      if (stat == null) return null;
      final metadata = stat.metaData;
      final size = stat.size ?? 0;
      final etag = stat.etag;
      return ArtifactReference.fromTrusted(
        key: key,
        size: size,
        // S3 does not store the content hash, so a stat cannot recover the
        // SHA-256; leave it null rather than mislabelling the ETag as a hash.
        // The authoritative sha256 is the one [put] returned.
        sha256: null,
        contentType: metadata?['content-type'],
        etag: etag,
        retention: artifactRetentionFromMetadata(metadata),
      );
    });
  }

  /// Whether [error] means "no such key": an explicit
  /// [ArtifactNotFoundException], a 404 `MinioS3Error` from the upstream
  /// client, or the typed 404 [AppFailure] the result boundary produces.
  bool _isNotFound(Object error) {
    if (error is ArtifactNotFoundException) return true;
    if (error is AppFailure) {
      return error is NotFoundFailure || error.code == 's3.404';
    }
    if (error is MinioS3Error) return error.response?.statusCode == 404;
    return false;
  }

  @override
  Future<Result<bool, AppFailure>> exists(
    String key, {
    ZfaContext? context,
  }) async {
    final result = await stat(key, context: context);
    return result.map((ref) => ref != null);
  }

  @override
  Future<Result<void, AppFailure>> delete(String key, {ZfaContext? context}) {
    return _guard<void>(context, () async {
      _throwIfCancelled(key, context);
      await _withRetries<void>(
        key,
        context,
        () => _backend.removeObject(bucket, key),
      );
    });
  }

  @override
  Future<Result<List<String>, AppFailure>> list({
    String? prefix,
    ZfaContext? context,
  }) {
    return _guard(context, () {
      _throwIfCancelled('', context);
      return _withRetries<List<String>>(
        '',
        context,
        () => _backend.listObjects(bucket, prefix: prefix),
      );
    });
  }

  /// Runs [op] behind the typed boundary.
  ///
  /// A context abort keeps the kernel's own failure; every other error is
  /// normalized to an [AppFailure] by [artifactFailure].
  Future<Result<T, AppFailure>> _guard<T>(
    ZfaContext? context,
    Future<T> Function() op,
  ) async {
    try {
      context?.throwIfCancelled();
      return Result.ok(await op());
    } on ZfaContextAbortedException catch (aborted) {
      return Result.err(aborted.failure);
    } on Object catch (error) {
      return Result.err(artifactFailure(error));
    }
  }

  Future<T> _withRetries<T>(
    String key,
    ZfaContext? context,
    Future<T> Function() op,
  ) async {
    var attempt = 0;
    while (true) {
      attempt++;
      _throwIfCancelled(key, context);
      try {
        return await op();
      } on Object catch (error) {
        if (error is ZfaContextAbortedException) rethrow;
        final decision = classifier(error);
        if (decision != ArtifactRetryClass.transient ||
            attempt >= maxAttempts) {
          throw _normalize(error, key);
        }
        if (retryDelay > Duration.zero) await Future<void>.delayed(retryDelay);
      }
    }
  }

  Stream<T> _withRetriesStream<T>(
    String key,
    ZfaContext? context,
    Stream<T> Function() opener,
  ) async* {
    var attempt = 0;
    while (true) {
      attempt++;
      _throwIfCancelled(key, context);
      try {
        // `await for` (not `yield*`) so an error the source stream throws is
        // caught here and can drive a retry, instead of being forwarded to the
        // listener.
        await for (final chunk in opener()) {
          yield chunk;
        }
        return;
      } on Object catch (error) {
        if (error is ZfaContextAbortedException) rethrow;
        final decision = classifier(error);
        if (decision != ArtifactRetryClass.transient ||
            attempt >= maxAttempts) {
          throw _normalize(error, key);
        }
        if (retryDelay > Duration.zero) await Future<void>.delayed(retryDelay);
      }
    }
  }

  Object _normalize(Object error, String key) {
    if (error is ArtifactException) return error;
    // A missing key keeps its typed identity: the real client answers a 404
    // `MinioS3Error`, and `getBytes` maps the resulting
    // `ArtifactNotFoundException` to `null`. Normalizing it to a fatal storage
    // failure would make that documented `null` unreachable against a real
    // backend.
    if (_isNotFound(error)) return ArtifactNotFoundException(key);
    if (error is MinioRequestCancelledError) {
      return ArtifactCancelledException(key);
    }
    return ArtifactFatalException('$error', key);
  }
}

/// A fresh single-subscription stream over [bytes], in 64 KiB chunks.
Stream<Uint8List> _freshStream(Uint8List bytes) async* {
  const chunk = 64 * 1024;
  if (bytes.isEmpty) return;
  for (var i = 0; i < bytes.length; i += chunk) {
    yield Uint8List.sublistView(bytes, i, (i + chunk).clamp(0, bytes.length));
  }
}
