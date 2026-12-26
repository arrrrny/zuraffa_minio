import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:convert/convert.dart';
import 'package:crypto/crypto.dart';
import 'package:zuraffa_minio/src/minio.dart';
import 'package:zuraffa_minio/models.dart';
import 'package:zuraffa_minio/src/minio_client.dart';
import 'package:zuraffa_minio/src/minio_helpers.dart';
import 'package:zuraffa_minio/src/utils.dart';

class MinioUploader implements StreamConsumer<Uint8List> {
  MinioUploader(
    this.minio,
    this.client,
    this.bucket,
    this.object,
    this.partSize,
    this.metadata,
    this.onProgress, {
    this.maxParallelUploads = 1,
  });

  final MinioUpstream minio;
  final MinioClient client;
  final String bucket;
  final String object;
  final int partSize;
  final Map<String, String> metadata;
  final void Function(int)? onProgress;

  /// How many parts may be uploaded at the same time.
  ///
  /// The default of 1 keeps the sequential behaviour of the upstream client.
  /// A higher value uploads the parts of a multipart upload concurrently,
  /// which is what upstream issue #98 asked for.
  final int maxParallelUploads;

  var _partNumber = 1;

  String? _etag;

  // Complete object upload, value is the length of the part.
  final _parts = <CompletedPart, int>{};

  Map<int?, Part>? _oldParts;

  String? _uploadId;

  // The number of bytes uploaded of the current part.
  int? bytesUploaded;

  // The number of bytes uploaded so far by the parts that are still in
  // flight. Only more than zero when the parts are uploaded in parallel.
  int _inflightBytes = 0;

  @override
  Future<void> addStream(Stream<Uint8List> stream) async {
    if (maxParallelUploads > 1) {
      await _addStreamParallel(stream);
      return;
    }

    await for (var chunk in stream) {
      List<int>? md5digest;
      final headers = <String, String>{};
      headers.addAll(metadata);
      headers['Content-Length'] = chunk.length.toString();
      if (!client.enableSHA256) {
        md5digest = md5.convert(chunk).bytes;
        headers['Content-MD5'] = base64.encode(md5digest);
      }

      if (_partNumber == 1 && chunk.length < partSize) {
        _etag = await _uploadChunk(chunk, headers, null);
        return;
      }

      if (_uploadId == null) {
        await _initMultipartUpload();
      }

      final partNumber = _partNumber++;

      if (_oldParts != null) {
        final oldPart = _oldParts![partNumber];
        if (oldPart != null) {
          md5digest ??= md5.convert(chunk).bytes;
          if (hex.encode(md5digest) == oldPart.eTag) {
            final part = CompletedPart.fromTrusted(
              eTag: oldPart.eTag,
              partNumber: partNumber,
            );
            _parts[part] = oldPart.size!;
            continue;
          }
        }
      }

      final queries = <String, String?>{
        'partNumber': '$partNumber',
        'uploadId': _uploadId,
      };

      final etag = await _uploadChunk(chunk, headers, queries);
      final part = CompletedPart.fromTrusted(
        eTag: etag,
        partNumber: partNumber,
      );
      _parts[part] = chunk.length;
    }
  }

  /// Uploads the parts of a multipart upload concurrently.
  ///
  /// At most [maxParallelUploads] requests are in flight at the same time.
  /// The parts are completed in the order the server needs them, whatever
  /// order they finish in.
  Future<void> _addStreamParallel(Stream<Uint8List> stream) async {
    final inFlight = <Future<void>>[];

    // `Object` and `Error` are shadowed in this library by the S3 model
    // classes of the same name, so the failure is typed through the
    // `PlainObject` alias instead: it is an `Object?`.
    PlainObject? failure;

    void rethrowFailure() {
      final error = failure;
      if (error == null) return;
      throw error;
    }

    await for (var chunk in stream) {
      if (_partNumber == 1 && chunk.length < partSize) {
        // The object fits in a single request, so there is nothing to
        // parallelize.
        _etag = await _uploadChunk(chunk, getHeaders(chunk), null);
        return;
      }

      if (_uploadId == null) {
        await _initMultipartUpload();
      }

      final partNumber = _partNumber++;

      if (_oldParts != null) {
        final oldPart = _oldParts![partNumber];
        if (oldPart != null) {
          final md5digest = md5.convert(chunk).bytes;
          if (hex.encode(md5digest) == oldPart.eTag) {
            final part = CompletedPart.fromTrusted(
              eTag: oldPart.eTag,
              partNumber: partNumber,
            );
            _parts[part] = oldPart.size!;
            continue;
          }
        }
      }

      final queries = <String, String?>{
        'partNumber': '$partNumber',
        'uploadId': _uploadId,
      };

      // The failure of a part is remembered instead of thrown, so the other
      // parts that are still in flight do not end up as unhandled errors.
      final future = () async {
        try {
          await _uploadPart(chunk, partNumber, queries);
        } on Object catch (error) {
          failure ??= error;
        }
      }();
      inFlight.add(future);

      if (inFlight.length >= maxParallelUploads) {
        // Keep the number of in-flight requests bounded. The oldest one is
        // awaited first, so a failure surfaces in the order the parts were
        // started.
        await inFlight.removeAt(0);
        rethrowFailure();
      }
    }

    await Future.wait(inFlight);
    rethrowFailure();
  }

