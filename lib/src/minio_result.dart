/// The typed v8 boundary for the upstream-shaped [Minio] client.
///
/// The client keeps the upstream `minio` API (it is the vendored,
/// upstream-shaped implementation this fork maintains), and this extension is
/// the boundary the v8 consumers drive: every operation below returns the
/// kernel's [Result] and accepts the ambient [ZfaContext], so a caller can
/// cancel or time-box the call and receives an [AppFailure] instead of a
/// thrown [MinioError].
///
/// For a streamed operation ([getObjectResult], [getPartialObjectResult]) the
/// [Result] covers the call that opens the stream, and the context is observed
/// before and after that call only. An error raised while the body is consumed
/// is still the underlying stream's raw [MinioError], and a context cancelled
/// mid-download is not observed again — the same caveat `ArtifactStore.get`
/// documents. A caller that needs that guarantee must watch the returned
/// stream itself.
///
/// ```dart
/// final result = await minio.statObjectResult('bucket', 'key', context: ctx);
/// final stat = result.getOrElse(() => throw StateError('object missing'));
/// ```
///
/// The names carry the `Result` suffix because Dart resolves an instance
/// member before an extension member: a same-named extension method would be
/// unreachable on a [Minio] instance.
library;

import 'dart:typed_data';

import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_minio/minio.dart';
import 'package:zuraffa_minio/models.dart' hide Object;

/// The typed kernel failure for a MinIO / S3 error.
///
/// The S3 status decides the variant: 401/403 is an authentication failure,
/// 404 a not-found, 429 a rate limit, 5xx a storage failure; anything else
/// keeps its message as a storage failure, and a non-S3 error is normalized by
/// [AppFailure.from].
AppFailure minioFailure(Object error) {
  if (error is AppFailure) return error;
  if (error is ZfaContextAbortedException) return error.failure;
  if (error is MinioS3Error) {
    final status = error.response?.statusCode;
    final message = error.message ?? '$error';
    switch (status) {
      case 401:
      case 403:
        return AppFailure.unauthenticated(message: message, code: 's3.$status');
      case 404:
        return AppFailure.notFound(message: message, code: 's3.404');
      case 429:
        return AppFailure.rateLimit(message: message, code: 's3.429');
    }
    if (status != null && status >= 500) {
      return AppFailure.storage(message: message, code: 's3.$status');
    }
    return AppFailure.storage(
      message: message,
      code: 's3.${status ?? 'error'}',
    );
  }
  if (error is MinioError) {
    return AppFailure.storage(
      message: error.message ?? '$error',
      code: 'minio',
    );
  }
  return AppFailure.from(error);
}

/// Typed, context-aware counterparts of the [Minio] operations.
extension MinioResultBoundary on Minio {
  Future<Result<T, AppFailure>> _guard<T>(
    ZfaContext? context,
    Future<T> Function() operation,
  ) async {
    try {
      context?.throwIfCancelled();
      final value = await operation();
      context?.throwIfCancelled();
      return Result.ok(value);
    } on ZfaContextAbortedException catch (aborted) {
      return Result.err(aborted.failure);
    } catch (error) {
      return Result.err(minioFailure(error));
    }
  }

  Future<Result<void, AppFailure>> _guardVoid(
    ZfaContext? context,
    Future<void> Function() operation,
  ) async {
    try {
      context?.throwIfCancelled();
      await operation();
      context?.throwIfCancelled();
      return const Ok<void, AppFailure>(null);
    } on ZfaContextAbortedException catch (aborted) {
      return Result.err(aborted.failure);
    } catch (error) {
      return Result.err(minioFailure(error));
    }
  }

  /// Typed [bucketExists].
  Future<Result<bool, AppFailure>> bucketExistsResult(
    String bucket, {
    ZfaContext? context,
  }) => _guard(context, () => bucketExists(bucket));

  /// Typed [makeBucket].
  Future<Result<void, AppFailure>> makeBucketResult(
    String bucket, {
    String? region,
    ZfaContext? context,
  }) => _guardVoid(context, () => makeBucket(bucket, region));

  /// Typed [removeBucket].
  Future<Result<void, AppFailure>> removeBucketResult(
    String bucket, {
    ZfaContext? context,
  }) => _guardVoid(context, () => removeBucket(bucket));

  /// Typed [putObject].
  Future<Result<String, AppFailure>> putObjectResult(
    String bucket,
    String object,
    Stream<Uint8List> data, {
    int? size,
    int? chunkSize,
    Map<String, String>? metadata,
    void Function(int)? onProgress,
    int maxParallelUploads = 1,
    ZfaContext? context,
  }) => _guard(
    context,
    () => putObject(
      bucket,
      object,
      data,
      size: size,
      chunkSize: chunkSize,
      metadata: metadata,
      onProgress: onProgress,
      maxParallelUploads: maxParallelUploads,
    ),
  );

