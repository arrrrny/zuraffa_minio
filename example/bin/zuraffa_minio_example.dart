/// Offline, deterministic, self-verifying example covering `EXAMPLE_PLAN.md`
/// (`REQ-01` .. `REQ-11`) for `package:zuraffa_minio`.
///
/// Run from `example/`:
/// ```sh
/// dart pub get
/// dart format --output=none --set-exit-if-changed .
/// dart analyze --fatal-infos
/// dart run
/// ```
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:xml/xml.dart' as xml;
import 'package:zuraffa_minio/artifacts.dart';
import 'package:zuraffa_minio/io.dart';
import 'package:zuraffa_minio/minio.dart';
import 'package:zuraffa_minio/models.dart';
import 'package:zuraffa_minio_example/barrel_parity_check.dart';
import 'package:zuraffa_minio_example/mock_s3_server.dart';
import 'package:zuraffa_minio_example/model_checks.dart';
import 'package:zuraffa_minio_example/runner.dart';

Future<void> main() async {
  final runner = CheckRunner();
  final server = await MockS3Server.start();
  try {
    await _runReq01(runner, server);
    await _runReq02(runner, server);
    await _runReq03(runner, server);
    await _runReq04(runner, server);
    await _runReq05(runner, server);
    await _runReq06(runner, server);
    runReq07(runner);
    runReq08(runner);
    runReq09(runner);
    runReq10(runner);
    verifyDefaultBarrelParity();
    runner.pass('REQ-11', 'Default barrel parity & S3Object hide-rule probe');
    runner.finish();
  } finally {
    await server.close();
  }
}

Minio _clientFor(
  MockS3Server server, {
  MinioCancellationToken? cancellationToken,
}) => unwrap(
  Minio.create(
    endPoint: server.host,
    port: server.port,
    accessKey: 'demo-key',
    secretKey: 'demo-secret',
    useSSL: false,
    region: 'us-east-1',
    cancellationToken: cancellationToken,
  ),
  'Minio.create',
);

/// REQ-01: Client factory, dynamic credential renewal, and validation errors.
Future<void> _runReq01(CheckRunner runner, MockS3Server server) async {
  final staticClient = _clientFor(server);
  // Confirm deprecated typedef still aliases Minio.
  // ignore: deprecated_member_use -- REQ-01 verifies deprecated MinioResultClient alias.
  final MinioResultClient aliased = staticClient;
  expect(identical(aliased, staticClient), 'MinioResultClient aliases Minio');

  // Dynamic credential provider renewal.
  var calls = 0;
  final rotatingClient = unwrap(
    Minio.withCredentialsProvider(
      endPoint: server.host,
      port: server.port,
      useSSL: false,
      region: 'us-east-1',
      credentialsTtl: Duration.zero,
      credentialsProvider: () async {
        calls++;
        return MinioCredentials(
          accessKey: 'key-$calls',
          secretKey: 'secret-$calls',
          sessionToken: 'tok-$calls',
        );
      },
    ),
    'Minio.withCredentialsProvider',
  );
  server.clearRequests();
  unwrap(await rotatingClient.listBuckets(), 'listBuckets #1');
  final firstAuth = server.requests.last.headers['authorization'] ?? '';
  final firstTok = server.requests.last.headers['x-amz-security-token'];
  unwrap(await rotatingClient.refreshCredentials(), 'refreshCredentials');
  final creds = unwrap(
    await rotatingClient.resolveCredentials(),
    'resolveCredentials',
  );
  expect(calls >= 2, 'credentialsProvider invoked on renewal (calls=$calls)');
  expectEq(firstTok, 'tok-1', 'first x-amz-security-token');
  expect(firstAuth.contains('key-1/'), 'first signature uses key-1');
  expect(creds.accessKey.startsWith('key-'), 'renewed credentials populated');

  // Validation error factory mapping (never uncaught throws).
  expectErr(
    Minio.create(endPoint: '', accessKey: 'a', secretKey: 'b', useSSL: false),
    'empty endpoint',
  );
  expectErr(
    Minio.create(
      endPoint: '127.0.0.1',
      port: 70000,
      accessKey: 'a',
      secretKey: 'b',
      useSSL: false,
    ),
    'port 70000',
  );
  expectErr(
    Minio.create(
      endPoint: '127.0.0.1',
      port: -1,
      accessKey: 'a',
      secretKey: 'b',
      useSSL: false,
    ),
    'port -1',
  );
  expectErr(
    Minio.create(
      endPoint: '::1',
      accessKey: 'a',
      secretKey: 'b',
      useSSL: false,
    ),
    'IPv6 endpoint',
  );
  expectErr(await staticClient.makeBucket('AB'), 'invalid bucket name');
  expectErr(await staticClient.statObject('valid-bucket', ''), 'empty object');
  expectErr(
    await staticClient.presignedGetObject('valid-bucket', 'k', expires: -5),
    'negative expires',
  );
  expectErr(
    await staticClient.listObjectsQuery(
      'valid-bucket',
      'p' * 1025,
      null,
      '',
      1,
    ),
    'oversized prefix',
  );

  // All 12 validation/config error types construct cleanly.
  final errors = <MinioError>[
    MinioAnonymousRequestError('anon'),
    MinioInvalidArgumentError('arg'),
    MinioInvalidPortError('port'),
    MinioInvalidEndpointError('endpoint'),
    MinioInvalidBucketNameError('bucket'),
    MinioInvalidObjectNameError('object'),
    MinioAccessKeyRequiredError('ak'),
    MinioSecretKeyRequiredError('sk'),
    MinioExpiresParamError('expires'),
    MinioInvalidDateError('date'),
    MinioInvalidPrefixError('prefix'),
    MinioInvalidBucketPolicyError('policy'),
  ];
  expectEq(errors.length, 12, '12 validation error classes');

  staticClient.close();
  rotatingClient.close();
  runner.pass(
    'REQ-01',
    'Client factory, credential renewal & 12 validation errors',
  );
}

