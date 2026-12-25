/// The typed v8 boundary for the upstream-shaped [MinioUpstream] client.
///
/// The client keeps the upstream `minio` API (it is the vendored,
/// upstream-shaped implementation this fork maintains), and this extension is
/// the boundary the v8 consumers drive: every operation below returns the
/// kernel's [Result] and accepts the ambient [ZfaContext], so a caller can
/// cancel or time-box the call and receives an [AppFailure] instead of a
/// thrown [MinioError].
///
/// Two families of streamed operations exist. For the operations that open a
/// byte stream ([getObjectResult], [getPartialObjectResult]) the [Result]
/// covers the call that opens the stream, and the context is observed before
/// and after that call only: an error raised while the body is consumed is
/// still the underlying stream's raw [MinioError], and a context cancelled
/// mid-download is not observed again — the same caveat `ArtifactStore.get`
/// documents. The listing operations ([listObjectsResult],
/// [listObjectsV2Result], [listIncompleteUploadsResult], [listPartsResult])
/// are guarded event by event instead: the context is observed per event, and
/// a stream error becomes one final [Err]. A caller that needs the mid-stream
/// guarantee on a byte stream must watch the returned stream itself.
///
/// ```dart
/// final result = await minio.statObjectResult('bucket', 'key', context: ctx);
/// final stat = result.getOrElse(() => throw StateError('object missing'));
/// ```
///
/// The names carry the `Result` suffix because Dart resolves an instance
/// member before an extension member: a same-named extension method would be
/// unreachable on a [MinioUpstream] instance.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_minio/src/minio.dart';
import 'package:zuraffa_minio/src/minio_errors.dart';
import 'package:zuraffa_minio/src/minio_poller.dart';
import 'package:zuraffa_minio/src/minio_stream.dart';
import 'package:zuraffa_minio/models.dart' hide S3Object;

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

/// Typed, context-aware counterparts of the [MinioUpstream] operations.
extension MinioResultBoundary on MinioUpstream {
  Future<Result<T, AppFailure>> _guard<T>(
    ZfaContext? context,
    Future<T> Function() operation, {
    void Function(T value)? onAbandon,
  }) async {
    try {
      context?.throwIfCancelled();
      final value = await operation();
      try {
        context?.throwIfCancelled();
      } on ZfaContextAbortedException {
        // Cancelled while the operation ran: release the resource it started
        // before reporting the cancellation, so a started poller or byte
        // stream does not outlive the only reference to it.
        onAbandon?.call(value);
        rethrow;
      }
      return Result.ok(value);
    } on ZfaContextAbortedException catch (aborted) {
      return Result.err(aborted.failure);
    } on Object catch (error) {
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
    } on Object catch (error) {
      return Result.err(minioFailure(error));
    }
  }

