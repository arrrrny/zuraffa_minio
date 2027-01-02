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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'Tag',
      nest: () {
        if (key != null) {
          builder.element('Key', nest: key);
        }

        if (value != null) {
          builder.element('Value', nest: value);
        }
      },
    );
    return builder.buildDocument();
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
    tagSet = fromXmlOrNull<Tag>(xml, 'TagSet', TagXml.fromXml);
    return Tagging.fromTrusted(tagSet: tagSet);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'Tagging',
      nest: () {
        if (tagSet != null) {
          builder.element(
            'TagSet',
            nest: (tagSet!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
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
    grantee = fromXmlOrNull<Grantee>(xml, 'Grantee', GranteeXml.fromXml);
    permission = getProp(xml, 'Permission')?.innerText;
    return TargetGrant.fromTrusted(grantee: grantee, permission: permission);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'TargetGrant',
      nest: () {
        if (grantee != null) {
          builder.element(
            'Grantee',
            nest: (grantee!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (permission != null) {
          builder.element('Permission', nest: permission);
        }
      },
    );
    return builder.buildDocument();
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
    filter = fromXmlOrNull<NotificationConfigurationFilter>(
      xml,
      'Filter',
      NotificationConfigurationFilterXml.fromXml,
    );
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'TopicConfiguration',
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

        if (topicArn != null) {
          builder.element('Topic', nest: topicArn);
        }
      },
    );
    return builder.buildDocument();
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'TopicConfigurationDeprecated',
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

        if (topic != null) {
          builder.element('Topic', nest: topic);
        }
      },
    );
    return builder.buildDocument();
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'VersioningConfiguration',
      nest: () {
        if (mFADelete != null) {
          builder.element('MFADelete', nest: mFADelete);
        }

        if (status != null) {
          builder.element('Status', nest: status);
        }
      },
    );
    return builder.buildDocument();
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
    errorDocument = fromXmlOrNull<ErrorDocument>(
      xml,
      'ErrorDocument',
      ErrorDocumentXml.fromXml,
    );
    indexDocument = fromXmlOrNull<IndexDocument>(
      xml,
      'IndexDocument',
      IndexDocumentXml.fromXml,
    );
    redirectAllRequestsTo = fromXmlOrNull<RedirectAllRequestsTo>(
      xml,
      'RedirectAllRequestsTo',
      RedirectAllRequestsToXml.fromXml,
    );
    routingRules = fromXmlOrNull<RoutingRule>(
      xml,
      'RoutingRules',
      RoutingRuleXml.fromXml,
    );
    return WebsiteConfiguration.fromTrusted(
      errorDocument: errorDocument,
      indexDocument: indexDocument,
      redirectAllRequestsTo: redirectAllRequestsTo,
      routingRules: routingRules,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'WebsiteConfiguration',
      nest: () {
        if (errorDocument != null) {
          builder.element(
            'ErrorDocument',
            nest: (errorDocument!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (indexDocument != null) {
          builder.element(
            'IndexDocument',
            nest: (indexDocument!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (redirectAllRequestsTo != null) {
          builder.element(
            'RedirectAllRequestsTo',
            nest: (redirectAllRequestsTo!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (routingRules != null) {
          builder.element(
            'RoutingRules',
            nest: (routingRules!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}
