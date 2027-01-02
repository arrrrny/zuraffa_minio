import 'package:xml/xml.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'minio_models_generated.zorphy.dart';

part 'minio_models_generated/analytics.dart';
part 'minio_models_generated/bucket_lifecycle_part1.dart';
part 'minio_models_generated/core_assorted.dart';
part 'minio_models_generated/cors_csv.dart';
part 'minio_models_generated/delete_encryption_error.dart';
part 'minio_models_generated/filter_rule.dart';
part 'minio_models_generated/inventory.dart';
part 'minio_models_generated/logging_metadata.dart';
part 'minio_models_generated/multipart.dart';
part 'minio_models_generated/notification.dart';
part 'minio_models_generated/object_lock.dart';
part 'minio_models_generated/parquet_part.dart';
part 'minio_models_generated/queue_records.dart';
part 'minio_models_generated/replication.dart';
part 'minio_models_generated/routing_rule.dart';
part 'minio_models_generated/server_side_encryption.dart';
part 'minio_models_generated/tag_topic.dart';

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
