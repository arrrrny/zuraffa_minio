// Part of minio_result_client.dart.
part of '../minio_result_client.dart';

// The typed [Minio] client. Each public method delegates to a cohesive
// helper in the sibling parts; the upstream-shaped calls live once there
// (issue #44). The public API and import paths are unchanged.

/// The typed client: every operation returns a [Result] and takes a
/// [ZfaContext].
///
/// A streamed operation ([listObjects], [listObjectsV2], [listParts],
/// [listIncompleteUploads]) yields one [Result] per event: a failure becomes
/// one final [Err] instead of escaping the stream.
class Minio {
  Minio._(this._client);

  /// The upstream-shaped client behind the typed surface.
  final MinioUpstream _client;

  /// The upstream-shaped client behind this surface.
  ///
  /// Internal: the package's io helpers and tests drive it; it is not part
  /// of the public API.
  @internal
  MinioUpstream get upstreamClient => _client;

  /// Releases the HTTP resources the client owns.
  void close() => _client.close();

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

  Future<Result<MinioCredentials, AppFailure>> resolveCredentials({
    ZfaContext? context,
  }) => _client.resolveCredentialsResult(context: context);

  Future<Result<void, AppFailure>> refreshCredentials({ZfaContext? context}) =>
      _client.refreshCredentialsResult(context: context);

  Future<Result<bool, AppFailure>> bucketExists(
    String bucket, {
    ZfaContext? context,
  }) => _bucketExists(_client, bucket, context: context);

  Future<Result<void, AppFailure>> makeBucket(
    String bucket, [
    String? region,
    ZfaContext? context,
  ]) => _makeBucket(_client, bucket, region: region, context: context);

  Future<Result<void, AppFailure>> removeBucket(
    String bucket, {
    ZfaContext? context,
  }) => _removeBucket(_client, bucket, context: context);

  Future<Result<Map<String, Object?>?, AppFailure>> getBucketPolicy(
    String bucket, {
    ZfaContext? context,
  }) => _getBucketPolicy(_client, bucket, context: context);

  Future<Result<void, AppFailure>> setBucketPolicy(
    String bucket, [
    Map<String, Object?>? policy,
    ZfaContext? context,
  ]) => _setBucketPolicy(_client, bucket, policy: policy, context: context);

  Future<Result<NotificationConfiguration, AppFailure>> getBucketNotification(
    String bucket, {
    ZfaContext? context,
  }) => _getBucketNotification(_client, bucket, context: context);

  Future<Result<void, AppFailure>> setBucketNotification(
    String bucket,
    NotificationConfiguration config, {
    ZfaContext? context,
  }) => _setBucketNotification(_client, bucket, config, context: context);

  Future<Result<void, AppFailure>> removeAllBucketNotification(
    String bucket, {
    ZfaContext? context,
  }) => _removeAllBucketNotification(_client, bucket, context: context);

  Future<Result<String, AppFailure>> getBucketRegion(
    String bucket, {
    ZfaContext? context,
  }) => _getBucketRegion(_client, bucket, context: context);

  Future<Result<NotificationPoller, AppFailure>> listenBucketNotification(
    String bucket, {
    String? prefix,
    String? suffix,
    List<String>? events,
    ZfaContext? context,
  }) => _listenBucketNotification(
    _client,
    bucket,
    prefix: prefix,
    suffix: suffix,
    events: events,
    context: context,
  );

  Future<Result<List<Bucket>, AppFailure>> listBuckets({ZfaContext? context}) =>
      _listBuckets(_client, context: context);

  Stream<Result<ListObjectsResult, AppFailure>> listObjects(
    String bucket, {
    String prefix = '',
    bool recursive = false,
    ZfaContext? context,
  }) => _listObjects(
    _client,
    bucket,
    prefix: prefix,
    recursive: recursive,
    context: context,
  );

  Future<Result<ListObjectsResult, AppFailure>> listAllObjects(
    String bucket, {
    String prefix = '',
    bool recursive = false,
    ZfaContext? context,
  }) => _listAllObjects(
    _client,
    bucket,
    prefix: prefix,
    recursive: recursive,
    context: context,
  );

  Future<Result<ListObjectsOutput, AppFailure>> listObjectsQuery(
    String bucket,
    String prefix,
    String? marker,
    String delimiter,
    int? maxKeys, {
    ZfaContext? context,
  }) => _listObjectsQuery(
    _client,
    bucket,
    prefix,
    marker,
    delimiter,
    maxKeys,
    context: context,
  );

  Stream<Result<ListObjectsResult, AppFailure>> listObjectsV2(
    String bucket, {
    String prefix = '',
    bool recursive = false,
    String? startAfter,
    ZfaContext? context,
  }) => _listObjectsV2(
    _client,
    bucket,
    prefix: prefix,
    recursive: recursive,
    startAfter: startAfter,
    context: context,
  );

  Future<Result<ListObjectsResult, AppFailure>> listAllObjectsV2(
    String bucket, {
    String prefix = '',
    bool recursive = false,
    ZfaContext? context,
  }) => _listAllObjectsV2(
    _client,
    bucket,
    prefix: prefix,
    recursive: recursive,
    context: context,
  );

  Future<Result<ListObjectsV2Output, AppFailure>> listObjectsV2Query(
    String bucket,
    String prefix,
    String? continuationToken,
    String delimiter,
    int? maxKeys,
    String? startAfter, {
    ZfaContext? context,
  }) => _listObjectsV2Query(
    _client,
    bucket,
    prefix,
    continuationToken,
    delimiter,
    maxKeys,
    startAfter,
    context: context,
  );

