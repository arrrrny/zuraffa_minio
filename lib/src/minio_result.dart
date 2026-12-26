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

part 'minio_result/guards.dart';
part 'minio_result/boundary.dart';
