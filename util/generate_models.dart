/// The generator of the S3 models of this package.
///
/// It reads the API documentation of Amazon S3 and writes
/// `lib/src/minio_models_generated.dart`.
///
/// The committed file does not come out of this generator alone: it is the
/// file of the upstream package with the changes of this fork, and the
/// generator writes the models of the documentation.
///
/// The models of the notification configuration are the ones the generator
/// writes in a shape of its own, because the shape of the API is not the one
/// of the types the documentation describes: the configurations are the
/// direct children of the notification configuration, the events are one
/// `<Event>` element per event, and the destination is written `<Queue>`,
/// `<Topic>` and `<CloudFunction>`.
library;

import 'dart:io';

import 'package:html/dom.dart' show Element;
import 'package:html/parser.dart' show parse;
import 'package:http/http.dart' as http;

/// The header of the generated file.
///
/// The header holds the helpers every model uses. They are written so that
/// the code of the models compiles: `getProp` returns a nullable element,
/// because a document does not have to hold the element that is asked for.
///
/// The header is the beginning of the committed file as well, so the two
/// cannot drift apart: `test/generator_test.dart` checks it.
const String imports = '''
import 'package:xml/xml.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
''';

/// The part the Zorphy builder writes the concrete classes into.
const String partDirective = "part 'minio_models_generated.zorphy.dart';";

/// The header of the committed file: the imports, the part directive and the
/// helpers of the codecs.
const String header = '$imports\n$partDirective\n\n';

/// The helpers every model's codec uses.
///
/// They are written so that the code of the models compiles: `getProp`
/// returns a nullable element, because a document does not have to hold the
/// element that is asked for.
const String helpers = '''

XmlElement? getProp(XmlElement? xml, String name) {
  if (xml == null) return null;
  final result = xml.findElements(name);
  return result.isNotEmpty ? result.first : null;
}

/// The `<Xxxs>` element of a model holds one child element per item.
List<T>? listFromXml<T>(
  XmlElement? xml,
  String itemName,
  T Function(XmlElement? xml) parse,
) {
  if (xml == null) return null;
  final items = <T>[];
  for (final child in xml.findElements(itemName)) {
    items.add(parse(child));
  }
  return items;
}

/// Reads an optional object child.
///
/// A document does not have to hold the element. When it does not, the child
/// is `null` instead of an all-null model that `ChildXml.fromXml(null)`
/// would build: a missing optional nested element deserializes to `null`.
T? fromXmlOrNull<T>(
  XmlElement? xml,
  String element,
  T Function(XmlElement? xml) parse,
) {
  final child = getProp(xml, element);
  return child == null ? null : parse(child);
}

/// The events of a notification configuration are one `<Event>` element per
/// event, directly under the configuration. A server that writes them as the
/// text of a single `<Events>` element is read as well.
List<String>? eventsFromXml(XmlElement? xml) {
  if (xml == null) return null;
  final events = <String>[];
  for (final event in xml.findElements('Event')) {
    events.add(event.innerText);
  }
  if (events.isEmpty) {
    final wrapper = getProp(xml, 'Events');
    if (wrapper != null) {
      for (final event in wrapper.findElements('Event')) {
        events.add(event.innerText);
      }
      if (events.isEmpty) {
        final text = wrapper.innerText.trim();
        if (text.isNotEmpty) {
          events.add(text);
        }
      }
    }
  }
  return events;
}

/// The configurations of a notification configuration are the direct children
/// of the `<NotificationConfiguration>` element, one element per
/// configuration.
///
/// A server that wraps them in an element of their own is read as well, so a
/// document written by an older version of this package is not lost.
List<T>? configurationsFromXml<T>(
  XmlElement? xml,
  String elementName,
  T Function(XmlElement? xml) parse, {
  String? wrapperName,
  String? wrapperItemName,
}) {
  if (xml == null) return null;
  final configurations = <T>[];
  for (final child in xml.findElements(elementName)) {
    configurations.add(parse(child));
  }
  if (configurations.isEmpty && wrapperName != null) {
    final wrapper = getProp(xml, wrapperName);
    if (wrapper != null) {
      for (final child in wrapper.findElements(
        wrapperItemName ?? elementName,
      )) {
        configurations.add(parse(child));
      }
    }
  }
  return configurations;
}

/// Builds the XML a model serializes to, on the stable node constructors.
///
/// `package:xml` deprecated `XmlBuilder` in 7.4.0 and only added
/// `XmlNodeBuilder` in 7.4.0, so neither is usable across this package's
/// `xml >=6.6.1` floor (the `vector_graphics_compiler` ceiling, issue #8)
/// while the proof gate forbids `// ignore:` suppressions. This builds the
/// same trees with `XmlElement`/`XmlText`/`XmlDocument`, which are stable
/// across the whole range, so the codecs compile and serialize identically
/// on every supported xml without a suppression.
class MinioXmlBuilder {
  final List<XmlElement> _open = <XmlElement>[];
  final List<XmlNode> _root = <XmlNode>[];

  void element(String name, {Object? nest}) {
    final element = XmlElement(XmlName(name));
    final parent = _open.isEmpty ? null : _open.last;
    if (parent == null) {
      _root.add(element);
    } else {
      parent.children.add(element);
    }
    _insert(element, nest);
  }

  void _insert(XmlElement parent, Object? nest) {
    if (nest == null) return;
    switch (nest) {
      case final String text:
        parent.children.add(XmlText(text));
      case final Iterable<Object> iterable:
        for (final item in iterable) {
          _insert(parent, item);
        }
      case final void Function() callback:
        _open.add(parent);
        callback();
        _open.removeLast();
      case XmlNode node:
        _addNode(parent, node);
      default:
        parent.children.add(XmlText(nest.toString()));
    }
  }

  void _addNode(XmlElement parent, XmlNode node) {
    switch (node) {
      case XmlText text:
        parent.children.add(XmlText(text.value));
      case XmlElement element:
        parent.children.add(element.copy());
      default:
        parent.children.add(node.copy());
    }
  }

  XmlDocument buildDocument() {
    final document = XmlDocument(_root);
    _root.clear();
    _open.clear();
    return document;
  }
}
''';

