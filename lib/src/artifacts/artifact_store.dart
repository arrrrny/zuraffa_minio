/// The typed artifact-store port (v8, MIN-V8-000) and its value types.
///
/// This is the boundary large raw payloads — HTML dumps, screenshots,
/// diagnostic PDFs — cross to reach blob storage instead of being embedded in
/// normalized listing documents, serialized UI, telemetry or exception
/// messages. A caller stores bytes through an [ArtifactStore] and keeps only
/// the returned [ArtifactReference] (key + size + content hash + content type
/// + retention metadata): the reference is safe to persist in a document store
/// because it never carries the payload.
///
/// The port is deliberately a **superset** of the storage package's
/// `ArtifactStore` byte port (`put`/`get`/`contentType`/`exists`/`delete`/
/// `list`): it adds streaming, a content hash, retention metadata and an
/// idempotent content-addressed identity. `zuraffa_minio` cannot import the
/// storage package (that package depends on this one), so the port lives here
/// and the storage-side adapter bridges to it.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_minio/src/artifacts/artifact_reference/artifact_reference.dart';
import 'package:zuraffa_minio/src/artifacts/artifact_retention/artifact_retention.dart';
import 'package:zuraffa_minio/src/minio_errors.dart';

/// How an [ArtifactStore] operation failed, for typed retry decisions.
///
/// A [transient] failure may succeed on a later attempt (5xx, 429, a dropped
/// socket); a [fatal] one will not (4xx, a malformed key); [none] means the
/// operation did not fail because of an error at all (it was cancelled).
enum ArtifactRetryClass { none, transient, fatal }

/// Base class for every artifact-store failure.
///
/// The message never carries payload bytes — only the key and a reason — so a
/// logged or re-thrown artifact error cannot leak a base64 blob.
class ArtifactException implements Exception {
  /// Creates an artifact error for [key] with a human [reason].
  const ArtifactException(this.key, this.reason);

  /// The artifact key the failing operation targeted.
  final String key;

  /// A short, payload-free explanation.
  final String reason;

  @override
  String toString() => 'ArtifactException($key): $reason';
}

/// The operation was cancelled through its cancellation token.
class ArtifactCancelledException extends ArtifactException {
  /// Creates a cancellation for [key].
  const ArtifactCancelledException(super.key, [super.reason = 'cancelled']);
}

/// The artifact is absent.
class ArtifactNotFoundException extends ArtifactException {
  /// Creates a not-found for [key].
  const ArtifactNotFoundException(super.key, [super.reason = 'not found']);
}

/// A failure that may succeed if retried (transient backend error).
class ArtifactRetryableException extends ArtifactException {
  /// Creates a retryable failure for [key] with [reason].
  const ArtifactRetryableException(super.reason, [super.key = '']);
}

/// A failure that must not be retried (a permanent backend rejection).
class ArtifactFatalException extends ArtifactException {
  /// Creates a fatal failure for [key] with [reason].
  const ArtifactFatalException(super.reason, [super.key = '']);
}

/// Decides whether an error thrown by a backend operation is worth retrying.
typedef ArtifactRetryClassifier = ArtifactRetryClass Function(Object error);

/// The default classifier: cancellation is [ArtifactRetryClass.none], an
/// explicit [ArtifactRetryableException] is [ArtifactRetryClass.transient], an
/// explicit [ArtifactFatalException] / [ArtifactNotFoundException] is
/// [ArtifactRetryClass.fatal], and an S3 error is transient only for a 5xx or
/// 429 status. Anything unrecognised is fatal — never spin on the unknown.
ArtifactRetryClass defaultArtifactRetryClassifier(Object error) {
  if (error is ArtifactCancelledException) return ArtifactRetryClass.none;
  if (error is ArtifactRetryableException) return ArtifactRetryClass.transient;
  if (error is ArtifactNotFoundException) return ArtifactRetryClass.fatal;
  if (error is ArtifactFatalException) return ArtifactRetryClass.fatal;
  return _classifyMinioError(error);
}

ArtifactRetryClass _classifyMinioError(Object error) {
  // Imported lazily by type name to keep this file free of the client import
  // cycle; MinioS3Error carries the HTTP status on its response.
  final status = _s3StatusCode(error);
  if (status == null) return ArtifactRetryClass.fatal;
  if (status == 429 || status >= 500) return ArtifactRetryClass.transient;
  return ArtifactRetryClass.fatal;
}

