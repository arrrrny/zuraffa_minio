part of '../minio_models_generated.dart';

/** notification models: Zorro schema classes and their XML codecs. */

/// A container for specifying the notification configuration of the bucket. If this element is empty, notifications are turned off for the bucket.
@ZorphyValue()
abstract class $NotificationConfiguration {
  /// Describes the AWS Lambda functions to invoke and the events for which to invoke them.
  List<$LambdaFunctionConfiguration>? get lambdaFunctionConfigurations;

  /// The Amazon Simple Queue Service queues to publish messages to and the events for which to publish messages.
  List<$QueueConfiguration>? get queueConfigurations;

  /// The topic to which notifications are sent and the events for which notifications are generated.
  List<$TopicConfiguration>? get topicConfigurations;
}

/// Container for specifying the AWS Lambda notification configuration.

extension NotificationConfigurationXml on NotificationConfiguration {
  static NotificationConfiguration fromXml(XmlElement? xml) {
    List<LambdaFunctionConfiguration>? lambdaFunctionConfigurations;
    List<QueueConfiguration>? queueConfigurations;
    List<TopicConfiguration>? topicConfigurations;
    lambdaFunctionConfigurations =
        configurationsFromXml<LambdaFunctionConfiguration>(
          xml,
          'CloudFunctionConfiguration',
          LambdaFunctionConfigurationXml.fromXml,
          wrapperName: 'LambdaFunctionConfigurations',
          wrapperItemName: 'LambdaFunctionConfiguration',
        );
    queueConfigurations = configurationsFromXml<QueueConfiguration>(
      xml,
      'QueueConfiguration',
      QueueConfigurationXml.fromXml,
      wrapperName: 'QueueConfigurations',
    );
    topicConfigurations = configurationsFromXml<TopicConfiguration>(
      xml,
      'TopicConfiguration',
      TopicConfigurationXml.fromXml,
      wrapperName: 'TopicConfigurations',
    );
    return NotificationConfiguration.fromTrusted(
      lambdaFunctionConfigurations: lambdaFunctionConfigurations,
      queueConfigurations: queueConfigurations,
      topicConfigurations: topicConfigurations,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (lambdaFunctionConfigurations != null) {
      for (final configuration in lambdaFunctionConfigurations!) {
        children.add(
          XmlElement.tag(
            'CloudFunctionConfiguration',
            children:
                (configuration.toXml() as XmlDocument).rootElement.children,
          ),
        );
      }
    }
    if (queueConfigurations != null) {
      for (final configuration in queueConfigurations!) {
        children.add(
          XmlElement.tag(
            'QueueConfiguration',
            children:
                (configuration.toXml() as XmlDocument).rootElement.children,
          ),
        );
      }
    }
    if (topicConfigurations != null) {
      for (final configuration in topicConfigurations!) {
        children.add(
          XmlElement.tag(
            'TopicConfiguration',
            children:
                (configuration.toXml() as XmlDocument).rootElement.children,
          ),
        );
      }
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'NotificationConfiguration',
        children: children,
      ).toXmlString(),
    );
  }
}

/// Container for specifying the AWS Lambda notification configuration.
@ZorphyValue()
abstract class $NotificationConfigurationDeprecated {
  /// Container for specifying the AWS Lambda notification configuration.
  $CloudFunctionConfiguration? get cloudFunctionConfiguration;

  /// This data type is deprecated. This data type specifies the configuration for publishing messages to an Amazon Simple Queue Service (Amazon SQS) queue when Amazon S3 detects specified events.
  $QueueConfigurationDeprecated? get queueConfiguration;

  /// This data type is deprecated. A container for specifying the configuration for publication of messages to an Amazon Simple Notification Service (Amazon SNS) topic when Amazon S3 detects specified events.
  $TopicConfigurationDeprecated? get topicConfiguration;
}

/// Specifies object key name filtering rules. For information about key name filtering, see Configuring Event Notifications in the Amazon Simple Storage Service Developer Guide.

