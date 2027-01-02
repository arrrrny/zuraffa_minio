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

