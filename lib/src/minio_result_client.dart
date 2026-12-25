/// The typed v8 client of the package's default library.
///
/// [Minio] wraps the upstream-shaped [MinioUpstream] client and exposes
/// every operation as the kernel's [Result] with the ambient [ZfaContext], so
/// a caller can cancel or time-box a call and receives an [AppFailure]
/// instead of a thrown [MinioError]. The upstream-shaped API is internal to
/// this package: the default library exports only this typed client and the
/// credentials types.
library;

import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:meta/meta.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_minio/src/minio.dart';
import 'package:zuraffa_minio/src/minio_cancellation.dart';
import 'package:zuraffa_minio/src/minio_poller.dart';
import 'package:zuraffa_minio/src/minio_result.dart';
import 'package:zuraffa_minio/src/minio_stream.dart';
import 'package:zuraffa_minio/models.dart' hide S3Object;

/// The typed client: every operation returns a [Result] and takes a
/// [ZfaContext].
///
/// ```dart
/// final client = Minio.create(
///   endPoint: '127.0.0.1',
///   port: 9000,
///   accessKey: 'minioadmin',
///   secretKey: 'minioadmin',
///   useSSL: false,
/// ).getOrElse(() => throw StateError('client creation failed'));
/// final buckets = await client.listBuckets(context: context);
/// ```
///
/// A streamed operation ([listObjects], [listObjectsV2], [listParts],
/// [listIncompleteUploads]) yields one [Result] per event: a failure becomes
/// one final [Err] instead of escaping the stream.
class Minio {
  Minio._(this._client);

  /// The upstream-shaped client behind the typed surface.
  final MinioUpstream _client;

  /// Creates a typed client, or the typed failure of an invalid endpoint or
  /// port.
  static Result<Minio, AppFailure> create({
    required String endPoint,
    required String accessKey,
    required String secretKey,
    int? port,
    bool useSSL = true,
    String? sessionToken,
    String? region,
    bool? pathStyle,
    bool enableTrace = false,
    void Function(String message)? logger,
    http.Client? httpClient,
    MinioCredentialsProvider? credentialsProvider,
    Duration credentialsTtl = const Duration(minutes: 5),
    MinioCancellationToken? cancellationToken,
  }) {
    try {
      return Result.ok(
        Minio._(
          MinioUpstream(
            endPoint: endPoint,
            accessKey: accessKey,
            secretKey: secretKey,
            port: port,
            useSSL: useSSL,
            sessionToken: sessionToken,
            region: region,
            pathStyle: pathStyle,
            enableTrace: enableTrace,
            logger: logger,
            httpClient: httpClient,
            credentialsProvider: credentialsProvider,
            credentialsTtl: credentialsTtl,
            cancellationToken: cancellationToken,
          ),
        ),
      );
    } on Object catch (error) {
      return Result.err(minioFailure(error));
    }
  }

  /// Creates a typed client that resolves its credentials itself, or the
  /// typed failure of an invalid endpoint or port.
  static Result<Minio, AppFailure> withCredentialsProvider({
    required String endPoint,
    required MinioCredentialsProvider credentialsProvider,
    int? port,
    bool useSSL = true,
    String? region,
    bool? pathStyle,
    bool enableTrace = false,
    void Function(String message)? logger,
    http.Client? httpClient,
    Duration credentialsTtl = const Duration(minutes: 5),
    MinioCancellationToken? cancellationToken,
  }) {
    try {
      return Result.ok(
        Minio._(
          MinioUpstream.withCredentialsProvider(
            endPoint: endPoint,
            credentialsProvider: credentialsProvider,
            port: port,
            useSSL: useSSL,
            region: region,
            pathStyle: pathStyle,
            enableTrace: enableTrace,
            logger: logger,
            httpClient: httpClient,
            credentialsTtl: credentialsTtl,
            cancellationToken: cancellationToken,
          ),
        ),
      );
    } on Object catch (error) {
      return Result.err(minioFailure(error));
    }
  }

  /// The upstream-shaped client behind this surface.
  ///
  /// Internal: the package's io helpers and tests drive it; it is not part
  /// of the public API.
  @internal
  MinioUpstream get upstreamClient => _client;

  /// Releases the HTTP resources the client owns.
  void close() => _client.close();

  /// Typed [MinioUpstream.resolveCredentials].
  Future<Result<MinioCredentials, AppFailure>> resolveCredentials({
    ZfaContext? context,
  }) => _client.resolveCredentialsResult(context: context);

  /// Typed [MinioUpstream.refreshCredentials].
  Future<Result<void, AppFailure>> refreshCredentials({ZfaContext? context}) =>
      _client.refreshCredentialsResult(context: context);

