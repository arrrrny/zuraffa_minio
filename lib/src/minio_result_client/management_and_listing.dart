// Part of minio_result_client.dart.
part of '../minio_result_client.dart';

// Implementation helpers for the bucket-management and listing operations.
// The public methods on [Minio] in the library root delegate here; the
// upstream-shaped calls live once, in these cohesive helpers (issue #44).

/// Typed [MinioUpstream.bucketExists].
Future<Result<bool, AppFailure>> _bucketExists(
  MinioUpstream client,
  String bucket, {
  ZfaContext? context,
}) => client.bucketExistsResult(bucket, context: context);

/// Typed [MinioUpstream.makeBucket].
Future<Result<void, AppFailure>> _makeBucket(
  MinioUpstream client,
  String bucket, {
  String? region,
  ZfaContext? context,
}) => client.makeBucketResult(bucket, region: region, context: context);

/// Typed [MinioUpstream.removeBucket].
Future<Result<void, AppFailure>> _removeBucket(
  MinioUpstream client,
  String bucket, {
  ZfaContext? context,
}) => client.removeBucketResult(bucket, context: context);

/// Typed [MinioUpstream.getBucketPolicy].
Future<Result<Map<String, Object?>?, AppFailure>> _getBucketPolicy(
  MinioUpstream client,
  String bucket, {
  ZfaContext? context,
}) => client.getBucketPolicyResult(bucket, context: context);

/// Typed [MinioUpstream.setBucketPolicy].
Future<Result<void, AppFailure>> _setBucketPolicy(
  MinioUpstream client,
  String bucket, {
  Map<String, Object?>? policy,
  ZfaContext? context,
}) => client.setBucketPolicyResult(bucket, policy: policy, context: context);

/// Typed [MinioUpstream.getBucketNotification].
Future<Result<NotificationConfiguration, AppFailure>> _getBucketNotification(
  MinioUpstream client,
  String bucket, {
  ZfaContext? context,
}) => client.getBucketNotificationResult(bucket, context: context);

/// Typed [MinioUpstream.setBucketNotification].
Future<Result<void, AppFailure>> _setBucketNotification(
  MinioUpstream client,
  String bucket,
  NotificationConfiguration config, {
  ZfaContext? context,
}) => client.setBucketNotificationResult(bucket, config, context: context);

/// Typed [MinioUpstream.removeAllBucketNotification].
Future<Result<void, AppFailure>> _removeAllBucketNotification(
  MinioUpstream client,
  String bucket, {
  ZfaContext? context,
}) => client.removeAllBucketNotificationResult(bucket, context: context);

/// Typed [MinioUpstream.getBucketRegion].
Future<Result<String, AppFailure>> _getBucketRegion(
  MinioUpstream client,
  String bucket, {
  ZfaContext? context,
}) => client.getBucketRegionResult(bucket, context: context);

/// Typed [MinioUpstream.listenBucketNotification].
Future<Result<NotificationPoller, AppFailure>> _listenBucketNotification(
  MinioUpstream client,
  String bucket, {
  String? prefix,
  String? suffix,
  List<String>? events,
  ZfaContext? context,
}) => client.listenBucketNotificationResult(
  bucket,
  prefix: prefix,
  suffix: suffix,
  events: events,
  context: context,
);

/// Typed [MinioUpstream.listBuckets].
Future<Result<List<Bucket>, AppFailure>> _listBuckets(
  MinioUpstream client, {
  ZfaContext? context,
}) => client.listBucketsResult(context: context);

/// Typed [MinioUpstream.listObjects].
Stream<Result<ListObjectsResult, AppFailure>> _listObjects(
  MinioUpstream client,
  String bucket, {
  String prefix = '',
  bool recursive = false,
  ZfaContext? context,
}) => client.listObjectsResult(
  bucket,
  prefix: prefix,
  recursive: recursive,
  context: context,
);

/// Typed [MinioUpstream.listAllObjects].
Future<Result<ListObjectsResult, AppFailure>> _listAllObjects(
  MinioUpstream client,
  String bucket, {
  String prefix = '',
  bool recursive = false,
  ZfaContext? context,
}) => client.listAllObjectsResult(
  bucket,
  prefix: prefix,
  recursive: recursive,
  context: context,
);

