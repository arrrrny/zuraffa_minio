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
    filter = NotificationConfigurationFilterXml.fromXml(getProp(xml, 'Filter'));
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
    final children = <XmlNode>[];
    if (events != null) {
      for (final event in events!) {
        children.add(XmlElement.tag('Event', children: [XmlText(event)]));
      }
    }
    if (filter != null) {
      children.add(
        XmlElement.tag(
          'Filter',
          children: (filter!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (id != null) {
      children.add(XmlElement.tag('Id', children: [XmlText(id!)]));
    }

    if (queueArn != null) {
      children.add(XmlElement.tag('Queue', children: [XmlText(queueArn!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('QueueConfiguration', children: children).toXmlString(),
    );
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
    final children = <XmlNode>[];
    if (event != null) {
      children.add(XmlElement.tag('Event', children: [XmlText(event!)]));
    }

    if (events != null) {
      children.add(XmlElement.tag('Events', children: [XmlText(events!)]));
    }

    if (id != null) {
      children.add(XmlElement.tag('Id', children: [XmlText(id!)]));
    }

    if (queue != null) {
      children.add(XmlElement.tag('Queue', children: [XmlText(queue!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'QueueConfigurationDeprecated',
        children: children,
      ).toXmlString(),
    );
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
    final children = <XmlNode>[];
    if (payload != null) {
      children.add(XmlElement.tag('Payload', children: [XmlText(payload!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('RecordsEvent', children: children).toXmlString(),
    );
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
    final children = <XmlNode>[];
    if (hostName != null) {
      children.add(XmlElement.tag('HostName', children: [XmlText(hostName!)]));
    }

    if (httpRedirectCode != null) {
      children.add(
        XmlElement.tag(
          'HttpRedirectCode',
          children: [XmlText(httpRedirectCode!)],
        ),
      );
    }

    if (protocol != null) {
      children.add(XmlElement.tag('Protocol', children: [XmlText(protocol!)]));
    }

    if (replaceKeyPrefixWith != null) {
      children.add(
        XmlElement.tag(
          'ReplaceKeyPrefixWith',
          children: [XmlText(replaceKeyPrefixWith!)],
        ),
      );
    }

    if (replaceKeyWith != null) {
      children.add(
        XmlElement.tag('ReplaceKeyWith', children: [XmlText(replaceKeyWith!)]),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('Redirect', children: children).toXmlString(),
    );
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
    final children = <XmlNode>[];
    if (hostName != null) {
      children.add(XmlElement.tag('HostName', children: [XmlText(hostName!)]));
    }

    if (protocol != null) {
      children.add(XmlElement.tag('Protocol', children: [XmlText(protocol!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('RedirectAllRequestsTo', children: children).toXmlString(),
    );
  }
}
