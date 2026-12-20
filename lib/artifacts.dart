/// The typed artifact store for MinIO / S3 (v8, MIN-V8-000).
///
/// Large raw payloads — HTML dumps, screenshots, diagnostic PDFs — belong in
/// blob storage, not inside normalized listing documents or serialized UI.
/// [MinioArtifactStore] implements the [ArtifactStore] port on a MinIO client
/// and hands back an [ArtifactReference] (key + size + content hash + content
/// type + retention) that is safe to persist in a document store because it
/// never embeds the payload.
///
/// ```dart
/// final store = MinioArtifactStore(
///   backend: MinioBackend(minioClient),
///   bucket: 'artifacts',
/// );
/// final ref = await store.putBytes(
///   ArtifactStore.contentAddressedKey('raw', pageBytes),
///   pageBytes,
///   contentType: 'text/html',
/// );
/// // persist `ref` (metadata only); re-fetch the bytes with store.get(ref.key)
/// ```
library;

export 'src/artifacts/artifact_reference/artifact_reference.dart';
export 'src/artifacts/artifact_retention/artifact_retention.dart';
export 'src/artifacts/artifact_store.dart';
export 'src/artifacts/minio_artifact_store.dart';