/// One part of the split model files.
///
/// `file` is the file name under `lib/src/minio_models_generated/`,
/// `topic` the word its header comment names, and `models` the Dart class
/// names it holds, in file order.
class ModelPart {
  const ModelPart(this.file, this.topic, this.models);

  final String file;
  final String topic;
  final List<String> models;
}

/// The 17 part files the models are split into, in root order.
///
/// The generator writes the root as the header, these part directives and
/// the helpers, and every model into its part. Emitting the monolithic file
/// instead would orphan the parts and break the build on regeneration
/// (PR #56 review).
const List<ModelPart> modelParts = [
  ModelPart('analytics.dart', 'analytics', [
    'AnalyticsAndOperator',
    'AnalyticsConfiguration',
    'AnalyticsExportDestination',
    'AnalyticsFilter',
    'AnalyticsS3BucketDestination',
    'AbortIncompleteMultipartUpload',
    'AccelerateConfiguration',
    'AccessControlPolicy',
    'AccessControlTranslation',
  ]),
  ModelPart('bucket_lifecycle_part1.dart', 'bucket lifecycle part1', [
    'Bucket',
    'BucketLifecycleConfiguration',
    'BucketLoggingStatus',
    'LifecycleConfiguration',
    'LifecycleExpiration',
    'LifecycleRule',
    'LifecycleRuleAndOperator',
    'LifecycleRuleFilter',
    'NoncurrentVersionExpiration',
    'NoncurrentVersionTransition',
    'StorageClassAnalysis',
  ]),
  ModelPart('core_assorted.dart', 'core assorted', [
    'CloudFunctionConfiguration',
    'CommonPrefix',
    'CompletedMultipartUpload',
    'CompletedPart',
    'Condition',
    'ContinuationEvent',
    'CopyObjectResult',
    'CopyPartResult',
    'StorageClassAnalysisDataExport',
    'Transition',
  ]),
  ModelPart('cors_csv.dart', 'cors csv', [
    'CORSConfiguration',
    'CORSRule',
    'CreateBucketConfiguration',
    'CSVInput',
    'CSVOutput',
    'DefaultRetention',
  ]),
  ModelPart('delete_encryption_error.dart', 'delete encryption error', [
    'Delete',
    'DeletedObject',
    'DeleteMarkerEntry',
    'DeleteMarkerReplication',
    'Destination',
    'Encryption',
    'EncryptionConfiguration',
    'EndEvent',
    'Error',
    'ErrorDocument',
    'ExistingObjectReplication',
  ]),
  ModelPart('filter_rule.dart', 'filter rule', [
    'FilterRule',
    'GlacierJobParameters',
    'Grant',
    'Grantee',
    'IndexDocument',
    'Initiator',
    'InputSerialization',
  ]),
  ModelPart('inventory.dart', 'inventory', [
    'InventoryConfiguration',
    'InventoryDestination',
    'InventoryEncryption',
    'InventoryFilter',
    'InventoryS3BucketDestination',
    'InventorySchedule',
  ]),
  ModelPart('logging_metadata.dart', 'logging metadata', [
    'LoggingEnabled',
    'MetadataEntry',
    'JSONInput',
    'JSONOutput',
    'LambdaFunctionConfiguration',
  ]),
  ModelPart('multipart.dart', 'multipart', [
    'MultipartUpload',
    'Metrics',
    'MetricsAndOperator',
    'MetricsConfiguration',
    'MetricsFilter',
  ]),
  ModelPart('notification.dart', 'notification', [
    'NotificationConfiguration',
    'NotificationConfigurationDeprecated',
    'NotificationConfigurationFilter',
    'S3Object',
    'ObjectIdentifier',
  ]),
  ModelPart('object_lock.dart', 'object lock', [
    'ObjectLockConfiguration',
    'ObjectLockLegalHold',
    'ObjectLockRetention',
    'ObjectLockRule',
    'ObjectVersion',
    'OutputLocation',
    'OutputSerialization',
    'Owner',
  ]),
  ModelPart('parquet_part.dart', 'parquet part', [
    'ParquetInput',
    'Part',
    'PolicyStatus',
    'Progress',
    'ProgressEvent',
    'PublicAccessBlockConfiguration',
  ]),
  ModelPart('queue_records.dart', 'queue records', [
    'QueueConfiguration',
    'QueueConfigurationDeprecated',
    'RecordsEvent',
    'Redirect',
    'RedirectAllRequestsTo',
  ]),
  ModelPart('replication.dart', 'replication', [
    'ReplicationConfiguration',
    'ReplicationRule',
    'ReplicationRuleAndOperator',
    'ReplicationRuleFilter',
    'ReplicationTime',
    'ReplicationTimeValue',
    'RequestPaymentConfiguration',
    'RequestProgress',
    'RestoreRequest',
  ]),
  ModelPart('routing_rule.dart', 'routing rule', [
    'RoutingRule',
    'Rule',
    'S3KeyFilter',
    'S3Location',
    'ScanRange',
    'SelectObjectContentEventStream',
    'SelectParameters',
  ]),
  ModelPart('server_side_encryption.dart', 'server side encryption', [
    'ServerSideEncryptionByDefault',
    'ServerSideEncryptionConfiguration',
    'ServerSideEncryptionRule',
    'SourceSelectionCriteria',
    'SSEKMS',
    'SseKmsEncryptedObjects',
    'S3ManagedEncryption',
    'Stats',
    'StatsEvent',
  ]),
  ModelPart('tag_topic.dart', 'tag topic', [
    'Tag',
    'Tagging',
    'TargetGrant',
    'TopicConfiguration',
    'TopicConfigurationDeprecated',
    'VersioningConfiguration',
    'WebsiteConfiguration',
  ]),
];

