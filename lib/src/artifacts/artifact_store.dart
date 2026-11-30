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
  dynamic response;
  try {
    response = (error as dynamic).response;
  } on NoSuchMethodError {
    return null;
  }
  if (response == null) return null;
  try {
    return (response as dynamic).statusCode as int?;
  } on NoSuchMethodError {
    return null;
  }
}

/// Retention metadata stored alongside an artifact.
///
/// It is metadata, not bytes: a [retainUntil] timestamp and an optional
/// [policy] name a human can read in the bucket listing.
class ArtifactRetention {
  /// Creates retention metadata.
  const ArtifactRetention({this.retainUntil, this.policy});

  /// When the artifact may be deleted; `null` means no expiry.
  final DateTime? retainUntil;

  /// A named retention policy (e.g. `audit`), or `null`.
  final String? policy;

  /// Encodes to the object metadata map a backend persists.
  Map<String, String> toMetadata() => <String, String>{
    if (retainUntil != null)
      'artifact-retain-until': retainUntil!.toUtc().toIso8601String(),
    if (policy != null) 'artifact-retention-policy': policy!,
  };

  /// Reconstructs retention from a backend metadata map, or `null` when the
  /// map carries none.
  static ArtifactRetention? fromMetadata(Map<String, String?>? metadata) {
    if (metadata == null) return null;
    final until = metadata['artifact-retain-until'];
    final policy = metadata['artifact-retention-policy'];
    if (until == null && policy == null) return null;
    return ArtifactRetention(
      retainUntil: until == null ? null : DateTime.parse(until),
      policy: policy,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    if (retainUntil != null)
      'retainUntil': retainUntil!.toUtc().toIso8601String(),
    if (policy != null) 'policy': policy,
  };

  /// Reconstructs retention from [json].
  static ArtifactRetention? fromJson(Map<String, Object?>? json) {
    if (json == null) return null;
    final until = json['retainUntil'] as String?;
    final policy = json['policy'] as String?;
    if (until == null && policy == null) return null;
    return ArtifactRetention(
      retainUntil: until == null ? null : DateTime.parse(until),
      policy: policy,
    );
  }
}

/// A pointer to a stored artifact — metadata only, never the payload.
///
/// This is the value a caller persists in a document store (ZfaStore) and
/// passes around UI and telemetry: it carries the [key], the [size], the
/// [sha256] content hash, the [contentType] and the [retention], and nothing
/// that could embed raw page or screenshot bytes.
class ArtifactReference {
  /// Creates a reference.
  const ArtifactReference({
    required this.key,
    required this.size,
    this.sha256,
    this.contentType,
    this.etag,
    this.retention,
  });

  /// Reconstructs a reference from [json].
  factory ArtifactReference.fromJson(Map<String, Object?> json) =>
      ArtifactReference(
        key: json['key'] as String,
        size: json['size'] as int,
        sha256: json['sha256'] as String?,
        contentType: json['contentType'] as String?,
        etag: json['etag'] as String?,
        retention: ArtifactRetention.fromJson(
          json['retention'] as Map<String, Object?>?,
        ),
      );

  /// The store key the bytes live under.
  final String key;

  /// The artifact size in bytes.
  final int size;

  /// The lowercase hex SHA-256 of the bytes — the content identity — or `null`
  /// when the backend cannot supply it (e.g. a [stat] over S3, which stores an
  /// ETag but not the content hash). A `put`-derived reference always carries
  /// it; a `stat`-derived one leaves it `null` rather than mislabelling an ETag.
  final String? sha256;

  /// The content type (MIME), or `null` when stored without one.
  final String? contentType;

  /// The backend ETag, when it returned one.
  final String? etag;

  /// Retention metadata, or `null`.
  final ArtifactRetention? retention;

  /// Encodes to a JSON map safe to persist — no payload, no base64.
  Map<String, Object?> toJson() => <String, Object?>{
    'key': key,
    'size': size,
    if (sha256 != null) 'sha256': sha256,
    if (contentType != null) 'contentType': contentType,
    if (etag != null) 'etag': etag,
    if (retention != null) 'retention': retention!.toJson(),
  };

  @override
  String toString() =>
      'ArtifactReference($key, $size bytes, sha256=${sha256 ?? 'n/a'}, '
      'type=${contentType ?? 'n/a'})';
}

/// The typed artifact-store port.
///
/// Implementations store opaque bytes under a string [key] and return an
/// [ArtifactReference]; [get] streams large payloads straight through, and
/// [contentAddressedKey] gives an idempotent identity so the same bytes always
/// map to the same key. ([put] may buffer the payload in memory to make a
/// retry replayable — see its doc.)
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
  Future<ArtifactReference> put(
    String key,
    Stream<Uint8List> data, {
    String? contentType,
    ArtifactRetention? retention,
    Map<String, String>? metadata,
    int? size,
  });

  /// Convenience for in-memory bytes: a single-subscription put.
  Future<ArtifactReference> putBytes(
    String key,
    Uint8List bytes, {
    String? contentType,
    ArtifactRetention? retention,
    Map<String, String>? metadata,
  }) => put(
    key,
    _singleChunk(bytes),
    contentType: contentType,
    retention: retention,
    metadata: metadata,
    size: bytes.length,
  );

  /// Streams the bytes stored under [key].
  Stream<Uint8List> get(String key);

  /// Convenience that collects [get] into a single buffer, or `null` when the
  /// key is absent. A present-but-empty artifact yields an empty `Uint8List`
  /// (`[]`), not `null` — only an absent key returns `null`.
  Future<Uint8List?> getBytes(String key) async {
    final builder = BytesBuilder(copy: false);
    try {
      await get(key).forEach(builder.add);
    } on ArtifactNotFoundException {
      return null;
    }
    return builder.takeBytes();
  }

  /// The content type stored under [key], or `null`.
  Future<String?> contentType(String key);

  /// The [ArtifactReference] for [key], or `null` when absent.
  Future<ArtifactReference?> stat(String key);

  /// Whether an artifact is stored under [key].
  Future<bool> exists(String key);

  /// Deletes the artifact under [key]; a missing key is a no-op.
  Future<void> delete(String key);

  /// Every key whose name starts with [prefix], sorted.
  Future<List<String>> list({String? prefix});
}

Stream<Uint8List> _singleChunk(Uint8List bytes) async* {
  if (bytes.isNotEmpty) yield bytes;
}

/// Re-encodes a reference's JSON the way a document store would persist it —
/// exposed for callers that want a canonical string form.
String artifactReferenceToJsonString(ArtifactReference reference) =>
    jsonEncode(reference.toJson());
