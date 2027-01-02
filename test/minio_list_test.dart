import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:zuraffa_minio/src/minio.dart';

/// A [MinioUpstream] whose HTTP layer is [MockClient], so the emitted request
/// can be inspected without a server.
MinioUpstream _mockClient(
  Future<http.Response> Function(http.Request request) handler, {
  String endPoint = '127.0.0.1',
  int port = 9000,
  bool useSSL = false,
  String region = 'us-east-1',
}) => MinioUpstream(
  endPoint: endPoint,
  port: port,
  useSSL: useSSL,
  accessKey: 'accesskey',
  secretKey: 'secretkey',
  region: region,
  httpClient: MockClient(handler),
);

/// A minimal, namespace-free `ListBucketResult` that both the V1
/// ([listObjectsQuery]) and V2 ([listObjectsV2Query]) parsers accept.
const String _listBucketResultXml = '''
<?xml version="1.0" encoding="UTF-8"?>
<ListBucketResult>
  <IsTruncated>false</IsTruncated>
  <Contents>
    <Key>obj1.txt</Key>
    <Size>10</Size>
  </Contents>
  <Contents>
    <Key>obj2.txt</Key>
    <Size>20</Size>
  </Contents>
</ListBucketResult>
''';

http.Response _ok() => http.Response(_listBucketResultXml, 200);

void main() {
  group('issue #64 - listAllObjectsV2 must use ListObjects V2', () {
    test(
      '#64 listAllObjectsV2 sends list-type=2 and returns the objects',
      () async {
        http.Request? captured;
        final minio = _mockClient((request) async {
          captured = request;
          return _ok();
        });

        final result = await minio.listAllObjectsV2('bucket');
        final req = captured!;

        // The discriminating assertion: the wire format must be V2.
        expect(
          req.url.queryParameters['list-type'],
          '2',
          reason:
              'listAllObjectsV2 must delegate to listObjectsV2 '
              '(list-type=2), not listObjects (V1)',
        );
        // V1 paginates with `marker`; V2 with `continuation-token`.
        expect(req.url.queryParameters['marker'], isNull);
        expect(
          req.url.queryParameters['continuation-token'],
          isNull,
          reason: 'first page carries no continuation token',
        );

        // Positive control: the objects still come back.
        expect(result.objects.map((o) => o.key), ['obj1.txt', 'obj2.txt']);
        expect(result.objects.map((o) => o.size), [10, 20]);
        expect(result.prefixes, isEmpty);
      },
    );

    test('#64 listAllObjectsV2 passes prefix through and still sends '
        'list-type=2', () async {
      http.Request? captured;
      final minio = _mockClient((request) async {
        captured = request;
        return _ok();
      });

      await minio.listAllObjectsV2('bucket', prefix: 'logs/');
      final req = captured!;

      expect(req.url.queryParameters['list-type'], '2');
      expect(req.url.queryParameters['prefix'], 'logs/');
    });
  });
}