  /// Typed [MinioUpstream.bucketExists].
  Future<Result<bool, AppFailure>> bucketExists(
    String bucket, {
    ZfaContext? context,
  }) => _client.bucketExistsResult(bucket, context: context);

  /// Typed [MinioUpstream.completeMultipartUpload].
  Future<Result<String, AppFailure>> completeMultipartUpload(
    String bucket,
    String object,
    String uploadId,
    List<CompletedPart> parts, {
    ZfaContext? context,
  }) => _client.completeMultipartUploadResult(
    bucket,
    object,
    uploadId,
    parts,
    context: context,
  );

  /// Typed [MinioUpstream.copyObject].
  Future<Result<CopyObjectResult, AppFailure>> copyObject(
    String bucket,
    String object,
    String srcObject, [
    CopyConditions? conditions,
    ZfaContext? context,
  ]) => _client.copyObjectResult(
    bucket,
    object,
    srcObject,
    conditions: conditions,
    context: context,
  );

  /// Typed [MinioUpstream.findUploadId].
  Future<Result<String?, AppFailure>> findUploadId(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _client.findUploadIdResult(bucket, object, context: context);

  /// Typed [MinioUpstream.getBucketNotification].
  Future<Result<NotificationConfiguration, AppFailure>> getBucketNotification(
    String bucket, {
    ZfaContext? context,
  }) => _client.getBucketNotificationResult(bucket, context: context);

  /// Typed [MinioUpstream.getBucketPolicy].
  Future<Result<Map<String, Object?>?, AppFailure>> getBucketPolicy(
    String bucket, {
    ZfaContext? context,
  }) => _client.getBucketPolicyResult(bucket, context: context);

  /// Typed [MinioUpstream.getBucketRegion].
  Future<Result<String, AppFailure>> getBucketRegion(
    String bucket, {
    ZfaContext? context,
  }) => _client.getBucketRegionResult(bucket, context: context);

  /// Typed [MinioUpstream.getObject].
  ///
  /// The [Result] covers opening the stream; an error raised while it is
  /// consumed arrives on the stream (see [MinioResultBoundary]).
  Future<Result<MinioByteStream, AppFailure>> getObject(
    String bucket,
    String object, {
    void Function(int bytesRead, int? totalBytes)? onProgress,
    int parallelism = 1,
    int? chunkSize,
    ZfaContext? context,
  }) => _client.getObjectResult(
    bucket,
    object,
    onProgress: onProgress,
    parallelism: parallelism,
    chunkSize: chunkSize,
    context: context,
  );

  /// Typed [MinioUpstream.getPartialObject].
  Future<Result<MinioByteStream, AppFailure>> getPartialObject(
    String bucket,
    String object, [
    int? offset,
    int? length,
    void Function(int bytesRead, int? totalBytes)? onProgress,
    ZfaContext? context,
  ]) => _client.getPartialObjectResult(
    bucket,
    object,
    offset: offset,
    length: length,
    onProgress: onProgress,
    context: context,
  );

  /// Typed [MinioUpstream.initiateNewMultipartUpload].
  Future<Result<String, AppFailure>> initiateNewMultipartUpload(
    String bucket,
    String object,
    Map<String, String>? metaData, {
    ZfaContext? context,
  }) => _client.initiateNewMultipartUploadResult(
    bucket,
    object,
    metaData,
    context: context,
  );

  /// Typed [MinioUpstream.listIncompleteUploads].
  Stream<Result<IncompleteUpload, AppFailure>> listIncompleteUploads(
    String bucket,
    String prefix, [
    bool recursive = false,
    ZfaContext? context,
  ]) => _client.listIncompleteUploadsResult(bucket, prefix, recursive, context);

  /// Typed [MinioUpstream.listIncompleteUploadsQuery].
  Future<Result<ListMultipartUploadsOutput, AppFailure>>
  listIncompleteUploadsQuery(
    String bucket,
    String prefix,
    String? keyMarker,
    String? uploadIdMarker,
    String delimiter, {
    ZfaContext? context,
  }) => _client.listIncompleteUploadsQueryResult(
    bucket,
    prefix,
    keyMarker,
    uploadIdMarker,
    delimiter,
    context: context,
  );

  /// Typed [MinioUpstream.listenBucketNotification].
  Future<Result<NotificationPoller, AppFailure>> listenBucketNotification(
    String bucket, {
    String? prefix,
    String? suffix,
    List<String>? events,
    ZfaContext? context,
  }) => _client.listenBucketNotificationResult(
    bucket,
    prefix: prefix,
    suffix: suffix,
    events: events,
    context: context,
  );

  /// Typed [MinioUpstream.listBuckets].
  Future<Result<List<Bucket>, AppFailure>> listBuckets({ZfaContext? context}) =>
      _client.listBucketsResult(context: context);

  /// Typed [MinioUpstream.listObjects].
  Stream<Result<ListObjectsResult, AppFailure>> listObjects(
    String bucket, {
    String prefix = '',
    bool recursive = false,
    ZfaContext? context,
  }) => _client.listObjectsResult(
    bucket,
    prefix: prefix,
    recursive: recursive,
    context: context,
  );

  /// Typed [MinioUpstream.listAllObjects].
  Future<Result<ListObjectsResult, AppFailure>> listAllObjects(
    String bucket, {
    String prefix = '',
    bool recursive = false,
    ZfaContext? context,
  }) => _client.listAllObjectsResult(
    bucket,
    prefix: prefix,
    recursive: recursive,
    context: context,
  );

  /// Typed [MinioUpstream.listObjectsQuery].
  Future<Result<ListObjectsOutput, AppFailure>> listObjectsQuery(
    String bucket,
    String prefix,
    String? marker,
    String delimiter,
    int? maxKeys, {
    ZfaContext? context,
  }) => _client.listObjectsQueryResult(
    bucket,
    prefix,
    marker,
    delimiter,
    maxKeys,
    context: context,
  );

  /// Typed [MinioUpstream.listObjectsV2].
  Stream<Result<ListObjectsResult, AppFailure>> listObjectsV2(
    String bucket, {
    String prefix = '',
    bool recursive = false,
    String? startAfter,
    ZfaContext? context,
  }) => _client.listObjectsV2Result(
    bucket,
    prefix: prefix,
    recursive: recursive,
    startAfter: startAfter,
    context: context,
  );

  /// Typed [MinioUpstream.listAllObjectsV2].
  Future<Result<ListObjectsResult, AppFailure>> listAllObjectsV2(
    String bucket, {
    String prefix = '',
    bool recursive = false,
    ZfaContext? context,
  }) => _client.listAllObjectsV2Result(
    bucket,
    prefix: prefix,
    recursive: recursive,
    context: context,
  );

  /// Typed [MinioUpstream.listObjectsV2Query].
  Future<Result<ListObjectsV2Output, AppFailure>> listObjectsV2Query(
    String bucket,
    String prefix,
    String? continuationToken,
    String delimiter,
    int? maxKeys,
    String? startAfter, {
    ZfaContext? context,
  }) => _client.listObjectsV2QueryResult(
    bucket,
    prefix,
    continuationToken,
    delimiter,
    maxKeys,
    startAfter,
    context: context,
  );

  /// Typed [MinioUpstream.listParts].
  Stream<Result<Part, AppFailure>> listParts(
    String bucket,
    String object,
    String uploadId, {
    ZfaContext? context,
  }) => _client.listPartsResult(bucket, object, uploadId, context: context);

  /// Typed [MinioUpstream.listPartsQuery].
  Future<Result<ListPartsOutput, AppFailure>> listPartsQuery(
    String? bucket,
    String? object,
    String? uploadId,
    int? marker, {
    ZfaContext? context,
  }) => _client.listPartsQueryResult(
    bucket,
    object,
    uploadId,
    marker,
    context: context,
  );

  /// Typed [MinioUpstream.makeBucket].
  Future<Result<void, AppFailure>> makeBucket(
    String bucket, [
    String? region,
    ZfaContext? context,
  ]) => _client.makeBucketResult(bucket, region: region, context: context);

  /// Typed [MinioUpstream.presignedGetObject].
  Future<Result<String, AppFailure>> presignedGetObject(
    String bucket,
    String object, {
    int? expires,
    Map<String, String>? respHeaders,
    DateTime? requestDate,
    String? host,
    int? port,
    bool? useSSL,
    ZfaContext? context,
  }) => _client.presignedGetObjectResult(
    bucket,
    object,
    expires: expires,
    respHeaders: respHeaders,
    requestDate: requestDate,
    host: host,
    port: port,
    useSSL: useSSL,
    context: context,
  );

  /// Typed [MinioUpstream.presignedPostPolicy].
  Future<Result<PostPolicyResult, AppFailure>> presignedPostPolicy(
    PostPolicy postPolicy, {
    String? host,
    int? port,
    bool? useSSL,
    ZfaContext? context,
  }) => _client.presignedPostPolicyResult(
    postPolicy,
    host: host,
    port: port,
    useSSL: useSSL,
    context: context,
  );

  /// Typed [MinioUpstream.presignedPutObject].
  Future<Result<String, AppFailure>> presignedPutObject(
    String bucket,
    String object, {
    int? expires,
    String? host,
    int? port,
    bool? useSSL,
    ZfaContext? context,
  }) => _client.presignedPutObjectResult(
    bucket,
    object,
    expires: expires,
    host: host,
    port: port,
    useSSL: useSSL,
    context: context,
  );

  /// Typed [MinioUpstream.objectUrl].
  Future<Result<String, AppFailure>> objectUrl(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _client.objectUrlResult(bucket, object, context: context);

  /// Typed [MinioUpstream.presignedUrl].
  Future<Result<String, AppFailure>> presignedUrl(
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
  }) => _client.presignedUrlResult(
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
    context: context,
  );

  /// Typed [MinioUpstream.putObject].
  Future<Result<String, AppFailure>> putObject(
    String bucket,
    String object,
    Stream<Uint8List> data, {
    int? size,
    int? chunkSize,
    Map<String, String>? metadata,
    void Function(int)? onProgress,
    int maxParallelUploads = 1,
    ZfaContext? context,
  }) => _client.putObjectResult(
    bucket,
    object,
    data,
    size: size,
    chunkSize: chunkSize,
    metadata: metadata,
    onProgress: onProgress,
    maxParallelUploads: maxParallelUploads,
    context: context,
  );

  /// Typed [MinioUpstream.uploadPart].
  Future<Result<String, AppFailure>> uploadPart(
    String bucket,
    String object,
    String uploadId,
    int partNumber,
    List<int> data, {
    ZfaContext? context,
  }) => _client.uploadPartResult(
    bucket,
    object,
    uploadId,
    partNumber,
    data,
    context: context,
  );

  /// Typed [MinioUpstream.removeAllBucketNotification].
  Future<Result<void, AppFailure>> removeAllBucketNotification(
    String bucket, {
    ZfaContext? context,
  }) => _client.removeAllBucketNotificationResult(bucket, context: context);

  /// Typed [MinioUpstream.removeBucket].
  Future<Result<void, AppFailure>> removeBucket(
    String bucket, {
    ZfaContext? context,
  }) => _client.removeBucketResult(bucket, context: context);

  /// Typed [MinioUpstream.removeIncompleteUpload].
  Future<Result<void, AppFailure>> removeIncompleteUpload(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _client.removeIncompleteUploadResult(bucket, object, context: context);

  /// Typed [MinioUpstream.removeObject].
  Future<Result<void, AppFailure>> removeObject(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _client.removeObjectResult(bucket, object, context: context);

  /// Typed [MinioUpstream.removeObjects].
  Future<Result<void, AppFailure>> removeObjects(
    String bucket,
    List<String> objects, {
    ZfaContext? context,
  }) => _client.removeObjectsResult(bucket, objects, context: context);

  /// Typed [MinioUpstream.removeObjectsByPrefix].
  Future<Result<void, AppFailure>> removeObjectsByPrefix(
    String bucket,
    String prefix, {
    ZfaContext? context,
  }) => _client.removeObjectsByPrefixResult(bucket, prefix, context: context);

  /// Typed [MinioUpstream.setBucketNotification].
  Future<Result<void, AppFailure>> setBucketNotification(
    String bucket,
    NotificationConfiguration config, {
    ZfaContext? context,
  }) => _client.setBucketNotificationResult(bucket, config, context: context);

  /// Typed [MinioUpstream.setBucketPolicy].
  Future<Result<void, AppFailure>> setBucketPolicy(
    String bucket, [
    Map<String, Object?>? policy,
    ZfaContext? context,
  ]) => _client.setBucketPolicyResult(bucket, policy: policy, context: context);

  /// Typed [MinioUpstream.setObjectACL].
  Future<Result<void, AppFailure>> setObjectACL(
    String bucket,
    String object,
    String policy, {
    ZfaContext? context,
  }) => _client.setObjectACLResult(bucket, object, policy, context: context);

  /// Typed [MinioUpstream.getObjectACL].
  Future<Result<AccessControlPolicy, AppFailure>> getObjectACL(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _client.getObjectACLResult(bucket, object, context: context);

  /// Typed [MinioUpstream.statObject].
  Future<Result<StatObjectResult, AppFailure>> statObject(
    String bucket,
    String object, {
    bool retrieveAcls = true,
    ZfaContext? context,
  }) => _client.statObjectResult(
    bucket,
    object,
    retrieveAcls: retrieveAcls,
    context: context,
  );
}

/// The pre-v8 name of [Minio], kept so an existing import keeps compiling.
@Deprecated('Use Minio instead.')
typedef MinioResultClient = Minio;