extension NotificationConfigurationDeprecatedXml
    on NotificationConfigurationDeprecated {
  static NotificationConfigurationDeprecated fromXml(XmlElement? xml) {
    CloudFunctionConfiguration? cloudFunctionConfiguration;
    QueueConfigurationDeprecated? queueConfiguration;
    TopicConfigurationDeprecated? topicConfiguration;
    cloudFunctionConfiguration = CloudFunctionConfigurationXml.fromXml(
      getProp(xml, 'CloudFunctionConfiguration'),
    );
    queueConfiguration = QueueConfigurationDeprecatedXml.fromXml(
      getProp(xml, 'QueueConfiguration'),
    );
    topicConfiguration = TopicConfigurationDeprecatedXml.fromXml(
      getProp(xml, 'TopicConfiguration'),
    );
    return NotificationConfigurationDeprecated.fromTrusted(
      cloudFunctionConfiguration: cloudFunctionConfiguration,
      queueConfiguration: queueConfiguration,
      topicConfiguration: topicConfiguration,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (cloudFunctionConfiguration != null) {
      children.add(
        XmlElement.tag(
          'CloudFunctionConfiguration',
          children: (cloudFunctionConfiguration!.toXml() as XmlDocument)
              .rootElement
              .children,
        ),
      );
    }

    if (queueConfiguration != null) {
      children.add(
        XmlElement.tag(
          'QueueConfiguration',
          children:
              (queueConfiguration!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (topicConfiguration != null) {
      children.add(
        XmlElement.tag(
          'TopicConfiguration',
          children:
              (topicConfiguration!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'NotificationConfigurationDeprecated',
        children: children,
      ).toXmlString(),
    );
  }
}

/// Specifies object key name filtering rules. For information about key name filtering, see Configuring Event Notifications in the Amazon Simple Storage Service Developer Guide.
@ZorphyValue()
abstract class $NotificationConfigurationFilter {
  /// A container for object key name prefix and suffix filtering rules.
  $S3KeyFilter? get key;
}

/// An object consists of data and its descriptive metadata.

extension NotificationConfigurationFilterXml
    on NotificationConfigurationFilter {
  static NotificationConfigurationFilter fromXml(XmlElement? xml) {
    S3KeyFilter? key;
    key = S3KeyFilterXml.fromXml(getProp(xml, 'Key'));
    return NotificationConfigurationFilter.fromTrusted(key: key);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (key != null) {
      children.add(
        XmlElement.tag(
          'Key',
          children: (key!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'NotificationConfigurationFilter',
        children: children,
      ).toXmlString(),
    );
  }
}

/// An object consists of data and its descriptive metadata.
@ZorphyValue()
abstract class $S3Object {
  /// The entity tag is an MD5 hash of the object. ETag reflects only changes to the contents of an object, not its metadata.
  String? get eTag;

  /// The name that you assign to an object. You use the object key to retrieve the object.
  String? get key;

  /// The date the Object was Last Modified
  DateTime? get lastModified;

  /// The owner of the object
  $Owner? get owner;

  /// Size in bytes of the object
  int? get size;

  /// The class of storage used to store the object.
  String? get storageClass;
}

/// Object Identifier is unique value to identify objects.

extension S3ObjectXml on S3Object {
  static S3Object fromXml(XmlElement? xml) {
    String? eTag;
    String? key;
    DateTime? lastModified;
    Owner? owner;
    int? size;
    String? storageClass;
    eTag = getProp(xml, 'ETag')?.innerText;
    key = getProp(xml, 'Key')?.innerText;
    lastModified = DateTime.tryParse(
      getProp(xml, 'LastModified')?.innerText ?? '',
    );
    owner = OwnerXml.fromXml(getProp(xml, 'Owner'));
    size = int.tryParse(getProp(xml, 'Size')?.innerText ?? '');
    storageClass = getProp(xml, 'StorageClass')?.innerText;
    return S3Object.fromTrusted(
      eTag: eTag,
      key: key,
      lastModified: lastModified,
      owner: owner,
      size: size,
      storageClass: storageClass,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (eTag != null) {
      children.add(XmlElement.tag('ETag', children: [XmlText(eTag!)]));
    }

    if (key != null) {
      children.add(XmlElement.tag('Key', children: [XmlText(key!)]));
    }

    if (lastModified != null) {
      children.add(
        XmlElement.tag(
          'LastModified',
          children: [XmlText(lastModified!.toIso8601String())],
        ),
      );
    }

    if (owner != null) {
      children.add(
        XmlElement.tag(
          'Owner',
          children: (owner!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (size != null) {
      children.add(
        XmlElement.tag('Size', children: [XmlText(size.toString())]),
      );
    }

    if (storageClass != null) {
      children.add(
        XmlElement.tag('StorageClass', children: [XmlText(storageClass!)]),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('Object', children: children).toXmlString(),
    );
  }
}

/// Object Identifier is unique value to identify objects.
@ZorphyValue()
abstract class $ObjectIdentifier {
  /// Key name of the object to delete.
  String? get key;

  /// VersionId for the specific version of the object to delete.
  String? get versionId;
}

/// The container element for Object Lock configuration parameters.

extension ObjectIdentifierXml on ObjectIdentifier {
  static ObjectIdentifier fromXml(XmlElement? xml) {
    String? key;
    String? versionId;
    key = getProp(xml, 'Key')?.innerText;
    versionId = getProp(xml, 'VersionId')?.innerText;
    return ObjectIdentifier.fromTrusted(key: key, versionId: versionId);
  }

  XmlElement toXml() {
    final children = <XmlNode>[];
    if (key != null) {
      children.add(XmlElement.tag('Key', children: [XmlText(key!)]));
    }
    if (versionId != null) {
      children.add(
        XmlElement.tag('VersionId', children: [XmlText(versionId!)]),
      );
    }
    return XmlElement.tag('Object', children: children);
  }
}