/// The part directives of the split model files, in root order.
String get modelPartDirectives => modelParts
    .map((part) => "part 'minio_models_generated/${part.file}';")
    .join('\n');

/// The root of the generated library: the header, the part directives and
/// the helpers.
String buildRoot() => '$header$modelPartDirectives\n$helpers';

/// The content of one part file: its `part of` header, the topic comment
/// and the models it holds, in order.
String buildPartFile(ModelPart part, Map<String, String> codes) {
  final buffer = StringBuffer()
    ..writeln("part of '../minio_models_generated.dart';")
    ..writeln()
    ..writeln(
      '/** ${part.topic} models: Zorro schema classes and their XML codecs. */',
    )
    ..writeln();
  for (var i = 0; i < part.models.length; i++) {
    if (i > 0) buffer.write('\n\n');
    buffer.write(codes[part.models[i]]!.trimRight());
  }
  buffer.writeln();
  return buffer.toString();
}

void main() async {
  final urls = await getAllModelUrls();
  final codes = <String, String>{};
  for (final url in urls) {
    final (name, code) = await getModel(url);
    if (codes.containsKey(name)) {
      throw StateError('the documentation defines $name twice');
    }
    codes[name] = code;
  }

  // Every model is placed in exactly one part and every part model exists:
  // a silent drop or a stale part would break the build on regeneration.
  final placed = <String>{};
  for (final part in modelParts) {
    for (final name in part.models) {
      if (!codes.containsKey(name)) {
        throw StateError(
          '${part.file} holds $name, which the documentation does not define',
        );
      }
      if (!placed.add(name)) {
        throw StateError('$name is placed in more than one part');
      }
    }
  }
  final unplaced = codes.keys.where((n) => !placed.contains(n)).toList()
    ..sort();
  if (unplaced.isNotEmpty) {
    throw StateError(
      'models not placed in any part (add them to a ModelPart in '
      'util/generate_models.dart): $unplaced',
    );
  }

  await File('lib/src/minio_models_generated.dart').writeAsString(buildRoot());

  for (final part in modelParts) {
    await File('lib/src/minio_models_generated/${part.file}')
        .writeAsString(buildPartFile(part, codes));
  }
}

