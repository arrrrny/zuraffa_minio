import 'package:test/test.dart';
import 'package:xml/xml.dart';
import 'package:zuraffa_minio/models.dart';

/// The root element of a model's own document.
XmlElement rootOf(XmlNode node) => (node as XmlDocument).rootElement;

void main() {
  group('an absent optional nested element deserializes to null', () {
    test('an empty CORSConfiguration round-trips to a null cORSRules', () {
      final emptyCors = CORSConfiguration.fromTrusted(cORSRules: null);

      final parsed = CORSConfigurationXml.fromXml(rootOf(emptyCors.toXml()));

      expect(
        parsed.cORSRules,
        isNull,
        reason:
            'an empty CORSConfiguration must keep cORSRules null, not '
            'an all-null CORSRule',
      );
    });

    test(
      'an empty WebsiteConfiguration round-trips to null optional children',
      () {
        final emptyWebsite = WebsiteConfiguration.fromTrusted();

        final parsed = WebsiteConfigurationXml.fromXml(
          rootOf(emptyWebsite.toXml()),
        );

        expect(parsed.errorDocument, isNull);
        expect(parsed.indexDocument, isNull);
        expect(parsed.redirectAllRequestsTo, isNull);
        expect(parsed.routingRules, isNull);
      },
    );

    test('a CORSRule with absent children round-trips to null children', () {
      final emptyRule = CORSRule.fromTrusted();
      final parsed = CORSConfigurationXml.fromXml(
        rootOf(CORSConfiguration.fromTrusted(cORSRules: emptyRule).toXml()),
      ).cORSRules;

      expect(parsed, isNotNull);
      expect(parsed!.allowedOrigins, isNull);
      expect(parsed.allowedMethods, isNull);
      expect(parsed.allowedHeaders, isNull);
      expect(parsed.exposeHeaders, isNull);
      expect(parsed.maxAgeSeconds, isNull);
    });

    test('a present CORS rule still round-trips its values', () {
      final rule = CORSRule.fromTrusted(
        allowedOrigins: 'https://example.com',
        allowedMethods: 'GET',
        maxAgeSeconds: 3000,
      );
      final parsed = CORSConfigurationXml.fromXml(
        rootOf(CORSConfiguration.fromTrusted(cORSRules: rule).toXml()),
      ).cORSRules;

      expect(parsed, isNotNull);
      expect(parsed!.allowedOrigins, 'https://example.com');
      expect(parsed.allowedMethods, 'GET');
      expect(parsed.maxAgeSeconds, 3000);
    });

    test('a present WebsiteConfiguration child still round-trips', () {
      final website = WebsiteConfiguration.fromTrusted(
        indexDocument: IndexDocument.fromTrusted(suffix: 'index.html'),
      );
      final parsed = WebsiteConfigurationXml.fromXml(rootOf(website.toXml()));

      expect(parsed.indexDocument, isNotNull);
      expect(parsed.indexDocument!.suffix, 'index.html');
      expect(parsed.errorDocument, isNull);
      expect(parsed.redirectAllRequestsTo, isNull);
      expect(parsed.routingRules, isNull);
    });
  });
}
