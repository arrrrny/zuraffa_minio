// Part of minio.dart — object operations: reads (including parallel range
// downloads and partial ranges), stat/copy, single-object removal and uploads.

part of '../minio.dart';

/// Object-level operations of [MinioUpstream].
mixin _ObjectOps on _MinioCoreBase {
  /// get a readable stream of the object content.
  ///
  /// [onProgress] is invoked as the stream is consumed with the number of
  /// bytes received so far and the total size of the object when the server
  /// announced it (upstream issues #4 and #20).
  ///
  /// When [parallelism] is greater than one the object is fetched as
  /// concurrent byte ranges and streamed back in the original order
  /// (upstream issue #112). [chunkSize] is the size of a range; it defaults
  /// to a value that splits the object into [parallelism] pieces of at least
  /// 8 MiB.
  Future<MinioByteStream> getObject(
    String bucket,
    String object, {
    void Function(int bytesRead, int? totalBytes)? onProgress,
    int parallelism = 1,
    int? chunkSize,
  }) {
    // The chunk size is checked here and not only in the planner of the
    // ranges: a chunk size of zero would otherwise be rejected only after
    // the size of the object had been fetched over the network.
    if (chunkSize != null && chunkSize <= 0) {
      throw ArgumentError.value(chunkSize, 'chunkSize', 'must be positive');
    }

    if (parallelism > 1) {
      return _getObjectInParallel(
        bucket,
        object,
        parallelism: parallelism,
        chunkSize: chunkSize,
        onProgress: onProgress,
      );
    }

    return getPartialObject(bucket, object, null, null, onProgress);
  }

  /// Fetches an object as concurrent byte ranges.
  ///
  /// The ranges are requested in parallel and the bytes are streamed back in
  /// the order of the object, so the result is the same as a sequential
  /// download (upstream issue #112).
  Future<MinioByteStream> _getObjectInParallel(
    String bucket,
    String object, {
    required int parallelism,
    int? chunkSize,
    void Function(int bytesRead, int? totalBytes)? onProgress,
  }) async {
    final stat = await statObject(bucket, object, retrieveAcls: false);
    final totalBytes = stat.size;

    if (totalBytes == null || totalBytes == 0) {
      // Without a size there is nothing to split the object into.
      return getPartialObject(bucket, object, null, null, onProgress);
    }

    return fetchInParallel(
      fetch: (offset, length) async {
        final stream = await getPartialObject(bucket, object, offset, length);
        final bytes = <int>[];
        await for (final chunk in stream) {
          bytes.addAll(chunk);
        }
        return Uint8List.fromList(bytes);
      },
      totalBytes: totalBytes,
      chunkSize: chunkSize ?? _defaultChunkSize(totalBytes, parallelism),
      parallelism: parallelism,
      onProgress: onProgress,
    );
  }

  /// The size of a range of a parallel download.
  int _defaultChunkSize(int totalBytes, int parallelism) {
    const minimum = 8 * 1024 * 1024;
    final perWorker = (totalBytes / parallelism).ceil();
    return perWorker < minimum ? minimum : perWorker;
  }

  /// Reports the progress of a download as its bytes arrive.
  Stream<List<int>> _withDownloadProgress(
    Stream<List<int>> source,
    int? totalBytes,
    void Function(int bytesRead, int? totalBytes)? onProgress,
  ) {
    if (onProgress == null) return source;

    var received = 0;
    return source.map((chunk) {
      received += chunk.length;
      onProgress(received, totalBytes);
      return chunk;
    });
  }

  /// get a readable stream of the partial object content.
  ///
  /// [onProgress] is invoked as the stream is consumed with the number of
  /// bytes received so far and the total size of the requested range when
  /// the server announced it (upstream issues #4 and #20). It is optional
  /// positional because the method already has optional positional
  /// parameters.
  Future<MinioByteStream> getPartialObject(
    String bucket,
    String object, [
    int? offset,
    int? length,
    void Function(int bytesRead, int? totalBytes)? onProgress,
  ]) async {
    assert(offset == null || offset >= 0);
    assert(length == null || length > 0);

    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);

    String? range;
    if (offset != null || length != null) {
      if (offset != null) {
        range = 'bytes=$offset-';
      } else {
        range = 'bytes=0-';
        offset = 0;
      }
      if (length != null) {
        range += '${(length + offset) - 1}';
      }
    }

    final headers = range != null ? {'range': range} : null;
    final expectedStatus = range != null ? 206 : 200;

    final resp = await _client.requestStream(
      method: 'GET',
      bucket: bucket,
      object: object,
      headers: headers,
    );

    await validateStreamed(resp, expect: expectedStatus);

    final contentLength = resp.contentLength;
    return MinioByteStream.fromStream(
      stream: _withDownloadProgress(resp.stream, contentLength, onProgress),
      contentLength: contentLength,
    );
  }

  /// Stat information of the object.
  Future<StatObjectResult> statObject(
    String bucket,
    String object, {
    bool retrieveAcls = true,
  }) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);

    final resp = await _client.request(
      method: 'HEAD',
      bucket: bucket,
      object: object,
    );

    validate(resp, expect: 200);

    var etag = resp.headers['etag'];
    if (etag != null) {
      etag = trimDoubleQuote(etag);
    }

    // A HEAD response does not have to carry every header: some S3
    // implementations answer without a content-length, and a missing
    // last-modified is equally possible. Reading them with a bang operator
    // turned both into a "Null check operator used on a null value" crash
    // (upstream issue #108) - the fields are nullable, so the answer is too.
    final contentLength = resp.headers['content-length'];
    final lastModified = resp.headers['last-modified'];

    return StatObjectResult(
      etag: etag,
      size: contentLength == null ? null : int.tryParse(contentLength),
      metaData: extractMetadata(resp.headers),
      lastModified: lastModified == null
          ? null
          : parseRfc7231Time(lastModified),
      acl: retrieveAcls ? await getObjectACL(bucket, object) : null,
    );
  }

  Future<AccessControlPolicy> getObjectACL(String bucket, String object) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);

    final resp = await _client.request(
      method: 'GET',
      bucket: bucket,
      object: object,
      queries: {'acl': ''},
    );

    validate(resp, expect: 200);

    return AccessControlPolicyXml.fromXml(
      xml.XmlDocument.parse(resp.body)
          .findElements('AccessControlPolicy')
          .first,
    );
  }

  /// The URL of an object.
  ///
  /// The URL is not signed: it points at the object and can be used by
  /// everyone who may read the bucket. Use [presignedGetObject] for a URL
  /// that carries a signature (upstream issue #12).
  Future<String> objectUrl(String bucket, String object) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);

    final region = await getBucketRegion(bucket);
    final url = _client.getRequestUrl(
      bucket,
      object,
      null,
      null,
      region: region,
    );
    return url.toString();
  }

  /// Copy the object.
  Future<CopyObjectResult> copyObject(
    String bucket,
    String object,
    String srcObject, [
    CopyConditions? conditions,
  ]) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);
    MinioInvalidObjectNameError.check(srcObject);

    final headers = <String, String>{};
    headers['x-amz-copy-source'] = srcObject;

    if (conditions != null) {
      if (conditions.modified != null) {
        headers['x-amz-copy-source-if-modified-since'] = conditions.modified!;
      }
      if (conditions.unmodified != null) {
        headers['x-amz-copy-source-if-unmodified-since'] =
            conditions.unmodified!;
      }
      if (conditions.matchETag != null) {
        headers['x-amz-copy-source-if-match'] = conditions.matchETag!;
      }
      if (conditions.matchETagExcept != null) {
        headers['x-amz-copy-source-if-none-match'] =
            conditions.matchETagExcept!;
      }
    }

    final resp = await _client.request(
      method: 'PUT',
      bucket: bucket,
      object: object,
      headers: headers,
    );

    validate(resp);

    final node = xml.XmlDocument.parse(resp.body);
    final result = CopyObjectResultXml.fromXml(node.rootElement);
    return result.copyWith(eTag: trimDoubleQuote(result.eTag!));
  }

  /// Remove the specified object.
  Future<void> removeObject(String bucket, String object) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);

    final resp = await _client.request(
      method: 'DELETE',
      bucket: bucket,
      object: object,
    );

    validate(resp, expect: 204);
  }

  /// Uploads the object. Returns the ETag of the uploaded object.
  ///
  /// [maxParallelUploads] is how many parts of a multipart upload may be in
  /// flight at the same time. The default of 1 uploads the parts one after
  /// the other, like the upstream client does; a higher value is faster on a
  /// high latency link (upstream issue #98).
  Future<String> putObject(
    String bucket,
    String object,
    Stream<Uint8List> data, {
    int? size,
    int? chunkSize,
    Map<String, String>? metadata,
    void Function(int)? onProgress,
    int maxParallelUploads = 1,
  }) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);

    if (size != null && size < 0) {
      throw MinioInvalidArgumentError('invalid size value: $size');
    }

    if (chunkSize != null && chunkSize < 5 * 1024 * 1024) {
      throw MinioInvalidArgumentError('Minimum chunk size is 5MB');
    }

    if (maxParallelUploads < 1) {
      throw MinioInvalidArgumentError(
        'invalid maxParallelUploads value: $maxParallelUploads',
      );
    }

    metadata = prependXAMZMeta(metadata ?? <String, String>{});

    final partSize = chunkSize ?? _calculatePartSize(size ?? maxObjectSize);

    final uploader = MinioUploader(
      _self,
      _client,
      bucket,
      object,
      partSize,
      metadata,
      onProgress,
      maxParallelUploads: maxParallelUploads,
    );
    final chunker = MinChunkSize(partSize);
    final etag = await data.transform(chunker).pipe(uploader);
    return etag.toString();
  }
}