  /// Guards a source stream event by event: a value becomes an [Ok], a thrown
  /// error one final [Err] instead of escaping the stream.
  Stream<Result<T, AppFailure>> _guardStream<T>(
    ZfaContext? context,
    Stream<T> source,
  ) async* {
    try {
      context?.throwIfCancelled();
      await for (final value in source) {
        context?.throwIfCancelled();
        yield Result.ok(value);
      }
    } on ZfaContextAbortedException catch (aborted) {
      yield Result.err(aborted.failure);
    } on Object catch (error) {
      yield Result.err(minioFailure(error));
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
    onAbandon: (stream) =>
        unawaited(stream.listen(null, onError: (Object _) {}).cancel()),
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
    onAbandon: (stream) =>
        unawaited(stream.listen(null, onError: (Object _) {}).cancel()),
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

  /// Typed [resolveCredentials].
  Future<Result<MinioCredentials, AppFailure>> resolveCredentialsResult({
    ZfaContext? context,
  }) => _guard(context, resolveCredentials);

  /// Typed [refreshCredentials].
  Future<Result<void, AppFailure>> refreshCredentialsResult({
    ZfaContext? context,
  }) => _guardVoid(context, refreshCredentials);

  /// Typed [completeMultipartUpload].
  Future<Result<String, AppFailure>> completeMultipartUploadResult(
    String bucket,
    String object,
    String uploadId,
    List<CompletedPart> parts, {
    ZfaContext? context,
  }) => _guard(
    context,
    () => completeMultipartUpload(bucket, object, uploadId, parts),
  );

  /// Typed [findUploadId].
  Future<Result<String?, AppFailure>> findUploadIdResult(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _guard(context, () => findUploadId(bucket, object));

  /// Typed [getBucketNotification].
  Future<Result<NotificationConfiguration, AppFailure>>
  getBucketNotificationResult(String bucket, {ZfaContext? context}) =>
      _guard(context, () => getBucketNotification(bucket));

  /// Typed [getBucketRegion].
  Future<Result<String, AppFailure>> getBucketRegionResult(
    String bucket, {
    ZfaContext? context,
  }) => _guard(context, () => getBucketRegion(bucket));

  /// Typed [initiateNewMultipartUpload].
  Future<Result<String, AppFailure>> initiateNewMultipartUploadResult(
    String bucket,
    String object,
    Map<String, String>? metaData, {
    ZfaContext? context,
  }) => _guard(
    context,
    () => initiateNewMultipartUpload(bucket, object, metaData),
  );

  /// Typed [listIncompleteUploads]: every event is a [Result], and an error
  /// becomes one final [Err] instead of escaping the stream.
  Stream<Result<IncompleteUpload, AppFailure>> listIncompleteUploadsResult(
    String bucket,
    String prefix, [
    bool recursive = false,
    ZfaContext? context,
  ]) => _guardStream(context, listIncompleteUploads(bucket, prefix, recursive));

  /// Typed [listIncompleteUploadsQuery].
  Future<Result<ListMultipartUploadsOutput, AppFailure>>
  listIncompleteUploadsQueryResult(
    String bucket,
    String prefix,
    String? keyMarker,
    String? uploadIdMarker,
    String delimiter, {
    ZfaContext? context,
  }) => _guard(
    context,
    () => listIncompleteUploadsQuery(
      bucket,
      prefix,
      keyMarker,
      uploadIdMarker,
      delimiter,
    ),
  );

  /// Typed [listenBucketNotification].
  Future<Result<NotificationPoller, AppFailure>> listenBucketNotificationResult(
    String bucket, {
    String? prefix,
    String? suffix,
    List<String>? events,
    ZfaContext? context,
  }) => _guard(
    context,
    () async => listenBucketNotification(
      bucket,
      prefix: prefix,
      suffix: suffix,
      events: events,
    ),
    onAbandon: (poller) => unawaited(poller.dispose()),
  );

  /// Typed [listObjects]: every event is a [Result], and an error becomes one
  /// final [Err] instead of escaping the stream.
  Stream<Result<ListObjectsResult, AppFailure>> listObjectsResult(
    String bucket, {
    String prefix = '',
    bool recursive = false,
    ZfaContext? context,
  }) => _guardStream(
    context,
    listObjects(bucket, prefix: prefix, recursive: recursive),
  );

  /// Typed [listObjectsQuery].
  Future<Result<ListObjectsOutput, AppFailure>> listObjectsQueryResult(
    String bucket,
    String prefix,
    String? marker,
    String delimiter,
    int? maxKeys, {
    ZfaContext? context,
  }) => _guard(
    context,
    () => listObjectsQuery(bucket, prefix, marker, delimiter, maxKeys),
  );

  /// Typed [listObjectsV2]: every event is a [Result], and an error becomes
  /// one final [Err] instead of escaping the stream.
  Stream<Result<ListObjectsResult, AppFailure>> listObjectsV2Result(
    String bucket, {
    String prefix = '',
    bool recursive = false,
    String? startAfter,
    ZfaContext? context,
  }) => _guardStream(
    context,
    listObjectsV2(
      bucket,
      prefix: prefix,
      recursive: recursive,
      startAfter: startAfter,
    ),
  );

  /// Typed [listAllObjectsV2].
  Future<Result<ListObjectsResult, AppFailure>> listAllObjectsV2Result(
    String bucket, {
    String prefix = '',
    bool recursive = false,
    ZfaContext? context,
  }) => _guard(
    context,
    () => listAllObjectsV2(bucket, prefix: prefix, recursive: recursive),
  );

  /// Typed [listObjectsV2Query].
  Future<Result<ListObjectsV2Output, AppFailure>> listObjectsV2QueryResult(
    String bucket,
    String prefix,
    String? continuationToken,
    String delimiter,
    int? maxKeys,
    String? startAfter, {
    ZfaContext? context,
  }) => _guard(
    context,
    () => listObjectsV2Query(
      bucket,
      prefix,
      continuationToken,
      delimiter,
      maxKeys,
      startAfter,
    ),
  );

  /// Typed [listParts]: every event is a [Result], and an error becomes one
  /// final [Err] instead of escaping the stream.
  Stream<Result<Part, AppFailure>> listPartsResult(
    String bucket,
    String object,
    String uploadId, {
    ZfaContext? context,
  }) => _guardStream(context, listParts(bucket, object, uploadId));

  /// Typed [listPartsQuery].
  Future<Result<ListPartsOutput, AppFailure>> listPartsQueryResult(
    String? bucket,
    String? object,
    String? uploadId,
    int? marker, {
    ZfaContext? context,
  }) => _guard(context, () => listPartsQuery(bucket, object, uploadId, marker));

  /// Typed [presignedPostPolicy].
  Future<Result<PostPolicyResult, AppFailure>> presignedPostPolicyResult(
    PostPolicy postPolicy, {
    String? host,
    int? port,
    bool? useSSL,
    ZfaContext? context,
  }) => _guard(
    context,
    () =>
        presignedPostPolicy(postPolicy, host: host, port: port, useSSL: useSSL),
  );

  /// Typed [uploadPart].
  Future<Result<String, AppFailure>> uploadPartResult(
    String bucket,
    String object,
    String uploadId,
    int partNumber,
    List<int> data, {
    ZfaContext? context,
  }) => _guard(
    context,
    () => uploadPart(bucket, object, uploadId, partNumber, data),
  );

  /// Typed [removeAllBucketNotification].
  Future<Result<void, AppFailure>> removeAllBucketNotificationResult(
    String bucket, {
    ZfaContext? context,
  }) => _guardVoid(context, () => removeAllBucketNotification(bucket));

  /// Typed [removeIncompleteUpload].
  Future<Result<void, AppFailure>> removeIncompleteUploadResult(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _guardVoid(context, () => removeIncompleteUpload(bucket, object));

  /// Typed [removeObjectsByPrefix].
  Future<Result<void, AppFailure>> removeObjectsByPrefixResult(
    String bucket,
    String prefix, {
    ZfaContext? context,
  }) => _guardVoid(context, () => removeObjectsByPrefix(bucket, prefix));

  /// Typed [setBucketNotification].
  Future<Result<void, AppFailure>> setBucketNotificationResult(
    String bucket,
    NotificationConfiguration config, {
    ZfaContext? context,
  }) => _guardVoid(context, () => setBucketNotification(bucket, config));

  /// Typed [setObjectACL].
  Future<Result<void, AppFailure>> setObjectACLResult(
    String bucket,
    String object,
    String policy, {
    ZfaContext? context,
  }) => _guardVoid(context, () => setObjectACL(bucket, object, policy));

  /// Typed [getObjectACL].
  Future<Result<AccessControlPolicy, AppFailure>> getObjectACLResult(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _guard(context, () => getObjectACL(bucket, object));
}
