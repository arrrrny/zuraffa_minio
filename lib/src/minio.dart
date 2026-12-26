import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart' as xml;
import 'package:xml/xml.dart' show XmlElement;
import 'package:zuraffa_minio/src/minio_cancellation.dart';
import 'package:zuraffa_minio/src/minio_client.dart';
import 'package:zuraffa_minio/src/minio_errors.dart';
import 'package:zuraffa_minio/src/minio_helpers.dart';
import 'package:zuraffa_minio/src/minio_models.dart';
import 'package:zuraffa_minio/src/minio_models_generated.dart';
import 'package:zuraffa_minio/src/minio_parallel.dart';
import 'package:zuraffa_minio/src/minio_poller.dart';
import 'package:zuraffa_minio/src/minio_sign.dart';
import 'package:zuraffa_minio/src/minio_stream.dart';
import 'package:zuraffa_minio/src/minio_uploader.dart';
import 'package:zuraffa_minio/src/utils.dart';

part 'minio/minio_core.dart';

part 'minio/minio_bucket.dart';

part 'minio/minio_object.dart';

part 'minio/minio_multipart.dart';

part 'minio/minio_presigned.dart';

part 'minio/minio_list.dart';

/// A set of credentials used to sign the requests of a [MinioUpstream] client.
///
/// This answers upstream issue #94 ("Support temporary credentials / session
/// token renewal") of the `minio` package: short-lived credentials of a
/// security token service can be handed to the client through a
/// `credentialsProvider` instead of being fixed at construction time.
class MinioCredentials {
  /// Creates a credential set.
  MinioCredentials({
    required this.accessKey,
    required this.secretKey,
    this.sessionToken,
  });

  /// The access key identifying the account.
  final String accessKey;

  /// The secret key of the account.
  final String secretKey;

  /// The session token accompanying the credentials, if any.
  final String? sessionToken;
}

/// Resolves the credentials a [MinioUpstream] client signs with.
///
/// Called by the client whenever it needs credentials that may have expired;
/// see [MinioCredentials] and upstream issue #94.
typedef MinioCredentialsProvider = Future<MinioCredentials> Function();

/// The S3 client: construction, credential lifecycle, the region cache and
/// the shared primitives the operation groups below are built from.
///
/// The public surface (constructors, fields, getters and every operation) is
/// unchanged; the methods live in the `part` files beside this library root,
/// each grouped by single responsibility, so no file exceeds the 600-LOC
/// ceiling while the public API stays byte-identical.
class MinioUpstream extends _MinioCoreBase
    with _BucketOps, _ObjectOps, _MultipartOps, _PresignedOps, _ListOps {
  /// Initializes a new client object.
  ///
  /// The keys are required on purpose. A client whose keys were forgotten
  /// signs every request with an empty key and is anonymous without saying
  /// so; a compile error is the better answer. A client that resolves its
  /// own credentials uses [MinioUpstream.withCredentialsProvider] instead.
  MinioUpstream({
    required super.endPoint,
    required super.accessKey,
    required super.secretKey,
    super.port,
    super.useSSL = true,
    super.sessionToken,
    super.region,
    super.pathStyle,
    super.enableTrace = false,
    super.logger,
    super.httpClient,
    super.credentialsProvider,
    super.credentialsTtl = const Duration(minutes: 5),
    super.cancellationToken,
  });

  /// Initializes a client that resolves its credentials itself.
  ///
  /// The provider is called before every signature that needs fresh
  /// credentials, and its result is cached for [credentialsTtl]
  /// (upstream issue #94).
  MinioUpstream.withCredentialsProvider({
    required super.endPoint,
    required super.credentialsProvider,
    super.port,
    super.useSSL = true,
    super.region,
    super.pathStyle,
    super.enableTrace = false,
    super.logger,
    super.httpClient,
    super.credentialsTtl = const Duration(minutes: 5),
    super.cancellationToken,
  });
}
