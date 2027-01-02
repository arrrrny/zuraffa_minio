import 'dart:io';

import 'package:test/test.dart';

import '../util/generate_models.dart';

FieldSpec _field(
  String name,
  String typeName, {
  bool isObject = false,
  bool isArray = false,
}) {
  final type = TypeSpec()
    ..name = typeName
    ..dartName = isArray ? 'List<$typeName>' : typeName
    ..isObject = isObject
    ..isArray = isArray;
  return FieldSpec()
    ..name = name
    ..dartName = name[0].toLowerCase() + name.substring(1)
    ..description = 'The $name of the thing.'
    ..isRequired = false
    ..type = type;
}

/// The stubs of the models a sample refers to.
const String _stubs = '''
abstract class \$S3KeyFilter {}

class S3KeyFilter {
  S3KeyFilter.fromTrusted();
}

extension S3KeyFilterXml on S3KeyFilter {
  static S3KeyFilter fromXml(XmlElement? xml) => S3KeyFilter.fromTrusted();

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element('S3KeyFilter');
    return builder.buildDocument();
  }
}

abstract class \$ObjectIdentifier {}

class ObjectIdentifier {
  ObjectIdentifier.fromTrusted();
}

extension ObjectIdentifierXml on ObjectIdentifier {
  static ObjectIdentifier fromXml(XmlElement? xml) =>
      ObjectIdentifier.fromTrusted();

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element('ObjectIdentifier');
    return builder.buildDocument();
  }
}
''';

/// The concrete half of the sample, the class Zorphy would generate.
const String _sample = '''
class Sample {
  Sample.fromTrusted({
    this.name,
    this.count,
    this.enabled,
    this.created,
    this.filter,
    this.objects,
    this.allowedHeaders,
  });

  final String? name;
  final int? count;
  final bool? enabled;
  final DateTime? created;
  final S3KeyFilter? filter;
  final List<ObjectIdentifier>? objects;
  final List<String>? allowedHeaders;
}
''';

