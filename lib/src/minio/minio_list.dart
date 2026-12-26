// Part of minio.dart — bucket/object listing and bulk removal.

part of '../minio.dart';

/// Listing and bulk-removal operations of [MinioUpstream].
mixin _ListOps on _MinioCoreBase {
  /// List of buckets created.
  Future<List<Bucket>> listBuckets() async {
    final resp = await _client.request(
      method: 'GET',
      region: region ?? 'us-east-1',
    );
    validate(resp);
    final bucketsNode = xml.XmlDocument.parse(resp.body)
        .findAllElements('Buckets')
        .first;
    // The children of <Buckets> are not guaranteed to be elements: a server
    // that indents its XML puts whitespace text nodes between them, and
    // casting those to XmlElement threw (upstream issue #49).
    return bucketsNode.children
        .whereType<XmlElement>()
        .map(BucketXml.fromXml)
        .toList();
  }

  /// Returns all [S3Object]s in a bucket.
  /// To list objects in a bucket with prefix, set [prefix] to the desired prefix.
  Stream<ListObjectsResult> listObjects(
    String bucket, {
    String prefix = '',
    bool recursive = false,
  }) async* {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidPrefixError.check(prefix);
    final delimiter = recursive ? '' : '/';

    String? marker;
    var isTruncated = false;

    do {
      final resp = await listObjectsQuery(
        bucket,
        prefix,
        marker,
        delimiter,
        1000,
      );
      isTruncated = resp.isTruncated!;
      marker = resp.nextMarker;
      yield ListObjectsResult(
        objects: resp.contents!,
        prefixes: resp.commonPrefixes.map((e) => e.prefix!).toList(),
      );
    } while (isTruncated);
  }

  /// Returns all [S3Object]s in a bucket. This is a shortcut for [listObjects].
  /// Use [listObjects] to list buckets with a large number of objects.
  Future<ListObjectsResult> listAllObjects(
    String bucket, {
    String prefix = '',
    bool recursive = false,
  }) async {
    final chunks = listObjects(bucket, prefix: prefix, recursive: recursive);
    final objects = <S3Object>[];
    final prefixes = <String>[];
    await for (final chunk in chunks) {
      objects.addAll(chunk.objects);
      prefixes.addAll(chunk.prefixes);
    }
    return ListObjectsResult(objects: objects, prefixes: prefixes);
  }

  /// list a batch of objects
  Future<ListObjectsOutput> listObjectsQuery(
    String bucket,
    String prefix,
    String? marker,
    String delimiter,
    int? maxKeys,
  ) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidPrefixError.check(prefix);

    final queries = <String, PlainObject?>{};
    queries['prefix'] = prefix;
    queries['delimiter'] = delimiter;

    if (marker != null) {
      queries['marker'] = marker;
    }

    if (maxKeys != null) {
      maxKeys = maxKeys >= 1000 ? 1000 : maxKeys;
      queries['max-keys'] = maxKeys.toString();
    }

    final resp = await _client.request(
      method: 'GET',
      bucket: bucket,
      queries: queries,
    );

    validate(resp);

    final node = xml.XmlDocument.parse(resp.body);
    final isTruncated = getNodeProp(node.rootElement, 'IsTruncated')!.innerText;
    final nextMarker = getNodeProp(node.rootElement, 'NextMarker')?.innerText;
    final objs = node
        .findAllElements('Contents')
        .map((c) => S3ObjectXml.fromXml(c));
    final prefixes = node
        .findAllElements('CommonPrefixes')
        .map((c) => CommonPrefixXml.fromXml(c));

    return ListObjectsOutput()
      ..contents = objs.toList()
      ..commonPrefixes = prefixes.toList()
      ..isTruncated = isTruncated.toLowerCase() == 'true'
      ..nextMarker = nextMarker;
  }

  /// Returns all [S3Object]s in a bucket.
  /// To list objects in a bucket with prefix, set [prefix] to the desired prefix.
  /// This uses ListObjectsV2 in the S3 API. For backward compatibility, use
  /// [listObjects] instead.
  Stream<ListObjectsResult> listObjectsV2(
    String bucket, {
    String prefix = '',
    bool recursive = false,
    String? startAfter,
  }) async* {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidPrefixError.check(prefix);
    final delimiter = recursive ? '' : '/';

    bool? isTruncated = false;
    String? continuationToken;

    do {
      final resp = await listObjectsV2Query(
        bucket,
        prefix,
        continuationToken,
        delimiter,
        1000,
        startAfter,
      );
      isTruncated = resp.isTruncated;
      continuationToken = resp.nextContinuationToken;
      yield ListObjectsResult(
        objects: resp.contents!,
        prefixes: resp.commonPrefixes.map((e) => e.prefix!).toList(),
      );
    } while (isTruncated!);
  }

  /// Returns all [S3Object]s in a bucket. This is a shortcut for [listObjectsV2].
  /// Use [listObjects] to list buckets with a large number of objects.
  /// This uses ListObjectsV2 in the S3 API. For backward compatibility, use
  /// [listAllObjects] instead.
  Future<ListObjectsResult> listAllObjectsV2(
    String bucket, {
    String prefix = '',
    bool recursive = false,
  }) async {
    final chunks = listObjects(bucket, prefix: prefix, recursive: recursive);
    final objects = <S3Object>[];
    final prefixes = <String>[];
    await for (final chunk in chunks) {
      objects.addAll(chunk.objects);
      prefixes.addAll(chunk.prefixes);
    }
    return ListObjectsResult(objects: objects, prefixes: prefixes);
  }

  /// listObjectsV2Query - (List Objects V2) - List some or all (up to 1000) of the objects in a bucket.
  Future<ListObjectsV2Output> listObjectsV2Query(
    String bucket,
    String prefix,
    String? continuationToken,
    String delimiter,
    int? maxKeys,
    String? startAfter,
  ) async {
    MinioInvalidBucketNameError.check(bucket);
    MinioInvalidPrefixError.check(prefix);

    final queries = <String, PlainObject?>{};
    queries['prefix'] = prefix;
    queries['delimiter'] = delimiter;
    queries['list-type'] = '2';

    if (continuationToken != null) {
      queries['continuation-token'] = continuationToken;
    }

    if (startAfter != null) {
      queries['start-after'] = startAfter;
    }

    if (maxKeys != null) {
      maxKeys = maxKeys >= 1000 ? 1000 : maxKeys;
      queries['max-keys'] = maxKeys.toString();
    }

    final resp = await _client.request(
      method: 'GET',
      bucket: bucket,
      queries: queries,
    );

    validate(resp);

    final node = xml.XmlDocument.parse(resp.body);
    final isTruncated = getNodeProp(node.rootElement, 'IsTruncated')!.innerText;
    final nextContinuationToken = getNodeProp(
      node.rootElement,
      'NextContinuationToken',
    )?.innerText;
    final objs = node
        .findAllElements('Contents')
        .map((c) => S3ObjectXml.fromXml(c));
    final prefixes = node
        .findAllElements('CommonPrefixes')
        .map((c) => CommonPrefixXml.fromXml(c));

    return ListObjectsV2Output()
      ..contents = objs.toList()
      ..commonPrefixes = prefixes.toList()
      ..isTruncated = isTruncated.toLowerCase() == 'true'
      ..nextContinuationToken = nextContinuationToken;
  }

  /// Remove all the objects residing in the objectsList.
  Future<void> removeObjects(String bucket, List<String> objects) async {
    MinioInvalidBucketNameError.check(bucket);

    final bunches = groupList(objects, 1000);

    for (var bunch in bunches) {
      final payload = Delete.fromTrusted(
        objects: bunch
            .map(
              (key) => ObjectIdentifier.fromTrusted(key: key, versionId: null),
            )
            .toList(),
        quiet: true,
      ).toXml().toString();

      final headers = {'Content-MD5': md5Base64(payload)};

      await _client.request(
        method: 'POST',
        bucket: bucket,
        resource: 'delete',
        headers: headers,
        payload: payload,
      );
    }
  }

  /// Removes every object whose name starts with [prefix].
  ///
  /// This is how a "folder" is deleted on a server that has no folders: the
  /// objects under the prefix are removed (upstream issue #99).
  Future<void> removeObjectsByPrefix(String bucket, String prefix) async {
    MinioInvalidBucketNameError.check(bucket);

    final objects = <String>[];
    await for (final chunk in listObjects(
      bucket,
      prefix: prefix,
      recursive: true,
    )) {
      for (final object in chunk.objects) {
        final key = object.key;
        if (key != null) objects.add(key);
      }
    }

    if (objects.isEmpty) return;

    await removeObjects(bucket, objects);
  }
}
