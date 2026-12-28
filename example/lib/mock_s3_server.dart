/// In-process loopback S3-compatible HTTP server for offline verification.
///
/// Binds to `127.0.0.1` on an ephemeral port (`0`), stores buckets, objects,
/// policies, notifications, and multipart uploads in memory, and lets tests
/// inject deterministic fault responses without any external network access.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:xml/xml.dart' as xml;

class StoredObject {
  StoredObject({
    required this.bytes,
    required this.etag,
    required this.lastModified,
    this.metadata = const {},
  });

  final Uint8List bytes;
  final String etag;
  final DateTime lastModified;
  final Map<String, String> metadata;
}

class StoredMultipart {
  StoredMultipart({
    required this.uploadId,
    required this.bucket,
    required this.key,
    required this.initiated,
  });

  final String uploadId;
  final String bucket;
  final String key;
  final DateTime initiated;
  final Map<int, ({Uint8List bytes, String etag, DateTime lastModified})>
  parts = {};
}

/// A recorded HTTP request received by [MockS3Server].
class RecordedRequest {
  RecordedRequest({
    required this.method,
    required this.uri,
    required this.headers,
    required this.body,
  });

  final String method;
  final Uri uri;
  final Map<String, String> headers;
  final Uint8List body;
}

class MockS3Server {
  MockS3Server._(this._server);

  final HttpServer _server;
  final List<RecordedRequest> requests = [];
  final Map<String, Map<String, StoredObject>> buckets = {};
  final Map<String, String> bucketPolicies = {};
  final Map<String, String> bucketNotifications = {};
  final Map<String, StoredMultipart> multiparts = {};
  final Map<String, String> objectAcls = {};
  int _uploadCounter = 0;
  int _etagCounter = 0;

  /// ETags are stored bare; HTTP conditional headers carry them quoted —
  /// normalize both sides before comparing.
  String _stripQuotes(String etag) =>
      (etag.length >= 2 && etag.startsWith('"') && etag.endsWith('"'))
      ? etag.substring(1, etag.length - 1)
      : etag;

  /// Optional override invoked before the default S3 handler.
  ///
  /// Return `true` if the override fully handled and closed [request].
  Future<bool> Function(HttpRequest request)? overrideHandler;

  /// Optional chunks emitted when a client calls `listenBucketNotification`.
  List<String> notificationChunks = const [];

  /// Optional delay before completing a notification stream.
  Duration notificationHold = const Duration(milliseconds: 250);

  String get host => _server.address.address;
  int get port => _server.port;

