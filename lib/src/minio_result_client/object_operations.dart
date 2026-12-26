// Part of minio_result_client.dart.
part of '../minio_result_client.dart';

// Implementation helpers for the object operations and multipart uploads.
// The public methods on [Minio] in the library root delegate here; the
// upstream-shaped calls live once, in these cohesive helpers (issue #44).

/// Typed [MinioUpstream.getObject].
Future<Result<MinioByteStream, AppFailure>> _getObject(
  MinioUpstream client,
  String bucket,
  String object, {
  void Function(int bytesRead, int? totalBytes)? onProgress,
  int parallelism = 1,
  int? chunkSize,
  ZfaContext? context,
}) => client.getObjectResult(
  bucket,
  object,
  onProgress: onProgress,
  parallelism: parallelism,
  chunkSize: chunkSize,
  context: context,
);

/// Typed [MinioUpstream.getPartialObject].
Future<Result<MinioByteStream, AppFailure>> _getPartialObject(
  MinioUpstream client,
  String bucket,
  String object, {
  int? offset,
  int? length,
  void Function(int bytesRead, int? totalBytes)? onProgress,
  ZfaContext? context,
}) => client.getPartialObjectResult(
  bucket,
  object,
  offset: offset,
  length: length,
  onProgress: onProgress,
  context: context,
);

/// Typed [MinioUpstream.putObject].
Future<Result<String, AppFailure>> _putObject(
  MinioUpstream client,
  String bucket,
  String object,
  Stream<Uint8List> data, {
  int? size,
  int? chunkSize,
  Map<String, String>? metadata,
  void Function(int)? onProgress,
  int maxParallelUploads = 1,
  ZfaContext? context,
}) => client.putObjectResult(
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

/// Typed [MinioUpstream.statObject].
Future<Result<StatObjectResult, AppFailure>> _statObject(
  MinioUpstream client,
  String bucket,
  String object, {
  bool retrieveAcls = true,
  ZfaContext? context,
}) => client.statObjectResult(
  bucket,
  object,
  retrieveAcls: retrieveAcls,
  context: context,
);

/// Typed [MinioUpstream.removeObject].
Future<Result<void, AppFailure>> _removeObject(
  MinioUpstream client,
  String bucket,
  String object, {
  ZfaContext? context,
}) => client.removeObjectResult(bucket, object, context: context);

/// Typed [MinioUpstream.removeObjects].
Future<Result<void, AppFailure>> _removeObjects(
  MinioUpstream client,
  String bucket,
  List<String> objects, {
  ZfaContext? context,
}) => client.removeObjectsResult(bucket, objects, context: context);

/// Typed [MinioUpstream.removeIncompleteUpload].
Future<Result<void, AppFailure>> _removeIncompleteUpload(
  MinioUpstream client,
  String bucket,
  String object, {
  ZfaContext? context,
}) => client.removeIncompleteUploadResult(bucket, object, context: context);

/// Typed [MinioUpstream.setObjectACL].
Future<Result<void, AppFailure>> _setObjectACL(
  MinioUpstream client,
  String bucket,
  String object,
  String policy, {
  ZfaContext? context,
}) => client.setObjectACLResult(bucket, object, policy, context: context);

/// Typed [MinioUpstream.getObjectACL].
Future<Result<AccessControlPolicy, AppFailure>> _getObjectACL(
  MinioUpstream client,
  String bucket,
  String object, {
  ZfaContext? context,
}) => client.getObjectACLResult(bucket, object, context: context);

/// Typed [MinioUpstream.objectUrl].
Future<Result<String, AppFailure>> _objectUrl(
  MinioUpstream client,
  String bucket,
  String object, {
  ZfaContext? context,
}) => client.objectUrlResult(bucket, object, context: context);

/// Typed [MinioUpstream.presignedGetObject].
Future<Result<String, AppFailure>> _presignedGetObject(
  MinioUpstream client,
  String bucket,
  String object, {
  int? expires,
  Map<String, String>? respHeaders,
  DateTime? requestDate,
  String? host,
  int? port,
  bool? useSSL,
  ZfaContext? context,
}) => client.presignedGetObjectResult(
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
Future<Result<PostPolicyResult, AppFailure>> _presignedPostPolicy(
  MinioUpstream client,
  PostPolicy postPolicy, {
  String? host,
  int? port,
  bool? useSSL,
  ZfaContext? context,
}) => client.presignedPostPolicyResult(
  postPolicy,
  host: host,
  port: port,
  useSSL: useSSL,
  context: context,
);

/// Typed [MinioUpstream.presignedPutObject].
Future<Result<String, AppFailure>> _presignedPutObject(
  MinioUpstream client,
  String bucket,
  String object, {
  int? expires,
  String? host,
  int? port,
  bool? useSSL,
  ZfaContext? context,
}) => client.presignedPutObjectResult(
  bucket,
  object,
  expires: expires,
  host: host,
  port: port,
  useSSL: useSSL,
  context: context,
);

/// Typed [MinioUpstream.presignedUrl].
Future<Result<String, AppFailure>> _presignedUrl(
  MinioUpstream client,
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
}) => client.presignedUrlResult(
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

/// Typed [MinioUpstream.initiateNewMultipartUpload].
Future<Result<String, AppFailure>> _initiateNewMultipartUpload(
  MinioUpstream client,
  String bucket,
  String object,
  Map<String, String>? metaData, {
  ZfaContext? context,
}) => client.initiateNewMultipartUploadResult(
  bucket,
  object,
  metaData,
  context: context,
);

/// Typed [MinioUpstream.completeMultipartUpload].
Future<Result<String, AppFailure>> _completeMultipartUpload(
  MinioUpstream client,
  String bucket,
  String object,
  String uploadId,
  List<CompletedPart> parts, {
  ZfaContext? context,
}) => client.completeMultipartUploadResult(
  bucket,
  object,
  uploadId,
  parts,
  context: context,
);

/// Typed [MinioUpstream.uploadPart].
Future<Result<String, AppFailure>> _uploadPart(
  MinioUpstream client,
  String bucket,
  String object,
  String uploadId,
  int partNumber,
  List<int> data, {
  ZfaContext? context,
}) => client.uploadPartResult(
  bucket,
  object,
  uploadId,
  partNumber,
  data,
  context: context,
);

/// Typed [MinioUpstream.findUploadId].
Future<Result<String?, AppFailure>> _findUploadId(
  MinioUpstream client,
  String bucket,
  String object, {
  ZfaContext? context,
}) => client.findUploadIdResult(bucket, object, context: context);

/// The pre-v8 name of [Minio], kept so an existing import keeps compiling.
@Deprecated('Use Minio instead.')
typedef MinioResultClient = Minio;