/// REQ-02: Bucket/object lifecycle, streams, cancellation & error probes.
Future<void> _runReq02(CheckRunner runner, MockS3Server server) async {
  final minio = _clientFor(server);
  const bucket = 'example-bucket';
  const key = 'docs/hello.txt';
  final payload = Uint8List.fromList(utf8.encode('hello zuraffa_minio v8!'));

  // Bucket lifecycle.
  expectEq(unwrap(await minio.bucketExists(bucket)), false, 'bucket absent');
  unwrap(await minio.makeBucket(bucket), 'makeBucket');
  expectEq(unwrap(await minio.bucketExists(bucket)), true, 'bucket exists');
  final buckets = unwrap(await minio.listBuckets(), 'listBuckets');
  expect(buckets.any((b) => b.name == bucket), 'bucket listed');
  expectEq(unwrap(await minio.getBucketRegion(bucket)), 'us-east-1', 'region');
  unwrap(
    await minio.setBucketPolicy(bucket, {'Version': '2012-10-17'}),
    'setBucketPolicy',
  );
  final policy = unwrap(await minio.getBucketPolicy(bucket), 'getBucketPolicy');
  expectEq(policy?['Version'], '2012-10-17', 'policy round-trip');

  // Put / Stat / Get / PartialGet.
  final progress = <int>[];
  final etag = unwrap(
    await minio.putObject(
      bucket,
      key,
      Stream<Uint8List>.value(payload),
      size: payload.length,
      metadata: {'content-type': 'text/plain', 'author': 'example'},
      onProgress: progress.add,
    ),
    'putObject',
  );
  expect(etag.isNotEmpty, 'putObject returned etag');
  expect(progress.isNotEmpty, 'putObject reported progress');

  final stat = unwrap(await minio.statObject(bucket, key), 'statObject');
  expectEq(stat.size, payload.length, 'stat size');
  expectEq(stat.etag, etag, 'stat etag');

  final MinioByteStream stream = unwrap(
    await minio.getObject(bucket, key),
    'getObject',
  );
  expectBytesEq(await collectBytes(stream), payload, 'getObject bytes');

  final partial = unwrap(
    await minio.getPartialObject(bucket, key, 0, 5),
    'getPartialObject',
  );
  expectBytesEq(
    await collectBytes(partial),
    utf8.encode('hello'),
    'getPartialObject bytes',
  );

  // Listing (V1 + V2).
  final allV1 = unwrap(
    await minio.listAllObjects(bucket, recursive: true),
    'listAllObjects',
  );
  expect(allV1.objects.any((o) => o.key == key), 'listAllObjects finds key');

  final q1 = unwrap(
    await minio.listObjectsQuery(bucket, '', null, '/', 100),
    'listObjectsQuery',
  );
  expectEq(q1.isTruncated, false, 'listObjectsQuery truncated');
  expectEq(q1.commonPrefixes.first.prefix, 'docs/', 'common prefix');

  server.clearRequests();
  final allV2 = unwrap(
    await minio.listAllObjectsV2(bucket, recursive: true),
    'listAllObjectsV2',
  );
  expect(allV2.objects.any((o) => o.key == key), 'listAllObjectsV2 finds key');
  // WORKAROUND(list-all-objects-v2-calls-v1): https://github.com/arrrrny/zuraffa_minio/issues/64 — .workarounds/list-all-objects-v2-calls-v1/workaround.md
  final allV2UsedListType2 = server.requests.any(
    (r) => r.uri.queryParameters['list-type'] == '2',
  );
  if (!allV2UsedListType2) {
    print(
      '  [note] listAllObjectsV2 omitted list-type=2 (arrrrny/zuraffa_minio#64)',
    );
  }
  server.clearRequests();
  await for (final chunk in minio.listObjectsV2(bucket, recursive: true)) {
    expect(
      unwrap(chunk, 'listObjectsV2').objects.any((o) => o.key == key),
      'listObjectsV2 stream finds key',
    );
  }
  expect(
    server.requests.any((r) => r.uri.queryParameters['list-type'] == '2'),
    'listObjectsV2 sends list-type=2',
  );

  final q2 = unwrap(
    await minio.listObjectsV2Query(bucket, '', null, '', 100, null),
    'listObjectsV2Query',
  );
  expectEq(q2.contents?.first.key, key, 'listObjectsV2Query finds key');

  // Copy with CopyConditions.
  final conditions = CopyConditions()
    ..setMatchETag('"$etag"')
    ..setUnmodified(DateTime.utc(2020, 1, 1));
  final copied = unwrap(
    await minio.copyObject(bucket, 'docs/copy.txt', '$bucket/$key', conditions),
    'copyObject',
  );
  expect((copied.eTag ?? '').isNotEmpty, 'copyObject etag');

  // S3 copy semantics invert the date preconditions vs HTTP GET: a past
  // if-modified-since fails on a fresh source, and a mismatched If-Match
  // must 412 — the positive alone proved nothing about enforcement.
  expectErr(
    await minio.copyObject(
      bucket,
      'docs/copy-neg-etag.txt',
      '$bucket/$key',
      CopyConditions()..setMatchETag('"wrong-etag"'),
    ),
    'copy with mismatched If-Match fails (412)',
  );
  expectErr(
    await minio.copyObject(
      bucket,
      'docs/copy-neg-modified.txt',
      '$bucket/$key',
      CopyConditions()..setModified(DateTime.utc(2020, 1, 1)),
    ),
    'copy with stale if-modified-since fails (412)',
  );

  // Presigned URLs & PostPolicy.
  final url = unwrap(await minio.objectUrl(bucket, key), 'objectUrl');
  expect(url.contains('/$bucket/$key'), 'objectUrl path');
  final signedGet = unwrap(
    await minio.presignedGetObject(bucket, key, expires: 60),
    'presignedGetObject',
  );
  expect(signedGet.contains('X-Amz-Signature='), 'presignedGetObject signed');

  final postPolicy = PostPolicy()
    ..setBucket(bucket)
    ..setKey('docs/post.txt')
    ..setContentType('text/plain')
    ..setContentLengthRange(1, 1024);
  final postResult = unwrap(
    await minio.presignedPostPolicy(postPolicy),
    'presignedPostPolicy',
  );
  expect((postResult.postURL ?? '').isNotEmpty, 'postURL present');
  final expStr = postPolicy.policy['expiration'] as String;
  final exp = DateTime.parse(expStr);
  // WORKAROUND(post-policy-default-expiration): https://github.com/arrrrny/zuraffa_minio/issues/65 — .workarounds/post-policy-default-expiration/workaround.md
  if (!exp.isAfter(DateTime.now().toUtc().add(const Duration(days: 6)))) {
    print(
      '  [note] presignedPostPolicy default expiration was $expStr (arrrrny/zuraffa_minio#65)',
    );
  }
  final explicitExp = DateTime.now().toUtc().add(const Duration(days: 7));
  final explicitPolicy = PostPolicy()
    ..setBucket(bucket)
    ..setKey('docs/post-explicit.txt')
    ..setExpires(explicitExp);
  final explicitResult = unwrap(
    await minio.presignedPostPolicy(explicitPolicy),
    'presignedPostPolicy (explicit expires)',
  );
  expect(
    explicitResult.formData?['x-amz-signature']?.isNotEmpty ?? false,
    'explicit postPolicy signed',
  );

  // Cancellation via ZfaContext (using already-expired deadline; no extra
  // zuraffa_core dep needed) and MinioCancellationToken.
  final abortedCtx = ZfaContext.root(
    deadline: DateTime.now().toUtc().subtract(const Duration(seconds: 1)),
  );
  final ctxErr = expectErr(
    await minio.statObject(bucket, key, context: abortedCtx),
    'expired ZfaContext deadline',
  );
  expect(
    ctxErr.message.isNotEmpty,
    'ZfaContext returns typed failure: $ctxErr',
  );

  final token = MinioCancellationToken()..cancel();
  final cancelledClient = _clientFor(server, cancellationToken: token);
  expectErr(
    await cancelledClient.listBuckets(),
    'cancelled MinioCancellationToken',
  );
  cancelledClient.close();

  // Error class constructors & malformed XML / S3 error mapping probes.
  expect(MinioIncorrectSizeError('size').toString().contains('size'), 'err');
  expect(MinioInvalidXMLError('xml').toString().contains('xml'), 'err');
  expect(MinioS3Error('s3').toString().contains('s3'), 'err');
  expect(MinioRequestCancelledError('c').toString().contains('c'), 'err');

  server.overrideHandler = (req) async {
    req.response.statusCode = 500;
    req.response.write('<not-valid-xml');
    await req.response.close();
    return true;
  };
  final badXmlFailure = expectErr(
    await minio.listBuckets(),
    'malformed XML on listBuckets',
  );
  expect(
    badXmlFailure.code != null,
    'malformed XML yields typed AppFailure: $badXmlFailure',
  );

  // Probe: S3 XML error without <?xml declaration on validate().
  server.overrideHandler = (req) async {
    req.response.statusCode = 403;
    req.response.write(
      '<Error><Code>AccessDenied</Code><Message>Denied without prolog</Message></Error>',
    );
    await req.response.close();
    return true;
  };
  final noPrologFailure = expectErr(
    await minio.listBuckets(),
    'S3 error XML without prolog',
  );
  // WORKAROUND(validate-xml-without-prolog): https://github.com/arrrrny/zuraffa_minio/issues/66 — .workarounds/validate-xml-without-prolog/workaround.md
  if (!noPrologFailure.message.contains('Denied without prolog')) {
    print(
      '  [note] validate() dropped <Error> XML without prolog -> "${noPrologFailure.message}" (arrrrny/zuraffa_minio#66)',
    );
  }
  server.overrideHandler = (req) async {
    req.response.statusCode = 403;
    req.response.write(
      '<?xml version="1.0" encoding="UTF-8"?>'
      '<Error><Code>AccessDenied</Code><Message>Denied with prolog</Message></Error>',
    );
    await req.response.close();
    return true;
  };
  final withPrologFailure = expectErr(
    await minio.listBuckets(),
    'S3 error XML with prolog',
  );
  expect(
    withPrologFailure.message.contains('Denied with prolog'),
    'validate() parses S3 <Error> XML with <?xml prolog',
  );
  server.overrideHandler = null;

  // Remove object & removeObjectsByPrefix.
  unwrap(await minio.removeObject(bucket, key), 'removeObject');
  unwrap(await minio.removeObjectsByPrefix(bucket, 'docs/'), 'removeByPrefix');
  final after = unwrap(
    await minio.listAllObjects(bucket, recursive: true),
    'list after remove',
  );
  expect(after.objects.isEmpty, 'bucket empty after remove');
  unwrap(await minio.removeBucket(bucket), 'removeBucket');

  minio.close();
  runner.workaround(
    'REQ-02',
    'arrrrny/zuraffa_minio#64,#65,#66',
    'Bucket/object lifecycle, streams, cancellation & error mapping',
  );
}