int? _s3StatusCode(Object error) {
  if (error is MinioS3Error) return error.response?.statusCode;
  // The typed client normalizes an S3 error to an AppFailure whose code is
  // 's3.<status>': the retry policy must see the same status either way.
  if (error is AppFailure) {
    final code = error.code;
    if (code != null && code.startsWith('s3.')) {
      return int.tryParse(code.substring(3));
    }
  }
  return null;
}

/// Metadata helpers for the Zorphy-generated [ArtifactRetention].
extension ArtifactRetentionMetadata on ArtifactRetention {
  /// Encodes to the object metadata map a backend persists.
  Map<String, String> toMetadata() => <String, String>{
    if (retainUntil != null)
      'artifact-retain-until': retainUntil!.toUtc().toIso8601String(),
    'artifact-retention-policy': ?policy,
  };
}

/// Reconstructs retention from a backend metadata map, or `null` when the map
/// carries none.
ArtifactRetention? artifactRetentionFromMetadata(
  Map<String, String?>? metadata,
) {
  if (metadata == null) return null;
  final until = metadata['artifact-retain-until'];
  final policy = metadata['artifact-retention-policy'];
  if (until == null && policy == null) return null;
  return ArtifactRetention.fromTrusted(
    retainUntil: until == null ? null : DateTime.parse(until),
    policy: policy,
  );
}

/// JSON helpers for the Zorphy-generated [ArtifactReference].
extension ArtifactReferenceWire on ArtifactReference {
  /// Encodes to a JSON map safe to persist — no payload, no base64.
  Map<String, Object?> toJsonMap() => toWire();
}

/// A typed artifact failure carried where a [Result] cannot be returned
/// (a byte [Stream] yields chunks, not one outcome).
class ArtifactFailureException implements Exception {
  /// Wraps [failure].
  const ArtifactFailureException(this.failure);

  /// The typed kernel failure behind the stream error.
  final AppFailure failure;

  @override
  String toString() => 'ArtifactFailureException: $failure';
}

/// The typed kernel failure for an artifact error.
///
/// It is the one mapping every boundary uses: an explicit artifact exception
/// keeps its meaning, an S3 status becomes the matching kernel variant, and
/// anything unrecognised is normalized by [AppFailure.from].
AppFailure artifactFailure(Object error) {
  if (error is AppFailure) return error;
  if (error is ZfaContextAbortedException) return error.failure;
  if (error is ArtifactCancelledException) {
    return AppFailure.cancelled(
      message: '${error.key}: ${error.reason}',
      code: 'artifact.cancelled',
    );
  }
  if (error is ArtifactNotFoundException) {
    return AppFailure.notFound(
      message: '${error.key}: ${error.reason}',
      code: 'artifact.notFound',
    );
  }
  if (error is ArtifactRetryableException) {
    return AppFailure.storage(
      message: '${error.key}: ${error.reason}',
      code: 'artifact.retryable',
    );
  }
  if (error is ArtifactFatalException) {
    return AppFailure.storage(
      message: '${error.key}: ${error.reason}',
      code: 'artifact.fatal',
    );
  }
  final status = _s3StatusCode(error);
  if (status != null) {
    if (status == 429) return AppFailure.rateLimit(message: '$error');
    if (status == 404) return AppFailure.notFound(message: '$error');
    if (status == 401 || status == 403) {
      return AppFailure.unauthenticated(message: '$error');
    }
    if (status >= 500) {
      return AppFailure.storage(message: '$error', code: 's3.$status');
    }
  }
  return AppFailure.from(error);
}

/// Bridges a Zorphy boundary decode to the kernel's [Result].
Result<T, AppFailure> zorphyResult<T>(ZorphyBoundaryResult<T> result) =>
    result.fold(
      (value) => Result.ok(value),
      (error) => Result.err(
        AppFailure.boundaryViolation(
          message: 'Malformed ${error.targetType} wire payload',
          violations: error.violations,
        ),
      ),
    );

/// Decodes a persisted [ArtifactReference] from its wire JSON, strictly.
Result<ArtifactReference, AppFailure> artifactReferenceFromWire(
  Map<String, Object?> wire,
) =>
    zorphyResult(ArtifactReference.fromWire(wire, mode: ZorphyWireMode.strict));