const baseUrl = 'https://docs.aws.amazon.com/AmazonS3/latest/API';

Future<List<String>> getAllModelUrls() async {
  print('Getting Index.');
  const url = '$baseUrl/API_Types_Amazon_Simple_Storage_Service.html';
  final page = await http.get(Uri.parse(url));
  final document = parse(page.body);
  final urls = document.querySelectorAll('.listitem a');
  return urls
      .map<String>((a) => a.attributes['href']!.substring(2))
      .map((a) => '$baseUrl/$a')
      .toList();
}

/// The generated code of one model, paired with its Dart class name.
Future<(String, String)> getModel(String url) async {
  print('Getting: $url.');
  final page = await http.get(Uri.parse(url));
  final document = parse(page.body);

  final wireName = document.querySelector('h1')!.text;
  final name = dartModelName(wireName);
  final description = document
      .querySelector('#main-col-body p')!
      .text
      .replaceAll(RegExp(r'\s+'), ' ');

  final fields = <FieldSpec>[];
  for (var dt in document.querySelectorAll('dt')) {
    final name = dt.text.trim();
    final spec = parseField(name, dt.nextElementSibling!);
    fields.add(spec);
  }

  return (name, generateModel(name, description, fields, wireName: wireName));
}

/// The code of one model.
///
/// Every field is nullable, so a document that does not hold it is read
/// without a bang. Every element is only written when the field has a value,
/// so a model that is half filled does not write empty elements into the
/// body of a request.
String generateModel(
  String name,
  String description,
  List<FieldSpec> fields, {
  String? wireName,
}) {
  final element = wireName ?? name;
  final buffer = StringBuffer();
  buffer.writeln('/// $description');
  buffer.writeln('@ZorphyValue()');
  buffer.writeln('abstract class \$$name {');
  for (final field in fields) {
    buffer.writeln('  /// ${field.description}');
    buffer.writeln(
      '  ${field.type.declaredArchetypeType} get ${field.dartName};',
    );
  }
  buffer.writeln('}');
  buffer.writeln('');

  buffer.writeln('extension ${name}Xml on $name {');
  buffer.writeln('  static $name fromXml(XmlElement? xml) {');
  for (final field in fields) {
    buffer.writeln('    ${field.type.declaredType} ${field.dartName};');
  }
  for (final field in fields) {
    buffer.writeln('    ${field.dartName} = ${readValue(field)};');
  }
  buffer.writeln('    return $name.fromTrusted(');
  for (final field in fields) {
    buffer.writeln('      ${field.dartName}: ${field.dartName},');
  }
  buffer.writeln('    );');
  buffer.writeln('  }');
  buffer.writeln('');

  buffer.writeln('  XmlNode toXml() {');
  buffer.writeln('    final builder = MinioXmlBuilder();');
  buffer.writeln("    builder.element('$element', nest: () {");
  for (final field in fields) {
    _writeField(buffer, field);
  }
  buffer.writeln('    });');
  buffer.writeln('    return builder.buildDocument();');
  buffer.writeln('  }');
  buffer.writeln('}');
  buffer.writeln('');

  return buffer.toString();
}

