part of '../minio_models_generated.dart';

/** queue records models: Zorro schema classes and their XML codecs. */

/// Specifies the configuration for publishing messages to an Amazon Simple Queue Service (Amazon SQS) queue when Amazon S3 detects specified events.
@ZorphyValue()
abstract class $QueueConfiguration {
  /// A collection of bucket events for which to send notifications
  List<String>? get events;

  /// Specifies object key name filtering rules. For information about key name filtering, see Configuring Event Notifications in the Amazon Simple Storage Service Developer Guide.
  $NotificationConfigurationFilter? get filter;

  /// An optional unique identifier for configurations in a notification configuration. If you don't provide one, Amazon S3 will assign an ID.
  String? get id;

  /// The Amazon Resource Name (ARN) of the Amazon SQS queue to which Amazon S3 publishes a message when it detects events of the specified type.
  String? get queueArn;
}

/// This data type is deprecated. Use QueueConfiguration for the same purposes. This data type specifies the configuration for publishing messages to an Amazon Simple Queue Service (Amazon SQS) queue when Amazon S3 detects specified events.

extension QueueConfigurationXml on QueueConfiguration {
  static QueueConfiguration fromXml(XmlElement? xml) {
    List<String>? events;
    NotificationConfigurationFilter? filter;
    String? id;
    String? queueArn;
    events = eventsFromXml(xml);
    filter = fromXmlOrNull<NotificationConfigurationFilter>(
      xml,
      'Filter',
      NotificationConfigurationFilterXml.fromXml,
    );
    id = getProp(xml, 'Id')?.innerText;
    queueArn =
        getProp(xml, 'Queue')?.innerText ?? getProp(xml, 'QueueArn')?.innerText;
    return QueueConfiguration.fromTrusted(
      events: events,
      filter: filter,
      id: id,
      queueArn: queueArn,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'QueueConfiguration',
      nest: () {
        if (events != null) {
          for (final event in events!) {
            builder.element('Event', nest: event);
          }
        }
        if (filter != null) {
          builder.element(
            'Filter',
            nest: (filter!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (id != null) {
          builder.element('Id', nest: id);
        }

        if (queueArn != null) {
          builder.element('Queue', nest: queueArn);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// This data type is deprecated. Use QueueConfiguration for the same purposes. This data type specifies the configuration for publishing messages to an Amazon Simple Queue Service (Amazon SQS) queue when Amazon S3 detects specified events.
@ZorphyValue()
abstract class $QueueConfigurationDeprecated {
  ///  This member has been deprecated.
  String? get event;

  /// A collection of bucket events for which to send notifications
  String? get events;

  /// An optional unique identifier for configurations in a notification configuration. If you don't provide one, Amazon S3 will assign an ID.
  String? get id;

  /// The Amazon Resource Name (ARN) of the Amazon SQS queue to which Amazon S3 publishes a message when it detects events of the specified type.
  String? get queue;
}

/// The container for the records event.

extension QueueConfigurationDeprecatedXml on QueueConfigurationDeprecated {
  static QueueConfigurationDeprecated fromXml(XmlElement? xml) {
    String? event;
    String? events;
    String? id;
    String? queue;
    event = getProp(xml, 'Event')?.innerText;
    events = getProp(xml, 'Events')?.innerText;
    id = getProp(xml, 'Id')?.innerText;
    queue = getProp(xml, 'Queue')?.innerText;
    return QueueConfigurationDeprecated.fromTrusted(
      event: event,
      events: events,
      id: id,
      queue: queue,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'QueueConfigurationDeprecated',
      nest: () {
        if (event != null) {
          builder.element('Event', nest: event);
        }

        if (events != null) {
          builder.element('Events', nest: events);
        }

        if (id != null) {
          builder.element('Id', nest: id);
        }

        if (queue != null) {
          builder.element('Queue', nest: queue);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// The container for the records event.
@ZorphyValue()
abstract class $RecordsEvent {
  /// The byte array of partial, one or more result records.
  String? get payload;
}

/// Specifies how requests are redirected. In the event of an error, you can specify a different error code to return.

extension RecordsEventXml on RecordsEvent {
  static RecordsEvent fromXml(XmlElement? xml) {
    String? payload;
    payload = getProp(xml, 'Payload')?.innerText;
    return RecordsEvent.fromTrusted(payload: payload);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'RecordsEvent',
      nest: () {
        if (payload != null) {
          builder.element('Payload', nest: payload);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Specifies how requests are redirected. In the event of an error, you can specify a different error code to return.
@ZorphyValue()
abstract class $Redirect {
  /// The host name to use in the redirect request.
  String? get hostName;

  /// The HTTP redirect code to use on the response. Not required if one of the siblings is present.
  String? get httpRedirectCode;

  /// Protocol to use when redirecting requests. The default is the protocol that is used in the original request.
  String? get protocol;

  /// The object key prefix to use in the redirect request. For example, to redirect requests for all pages with prefix docs/ (objects in the docs/ folder) to documents/, you can set a condition block with KeyPrefixEquals set to docs/ and in the Redirect set ReplaceKeyPrefixWith to /documents. Not required if one of the siblings is present. Can be present only if ReplaceKeyWith is not provided.
  String? get replaceKeyPrefixWith;

  /// The specific object key to use in the redirect request. For example, redirect request to error.html. Not required if one of the siblings is present. Can be present only if ReplaceKeyPrefixWith is not provided.
  String? get replaceKeyWith;
}

/// Specifies the redirect behavior of all requests to a website endpoint of an Amazon S3 bucket.

extension RedirectXml on Redirect {
  static Redirect fromXml(XmlElement? xml) {
    String? hostName;
    String? httpRedirectCode;
    String? protocol;
    String? replaceKeyPrefixWith;
    String? replaceKeyWith;
    hostName = getProp(xml, 'HostName')?.innerText;
    httpRedirectCode = getProp(xml, 'HttpRedirectCode')?.innerText;
    protocol = getProp(xml, 'Protocol')?.innerText;
    replaceKeyPrefixWith = getProp(xml, 'ReplaceKeyPrefixWith')?.innerText;
    replaceKeyWith = getProp(xml, 'ReplaceKeyWith')?.innerText;
    return Redirect.fromTrusted(
      hostName: hostName,
      httpRedirectCode: httpRedirectCode,
      protocol: protocol,
      replaceKeyPrefixWith: replaceKeyPrefixWith,
      replaceKeyWith: replaceKeyWith,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'Redirect',
      nest: () {
        if (hostName != null) {
          builder.element('HostName', nest: hostName);
        }

        if (httpRedirectCode != null) {
          builder.element('HttpRedirectCode', nest: httpRedirectCode);
        }

        if (protocol != null) {
          builder.element('Protocol', nest: protocol);
        }

        if (replaceKeyPrefixWith != null) {
          builder.element('ReplaceKeyPrefixWith', nest: replaceKeyPrefixWith);
        }

        if (replaceKeyWith != null) {
          builder.element('ReplaceKeyWith', nest: replaceKeyWith);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Specifies the redirect behavior of all requests to a website endpoint of an Amazon S3 bucket.
@ZorphyValue()
abstract class $RedirectAllRequestsTo {
  /// Name of the host where requests are redirected.
  String? get hostName;

  /// Protocol to use when redirecting requests. The default is the protocol that is used in the original request.
  String? get protocol;
}

/// A container for replication rules. You can add up to 1,000 rules. The maximum size of a replication configuration is 2 MB.

extension RedirectAllRequestsToXml on RedirectAllRequestsTo {
  static RedirectAllRequestsTo fromXml(XmlElement? xml) {
    String? hostName;
    String? protocol;
    hostName = getProp(xml, 'HostName')?.innerText;
    protocol = getProp(xml, 'Protocol')?.innerText;
    return RedirectAllRequestsTo.fromTrusted(
      hostName: hostName,
      protocol: protocol,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'RedirectAllRequestsTo',
      nest: () {
        if (hostName != null) {
          builder.element('HostName', nest: hostName);
        }

        if (protocol != null) {
          builder.element('Protocol', nest: protocol);
        }
      },
    );
    return builder.buildDocument();
  }
}