/// The typed artifact-store port.
///
/// Implementations store opaque bytes under a string [key] and return an
/// [ArtifactReference]; [get] streams large payloads straight through, and
/// [contentAddressedKey] gives an idempotent identity so the same bytes always
/// map to the same key. ([put] may buffer the payload in memory to make a
/// retry replayable — see its doc.)
///
/// Every operation crosses the v8 boundary: it returns the kernel's typed
/// [Result] and accepts the ambient [ZfaContext], so a caller can cancel or
/// time-box it and a backend error arrives as an [AppFailure] instead of a
/// raw exception.
abstract class ArtifactStore {
  /// Builds a content-addressed key under [prefix] for [bytes].
  ///
  /// Identical bytes produce an identical key, which is what makes a re-upload
  /// idempotent: `raw/<sha256>`.
  static String contentAddressedKey(String prefix, Uint8List bytes) {
    final hash = sha256.convert(bytes).toString();
    final trimmed = prefix.endsWith('/')
        ? prefix.substring(0, prefix.length - 1)
        : prefix;
    return trimmed.isEmpty ? hash : '$trimmed/$hash';
  }

  /// Stores [data] under [key] and returns its [ArtifactReference].
  ///
  /// [data] is a fresh stream the implementation may need to replay across
  /// retries, so a caller that wants retry safety passes a factory-backed
  /// stream (or a single-subscription stream for a one-shot put).
  ///
  /// An implementation may buffer the whole payload in memory so a retry can
  /// replay every byte from a fresh stream; the MinIO adapter does exactly that
  /// (it hashes and collects the source once before uploading). Prefer [get] /
  /// a streaming backend for multi-gigabyte artifacts where that buffering is a
  /// concern.
  Future<Result<ArtifactReference, AppFailure>> put(
    String key,
    Stream<Uint8List> data, {
    String? contentType,
    ArtifactRetention? retention,
    Map<String, String>? metadata,
    int? size,
    ZfaContext? context,
  });

  /// Convenience for in-memory bytes: a single-subscription put.
  Future<Result<ArtifactReference, AppFailure>> putBytes(
    String key,
    Uint8List bytes, {
    String? contentType,
    ArtifactRetention? retention,
    Map<String, String>? metadata,
    ZfaContext? context,
  }) => put(
    key,
    _singleChunk(bytes),
    contentType: contentType,
    retention: retention,
    metadata: metadata,
    size: bytes.length,
    context: context,
  );

  /// Streams the bytes stored under [key].
  ///
  /// This is the one method a [Result] cannot express per chunk: a failure
  /// after the stream started arrives as an [ArtifactFailureException]
  /// carrying the typed [AppFailure], and an aborted [context] as the
  /// kernel's [ZfaContextAbortedException].
  Stream<Uint8List> get(String key, {ZfaContext? context});

  /// Convenience that collects [get] into a single buffer, or `null` when the
  /// key is absent. A present-but-empty artifact yields an empty `Uint8List`
  /// (`[]`), not `null` — only an absent key returns `null`.
  Future<Result<Uint8List?, AppFailure>> getBytes(
    String key, {
    ZfaContext? context,
  }) async {
    final builder = BytesBuilder(copy: false);
    try {
      await get(key, context: context).forEach(builder.add);
    } on ArtifactNotFoundException {
      return Result.ok(null);
    } on ZfaContextAbortedException catch (aborted) {
      return Result.err(aborted.failure);
    } on ArtifactFailureException catch (error) {
      if (error.failure is NotFoundFailure) return Result.ok(null);
      return Result.err(error.failure);
    } on Object catch (error) {
      return Result.err(artifactFailure(error));
    }
    return Result.ok(builder.takeBytes());
  }

  /// The content type stored under [key], or `null`.
  Future<Result<String?, AppFailure>> contentType(
    String key, {
    ZfaContext? context,
  });

  /// The [ArtifactReference] for [key], or `null` when absent.
  Future<Result<ArtifactReference?, AppFailure>> stat(
    String key, {
    ZfaContext? context,
  });

  /// Whether an artifact is stored under [key].
  Future<Result<bool, AppFailure>> exists(String key, {ZfaContext? context});

  /// Deletes the artifact under [key]; a missing key is a no-op.
  Future<Result<void, AppFailure>> delete(String key, {ZfaContext? context});

  /// Every key whose name starts with [prefix], sorted.
  Future<Result<List<String>, AppFailure>> list({
    String? prefix,
    ZfaContext? context,
  });
}

Stream<Uint8List> _singleChunk(Uint8List bytes) async* {
  if (bytes.isNotEmpty) yield bytes;
}

/// Re-encodes a reference's JSON the way a document store would persist it —
/// exposed for callers that want a canonical string form.
String artifactReferenceToJsonString(ArtifactReference reference) =>
    jsonEncode(reference.toWire());