  /// Typed [getObject].
  ///
  /// The [Result] covers opening the stream; an error raised while it is
  /// consumed arrives on the stream (see the library doc).
  Future<Result<MinioByteStream, AppFailure>> getObjectResult(
    String bucket,
    String object, {
    void Function(int bytesRead, int? totalBytes)? onProgress,
    int parallelism = 1,
    int? chunkSize,
    ZfaContext? context,
  }) => _guard(
    context,
    () => getObject(
      bucket,
      object,
      onProgress: onProgress,
      parallelism: parallelism,
      chunkSize: chunkSize,
    ),
  );

  /// Typed [getPartialObject].
  ///
  /// The [Result] covers opening the stream; an error raised while it is
  /// consumed arrives on the stream (see the library doc).
  Future<Result<MinioByteStream, AppFailure>> getPartialObjectResult(
    String bucket,
    String object, {
    int? offset,
    int? length,
    void Function(int bytesRead, int? totalBytes)? onProgress,
    ZfaContext? context,
  }) => _guard(
    context,
    () => getPartialObject(bucket, object, offset, length, onProgress),
  );

  /// Typed [statObject].
  Future<Result<StatObjectResult, AppFailure>> statObjectResult(
    String bucket,
    String object, {
    bool retrieveAcls = true,
    ZfaContext? context,
  }) => _guard(
    context,
    () => statObject(bucket, object, retrieveAcls: retrieveAcls),
  );

  /// Typed [removeObject].
  Future<Result<void, AppFailure>> removeObjectResult(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _guardVoid(context, () => removeObject(bucket, object));

  /// Typed [removeObjects].
  Future<Result<void, AppFailure>> removeObjectsResult(
    String bucket,
    List<String> objects, {
    ZfaContext? context,
  }) => _guardVoid(context, () => removeObjects(bucket, objects));

  /// Typed [listBuckets].
  Future<Result<List<Bucket>, AppFailure>> listBucketsResult({
    ZfaContext? context,
  }) => _guard(context, listBuckets);

  /// Typed [listAllObjects].
  Future<Result<ListObjectsResult, AppFailure>> listAllObjectsResult(
    String bucket, {
    String prefix = '',
    bool recursive = false,
    ZfaContext? context,
  }) => _guard(
    context,
    () => listAllObjects(bucket, prefix: prefix, recursive: recursive),
  );

  /// Typed [getBucketPolicy].
  Future<Result<Map<String, Object?>?, AppFailure>> getBucketPolicyResult(
    String bucket, {
    ZfaContext? context,
  }) => _guard(context, () => getBucketPolicy(bucket));

  /// Typed [setBucketPolicy].
  Future<Result<void, AppFailure>> setBucketPolicyResult(
    String bucket, {
    Map<String, Object?>? policy,
    ZfaContext? context,
  }) => _guardVoid(context, () => setBucketPolicy(bucket, policy));

  /// Typed [copyObject].
  Future<Result<CopyObjectResult, AppFailure>> copyObjectResult(
    String bucket,
    String object,
    String srcObject, {
    CopyConditions? conditions,
    ZfaContext? context,
  }) =>
      _guard(context, () => copyObject(bucket, object, srcObject, conditions));

  /// Typed [presignedGetObject].
  Future<Result<String, AppFailure>> presignedGetObjectResult(
    String bucket,
    String object, {
    int? expires,
    Map<String, String>? respHeaders,
    DateTime? requestDate,
    String? host,
    int? port,
    bool? useSSL,
    ZfaContext? context,
  }) => _guard(
    context,
    () => presignedGetObject(
      bucket,
      object,
      expires: expires,
      respHeaders: respHeaders,
      requestDate: requestDate,
      host: host,
      port: port,
      useSSL: useSSL,
    ),
  );

  /// Typed [presignedPutObject].
  Future<Result<String, AppFailure>> presignedPutObjectResult(
    String bucket,
    String object, {
    int? expires,
    String? host,
    int? port,
    bool? useSSL,
    ZfaContext? context,
  }) => _guard(
    context,
    () => presignedPutObject(
      bucket,
      object,
      expires: expires,
      host: host,
      port: port,
      useSSL: useSSL,
    ),
  );

  /// Typed [presignedUrl].
  Future<Result<String, AppFailure>> presignedUrlResult(
    String method,
    String bucket,
    String object, {
    int? expires,
    String? resource,
    Map<String, String>? reqParams,
    DateTime? requestDate,
    String? host,
    int? port,
    bool? useSSL,
    ZfaContext? context,
  }) => _guard(
    context,
    () => presignedUrl(
      method,
      bucket,
      object,
      expires: expires,
      resource: resource,
      reqParams: reqParams,
      requestDate: requestDate,
      host: host,
      port: port,
      useSSL: useSSL,
    ),
  );

  /// Typed [objectUrl].
  Future<Result<String, AppFailure>> objectUrlResult(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _guard(context, () => objectUrl(bucket, object));
}