/// Typed [MinioUpstream.listObjectsQuery].
Future<Result<ListObjectsOutput, AppFailure>> _listObjectsQuery(
  MinioUpstream client,
  String bucket,
  String prefix,
  String? marker,
  String delimiter,
  int? maxKeys, {
  ZfaContext? context,
}) => client.listObjectsQueryResult(
  bucket,
  prefix,
  marker,
  delimiter,
  maxKeys,
  context: context,
);

/// Typed [MinioUpstream.listObjectsV2].
Stream<Result<ListObjectsResult, AppFailure>> _listObjectsV2(
  MinioUpstream client,
  String bucket, {
  String prefix = '',
  bool recursive = false,
  String? startAfter,
  ZfaContext? context,
}) => client.listObjectsV2Result(
  bucket,
  prefix: prefix,
  recursive: recursive,
  startAfter: startAfter,
  context: context,
);

/// Typed [MinioUpstream.listAllObjectsV2].
Future<Result<ListObjectsResult, AppFailure>> _listAllObjectsV2(
  MinioUpstream client,
  String bucket, {
  String prefix = '',
  bool recursive = false,
  ZfaContext? context,
}) => client.listAllObjectsV2Result(
  bucket,
  prefix: prefix,
  recursive: recursive,
  context: context,
);

/// Typed [MinioUpstream.listObjectsV2Query].
Future<Result<ListObjectsV2Output, AppFailure>> _listObjectsV2Query(
  MinioUpstream client,
  String bucket,
  String prefix,
  String? continuationToken,
  String delimiter,
  int? maxKeys,
  String? startAfter, {
  ZfaContext? context,
}) => client.listObjectsV2QueryResult(
  bucket,
  prefix,
  continuationToken,
  delimiter,
  maxKeys,
  startAfter,
  context: context,
);

/// Typed [MinioUpstream.listParts].
Stream<Result<Part, AppFailure>> _listParts(
  MinioUpstream client,
  String bucket,
  String object,
  String uploadId, {
  ZfaContext? context,
}) => client.listPartsResult(bucket, object, uploadId, context: context);

/// Typed [MinioUpstream.listPartsQuery].
Future<Result<ListPartsOutput, AppFailure>> _listPartsQuery(
  MinioUpstream client,
  String? bucket,
  String? object,
  String? uploadId,
  int? marker, {
  ZfaContext? context,
}) => client.listPartsQueryResult(
  bucket,
  object,
  uploadId,
  marker,
  context: context,
);

/// Typed [MinioUpstream.listIncompleteUploads].
Stream<Result<IncompleteUpload, AppFailure>> _listIncompleteUploads(
  MinioUpstream client,
  String bucket,
  String prefix, [
  bool recursive = false,
  ZfaContext? context,
]) => client.listIncompleteUploadsResult(bucket, prefix, recursive, context);

/// Typed [MinioUpstream.listIncompleteUploadsQuery].
Future<Result<ListMultipartUploadsOutput, AppFailure>>
_listIncompleteUploadsQuery(
  MinioUpstream client,
  String bucket,
  String prefix,
  String? keyMarker,
  String? uploadIdMarker,
  String delimiter, {
  ZfaContext? context,
}) => client.listIncompleteUploadsQueryResult(
  bucket,
  prefix,
  keyMarker,
  uploadIdMarker,
  delimiter,
  context: context,
);

/// Typed [MinioUpstream.copyObject].
Future<Result<CopyObjectResult, AppFailure>> _copyObject(
  MinioUpstream client,
  String bucket,
  String object,
  String srcObject, {
  CopyConditions? conditions,
  ZfaContext? context,
}) => client.copyObjectResult(
  bucket,
  object,
  srcObject,
  conditions: conditions,
  context: context,
);

/// Typed [MinioUpstream.removeObjectsByPrefix].
Future<Result<void, AppFailure>> _removeObjectsByPrefix(
  MinioUpstream client,
  String bucket,
  String prefix, {
  ZfaContext? context,
}) => client.removeObjectsByPrefixResult(bucket, prefix, context: context);