  Future<void> _uploadPart(
    Uint8List chunk,
    int partNumber,
    Map<String, String?> queries,
  ) async {
    var uploaded = 0;

    final etag = await _uploadChunk(chunk, getHeaders(chunk), queries, (bytes) {
      _inflightBytes += bytes - uploaded;
      uploaded = bytes;
      _reportUploadProgress();
    });

    _inflightBytes -= uploaded;

    final part = CompletedPart.fromTrusted(eTag: etag, partNumber: partNumber);
    _parts[part] = chunk.length;
    _reportUploadProgress();
  }

  @override
  Future<String?> close() async {
    if (_uploadId == null) return _etag;

    // The parts are completed in the order the server expects them, which is
    // the order of their part numbers and not the order they finished in.
    final parts = _parts.keys.toList()
      ..sort((a, b) => (a.partNumber ?? 0).compareTo(b.partNumber ?? 0));

    return minio.completeMultipartUpload(bucket, object, _uploadId!, parts);
  }

  Map<String, String> getHeaders(List<int> chunk) {
    final headers = <String, String>{};
    headers.addAll(metadata);
    headers['Content-Length'] = chunk.length.toString();
    if (!client.enableSHA256) {
      final md5digest = md5.convert(chunk).bytes;
      headers['Content-MD5'] = base64.encode(md5digest);
    }
    return headers;
  }

  Future<String?> _uploadChunk(
    Uint8List chunk,
    Map<String, String> headers,
    Map<String, String?>? queries, [
    void Function(int)? onProgress,
  ]) async {
    final resp = await client.request(
      method: 'PUT',
      headers: headers,
      queries: queries,
      bucket: bucket,
      object: object,
      payload: chunk,
      onProgress: onProgress ?? _updateProgress,
    );

    validate(resp);

    var etag = resp.headers['etag'];
    if (etag != null) etag = trimDoubleQuote(etag);

    return etag;
  }

  Future<void> _initMultipartUpload() async {
    // The active path starts a fresh multipart upload with
    // `initiateNewMultipartUpload` and resumes it with `listParts`; it never
    // probes for an existing upload id. The old `findUploadId` discovery call
    // (`_uploadId = await minio.findUploadId(bucket, object)`) is intentionally
    // not used: upstream minio-dart #7 reports a Signature Error on that call.
    // Tracking decision: arrrrny/zuraffa_minio#40.
    if (_uploadId == null) {
      _uploadId = await minio.initiateNewMultipartUpload(
        bucket,
        object,
        metadata,
      );
      return;
    }

    final parts = minio.listParts(bucket, object, _uploadId!);
    final entries = await parts
        .asyncMap((part) => MapEntry(part.partNumber, part))
        .toList();
    _oldParts = Map.fromEntries(entries);
  }

  void _updateProgress(int bytesUploaded) {
    this.bytesUploaded = bytesUploaded;
    _inflightBytes = bytesUploaded;
    _reportUploadProgress();
  }

  void _reportUploadProgress() {
    if (onProgress == null) {
      return;
    }

    var totalBytesUploaded = _inflightBytes;

    for (var part in _parts.keys) {
      totalBytesUploaded += _parts[part]!;
    }

    bytesUploaded = totalBytesUploaded;
    onProgress!(totalBytesUploaded);
  }
}
