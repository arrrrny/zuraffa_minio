// Part of minio.dart — presigned URL generation.

part of '../minio.dart';

/// Presigned-URL operations of [MinioUpstream].
mixin PresignedOps on MinioCoreBase {
  /// Generate a presigned URL for GET
  ///
  /// - [bucketName]: name of the bucket
  /// - [objectName]: name of the object
  /// - [expires]: expiry in seconds (optional, default 7 days)
  /// - [respHeaders]: response headers to override (optional)
  /// - [requestDate]: A date object, the url will be issued at (optional)
  /// - [host], [port], [useSSL]: the public address of the server, when it
  ///   differs from the one the client talks to (optional)
  Future<String> presignedGetObject(
    String bucket,
    String object, {
    int? expires,
    Map<String, String>? respHeaders,
    DateTime? requestDate,
    String? host,
    int? port,
    bool? useSSL,
  }) {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);

    return presignedUrl(
      'GET',
      bucket,
      object,
      expires: expires,
      reqParams: respHeaders,
      requestDate: requestDate,
      host: host,
      port: port,
      useSSL: useSSL,
    );
  }

  /// presignedPostPolicy can be used in situations where we want more control on the upload than what
  /// presignedPutObject() provides. i.e Using presignedPostPolicy we will be able to put policy restrictions
  /// on the object's `name` `bucket` `expiry` `Content-Type`
  ///
  /// - [host], [port], [useSSL]: the public address of the server, when it
  ///   differs from the one the client talks to (optional). The override is
  ///   used both in the url and in the signature (upstream issue #101).
  Future<PostPolicyResult> presignedPostPolicy(
    PostPolicy postPolicy, {
    String? host,
    int? port,
    bool? useSSL,
  }) async {
    if (_client.anonymous) {
      throw MinioAnonymousRequestError(
        'Presigned POST policy cannot be generated for anonymous requests',
      );
    }

    // The policy is signed with the credentials the client signs with, so
    // they have to be resolved before it is built (upstream issue #94).
    await resolveCredentials();

    final region = await getBucketRegion(postPolicy.formData['bucket']!);
    var date = DateTime.now().toUtc();
    var dateStr = makeDateLong(date);
    if (postPolicy.policy['expiration'] == null) {
      // 'expiration' is mandatory field for S3.
      // Set default expiration date of 7 days.
      var expires = DateTime.now().toUtc();
      expires = expires.add(const Duration(days: 7));
      postPolicy.setExpires(expires);
    }

    postPolicy.conditions.add(['eq', r'$x-amz-date', dateStr]);
    postPolicy.formData['x-amz-date'] = dateStr;

    postPolicy.conditions.add(['eq', r'$x-amz-algorithm', 'AWS4-HMAC-SHA256']);
    postPolicy.formData['x-amz-algorithm'] = 'AWS4-HMAC-SHA256';

    postPolicy.conditions.add([
      'eq',
      r'$x-amz-credential',
      '$accessKey/${getScope(region, date)}',
    ]);

    postPolicy.formData['x-amz-credential'] =
        '$accessKey/${getScope(region, date)}';

    if (sessionToken != null) {
      postPolicy.conditions.add(['eq', r'$x-amz-security-token', sessionToken]);
    }

    final policyBase64 = jsonBase64(postPolicy.policy);
    postPolicy.formData['policy'] = policyBase64;

    final signature = postPresignSignatureV4(
      region,
      date,
      secretKey,
      policyBase64,
    );

    postPolicy.formData['x-amz-signature'] = signature;
    final url = _client
        .getBaseRequest(
          'POST',
          postPolicy.formData['bucket'],
          null,
          region,
          null,
          null,
          null,
          null,
          host: host,
          port: port,
          useSSL: useSSL,
        )
        .url;
    final effectivePort = port ?? this.port;
    var portStr = (effectivePort == 80 || effectivePort == 443)
        ? ''
        : ':$effectivePort';
    var urlStr = '${url.scheme}://${url.host}$portStr${url.path}';
    return PostPolicyResult(postURL: urlStr, formData: postPolicy.formData);
  }

  /// Generate a presigned URL for PUT.
  /// Using this URL, the browser can upload to S3 only with the specified object name.
  ///
  /// - [bucketName]: name of the bucket
  /// - [objectName]: name of the object
  /// - [expires]: expiry in seconds (optional, default 7 days)
  /// - [host], [port], [useSSL]: the public address of the server, when it
  ///   differs from the one the client talks to (optional)
  Future<String> presignedPutObject(
    String bucket,
    String object, {
    int? expires,
    String? host,
    int? port,
    bool? useSSL,
  }) {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);
    return presignedUrl(
      'PUT',
      bucket,
      object,
      expires: expires,
      host: host,
      port: port,
      useSSL: useSSL,
    );
  }

  /// Generate a generic presigned URL which can be
  /// used for HTTP methods GET, PUT, HEAD and DELETE
  ///
  /// - [method]: name of the HTTP method
  /// - [bucketName]: name of the bucket
  /// - [objectName]: name of the object
  /// - [expires]: expiry in seconds (optional, default 7 days)
  /// - [reqParams]: request parameters (optional)
  /// - [requestDate]: A date object, the url will be issued at (optional)
  /// - [host], [port], [useSSL]: the public address of the server, when it
  ///   differs from the one the client talks to (optional). The override is
  ///   used both in the url and in the signature, so the two can never
  ///   disagree (upstream issue #101).
  Future<String> presignedUrl(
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
  }) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);

    if (expires != null && expires < 0) {
      throw MinioInvalidArgumentError('invalid expire time value: $expires');
    }

    expires ??= expires = 24 * 60 * 60 * 7; // 7 days in seconds
    reqParams ??= {};
    requestDate ??= DateTime.now().toUtc();

    // The signature is built from the credentials the client signs with, so
    // they have to be resolved before it is computed (upstream issue #94).
    await resolveCredentials();

    final region = await getBucketRegion(bucket);
    final request = _client.getBaseRequest(
      method,
      bucket,
      object,
      region,
      resource,
      reqParams,
      {},
      null,
      host: host,
      port: port,
      useSSL: useSSL,
    );
    return presignSignatureV4(_self, request, region, requestDate, expires);
  }
}
