part of '../minio_models_generated.dart';

/** logging metadata models: Zorro schema classes and their XML codecs. */

/// Describes where logs are stored and the prefix that Amazon S3 assigns to all log object keys for a bucket. For more information, see PUT Bucket logging in the Amazon Simple Storage Service API Reference.
@ZorphyValue()
abstract class $LoggingEnabled {
  /// Specifies the bucket where you want Amazon S3 to store server access logs. You can have your logs delivered to any bucket that you own, including the same bucket that is being logged. You can also configure multiple buckets to deliver their logs to the same target bucket. In this case, you should choose a different TargetPrefix for each source bucket so that the delivered log files can be distinguished by key.
  String? get targetBucket;

  /// Container for granting information.
  $TargetGrant? get targetGrants;

  /// A prefix for all log object keys. If you store log files from multiple Amazon S3 buckets in a single bucket, you can use a prefix to distinguish which log files came from which bucket.
  String? get targetPrefix;
}

/// A metadata key-value pair to store with an object.

extension LoggingEnabledXml on LoggingEnabled {
  static LoggingEnabled fromXml(XmlElement? xml) {
    String? targetBucket;
    TargetGrant? targetGrants;
    String? targetPrefix;
    targetBucket = getProp(xml, 'TargetBucket')?.innerText;
    targetGrants = TargetGrantXml.fromXml(getProp(xml, 'TargetGrants'));
    targetPrefix = getProp(xml, 'TargetPrefix')?.innerText;
    return LoggingEnabled.fromTrusted(
      targetBucket: targetBucket,
      targetGrants: targetGrants,
      targetPrefix: targetPrefix,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (targetBucket != null) {
      children.add(
        XmlElement.tag('TargetBucket', children: [XmlText(targetBucket!)]),
      );
    }

    if (targetGrants != null) {
      children.add(
        XmlElement.tag(
          'TargetGrants',
          children: (targetGrants!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (targetPrefix != null) {
      children.add(
        XmlElement.tag('TargetPrefix', children: [XmlText(targetPrefix!)]),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('LoggingEnabled', children: children).toXmlString(),
    );
  }
}

/// A metadata key-value pair to store with an object.
@ZorphyValue()
abstract class $MetadataEntry {
  /// Name of the Object.
  String? get name;

  /// Value of the Object.
  String? get value;
}

///  A container specifying replication metrics-related settings enabling metrics and Amazon S3 events for S3 Replication Time Control (S3 RTC). Must be specified together with a ReplicationTime block.

extension MetadataEntryXml on MetadataEntry {
  static MetadataEntry fromXml(XmlElement? xml) {
    String? name;
    String? value;
    name = getProp(xml, 'Name')?.innerText;
    value = getProp(xml, 'Value')?.innerText;
    return MetadataEntry.fromTrusted(name: name, value: value);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (name != null) {
      children.add(XmlElement.tag('Name', children: [XmlText(name!)]));
    }

    if (value != null) {
      children.add(XmlElement.tag('Value', children: [XmlText(value!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('MetadataEntry', children: children).toXmlString(),
    );
  }
}

/// Specifies JSON as object's input serialization format.
@ZorphyValue()
abstract class $JSONInput {
  /// The type of JSON. Valid values: Document, Lines.
  String? get type;
}

/// Specifies JSON as request's output serialization format.

extension JSONInputXml on JSONInput {
  static JSONInput fromXml(XmlElement? xml) {
    String? type;
    type = getProp(xml, 'Type')?.innerText;
    return JSONInput.fromTrusted(type: type);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (type != null) {
      children.add(XmlElement.tag('Type', children: [XmlText(type!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('JSONInput', children: children).toXmlString(),
    );
  }
}

/// Specifies JSON as request's output serialization format.
@ZorphyValue()
abstract class $JSONOutput {
  /// The value used to separate individual records in the output.
  String? get recordDelimiter;
}

/// A container for specifying the configuration for AWS Lambda notifications.

extension JSONOutputXml on JSONOutput {
  static JSONOutput fromXml(XmlElement? xml) {
    String? recordDelimiter;
    recordDelimiter = getProp(xml, 'RecordDelimiter')?.innerText;
    return JSONOutput.fromTrusted(recordDelimiter: recordDelimiter);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (recordDelimiter != null) {
      children.add(
        XmlElement.tag(
          'RecordDelimiter',
          children: [XmlText(recordDelimiter!)],
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('JSONOutput', children: children).toXmlString(),
    );
  }
}

/// A container for specifying the configuration for AWS Lambda notifications.
@ZorphyValue()
abstract class $LambdaFunctionConfiguration {
  /// The Amazon S3 bucket event for which to invoke the AWS Lambda function. For more information, see Supported Event Types in the Amazon Simple Storage Service Developer Guide.
  List<String>? get events;

  /// Specifies object key name filtering rules. For information about key name filtering, see Configuring Event Notifications in the Amazon Simple Storage Service Developer Guide.
  $NotificationConfigurationFilter? get filter;

  /// An optional unique identifier for configurations in a notification configuration. If you don't provide one, Amazon S3 will assign an ID.
  String? get id;

  /// The Amazon Resource Name (ARN) of the AWS Lambda function that Amazon S3 invokes when the specified event type occurs.
  String? get lambdaFunctionArn;
}

/// Container for lifecycle rules. You can add as many as 1000 rules.

extension LambdaFunctionConfigurationXml on LambdaFunctionConfiguration {
  static LambdaFunctionConfiguration fromXml(XmlElement? xml) {
    List<String>? events;
    NotificationConfigurationFilter? filter;
    String? id;
    String? lambdaFunctionArn;
    events = eventsFromXml(xml);
    filter = NotificationConfigurationFilterXml.fromXml(getProp(xml, 'Filter'));
    id = getProp(xml, 'Id')?.innerText;
    lambdaFunctionArn =
        getProp(xml, 'CloudFunction')?.innerText ??
        getProp(xml, 'LambdaFunctionArn')?.innerText;
    return LambdaFunctionConfiguration.fromTrusted(
      events: events,
      filter: filter,
      id: id,
      lambdaFunctionArn: lambdaFunctionArn,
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

    if (lambdaFunctionArn != null) {
      children.add(
        XmlElement.tag(
          'CloudFunction',
          children: [XmlText(lambdaFunctionArn!)],
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'LambdaFunctionConfiguration',
        children: children,
      ).toXmlString(),
    );
  }
}