  static Future<MockS3Server> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final mock = MockS3Server._(server);
    unawaited(mock._listen());
    return mock;
  }

  Future<void> close() async {
    await _server.close(force: true);
  }

  void clearRequests() => requests.clear();

  String _nextEtag() => 'etag-${++_etagCounter}';

  Future<void> _listen() async {
    await for (final request in _server) {
      try {
        await _handle(request);
      } on Object catch (error) {
        try {
          request.response.statusCode = 500;
          request.response.write('MockS3Server error: $error');
          await request.response.close();
        } on Object {
          // Socket already closed by client cancellation.
        }
      }
    }
  }

  Future<void> _handle(HttpRequest request) async {
    final override = overrideHandler;
    if (override != null && await override(request)) {
      return;
    }

    final bodyBytes = await _readAll(request);
    final headers = <String, String>{};
    request.headers.forEach((name, values) {
      headers[name.toLowerCase()] = values.join(',');
    });
    requests.add(
      RecordedRequest(
        method: request.method,
        uri: request.uri,
        headers: headers,
        body: bodyBytes,
      ),
    );

    final segments = request.uri.pathSegments
        .where((s) => s.isNotEmpty)
        .toList();
    final query = request.uri.queryParameters;

    // Root service: ListBuckets
    if (segments.isEmpty && request.method == 'GET') {
      final buf = StringBuffer()
        ..write('<?xml version="1.0" encoding="UTF-8"?>')
        ..write('<ListAllMyBucketsResult><Buckets>');
      for (final name in buckets.keys) {
        buf
          ..write('<Bucket><Name>${_esc(name)}</Name>')
          ..write('<CreationDate>2026-01-01T00:00:00.000Z</CreationDate>')
          ..write('</Bucket>');
      }
      buf.write('</Buckets></ListAllMyBucketsResult>');
      return _sendXml(request.response, 200, buf.toString());
    }

    final bucket = segments.first;
    final object = segments.length > 1 ? segments.sublist(1).join('/') : null;

    // Bucket-level operations
    if (object == null) {
      await _handleBucket(request, bucket, query, bodyBytes);
      return;
    }

    // Object-level operations
    await _handleObject(request, bucket, object, query, headers, bodyBytes);
  }

  Future<void> _handleBucket(
    HttpRequest request,
    String bucket,
    Map<String, String> query,
    Uint8List bodyBytes,
  ) async {
    final method = request.method;

    if (query.containsKey('location') && method == 'GET') {
      return _sendXml(
        request.response,
        200,
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<LocationConstraint>us-east-1</LocationConstraint>',
      );
    }

    if (query.containsKey('events') && method == 'GET') {
      request.response.statusCode = 200;
      request.response.headers.contentType = ContentType.json;
      request.response.bufferOutput = false;
      for (final chunk in notificationChunks) {
        request.response.write(chunk);
        await request.response.flush();
      }
      await Future<void>.delayed(notificationHold);
      await request.response.close();
      return;
    }

    if (query.containsKey('policy')) {
      if (method == 'PUT') {
        bucketPolicies[bucket] = utf8.decode(bodyBytes);
        return _sendEmpty(request.response, 204);
      }
      if (method == 'DELETE') {
        bucketPolicies.remove(bucket);
        return _sendEmpty(request.response, 204);
      }
      if (method == 'GET') {
        final policy = bucketPolicies[bucket] ?? '{"Version":"2012-10-17"}';
        return _sendText(request.response, 200, policy, 'application/json');
      }
    }

    if (query.containsKey('notification')) {
      if (method == 'PUT') {
        bucketNotifications[bucket] = utf8.decode(bodyBytes);
        return _sendEmpty(request.response, 200);
      }
      if (method == 'GET') {
        final body =
            bucketNotifications[bucket] ??
            '<?xml version="1.0" encoding="UTF-8"?>'
                '<NotificationConfiguration></NotificationConfiguration>';
        return _sendXml(request.response, 200, body);
      }
    }

    if (query.containsKey('delete') && method == 'POST') {
      final doc = xml.XmlDocument.parse(utf8.decode(bodyBytes));
      final store = buckets[bucket] ?? {};
      final deleted = <String>[];
      for (final obj in doc.findAllElements('Object')) {
        final key = obj.findElements('Key').first.innerText;
        store.remove(key);
        deleted.add(key);
      }
      final buf = StringBuffer()
        ..write('<?xml version="1.0" encoding="UTF-8"?><DeleteResult>');
      for (final key in deleted) {
        buf.write('<Deleted><Key>${_esc(key)}</Key></Deleted>');
      }
      buf.write('</DeleteResult>');
      return _sendXml(request.response, 200, buf.toString());
    }

    if (query.containsKey('uploads') && method == 'GET') {
      final prefix = query['prefix'] ?? '';
      final buf = StringBuffer()
        ..write('<?xml version="1.0" encoding="UTF-8"?>')
        ..write('<ListMultipartUploadsResult>')
        ..write('<Bucket>${_esc(bucket)}</Bucket>')
        ..write('<IsTruncated>false</IsTruncated>');
      for (final mp in multiparts.values) {
        if (mp.bucket == bucket && mp.key.startsWith(prefix)) {
          buf
            ..write('<Upload>')
            ..write('<Key>${_esc(mp.key)}</Key>')
            ..write('<UploadId>${_esc(mp.uploadId)}</UploadId>')
            ..write(
              '<Initiated>${mp.initiated.toUtc().toIso8601String()}</Initiated>',
            )
            ..write('</Upload>');
        }
      }
      buf.write('</ListMultipartUploadsResult>');
      return _sendXml(request.response, 200, buf.toString());
    }

    if (method == 'PUT') {
      buckets.putIfAbsent(bucket, () => {});
      return _sendEmpty(request.response, 200);
    }
    if (method == 'HEAD') {
      if (buckets.containsKey(bucket)) {
        return _sendEmpty(request.response, 200);
      }
      return _sendS3Error(request.response, 404, 'NoSuchBucket', 'No bucket');
    }
    if (method == 'DELETE') {
      buckets.remove(bucket);
      return _sendEmpty(request.response, 204);
    }
    if (method == 'GET') {
      final store = buckets[bucket];
      if (store == null) {
        return _sendS3Error(request.response, 404, 'NoSuchBucket', 'No bucket');
      }
      final prefix = query['prefix'] ?? '';
      final delimiter = query['delimiter'] ?? '';
      final isV2 = query['list-type'] == '2';
      final keys = store.keys.where((k) => k.startsWith(prefix)).toList()
        ..sort();
      final contents = <String>[];
      final commonPrefixes = <String>{};
      for (final key in keys) {
        if (delimiter.isNotEmpty) {
          final rest = key.substring(prefix.length);
          final idx = rest.indexOf(delimiter);
          if (idx >= 0) {
            commonPrefixes.add('$prefix${rest.substring(0, idx + 1)}');
            continue;
          }
        }
        contents.add(key);
      }
      final buf = StringBuffer()
        ..write('<?xml version="1.0" encoding="UTF-8"?><ListBucketResult>')
        ..write('<Name>${_esc(bucket)}</Name>')
        ..write('<Prefix>${_esc(prefix)}</Prefix>')
        ..write('<IsTruncated>false</IsTruncated>');
      if (isV2) {
        buf.write('<KeyCount>${contents.length}</KeyCount>');
      }
      for (final key in contents) {
        final obj = store[key]!;
        buf
          ..write('<Contents>')
          ..write('<Key>${_esc(key)}</Key>')
          ..write(
            '<LastModified>${obj.lastModified.toUtc().toIso8601String()}</LastModified>',
          )
          ..write('<ETag>"${_esc(obj.etag)}"</ETag>')
          ..write('<Size>${obj.bytes.length}</Size>')
          ..write('</Contents>');
      }
      for (final cp in commonPrefixes) {
        buf.write(
          '<CommonPrefixes><Prefix>${_esc(cp)}</Prefix></CommonPrefixes>',
        );
      }
      buf.write('</ListBucketResult>');
      return _sendXml(request.response, 200, buf.toString());
    }

    return _sendS3Error(request.response, 405, 'MethodNotAllowed', method);
  }

  Future<void> _handleObject(
    HttpRequest request,
    String bucket,
    String object,
    Map<String, String> query,
    Map<String, String> headers,
    Uint8List bodyBytes,
  ) async {
    final method = request.method;
    final store = buckets.putIfAbsent(bucket, () => {});

    // ACL
    if (query.containsKey('acl')) {
      if (method == 'PUT') {
        objectAcls['$bucket/$object'] = query['acl'] ?? '';
        return _sendEmpty(request.response, 200);
      }
      if (method == 'GET') {
        return _sendXml(
          request.response,
          200,
          '<?xml version="1.0" encoding="UTF-8"?>'
          '<AccessControlPolicy>'
          '<Owner><ID>owner-1</ID><DisplayName>demo</DisplayName></Owner>'
          '<AccessControlList><Grant>'
          '<Grantee xsi:type="CanonicalUser"><ID>owner-1</ID>'
          '<DisplayName>demo</DisplayName></Grantee>'
          '<Permission>FULL_CONTROL</Permission>'
          '</Grant></AccessControlList>'
          '</AccessControlPolicy>',
        );
      }
    }

    // Multipart initiation
    if (query.containsKey('uploads') && method == 'POST') {
      final id = 'upload-${++_uploadCounter}';
      multiparts[id] = StoredMultipart(
        uploadId: id,
        bucket: bucket,
        key: object,
        initiated: DateTime.now().toUtc(),
      );
      return _sendXml(
        request.response,
        200,
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<InitiateMultipartUploadResult>'
        '<Bucket>$bucket</Bucket>'
        '<Key>$object</Key>'
        '<UploadId>$id</UploadId>'
        '</InitiateMultipartUploadResult>',
      );
    }

    // Multipart part upload / list / complete / abort
    final uploadId = query['uploadId'];
    if (uploadId != null) {
      final mp = multiparts[uploadId];
      if (mp == null) {
        return _sendS3Error(
          request.response,
          404,
          'NoSuchUpload',
          'Upload not found',
        );
      }
      if (method == 'PUT' && query.containsKey('partNumber')) {
        final num = int.parse(query['partNumber']!);
        final etag = _nextEtag();
        mp.parts[num] = (
          bytes: bodyBytes,
          etag: etag,
          lastModified: DateTime.now().toUtc(),
        );
        request.response.headers.set('etag', '"$etag"');
        return _sendEmpty(request.response, 200);
      }
      if (method == 'GET') {
        final buf = StringBuffer()
          ..write('<?xml version="1.0" encoding="UTF-8"?><ListPartsResult>')
          ..write('<Bucket>${_esc(bucket)}</Bucket>')
          ..write('<Key>${_esc(object)}</Key>')
          ..write('<UploadId>${_esc(uploadId)}</UploadId>')
          ..write('<IsTruncated>false</IsTruncated>')
          ..write('<NextPartNumberMarker>0</NextPartNumberMarker>');
        final nums = mp.parts.keys.toList()..sort();
        for (final n in nums) {
          final part = mp.parts[n]!;
          buf
            ..write('<Part>')
            ..write('<PartNumber>$n</PartNumber>')
            ..write(
              '<LastModified>${part.lastModified.toUtc().toIso8601String()}</LastModified>',
            )
            ..write('<ETag>"${_esc(part.etag)}"</ETag>')
            ..write('<Size>${part.bytes.length}</Size>')
            ..write('</Part>');
        }
        buf.write('</ListPartsResult>');
        return _sendXml(request.response, 200, buf.toString());
      }
      if (method == 'POST') {
        final doc = xml.XmlDocument.parse(utf8.decode(bodyBytes));
        final builder = BytesBuilder(copy: false);
        for (final partEl in doc.findAllElements('Part')) {
          final num = int.parse(
            partEl.findElements('PartNumber').first.innerText,
          );
          final stored = mp.parts[num];
          if (stored != null) builder.add(stored.bytes);
        }
        final etag = _nextEtag();
        store[object] = StoredObject(
          bytes: builder.takeBytes(),
          etag: etag,
          lastModified: DateTime.now().toUtc(),
        );
        multiparts.remove(uploadId);
        return _sendXml(
          request.response,
          200,
          '<?xml version="1.0" encoding="UTF-8"?>'
          '<CompleteMultipartUploadResult>'
          '<Bucket>$bucket</Bucket>'
          '<Key>$object</Key>'
          '<ETag>"$etag"</ETag>'
          '</CompleteMultipartUploadResult>',
        );
      }
      if (method == 'DELETE') {
        multiparts.remove(uploadId);
        return _sendEmpty(request.response, 204);
      }
    }

    // Copy object
    final copySource = headers['x-amz-copy-source'];
    if (method == 'PUT' && copySource != null) {
      final clean = copySource.startsWith('/')
          ? copySource.substring(1)
          : copySource;
      final slash = clean.indexOf('/');
      final srcBucket = clean.substring(0, slash);
      final srcKey = clean.substring(slash + 1);
      final src = buckets[srcBucket]?[srcKey];
      if (src == null) {
        return _sendS3Error(request.response, 404, 'NoSuchKey', 'Missing src');
      }
      // Conditional copy: a failed precondition is 412 Precondition Failed.
      // S3 copy semantics invert the date preconditions vs HTTP GET —
      // if-modified-since fails when the source WAS modified since the date,
      // and if-unmodified-since fails when it was NOT.
      Future<void> failPrecondition() => _sendS3Error(
        request.response,
        412,
        'PreconditionFailed',
        'Precondition failed',
      );
      final ifMatch = headers['x-amz-copy-source-if-match'];
      if (ifMatch != null && src.etag != _stripQuotes(ifMatch)) {
        return failPrecondition();
      }
      final ifNoneMatch = headers['x-amz-copy-source-if-none-match'];
      if (ifNoneMatch != null && src.etag == _stripQuotes(ifNoneMatch)) {
        return failPrecondition();
      }
      final ifModifiedSince = headers['x-amz-copy-source-if-modified-since'];
      if (ifModifiedSince != null &&
          src.lastModified.isAfter(HttpDate.parse(ifModifiedSince))) {
        return failPrecondition();
      }
      final ifUnmodifiedSince =
          headers['x-amz-copy-source-if-unmodified-since'];
      if (ifUnmodifiedSince != null &&
          !src.lastModified.isAfter(HttpDate.parse(ifUnmodifiedSince))) {
        return failPrecondition();
      }
      final etag = _nextEtag();
      final now = DateTime.now().toUtc();
      store[object] = StoredObject(
        bytes: Uint8List.fromList(src.bytes),
        etag: etag,
        lastModified: now,
        metadata: Map<String, String>.from(src.metadata),
      );
      return _sendXml(
        request.response,
        200,
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<CopyObjectResult>'
        '<ETag>"$etag"</ETag>'
        '<LastModified>${now.toIso8601String()}</LastModified>'
        '</CopyObjectResult>',
      );
    }

    if (method == 'PUT') {
      final etag = _nextEtag();
      final meta = <String, String>{};
      headers.forEach((key, value) {
        if (key.startsWith('x-amz-meta-') || key == 'content-type') {
          meta[key] = value;
        }
      });
      store[object] = StoredObject(
        bytes: bodyBytes,
        etag: etag,
        lastModified: DateTime.now().toUtc(),
        metadata: meta,
      );
      request.response.headers.set('etag', '"$etag"');
      return _sendEmpty(request.response, 200);
    }

    if (method == 'HEAD') {
      final obj = store[object];
      if (obj == null) {
        return _sendEmpty(request.response, 404);
      }
      request.response.statusCode = 200;
      request.response.headers.set('etag', '"${obj.etag}"');
      request.response.headers.set('content-length', '${obj.bytes.length}');
      request.response.headers.set(
        'last-modified',
        HttpDate.format(obj.lastModified),
      );
      obj.metadata.forEach(request.response.headers.set);
      await request.response.close();
      return;
    }

    if (method == 'GET') {
      final obj = store[object];
      if (obj == null) {
        return _sendS3Error(request.response, 404, 'NoSuchKey', 'No such key');
      }
      final range = headers['range'];
      if (range != null && range.startsWith('bytes=')) {
        final spec = range.substring(6).split('-');
        final start = int.parse(spec[0]);
        final end = spec.length > 1 && spec[1].isNotEmpty
            ? int.parse(spec[1])
            : obj.bytes.length - 1;
        final slice = obj.bytes.sublist(start, end + 1);
        request.response.statusCode = 206;
        request.response.headers.set('content-length', '${slice.length}');
        request.response.headers.set(
          'content-range',
          'bytes $start-$end/${obj.bytes.length}',
        );
        request.response.add(slice);
        await request.response.close();
        return;
      }
      request.response.statusCode = 200;
      request.response.headers.set('etag', '"${obj.etag}"');
      request.response.headers.set('content-length', '${obj.bytes.length}');
      obj.metadata.forEach(request.response.headers.set);
      request.response.add(obj.bytes);
      await request.response.close();
      return;
    }

    if (method == 'DELETE') {
      store.remove(object);
      return _sendEmpty(request.response, 204);
    }

    return _sendS3Error(request.response, 405, 'MethodNotAllowed', method);
  }

  Future<Uint8List> _readAll(HttpRequest request) async {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in request) {
      builder.add(chunk);
    }
    return builder.takeBytes();
  }

  Future<void> _sendEmpty(HttpResponse response, int status) async {
    response.statusCode = status;
    await response.close();
  }

  Future<void> _sendXml(HttpResponse response, int status, String body) =>
      _sendText(response, status, body, 'application/xml');

  Future<void> _sendText(
    HttpResponse response,
    int status,
    String body,
    String contentType,
  ) async {
    final bytes = utf8.encode(body);
    response.statusCode = status;
    response.headers.set('content-type', contentType);
    response.headers.set('content-length', '${bytes.length}');
    response.add(bytes);
    await response.close();
  }

  Future<void> _sendS3Error(
    HttpResponse response,
    int status,
    String code,
    String message,
  ) => _sendXml(
    response,
    status,
    '<?xml version="1.0" encoding="UTF-8"?>'
    '<Error><Code>$code</Code><Message>$message</Message></Error>',
  );

  String _esc(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');
}
