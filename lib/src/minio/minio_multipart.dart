// Part of minio.dart — multipart uploads and incomplete-upload listing.

part of '../minio.dart';

/// Multipart operations of [MinioUpstream].
mixin MultipartOps on MinioCoreBase {
  /// Complete the multipart upload. After all the parts are uploaded issuing
  /// this call will aggregate the parts on the server into a single object.
  Future<String> completeMultipartUpload(
    String bucket,
    String object,
    String uploadId,
    List<CompletedPart> parts,
  ) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);

    var queries = {'uploadId': uploadId};

    // S3/MinIO reject out-of-order parts with InvalidPartOrder, so serialize
    // a copy sorted by part number (matching MinioUploader.close()). The
    // caller's list is not mutated.
    final sortedParts = [...parts]
      ..sort((a, b) => (a.partNumber ?? 0).compareTo(b.partNumber ?? 0));
    var payload = CompleteMultipartUpload(sortedParts).toXml().toString();

    final resp = await _client.request(
      method: 'POST',
      bucket: bucket,
      object: object,
      queries: queries,
      payload: payload,
    );
    validate(resp, expect: 200);

    final node = xml.XmlDocument.parse(resp.body);
    final errorNode = node.findAllElements('Error');
    if (errorNode.isNotEmpty) {
      final error = ErrorXml.fromXml(errorNode.first);
      throw MinioS3Error(error.message, error, resp);
    }

    final etag = node.findAllElements('ETag').first.innerText;
    return etag;
  }

  /// Find uploadId of an incomplete upload.
  Future<String?> findUploadId(String bucket, String object) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);

    MultipartUpload? latestUpload;
    String? keyMarker;
    String? uploadIdMarker;
    bool? isTruncated = false;

    do {
      final result = await listIncompleteUploadsQuery(
        bucket,
        object,
        keyMarker,
        uploadIdMarker,
        '',
      );
      for (var upload in result.uploads) {
        if (upload.key != object) continue;
        if (latestUpload == null ||
            upload.initiated!.isAfter(latestUpload.initiated!)) {
          latestUpload = upload;
        }
      }
      keyMarker = result.nextKeyMarker;
      uploadIdMarker = result.nextUploadIdMarker;
      isTruncated = result.isTruncated;
    } while (isTruncated!);

    return latestUpload?.uploadId;
  }

  /// Initiate a new multipart upload.
  Future<String> initiateNewMultipartUpload(
    String bucket,
    String object,
    Map<String, String>? metaData,
  ) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);

    final resp = await _client.request(
      method: 'POST',
      bucket: bucket,
      object: object,
      headers: metaData,
      resource: 'uploads',
    );

    validate(resp, expect: 200);

    final node = xml.XmlDocument.parse(resp.body);
    return node.findAllElements('UploadId').first.innerText;
  }

  /// Returns a stream that emits objects that are partially uploaded.
  Stream<IncompleteUpload> listIncompleteUploads(
    String bucket,
    String prefix, [
    bool recursive = false,
  ]) async* {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidPrefixError.check(prefix);

    final delimiter = recursive ? '' : '/';

    String? keyMarker;
    String? uploadIdMarker;
    var isTruncated = false;

    do {
      final result = await listIncompleteUploadsQuery(
        bucket,
        prefix,
        keyMarker,
        uploadIdMarker,
        delimiter,
      );
      for (var upload in result.uploads) {
        int? size;
        try {
          final parts = listParts(bucket, upload.key!, upload.uploadId!);
          size = await parts.fold<int>(
            0,
            (acc, item) => acc + (item.size ?? 0),
          );
        } on MinioS3Error {
          // The upload cannot be inspected any more - it expired, it was
          // completed elsewhere, or the server still lists an upload whose
          // bucket it has already deleted. One unreadable upload must not
          // fail the whole listing, so it is reported without a size.
          size = null;
        }
        yield IncompleteUpload(upload: upload, size: size);
      }
      keyMarker = result.nextKeyMarker;
      uploadIdMarker = result.nextUploadIdMarker;
      isTruncated = result.isTruncated!;
    } while (isTruncated);
  }

  /// Called by listIncompleteUploads to fetch a batch of incomplete uploads.
  Future<ListMultipartUploadsOutput> listIncompleteUploadsQuery(
    String bucket,
    String prefix,
    String? keyMarker,
    String? uploadIdMarker,
    String delimiter,
  ) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidPrefixError.check(prefix);

    // The `uploads` sub-resource is already added by the `resource` argument
    // below. Listing it here as well sent the parameter twice
    // (`?uploads&uploads&...`), and the signature - which is computed from
    // the parsed query, where a repeated key collapses to one - no longer
    // matched what the server signed, so every call failed with
    // "The request signature we calculated does not match the signature you
    // provided".
    var queries = <String, PlainObject?>{
      'prefix': prefix,
      'delimiter': delimiter,
    };

    if (keyMarker != null) {
      queries['key-marker'] = keyMarker;
    }
    if (uploadIdMarker != null) {
      queries['upload-id-marker'] = uploadIdMarker;
    }

    final resp = await _client.request(
      method: 'GET',
      bucket: bucket,
      resource: 'uploads',
      queries: queries,
    );

    validate(resp);

    final node = xml.XmlDocument.parse(resp.body);
    return ListMultipartUploadsOutput.fromXml(node.rootElement);
  }

  /// Get part-info of all parts of an incomplete upload specified by uploadId.
  Stream<Part> listParts(String bucket, String object, String uploadId) async* {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);

    var marker = 0;
    var isTruncated = false;
    do {
      final result = await listPartsQuery(bucket, object, uploadId, marker);
      marker = result.nextPartNumberMarker;
      isTruncated = result.isTruncated;
      yield* Stream.fromIterable(result.parts);
    } while (isTruncated);
  }

  /// Called by listParts to fetch a batch of part-info
  Future<ListPartsOutput> listPartsQuery(
    String? bucket,
    String? object,
    String? uploadId,
    int? marker,
  ) async {
    var queries = <String, PlainObject?>{'uploadId': uploadId};

    if (marker != null && marker != 0) {
      queries['part-number-marker'] = marker.toString();
    }

    final resp = await _client.request(
      method: 'GET',
      bucket: bucket,
      object: object,
      queries: queries,
    );

    validate(resp);

    final node = xml.XmlDocument.parse(resp.body);
    return ListPartsOutput.fromXml(node.rootElement);
  }

  /// Uploads a single part of a multipart upload.
  ///
  /// The upload must have been started with [initiateNewMultipartUpload]; the
  /// parts are finished with [completeMultipartUpload]. This is the API an
  /// application needs when it drives the multipart upload itself, for
  /// example to upload the parts in parallel (upstream issue #102).
  ///
  /// Returns the ETag of the part.
  Future<String> uploadPart(
    String bucket,
    String object,
    String uploadId,
    int partNumber,
    List<int> data,
  ) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);

    if (partNumber < 1 || partNumber > 10000) {
      throw MinioInvalidArgumentError('invalid partNumber value: $partNumber');
    }

    final headers = <String, String>{'Content-Length': '${data.length}'};
    if (!_client.enableSHA256) {
      headers['Content-MD5'] = base64.encode(md5.convert(data).bytes);
    }

    final resp = await _client.request(
      method: 'PUT',
      bucket: bucket,
      object: object,
      headers: headers,
      queries: {'partNumber': '$partNumber', 'uploadId': uploadId},
      // The request only carries a `Uint8List`, so a plain list of bytes is
      // copied into one instead of being rejected.
      payload: Uint8List.fromList(data),
    );

    validate(resp);

    final etag = resp.headers['etag'];
    return etag == null ? '' : trimDoubleQuote(etag);
  }

  /// Remove the partially uploaded object.
  Future<void> removeIncompleteUpload(String bucket, String object) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidObjectNameError.check(object);

    final uploadId = await findUploadId(bucket, object);
    if (uploadId == null) return;

    final resp = await _client.request(
      method: 'DELETE',
      bucket: bucket,
      object: object,
      queries: {'uploadId': uploadId},
    );

    validate(resp, expect: 204);
  }
}
