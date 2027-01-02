part of '../minio_models_generated.dart';

/** tag topic models: Zorro schema classes and their XML codecs. */

/// A container of a key value name pair.
@ZorphyValue()
abstract class $Tag {
  /// Name of the tag.
  String? get key;

  /// Value of the tag.
  String? get value;
}

/// Container for TagSet elements.

extension TagXml on Tag {
  static Tag fromXml(XmlElement? xml) {
    String? key;
    String? value;
    key = getProp(xml, 'Key')?.innerText;
    value = getProp(xml, 'Value')?.innerText;
    return Tag.fromTrusted(key: key, value: value);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (key != null) {
      children.add(XmlElement.tag('Key', children: [XmlText(key!)]));
    }

    if (value != null) {
      children.add(XmlElement.tag('Value', children: [XmlText(value!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('Tag', children: children).toXmlString(),
    );
  }
}

/// Container for TagSet elements.
@ZorphyValue()
abstract class $Tagging {
  /// A collection for a set of tags
  $Tag? get tagSet;
}

/// Container for granting information.

extension TaggingXml on Tagging {
  static Tagging fromXml(XmlElement? xml) {
    Tag? tagSet;
    tagSet = TagXml.fromXml(getProp(xml, 'TagSet'));
    return Tagging.fromTrusted(tagSet: tagSet);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (tagSet != null) {
      children.add(
        XmlElement.tag(
          'TagSet',
          children: (tagSet!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('Tagging', children: children).toXmlString(),
    );
  }
}

/// Container for granting information.
@ZorphyValue()
abstract class $TargetGrant {
  /// Container for the person being granted permissions.
  $Grantee? get grantee;

  /// Logging permissions assigned to the Grantee for the bucket.
  String? get permission;
}

/// A container for specifying the configuration for publication of messages to an Amazon Simple Notification Service (Amazon SNS) topic when Amazon S3 detects specified events.

extension TargetGrantXml on TargetGrant {
  static TargetGrant fromXml(XmlElement? xml) {
    Grantee? grantee;
    String? permission;
    grantee = GranteeXml.fromXml(getProp(xml, 'Grantee'));
    permission = getProp(xml, 'Permission')?.innerText;
    return TargetGrant.fromTrusted(grantee: grantee, permission: permission);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (grantee != null) {
      children.add(
        XmlElement.tag(
          'Grantee',
          children: (grantee!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (permission != null) {
      children.add(
        XmlElement.tag('Permission', children: [XmlText(permission!)]),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('TargetGrant', children: children).toXmlString(),
    );
  }
}

/// A container for specifying the configuration for publication of messages to an Amazon Simple Notification Service (Amazon SNS) topic when Amazon S3 detects specified events.
@ZorphyValue()
abstract class $TopicConfiguration {
  /// The Amazon S3 bucket event about which to send notifications. For more information, see Supported Event Types in the Amazon Simple Storage Service Developer Guide.
  List<String>? get events;

  /// Specifies object key name filtering rules. For information about key name filtering, see Configuring Event Notifications in the Amazon Simple Storage Service Developer Guide.
  $NotificationConfigurationFilter? get filter;

  /// An optional unique identifier for configurations in a notification configuration. If you don't provide one, Amazon S3 will assign an ID.
  String? get id;

  /// The Amazon Resource Name (ARN) of the Amazon SNS topic to which Amazon S3 publishes a message when it detects events of the specified type.
  String? get topicArn;
}

/// A container for specifying the configuration for publication of messages to an Amazon Simple Notification Service (Amazon SNS) topic when Amazon S3 detects specified events. This data type is deprecated. Use TopicConfiguration instead.

extension TopicConfigurationXml on TopicConfiguration {
  static TopicConfiguration fromXml(XmlElement? xml) {
    List<String>? events;
    NotificationConfigurationFilter? filter;
    String? id;
    String? topicArn;
    events = eventsFromXml(xml);
    filter = NotificationConfigurationFilterXml.fromXml(getProp(xml, 'Filter'));
    id = getProp(xml, 'Id')?.innerText;
    topicArn =
        getProp(xml, 'Topic')?.innerText ?? getProp(xml, 'TopicArn')?.innerText;
    return TopicConfiguration.fromTrusted(
      events: events,
      filter: filter,
      id: id,
      topicArn: topicArn,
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

    if (topicArn != null) {
      children.add(XmlElement.tag('Topic', children: [XmlText(topicArn!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('TopicConfiguration', children: children).toXmlString(),
    );
  }
}

/// A container for specifying the configuration for publication of messages to an Amazon Simple Notification Service (Amazon SNS) topic when Amazon S3 detects specified events. This data type is deprecated. Use TopicConfiguration instead.
@ZorphyValue()
abstract class $TopicConfigurationDeprecated {
  ///  This member has been deprecated.
  String? get event;

  /// A collection of events related to objects
  String? get events;

  /// An optional unique identifier for configurations in a notification configuration. If you don't provide one, Amazon S3 will assign an ID.
  String? get id;

  /// Amazon SNS topic to which Amazon S3 will publish a message to report the specified events for the bucket.
  String? get topic;
}

/// Specifies when an object transitions to a specified storage class. For more information about Amazon S3 lifecycle configuration rules, see Transitioning Objects Using Amazon S3 Lifecycle in the Amazon Simple Storage Service Developer Guide.

extension TopicConfigurationDeprecatedXml on TopicConfigurationDeprecated {
  static TopicConfigurationDeprecated fromXml(XmlElement? xml) {
    String? event;
    String? events;
    String? id;
    String? topic;
    event = getProp(xml, 'Event')?.innerText;
    events = getProp(xml, 'Events')?.innerText;
    id = getProp(xml, 'Id')?.innerText;
    topic = getProp(xml, 'Topic')?.innerText;
    return TopicConfigurationDeprecated.fromTrusted(
      event: event,
      events: events,
      id: id,
      topic: topic,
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

    if (topic != null) {
      children.add(XmlElement.tag('Topic', children: [XmlText(topic!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'TopicConfigurationDeprecated',
        children: children,
      ).toXmlString(),
    );
  }
}

/// Describes the versioning state of an Amazon S3 bucket. For more information, see PUT Bucket versioning in the Amazon Simple Storage Service API Reference.
@ZorphyValue()
abstract class $VersioningConfiguration {
  /// Specifies whether MFA delete is enabled in the bucket versioning configuration. This element is only returned if the bucket has been configured with MFA delete. If the bucket has never been so configured, this element is not returned.
  String? get mFADelete;

  /// The versioning state of the bucket.
  String? get status;
}

/// Specifies website configuration parameters for an Amazon S3 bucket.

extension VersioningConfigurationXml on VersioningConfiguration {
  static VersioningConfiguration fromXml(XmlElement? xml) {
    String? mFADelete;
    String? status;
    mFADelete = getProp(xml, 'MFADelete')?.innerText;
    status = getProp(xml, 'Status')?.innerText;
    return VersioningConfiguration.fromTrusted(
      mFADelete: mFADelete,
      status: status,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (mFADelete != null) {
      children.add(
        XmlElement.tag('MFADelete', children: [XmlText(mFADelete!)]),
      );
    }

    if (status != null) {
      children.add(XmlElement.tag('Status', children: [XmlText(status!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'VersioningConfiguration',
        children: children,
      ).toXmlString(),
    );
  }
}

/// Specifies website configuration parameters for an Amazon S3 bucket.
@ZorphyValue()
abstract class $WebsiteConfiguration {
  /// The name of the error document for the website.
  $ErrorDocument? get errorDocument;

  /// The name of the index document for the website.
  $IndexDocument? get indexDocument;

  /// The redirect behavior for every request to this bucket's website endpoint.
  $RedirectAllRequestsTo? get redirectAllRequestsTo;

  /// Rules that define when a redirect is applied and the redirect behavior.
  $RoutingRule? get routingRules;
}

extension WebsiteConfigurationXml on WebsiteConfiguration {
  static WebsiteConfiguration fromXml(XmlElement? xml) {
    ErrorDocument? errorDocument;
    IndexDocument? indexDocument;
    RedirectAllRequestsTo? redirectAllRequestsTo;
    RoutingRule? routingRules;
    errorDocument = ErrorDocumentXml.fromXml(getProp(xml, 'ErrorDocument'));
    indexDocument = IndexDocumentXml.fromXml(getProp(xml, 'IndexDocument'));
    redirectAllRequestsTo = RedirectAllRequestsToXml.fromXml(
      getProp(xml, 'RedirectAllRequestsTo'),
    );
    routingRules = RoutingRuleXml.fromXml(getProp(xml, 'RoutingRules'));
    return WebsiteConfiguration.fromTrusted(
      errorDocument: errorDocument,
      indexDocument: indexDocument,
      redirectAllRequestsTo: redirectAllRequestsTo,
      routingRules: routingRules,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (errorDocument != null) {
      children.add(
        XmlElement.tag(
          'ErrorDocument',
          children:
              (errorDocument!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (indexDocument != null) {
      children.add(
        XmlElement.tag(
          'IndexDocument',
          children:
              (indexDocument!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (redirectAllRequestsTo != null) {
      children.add(
        XmlElement.tag(
          'RedirectAllRequestsTo',
          children: (redirectAllRequestsTo!.toXml() as XmlDocument)
              .rootElement
              .children,
        ),
      );
    }

    if (routingRules != null) {
      children.add(
        XmlElement.tag(
          'RoutingRules',
          children: (routingRules!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('WebsiteConfiguration', children: children).toXmlString(),
    );
  }
}