/// REQ-03: Multipart upload, copy parts, initiator/owner & batch delete.
Future<void> _runReq03(CheckRunner runner, MockS3Server server) async {
  final minio = _clientFor(server);
  const bucket = 'mp-bucket';
  const key = 'large/file.bin';
  unwrap(await minio.makeBucket(bucket), 'makeBucket mp');

  // Active multipart flow: initiate -> upload 2 parts -> list uploads/parts -> complete.
  final uploadId = unwrap(
    await minio.initiateNewMultipartUpload(bucket, key, {
      'content-type': 'application/octet-stream',
    }),
    'initiateNewMultipartUpload',
  );
  final p1 = Uint8List.fromList(List<int>.filled(64, 1));
  final p2 = Uint8List.fromList(List<int>.filled(64, 2));
  final e1 = unwrap(
    await minio.uploadPart(bucket, key, uploadId, 1, p1),
    'uploadPart 1',
  );
  final e2 = unwrap(
    await minio.uploadPart(bucket, key, uploadId, 2, p2),
    'uploadPart 2',
  );
  final uploadsOut = unwrap(
    await minio.listIncompleteUploadsQuery(bucket, '', null, null, ''),
    'listIncompleteUploadsQuery',
  );
  expect(
    uploadsOut.uploads.any((u) => u.uploadId == uploadId),
    'listIncompleteUploadsQuery contains active uploadId',
  );
  final partsOut = unwrap(
    await minio.listPartsQuery(bucket, key, uploadId, null),
    'listPartsQuery',
  );
  expectEq(partsOut.parts.length, 2, 'listPartsQuery returns 2 parts');

  final streamedIncomplete = <IncompleteUpload>[];
  await for (final item in minio.listIncompleteUploads(bucket, '', true)) {
    streamedIncomplete.add(unwrap(item, 'listIncompleteUploads item'));
  }
  expectEq(streamedIncomplete.first.size, 128, 'incomplete upload total size');

  server.clearRequests();
  final finalEtag = unwrap(
    await minio.completeMultipartUpload(bucket, key, uploadId, [
      CompletedPart.fromTrusted(partNumber: 2, eTag: e2),
      CompletedPart.fromTrusted(partNumber: 1, eTag: e1),
    ]),
    'completeMultipartUpload',
  );
  expect(finalEtag.isNotEmpty, 'completeMultipartUpload etag');
  final completeReq = server.requests.firstWhere((r) => r.method == 'POST');
  final completeDoc = xml.XmlDocument.parse(utf8.decode(completeReq.body));
  final sentPartNums = completeDoc
      .findAllElements('PartNumber')
      .map((e) => int.parse(e.innerText))
      .toList();
  // WORKAROUND(complete-multipart-unsorted-parts): https://github.com/arrrrny/zuraffa_minio/issues/67 — .workarounds/complete-multipart-unsorted-parts/workaround.md
  if (!(sentPartNums.length == 2 &&
      sentPartNums[0] == 1 &&
      sentPartNums[1] == 2)) {
    print(
      '  [note] completeMultipartUpload sent unsorted PartNumbers $sentPartNums (arrrrny/zuraffa_minio#67)',
    );
  }
  final downloaded = await collectBytes(
    unwrap(await minio.getObject(bucket, key), 'getObject multipart'),
  );
  expectBytesEq(
    downloaded,
    sentPartNums[0] == 1 ? [...p1, ...p2] : [...p2, ...p1],
    'multipart assembled bytes',
  );

  // Abort path.
  unwrap(
    await minio.initiateNewMultipartUpload(bucket, 'aborted.bin', null),
    'initiate abortable upload',
  );
  unwrap(
    await minio.removeIncompleteUpload(bucket, 'aborted.bin'),
    'removeIncompleteUpload',
  );

  // XML round-trips for multipart, copy, initiator, owner, and batch delete models.
  final cmu = CompleteMultipartUpload([
    CompletedPart.fromTrusted(partNumber: 1, eTag: 'abc'),
  ]);
  expect(
    cmu.toXml().toString().contains('<PartNumber>1</PartNumber>'),
    'CompleteMultipartUpload.toXml',
  );
  final completedMp = CompletedMultipartUpload.fromTrusted(
    parts: CompletedPart.fromTrusted(partNumber: 1, eTag: 'abc'),
  );
  // WORKAROUND(completed-multipart-upload-to-xml-cast): https://github.com/arrrrny/zuraffa_minio/issues/68 — .workarounds/completed-multipart-upload-to-xml-cast/workaround.md
  try {
    completedMp.toXml();
  } on TypeError catch (error) {
    print(
      '  [note] CompletedMultipartUpload.toXml threw TypeError: $error (arrrrny/zuraffa_minio#68)',
    );
  }
  final parsedCompletedMp = CompletedMultipartUploadXml.fromXml(
    xml.XmlDocument.parse(
      '<CompletedMultipartUpload><Parts><ETag>abc</ETag><PartNumber>1</PartNumber></Parts></CompletedMultipartUpload>',
    ).rootElement,
  );
  expectEq(
    parsedCompletedMp.parts?.eTag,
    'abc',
    'CompletedMultipartUpload.fromXml round-trip',
  );
  final copyObj = CopyObjectResult.fromTrusted(
    eTag: 'e1',
    lastModified: DateTime.utc(2026, 1, 1),
  );
  expectEq(
    CopyObjectResultXml.fromXml(rootOf(copyObj.toXml())).eTag,
    'e1',
    'CopyObjectResult round-trip',
  );
  final copyPart = CopyPartResult.fromTrusted(
    eTag: 'p1',
    lastModified: DateTime.utc(2026, 1, 1),
  );
  expectEq(
    CopyPartResultXml.fromXml(rootOf(copyPart.toXml())).eTag,
    'p1',
    'CopyPartResult round-trip',
  );
  final initiator = Initiator.fromTrusted(iD: 'i1', displayName: 'Init');
  expectEq(
    InitiatorXml.fromXml(rootOf(initiator.toXml())).displayName,
    'Init',
    'Initiator round-trip',
  );
  final owner = Owner.fromTrusted(iD: 'o1', displayName: 'Own');
  expectEq(
    OwnerXml.fromXml(rootOf(owner.toXml())).iD,
    'o1',
    'Owner round-trip',
  );
  final del = Delete.fromTrusted(
    objects: [ObjectIdentifier.fromTrusted(key: 'a.txt', versionId: 'v1')],
    quiet: true,
  );
  expect(
    del.toXml().toString().contains('<Key>a.txt</Key>'),
    'Delete/ObjectIdentifier toXml',
  );
  final deletedObj = DeletedObject.fromTrusted(
    key: 'a.txt',
    versionId: 'v1',
    deleteMarker: true,
    deleteMarkerVersionId: 'dm1',
  );
  expectEq(
    DeletedObjectXml.fromXml(rootOf(deletedObj.toXml())).key,
    'a.txt',
    'DeletedObject round-trip',
  );
  final dm = DeleteMarkerEntry.fromTrusted(
    key: 'a.txt',
    versionId: 'v2',
    isLatest: true,
    lastModified: DateTime.utc(2026, 1, 1),
    owner: owner,
  );
  expectEq(
    DeleteMarkerEntryXml.fromXml(rootOf(dm.toXml())).versionId,
    'v2',
    'DeleteMarkerEntry round-trip',
  );

  // Batch delete over HTTP.
  unwrap(await minio.removeObjects(bucket, [key]), 'removeObjects');
  unwrap(await minio.removeBucket(bucket), 'removeBucket mp');
  minio.close();
  runner.workaround(
    'REQ-03',
    'arrrrny/zuraffa_minio#67,#68',
    'Multipart upload, copy parts & batch delete',
  );
}

