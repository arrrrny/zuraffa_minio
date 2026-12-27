import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:test/test.dart';
import 'package:zuraffa_minio/src/minio_client.dart';
import 'package:zuraffa_minio/src/minio_errors.dart';
import 'package:zuraffa_minio/src/minio_helpers.dart';

Uint8List _bytes(String s) => Uint8List.fromList(utf8.encode(s));

MinioResponse _s3Error(String body, String reason) =>
    MinioResponse.bytes(_bytes(body), 403, reasonPhrase: reason);

http.StreamedResponse _streamedS3Error(String body, String reason) {
  final bytes = _bytes(body);
  return http.StreamedResponse(
    Stream<List<int>>.value(bytes),
    403,
    contentLength: bytes.length,
    reasonPhrase: reason,
  );
}

void main() {
  group('helpers', () {
    test('should validate for s3 endpoint', () {
      expect(isValidEndpoint('s3.amazonaws.com'), isTrue);
    });
    test('should validate for s3 china', () {
      expect(isValidEndpoint('s3.cn-north-1.amazonaws.com.cn'), isTrue);
    });
    test('should validate for us-west-2', () {
      expect(isValidEndpoint('s3-us-west-2.amazonaws.com'), isTrue);
    });
    test('should fail for invalid endpoint characters', () {
      expect(isValidEndpoint('111.#2.11'), isFalse);
    });
    test('should validate for valid ip', () {
      expect(isValidIPv4('1.1.1.1'), isTrue);
    });
    test('should fail for invalid ip', () {
      expect(isValidIPv4('1.1.1'), isFalse);
    });
    test('should make date short', () {
      final date = DateTime.parse('2012-12-03T17:25:36.331Z');
      expect(makeDateShort(date), '20121203');
    });
    test('should make date long', () {
      final date = DateTime.parse('2017-08-11T17:26:34.935Z');
      expect(makeDateLong(date), '20170811T172634Z');
    });
  });

  group('validate() parses S3 <Error> XML (issue #66)', () {
    test('parses <Error> XML with a <?xml prolog', () {
      final resp = _s3Error(
        '<?xml version="1.0" encoding="UTF-8"?>'
            '<Error><Code>AccessDenied</Code><Message>Denied with prolog</Message></Error>',
        'Forbidden',
      );
      expect(
        () => validate(resp),
        throwsA(
          isA<MinioS3Error>()
              .having((e) => e.message, 'message', 'Denied with prolog')
              .having((e) => e.error?.code, 'code', 'AccessDenied'),
        ),
      );
    });

    test('parses <Error> XML without a <?xml prolog (issue #66)', () {
      final resp = _s3Error(
        '<Error><Code>AccessDenied</Code>'
            '<Message>Denied without prolog</Message></Error>',
        'Forbidden',
      );
      expect(
        () => validate(resp),
        throwsA(
          isA<MinioS3Error>()
              .having((e) => e.message, 'message', 'Denied without prolog')
              .having((e) => e.error?.code, 'code', 'AccessDenied'),
        ),
      );
    });

    test('parses <Error> XML with leading whitespace before the prolog (issue #66)', () {
      final resp = _s3Error(
        '  \n\t<?xml version="1.0"?>'
            '<Error><Code>AccessDenied</Code>'
            '<Message>Denied with whitespace</Message></Error>',
        'Forbidden',
      );
      expect(
        () => validate(resp),
        throwsA(
          isA<MinioS3Error>().having(
            (e) => e.message,
            'message',
            'Denied with whitespace',
          ),
        ),
      );
    });

    test('falls back to the reason phrase on malformed XML instead of leaking XmlException (issue #66)', () {
      final resp = _s3Error(
        '<?xml version="1.0"?><Error><Code>AccessDenied</Code>',
        'Forbidden',
      );
      expect(
        () => validate(resp),
        throwsA(
          isA<MinioS3Error>().having((e) => e.message, 'message', 'Forbidden'),
        ),
      );
    });
  });

  group('validateStreamed() handles malformed XML (issue #66)', () {
    test(
      'throws MinioInvalidXMLError, not a raw XmlException, on malformed XML',
      () async {
        final resp = _streamedS3Error(
          '<?xml version="1.0"?><Error><Code>AccessDenied</Code>',
          'Forbidden',
        );
        await expectLater(
          () => validateStreamed(resp),
          throwsA(isA<MinioInvalidXMLError>()),
        );
      },
    );

    test('parses <Error> XML without a <?xml prolog', () async {
      final resp = _streamedS3Error(
        '<Error><Code>AccessDenied</Code>'
            '<Message>Denied without prolog</Message></Error>',
        'Forbidden',
      );
      await expectLater(
        () => validateStreamed(resp),
        throwsA(
          isA<MinioS3Error>().having(
            (e) => e.message,
            'message',
            'Denied without prolog',
          ),
        ),
      );
    });

    test(
      'degrades to the reason phrase with a null error on a non-XML body',
      () async {
        final resp = _streamedS3Error('not xml', 'Forbidden');
        await expectLater(
          () => validateStreamed(resp),
          throwsA(
            isA<MinioS3Error>()
                .having((e) => e.message, 'message', 'Forbidden')
                .having((e) => e.error, 'error', isNull),
          ),
        );
      },
    );
  });
}