/// The expression that reads a field out of a document.
String readValue(FieldSpec field) {
  final element = field.name!;
  final type = field.type;

  if (isNotificationConfigurationList(field)) {
    // The configurations of a notification configuration are the direct
    // children of the notification configuration.
    final item = singularElementName(element);
    final buffer = StringBuffer();
    buffer.writeln('configurationsFromXml<${type.name}>(');
    buffer.writeln('      xml,');
    buffer.writeln("      '${elementNames[item] ?? item}',");
    buffer.writeln('      ${type.name}Xml.fromXml,');
    buffer.writeln("      wrapperName: '$element',");
    if (item != (elementNames[item] ?? item)) {
      buffer.writeln("      wrapperItemName: '$item',");
    }
    buffer.write('    )');
    return buffer.toString();
  }

  if (isEventList(field)) {
    // The events are one `<Event>` element per event, directly under the
    // configuration.
    return 'eventsFromXml(xml)';
  }

  if (type.isArray && type.isObject) {
    return 'listFromXml<${type.name}>(\n'
        "      getProp(xml, '$element'),\n"
        "      '${itemElementName(element)}',\n"
        '      ${type.name}Xml.fromXml,\n'
        '    )';
  }
  if (type.isArray) {
    return 'listFromXml<String>(\n'
        "      getProp(xml, '$element'),\n"
        "      '$element',\n"
        '      (item) => item?.innerText ?? \'\',\n'
        '    )';
  }
  switch (type.name) {
    case 'String':
      return readString(element);
    case 'int':
      return "int.tryParse(getProp(xml, '$element')?.innerText ?? '')";
    case 'bool':
      return "getProp(xml, '$element')?.innerText.toUpperCase() == 'TRUE'";
    case 'DateTime':
      return "DateTime.tryParse(getProp(xml, '$element')?.innerText ?? '')";
    default:
      // An object child that is absent is null, not an all-null model:
      // `fromXmlOrNull` returns null when the element is missing.
      return 'fromXmlOrNull<${type.name}>(xml, \'$element\', ${type.name}Xml.fromXml)';
  }
}

/// The expression that reads a text out of a document.
///
/// The element on the wire is not always named after the property of the
/// model: the destination of a notification configuration is written
/// `<Queue>`, `<Topic>` and `<CloudFunction>`. The name an older version of
/// this package wrote is read as well, so nothing is lost.
String readString(String element) {
  final wireElement = elementNames[element];
  if (wireElement == null) {
    return "getProp(xml, '$element')?.innerText";
  }
  return "getProp(xml, '$wireElement')?.innerText ?? getProp(xml, '$element')?.innerText";
}