/// REQ-04: Notification polling, event parsing & configuration models.
Future<void> _runReq04(CheckRunner runner, MockS3Server server) async {
  final minio = _clientFor(server);
  const bucket = 'notify-bucket';
  unwrap(await minio.makeBucket(bucket), 'makeBucket notify');

  final eventJson = jsonEncode({
    'Records': [
      {
        'eventName': 's3:ObjectCreated:Put',
        'eventTime': '2026-01-01T00:00:00.000Z',
        's3': {
          'object': {'key': 'dir/hello+world%201.txt', 'sequencer': '001'},
        },
      },
    ],
  });
  final parsed = parseNotificationRecords('\n$eventJson\n');
  expectEq(parsed.length, 1, 'parseNotificationRecords length');
  expectEq(
    eventKey(parsed.first),
    's3:ObjectCreated:Put/001',
    'eventKey extracts eventName/sequencer',
  );
  expect(
    parseNotificationRecords('   \n  ').isEmpty,
    'keep-alive whitespace yields empty records',
  );

  server.notificationChunks = ['\n', '$eventJson\n'];
  server.notificationHold = const Duration(milliseconds: 500);
  final poller = unwrap(
    await minio.listenBucketNotification(
      bucket,
      prefix: 'dir/',
      suffix: '.txt',
      events: ['s3:ObjectCreated:*'],
    ),
    'listenBucketNotification',
  );
  final received = await poller.stream.first.timeout(
    const Duration(seconds: 3),
  );
  expectEq(received['eventName'], 's3:ObjectCreated:Put', 'poller eventName');
  await poller.dispose();
  expectEq(poller.isStarted, false, 'poller stopped after dispose');

  // Notification configuration models & XML round-trips.
  final filter = NotificationConfigurationFilter.fromTrusted(
    key: S3KeyFilter.fromTrusted(
      filterRules: FilterRule.fromTrusted(name: 'prefix', value: 'uploads/'),
    ),
  );
  final config = NotificationConfiguration.fromTrusted(
    lambdaFunctionConfigurations: [
      LambdaFunctionConfiguration.fromTrusted(
        id: 'lambda-1',
        lambdaFunctionArn: 'arn:aws:lambda:us-east-1:123:function:fn',
        events: ['s3:ObjectCreated:*'],
        filter: filter,
      ),
    ],
    queueConfigurations: [
      QueueConfiguration.fromTrusted(
        id: 'q-1',
        queueArn: 'arn:aws:sqs:us-east-1:123:q',
        events: ['s3:ObjectCreated:*'],
        filter: filter,
      ),
    ],
    topicConfigurations: [
      TopicConfiguration.fromTrusted(
        id: 't-1',
        topicArn: 'arn:aws:sns:us-east-1:123:t',
        events: ['s3:ObjectCreated:*'],
        filter: filter,
      ),
    ],
  );
  unwrap(await minio.setBucketNotification(bucket, config), 'setNotification');
  final fetched = unwrap(
    await minio.getBucketNotification(bucket),
    'getNotification',
  );
  expectEq(
    fetched.queueConfigurations?.first.id,
    'q-1',
    'QueueConfiguration round-trip',
  );
  expectEq(
    fetched.topicConfigurations?.first.id,
    't-1',
    'TopicConfiguration round-trip',
  );
  expectEq(
    fetched.lambdaFunctionConfigurations?.first.id,
    'lambda-1',
    'LambdaFunctionConfiguration round-trip',
  );
  final deprecatedConfig = NotificationConfigurationDeprecated.fromTrusted(
    cloudFunctionConfiguration: CloudFunctionConfiguration.fromTrusted(
      id: 'cf-1',
      cloudFunction: 'arn:cf',
      event: 's3:ObjectCreated:*',
      invocationRole: 'role',
    ),
    queueConfiguration: QueueConfigurationDeprecated.fromTrusted(
      id: 'qd-1',
      queue: 'arn:q',
      event: 's3:ObjectCreated:*',
    ),
    topicConfiguration: TopicConfigurationDeprecated.fromTrusted(
      id: 'td-1',
      topic: 'arn:t',
      event: 's3:ObjectCreated:*',
    ),
  );
  expectEq(
    NotificationConfigurationDeprecatedXml.fromXml(
      rootOf(deprecatedConfig.toXml()),
    ).topicConfiguration?.id,
    'td-1',
    'NotificationConfigurationDeprecated round-trip',
  );
  unwrap(
    await minio.removeAllBucketNotification(bucket),
    'removeAllBucketNotification',
  );
  unwrap(await minio.removeBucket(bucket), 'removeBucket notify');
  minio.close();
  runner.pass('REQ-04', 'Notification polling, event parsing & config models');
}