  Stream<Result<Part, AppFailure>> listParts(
    String bucket,
    String object,
    String uploadId, {
    ZfaContext? context,
  }) => _listParts(_client, bucket, object, uploadId, context: context);

  Future<Result<ListPartsOutput, AppFailure>> listPartsQuery(
    String? bucket,
    String? object,
    String? uploadId,
    int? marker, {
    ZfaContext? context,
  }) => _listPartsQuery(
    _client,
    bucket,
    object,
    uploadId,
    marker,
    context: context,
  );

  Stream<Result<IncompleteUpload, AppFailure>> listIncompleteUploads(
    String bucket,
    String prefix, [
    bool recursive = false,
    ZfaContext? context,
  ]) => _listIncompleteUploads(_client, bucket, prefix, recursive, context);

  Future<Result<ListMultipartUploadsOutput, AppFailure>>
  listIncompleteUploadsQuery(
    String bucket,
    String prefix,
    String? keyMarker,
    String? uploadIdMarker,
    String delimiter, {
    ZfaContext? context,
  }) => _listIncompleteUploadsQuery(
    _client,
    bucket,
    prefix,
    keyMarker,
    uploadIdMarker,
    delimiter,
    context: context,
  );

  Future<Result<CopyObjectResult, AppFailure>> copyObject(
    String bucket,
    String object,
    String srcObject, [
    CopyConditions? conditions,
    ZfaContext? context,
  ]) => _copyObject(
    _client,
    bucket,
    object,
    srcObject,
    conditions: conditions,
    context: context,
  );

  Future<Result<void, AppFailure>> removeObjectsByPrefix(
    String bucket,
    String prefix, {
    ZfaContext? context,
  }) => _removeObjectsByPrefix(_client, bucket, prefix, context: context);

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
  }) => _getObject(
    _client,
    bucket,
    object,
    onProgress: onProgress,
    parallelism: parallelism,
    chunkSize: chunkSize,
    context: context,
  );

  Future<Result<MinioByteStream, AppFailure>> getPartialObject(
    String bucket,
    String object, [
    int? offset,
    int? length,
    void Function(int bytesRead, int? totalBytes)? onProgress,
    ZfaContext? context,
  ]) => _getPartialObject(
    _client,
    bucket,
    object,
    offset: offset,
    length: length,
    onProgress: onProgress,
    context: context,
  );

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
  }) => _putObject(
    _client,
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

  Future<Result<StatObjectResult, AppFailure>> statObject(
    String bucket,
    String object, {
    bool retrieveAcls = true,
    ZfaContext? context,
  }) => _statObject(
    _client,
    bucket,
    object,
    retrieveAcls: retrieveAcls,
    context: context,
  );

  Future<Result<void, AppFailure>> removeObject(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _removeObject(_client, bucket, object, context: context);

  Future<Result<void, AppFailure>> removeObjects(
    String bucket,
    List<String> objects, {
    ZfaContext? context,
  }) => _removeObjects(_client, bucket, objects, context: context);

  Future<Result<void, AppFailure>> removeIncompleteUpload(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _removeIncompleteUpload(_client, bucket, object, context: context);

  Future<Result<void, AppFailure>> setObjectACL(
    String bucket,
    String object,
    String policy, {
    ZfaContext? context,
  }) => _setObjectACL(_client, bucket, object, policy, context: context);

  Future<Result<AccessControlPolicy, AppFailure>> getObjectACL(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _getObjectACL(_client, bucket, object, context: context);

  Future<Result<String, AppFailure>> objectUrl(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _objectUrl(_client, bucket, object, context: context);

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
  }) => _presignedGetObject(
    _client,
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

  Future<Result<PostPolicyResult, AppFailure>> presignedPostPolicy(
    PostPolicy postPolicy, {
    String? host,
    int? port,
    bool? useSSL,
    ZfaContext? context,
  }) => _presignedPostPolicy(
    _client,
    postPolicy,
    host: host,
    port: port,
    useSSL: useSSL,
    context: context,
  );

  Future<Result<String, AppFailure>> presignedPutObject(
    String bucket,
    String object, {
    int? expires,
    String? host,
    int? port,
    bool? useSSL,
    ZfaContext? context,
  }) => _presignedPutObject(
    _client,
    bucket,
    object,
    expires: expires,
    host: host,
    port: port,
    useSSL: useSSL,
    context: context,
  );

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
  }) => _presignedUrl(
    _client,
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

  Future<Result<String, AppFailure>> initiateNewMultipartUpload(
    String bucket,
    String object,
    Map<String, String>? metaData, {
    ZfaContext? context,
  }) => _initiateNewMultipartUpload(
    _client,
    bucket,
    object,
    metaData,
    context: context,
  );

  Future<Result<String, AppFailure>> completeMultipartUpload(
    String bucket,
    String object,
    String uploadId,
    List<CompletedPart> parts, {
    ZfaContext? context,
  }) => _completeMultipartUpload(
    _client,
    bucket,
    object,
    uploadId,
    parts,
    context: context,
  );

  Future<Result<String, AppFailure>> uploadPart(
    String bucket,
    String object,
    String uploadId,
    int partNumber,
    List<int> data, {
    ZfaContext? context,
  }) => _uploadPart(
    _client,
    bucket,
    object,
    uploadId,
    partNumber,
    data,
    context: context,
  );

  Future<Result<String?, AppFailure>> findUploadId(
    String bucket,
    String object, {
    ZfaContext? context,
  }) => _findUploadId(_client, bucket, object, context: context);
}