/// The code that writes a field into a document.
void _writeField(StringBuffer buffer, FieldSpec field) {
  final element = field.name!;
  final type = field.type;
  final name = field.dartName;

  if (isNotificationConfigurationList(field)) {
    // The configurations of a notification configuration are the direct
    // children of the notification configuration. A wrapper element is
    // ignored by the server, and the configuration is then silently lost.
    final item = singularElementName(element);
    buffer.writeln('    if ($name != null) {');
    buffer.writeln('      for (final configuration in $name!) {');
    buffer.writeln('        builder.element(');
    buffer.writeln("          '${elementNames[item] ?? item}',");
    buffer.writeln(
      '          nest: (configuration.toXml() as XmlDocument).rootElement.children,',
    );
    buffer.writeln('        );');
    buffer.writeln('      }');
    buffer.writeln('    }');
    return;
  }

  if (isEventList(field)) {
    // The events are one `<Event>` element per event.
    buffer.writeln('    if ($name != null) {');
    buffer.writeln('      for (final event in $name!) {');
    buffer.writeln("        builder.element('Event', nest: event);");
    buffer.writeln('      }');
    buffer.writeln('    }');
    return;
  }

  if (type.isArray && type.isObject) {
    buffer.writeln('    if ($name != null) {');
    buffer.writeln("      builder.element('$element', nest: () {");
    buffer.writeln('        for (final item in $name!) {');
    buffer.writeln("          builder.element('${itemElementName(element)}',");
    buffer.writeln('              nest: (item.toXml() as XmlDocument)');
    buffer.writeln('                  .rootElement');
    buffer.writeln('                  .children,');
    buffer.writeln('          );');
    buffer.writeln('        }');
    buffer.writeln('      });');
    buffer.writeln('    }');
    return;
  }

  if (type.isArray) {
    buffer.writeln('    if ($name != null) {');
    buffer.writeln("      builder.element('$element', nest: () {");
    buffer.writeln('        for (final item in $name!) {');
    buffer.writeln("          builder.element('$element', nest: item);");
    buffer.writeln('        }');
    buffer.writeln('      });');
    buffer.writeln('    }');
    return;
  }

  buffer.writeln('    if ($name != null) {');
  switch (type.name) {
    case 'String':
      buffer.writeln(
        "      builder.element('${elementNames[element] ?? element}', nest: $name);",
      );
      break;
    case 'int':
      buffer.writeln(
        "      builder.element('${elementNames[element] ?? element}', nest: $name!.toString());",
      );
      break;
    case 'bool':
      buffer.writeln(
        "      builder.element('${elementNames[element] ?? element}', nest: $name! ? 'TRUE' : 'FALSE');",
      );
      break;
    case 'DateTime':
      buffer.writeln(
        "      builder.element('${elementNames[element] ?? element}', nest: $name!.toIso8601String());",
      );
      break;
    default:
      // A nested model is written as its children: the builder cannot take a
      // whole document as the content of an element.
      buffer.writeln('      builder.element(');
      buffer.writeln("        '${elementNames[element] ?? element}',");
      buffer.writeln(
        '        nest: ($name!.toXml() as XmlDocument).rootElement.children,',
      );
      buffer.writeln('      );');
  }
  buffer.writeln('    }');
}

/// Whether the field holds the configurations of a notification
/// configuration.
///
/// They are the direct children of the `<NotificationConfiguration>` element;
/// a wrapper element is ignored by the server.
bool isNotificationConfigurationList(FieldSpec field) {
  return field.type.isArray &&
      field.type.isObject &&
      (field.name ?? '').endsWith('Configurations');
}

/// Whether the field holds the events of a notification configuration.
///
/// They are one `<Event>` element per event, directly under the
/// configuration.
bool isEventList(FieldSpec field) {
  return field.name == 'Events' && field.type.isArray;
}

/// The name of the element that holds one item of a list.
///
/// The AWS documents name the type of the items but not the element that
/// holds them. The element is the name of the field without its plural
/// `s`, which is how the API names it: `Objects` holds `Object` elements.
String itemElementName(String fieldName) {
  final singular = singularElementName(fieldName);
  return elementNames[singular] ?? singular;
}

/// The name of the element that holds one item, without the name the wire
/// format uses.
String singularElementName(String fieldName) {
  if (fieldName.endsWith('ies')) {
    return '${fieldName.substring(0, fieldName.length - 3)}y';
  }
  if (fieldName.endsWith('s')) {
    return fieldName.substring(0, fieldName.length - 1);
  }
  return fieldName;
}