/// REQ-05: `dart:io` file transfer extensions & custom TLS HTTP client.
Future<void> _runReq05(CheckRunner runner, MockS3Server server) async {
  final tmp = Directory.systemTemp.createTempSync('zuraffa_minio_ex_');
  final minio = _clientFor(server);
  final tlsDefault = createTlsHttpClient();
  final tlsInsecure = createTlsHttpClient(allowInvalidCertificates: true);
  try {
    const bucket = 'io-bucket';
    unwrap(await minio.makeBucket(bucket), 'makeBucket io');

    final src = File('${tmp.path}/source.bin');
    final dst = File('${tmp.path}/downloaded.bin');
    final bytes = Uint8List.fromList(List<int>.generate(2048, (i) => i % 251));
    await src.writeAsBytes(bytes);

    final progress = <int>[];
    final etag = unwrap(
      await minio.fPutObject(
        bucket,
        'files/source.bin',
        src.path,
        metadata: {'origin': 'example'},
        onProgress: progress.add,
      ),
      'fPutObject',
    );
    expect(etag.isNotEmpty, 'fPutObject etag');
    expect(progress.isNotEmpty, 'fPutObject progress');

    unwrap(
      await minio.fGetObject(bucket, 'files/source.bin', dst.path),
      'fGetObject',
    );
    expectBytesEq(await dst.readAsBytes(), bytes, 'fGetObject byte parity');

    final cancelled = ZfaContext.root(
      deadline: DateTime.now().toUtc().subtract(const Duration(seconds: 1)),
    );
    final blockedPath = '${tmp.path}/should-not-exist.bin';
    expectErr(
      await minio.fGetObject(
        bucket,
        'files/source.bin',
        blockedPath,
        context: cancelled,
      ),
      'fGetObject cancelled',
    );
    expect(!File(blockedPath).existsSync(), 'cancelled fGetObject no write');

    unwrap(await minio.removeObject(bucket, 'files/source.bin'), 'rm io obj');
    unwrap(await minio.removeBucket(bucket), 'rm io bucket');
  } finally {
    tlsDefault.close();
    tlsInsecure.close();
    minio.close();
    if (tmp.existsSync()) tmp.deleteSync(recursive: true);
  }
  runner.pass('REQ-05', 'dart:io helpers (MinioX) & createTlsHttpClient');
}