void main() {
  test('the SSE-S3 model is named after its role, not its wire name', () {
    final type = parseType('Type: SSES3 data type');

    expect(type.name, 'S3ManagedEncryption');
    expect(type.isObject, isTrue);
    // The XML element keeps the wire name.
    expect(dartModelName('SSES3'), 'S3ManagedEncryption');
  });

  test('the Object model is named after its role, not its wire name', () {
    // `Object` would shadow `dart:core`'s `Object` in the generated code.
    expect(dartModelName('Object'), 'S3Object');
    expect(dartModelName('ObjectIdentifier'), 'ObjectIdentifier');
  });

  test('the generator writes code that compiles', () {
    final code = generateModel('Sample', 'A sample model.', [
      _field('Name', 'String'),
      _field('Count', 'int'),
      _field('Enabled', 'bool'),
      _field('Created', 'DateTime'),
      _field('Filter', 'S3KeyFilter', isObject: true),
      _field('Objects', 'ObjectIdentifier', isObject: true, isArray: true),
      _field('AllowedHeaders', 'String', isArray: true),
    ]);

    final directory = Directory('test/.generated_check');
    directory.createSync(recursive: true);
    final file = File('${directory.path}/sample.dart');
    file.writeAsStringSync('''
$imports
$helpers
$_stubs
$code
$_sample
void main() {
  final sample = SampleXml.fromXml(null);
  print(sample.toXml());
}
''');

    final result = Process.runSync(Platform.resolvedExecutable, [
      'run',
      file.path,
    ]);

    expect(
      result.exitCode,
      0,
      reason:
          'the generated code does not compile:\n'
          '${result.stdout}\n${result.stderr}',
    );

    directory.deleteSync(recursive: true);
  });

  test('the generator writes the nullable shape of the models', () {
    final code = generateModel('Sample', 'A sample model.', [
      _field('Name', 'String'),
      _field('Count', 'int'),
      _field('Created', 'DateTime'),
      _field('Filter', 'S3KeyFilter', isObject: true),
    ]);

    // The document does not have to hold every element of a model.
    expect(code, contains('static Sample fromXml(XmlElement? xml)'));
    expect(code, contains('String? get name;'));
    expect(code, contains('int? get count;'));
    expect(code, contains('DateTime? get created;'));

    // The codec reads into nullable locals, so a missing element is null.
    expect(code, contains('String? name;'));
    expect(code, contains('int? count;'));
    expect(code, contains('DateTime? created;'));

    // A value that is not there is not written.
    expect(code, contains('if (name != null) {'));
    expect(code, contains('if (count != null) {'));

    // A number and a date are parsed out of a text that may be empty.
    expect(
      code,
      contains("int.tryParse(getProp(xml, 'Count')?.innerText ?? '')"),
    );
    expect(
      code,
      contains("DateTime.tryParse(getProp(xml, 'Created')?.innerText ?? '')"),
    );

    // A nested model is written as its children.
    expect(code, contains('as XmlDocument).rootElement.children'));
  });

  test('the committed file starts with the header of the generator', () {
    // The file is named `_generated`: the helpers it uses must be the ones
    // the generator writes, or the two drift apart and a regeneration loses
    // the corrections.
    final committed = File('lib/src/minio_models_generated.dart')
        .readAsStringSync();

    expect(committed, startsWith(header));
    expect(committed, contains(helpers));
  });

  test('the committed root is the split layout the generator writes', () {
    // The root is the header, the 17 part directives and the helpers — not
    // the monolithic file, which would orphan the parts and break the build
    // on regeneration (PR #56 review). Byte equality pins the layout, so a
    // regeneration that writes the old single file fails here.
    expect(
      File('lib/src/minio_models_generated.dart').readAsStringSync(),
      buildRoot(),
    );
  });

  test('every split part exists, is headed, and holds exactly its models', () {
    for (final part in modelParts) {
      final file = File('lib/src/minio_models_generated/${part.file}');
      expect(file.existsSync(), isTrue, reason: '${part.file} is missing');

      final content = file.readAsStringSync();
      expect(
        content,
        startsWith(
          "part of '../minio_models_generated.dart';\n\n"
          '/** ${part.topic} models: Zorro schema classes and their XML codecs. */\n\n',
        ),
        reason: '${part.file} has the wrong header',
      );

      // The listed classes are present...
      for (final name in part.models) {
        expect(
          content,
          contains('abstract class \$$name'),
          reason: '${part.file} lost $name',
        );
      }
      // ...and nothing extra: a stale or overwritten part would show here.
      final classes = RegExp(
        r'^abstract class \$(\w+)',
        multiLine: true,
      ).allMatches(content).length;
      expect(
        classes,
        part.models.length,
        reason:
            '${part.file} holds $classes classes, expected ${part.models.length}',
      );
    }
  });

  group('the generator writes the notification configuration', () {
    test('with the elements the server reads', () {
      final code = generateModel('QueueConfiguration', 'A queue.', [
        _field('QueueArn', 'String'),
        _field('Id', 'String'),
        _field('Events', 'String', isArray: true),
      ]);

      // The destination is written `<Queue>`, and the name an older version
      // of this package wrote is read as well.
      expect(code, contains("getProp(xml, 'Queue')?.innerText"));
      expect(code, contains("getProp(xml, 'QueueArn')?.innerText"));
      expect(code, contains("builder.element('Queue', nest: queueArn)"));

      // The events are one `<Event>` element per event, directly under the
      // configuration.
      expect(code, contains('eventsFromXml(xml)'));
      expect(code, contains("builder.element('Event', nest: event)"));
      expect(code, contains('List<String>? events;'));
    });

    test('with the configurations as direct children', () {
      final code = generateModel('NotificationConfiguration', 'A config.', [
        _field(
          'QueueConfigurations',
          'QueueConfiguration',
          isObject: true,
          isArray: true,
        ),
      ]);

      // A wrapper element is ignored by the server, and the configuration is
      // then silently lost.
      expect(code, contains('configurationsFromXml<QueueConfiguration>'));
      expect(code, isNot(contains("builder.element('QueueConfigurations'")));
      expect(code, contains('builder.element('));
      expect(code, contains("'QueueConfiguration',"));
    });

    test('an absent object child deserializes to null, not an all-null model', () {
      final code = generateModel('Sample', 'A sample model.', [
        _field('Filter', 'S3KeyFilter', isObject: true),
      ]);

      // The codec guards the absent child instead of calling
      // `ChildXml.fromXml(null)` and building an all-null model.
      expect(
        code,
        contains(
          'fromXmlOrNull<S3KeyFilter>(xml, \'Filter\', S3KeyFilterXml.fromXml)',
        ),
      );

      final directory = Directory('test/.generated_check');
      directory.createSync(recursive: true);
      final file = File('${directory.path}/guard.dart');
      file.writeAsStringSync('''
$imports
$helpers
$_stubs
$code
$_sample
void main() {
  // A document that does not hold the optional child.
  final xml = XmlDocument.parse('<Sample></Sample>').rootElement;
  final parsed = SampleXml.fromXml(xml);
  print(parsed.filter == null);
}
''');

      final result = Process.runSync(Platform.resolvedExecutable, [
        'run',
        file.path,
      ]);

      expect(
        result.exitCode,
        0,
        reason:
            'the generated guard does not run:\n'
            '${result.stdout}\n${result.stderr}',
      );
      expect(result.stdout.trim(), 'true');
      directory.deleteSync(recursive: true);
    });
  });
}