/// The Dart class name of a model the S3 documentation names.
///
/// The documentation uses the AWS wire names. `SSES3` ends in a digit, which
/// rule 8 of the fleet's naming rules reads as a numeration, so the Dart
/// class is named after its role instead. The XML element keeps the wire
/// name: only the class is renamed.
const Map<String, String> modelNames = {
  'SSES3': 'S3ManagedEncryption',
  // `Object` would shadow `dart:core`'s `Object` inside the generated code of
  // its own library (Zorphy's part file spells `Object` in every entity), so
  // the class is named after its role. The XML element keeps the wire name.
  'Object': 'S3Object',
};

String dartModelName(String name) => modelNames[name] ?? name;

/// The name of the element on the wire for a property of a model.
///
/// The documentation names the property of the model, and the element on the
/// wire is not always named the same: the destination of a notification
/// configuration is written `<Queue>`, `<Topic>` and `<CloudFunction>`, and
/// the configuration of a lambda function is written
/// `<CloudFunctionConfiguration>`.
const Map<String, String> elementNames = {
  'QueueArn': 'Queue',
  'TopicArn': 'Topic',
  'LambdaFunctionArn': 'CloudFunction',
  'LambdaFunctionConfiguration': 'CloudFunctionConfiguration',
};

class FieldSpec {
  String? name;
  String? dartName;
  String? source;
  String? description;
  bool? isRequired;
  late TypeSpec type;

  @override
  String toString() {
    return '<Field $name>';
  }
}

class TypeSpec {
  String? name;
  String? dartName;
  bool isObject = false;
  bool isArray = false;

  /// The type of the field as it is declared.
  ///
  /// Every field is nullable: a document does not have to hold it.
  String get declaredType {
    if (isArray) return 'List<$name>?';
    return '$name?';
  }

  /// The type of the field in the archetype declaration.
  ///
  /// An object field names the `$`-prefixed declaration of its model, the
  /// way Zorphy resolves a nested archetype.
  String get declaredArchetypeType {
    final type = isObject ? '\$$name' : name;
    if (isArray) return 'List<$type>?';
    return '$type?';
  }

  @override
  String toString() {
    return '<TypeSpec $name>';
  }
}

String toCamelCase(String name) {
  return name.substring(0, 1).toLowerCase() + name.substring(1);
}

FieldSpec parseField(String name, Element dd) {
  final source = dd.text;
  final description = dd
      .querySelector('p')!
      .text
      .replaceAll(RegExp(r'\s+'), ' ');
  final isRequired = dd.text.contains('Required: Yes');
  var type = parseType(source);
  if (name == 'Events') {
    // The events of a notification configuration are one `<Event>` element
    // per event. The documentation does not name them as a list.
    type = TypeSpec()
      ..name = 'String'
      ..dartName = 'List<String>'
      ..isArray = true
      ..isObject = false;
  }

  return FieldSpec()
    ..name = name
    ..dartName = toCamelCase(name)
    ..source = source
    ..description = description
    ..isRequired = isRequired
    ..type = type;
}

TypeSpec parseType(String source) {
  if (source.contains('Type: Base64-encoded binary data object')) {
    return TypeSpec()..name = 'String';
  }

  const typeMap = {
    'Integer': 'int',
    'Long': 'int',
    'String': 'String',
    'strings': 'String',
    'Timestamp': 'DateTime',
    'Boolean': 'bool',
  };
  final pattern = RegExp(r'Type: (Array of |)(\w+)( data type|)');
  final match = pattern.firstMatch(source);
  if (match == null) {
    // A field whose type the documentation words in a way the generator does
    // not know is read as a string. The generator must not stop at the
    // first field it does not understand: the models that follow would be
    // missing from the file.
    stderr.writeln('unknown type "$source" - read as a string');
    return TypeSpec()..name = 'String';
  }

  final isArray = match.group(1)!.trim().isNotEmpty;
  final isObject = match.group(3)!.trim().isNotEmpty;
  final type = match.group(2);

  final dartType = isObject
      ? dartModelName(type!)
      : (typeMap[type] ?? 'String');
  final dartName = isArray ? 'List<$dartType>' : dartType;

  return TypeSpec()
    ..name = dartType
    ..dartName = dartName
    ..isObject = isObject
    ..isArray = isArray;
}
