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

part 'minio_result_client/client.dart';
part 'minio_result_client/management_and_listing.dart';
part 'minio_result_client/object_operations.dart';