/// REQ-06: Typed v8 artifact store, retention, wire codec & retry classifier.
Future<void> _runReq06(CheckRunner runner, MockS3Server server) async {
  final minio = _clientFor(server);
  const bucket = 'artifacts-bucket';
  unwrap(await minio.makeBucket(bucket), 'makeBucket artifacts');

  final backend = MinioBackend(minio);
  final store = MinioArtifactStore(
    backend: backend,
    bucket: bucket,
    maxAttempts: 2,
    retryDelay: Duration.zero,
  );
  final raw = Uint8List.fromList(utf8.encode('<html><body>ok</body></html>'));
  final key = ArtifactStore.contentAddressedKey('raw/', raw);
  final retention = ArtifactRetention.fromTrusted(
    retainUntil: DateTime.utc(2027, 6, 1),
    policy: 'standard-30d',
  );
  final ref = unwrap(
    await store.putBytes(
      key,
      raw,
      contentType: 'text/html',
      retention: retention,
    ),
    'store.putBytes',
  );
  expectEq(ref.key, key, 'artifact ref key');
  expectEq(ref.size, raw.length, 'artifact ref size');
  expect(ref.sha256 != null && ref.sha256!.length == 64, 'sha256 hex');

  // Wire round-trip & metadata-only contract.
  final wire = ref.toJsonMap();
  expect(!wire.toString().contains('<html>'), 'wire excludes raw payload');
  final encoded = artifactReferenceToJsonString(ref);
  final decoded = unwrap(
    artifactReferenceFromWire(jsonDecode(encoded) as Map<String, Object?>),
    'artifactReferenceFromWire',
  );
  expectEq(decoded, ref, 'ArtifactReference lossless round-trip');
  final badWire = artifactReferenceFromWire(<String, Object?>{'key': 123});
  expectErr(badWire, 'strict wire decode rejects bad payload');
  final meta = retention.toMetadata();
  expectEq(
    artifactRetentionFromMetadata(meta),
    retention,
    'ArtifactRetention metadata round-trip',
  );
  expect(
    artifactRetentionFromMetadata(const <String, String?>{}) == null,
    'empty retention metadata returns null',
  );

  expectEq(unwrap(await store.exists(key), 'exists'), true, 'artifact exists');
  expectEq(
    unwrap(await store.contentType(key), 'contentType'),
    'text/html',
    'artifact contentType',
  );
  expectBytesEq(
    unwrap(await store.getBytes(key), 'getBytes') ?? const [],
    raw,
    'artifact getBytes parity',
  );
  final listed = unwrap(await store.list(prefix: 'raw/'), 'list');
  expect(listed.contains(key), 'artifact list includes key');
  expect(
    unwrap(await store.stat('raw/missing'), 'stat missing') == null,
    'stat missing returns null',
  );
  expect(
    unwrap(await store.getBytes('raw/missing'), 'getBytes missing') == null,
    'getBytes missing returns null',
  );
  unwrap(await store.delete(key), 'delete');
  expectEq(
    unwrap(await store.exists(key), 'exists after delete'),
    false,
    'gone',
  );

  // Retry classifier & failure mapping.
  expectEq(
    defaultArtifactRetryClassifier(const ArtifactCancelledException('k')),
    ArtifactRetryClass.none,
    'cancelled -> none',
  );
  expectEq(
    defaultArtifactRetryClassifier(const ArtifactRetryableException('503')),
    ArtifactRetryClass.transient,
    'retryable -> transient',
  );
  expectEq(
    defaultArtifactRetryClassifier(const ArtifactNotFoundException('k')),
    ArtifactRetryClass.fatal,
    'notFound -> fatal',
  );
  expectEq(
    defaultArtifactRetryClassifier(const ArtifactFatalException('400')),
    ArtifactRetryClass.fatal,
    'fatal -> fatal',
  );
  final mapped = artifactFailure(const ArtifactRetryableException('boom', 'k'));
  expect(mapped.code == 'artifact.retryable', 'artifactFailure code');
  expect(
    ArtifactFailureException(AppFailure.storage(message: 's'))
        .toString()
        .contains('ArtifactFailureException'),
    'ArtifactFailureException.toString',
  );
  final okZorphy = unwrap(
    zorphyResult(ArtifactReference.fromWire(wire)),
    'zorphyResult',
  );
  expectEq(okZorphy.key, key, 'zorphyResult ok');

  // Custom fake MinioArtifactBackend exercising transient retry.
  var attempts = 0;
  final flaky = _FlakyArtifactBackend(() {
    attempts++;
    if (attempts == 1) throw const ArtifactRetryableException('transient', 'k');
  });
  final flakyStore = MinioArtifactStore(
    backend: flaky,
    bucket: bucket,
    maxAttempts: 2,
    retryDelay: Duration.zero,
  );
  unwrap(
    await flakyStore.putBytes('k', Uint8List.fromList([1, 2, 3])),
    'flaky retry succeeds on attempt 2',
  );
  expectEq(attempts, 2, 'retry attempted twice');

  unwrap(await minio.removeBucket(bucket), 'removeBucket artifacts');
  minio.close();
  runner.pass('REQ-06', 'Typed v8 ArtifactStore, retention & retry classifier');
}

class _FlakyArtifactBackend implements MinioArtifactBackend {
  _FlakyArtifactBackend(this._beforePut);
  final void Function() _beforePut;

  @override
  Stream<Uint8List> getObject(String bucket, String object) =>
      const Stream.empty();

  @override
  Future<List<String>> listObjects(String bucket, {String? prefix}) async => [];

  @override
  Future<String> putObject(
    String bucket,
    String object,
    Stream<Uint8List> data, {
    int? size,
    Map<String, String>? metadata,
  }) async {
    _beforePut();
    await data.drain<void>();
    return 'fake-etag';
  }

  @override
  Future<void> removeObject(String bucket, String object) async {}

  @override
  Future<StatObjectResult> statObject(String bucket, String object) async =>
      throw const ArtifactNotFoundException('missing');
}
