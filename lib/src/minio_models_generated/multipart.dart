part of '../minio_models_generated.dart';

/** multipart models: Zorro schema classes and their XML codecs. */

/// Container for the MultipartUpload for the Amazon S3 object.
@ZorphyValue()
abstract class $MultipartUpload {
  /// Date and time at which the multipart upload was initiated.
  DateTime? get initiated;

  /// Identifies who initiated the multipart upload.
  $Initiator? get initiator;

  /// Key of the object for which the multipart upload was initiated.
  String? get key;

  /// Specifies the owner of the object that is part of the multipart upload.
  $Owner? get owner;

  /// The class of storage used to store the object.
  String? get storageClass;

  /// Upload ID that identifies the multipart upload.
  String? get uploadId;
}

/// Specifies when noncurrent object versions expire. Upon expiration, Amazon S3 permanently deletes the noncurrent object versions. You set this lifecycle configuration action on a bucket that has versioning enabled (or suspended) to request that Amazon S3 delete noncurrent object versions at a specific period in the object's lifetime.

extension MultipartUploadXml on MultipartUpload {
  static MultipartUpload fromXml(XmlElement? xml) {
    DateTime? initiated;
    Initiator? initiator;
    String? key;
    Owner? owner;
    String? storageClass;
    String? uploadId;
    initiated = DateTime.tryParse(getProp(xml, 'Initiated')?.innerText ?? '');
    initiator = InitiatorXml.fromXml(getProp(xml, 'Initiator'));
    key = getProp(xml, 'Key')?.innerText;
    owner = OwnerXml.fromXml(getProp(xml, 'Owner'));
    storageClass = getProp(xml, 'StorageClass')?.innerText;
    uploadId = getProp(xml, 'UploadId')?.innerText;
    return MultipartUpload.fromTrusted(
      initiated: initiated,
      initiator: initiator,
      key: key,
      owner: owner,
      storageClass: storageClass,
      uploadId: uploadId,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (initiated != null) {
      children.add(
        XmlElement.tag(
          'Initiated',
          children: [XmlText(initiated!.toIso8601String())],
        ),
      );
    }

    if (initiator != null) {
      children.add(
        XmlElement.tag(
          'Initiator',
          children: (initiator!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (key != null) {
      children.add(XmlElement.tag('Key', children: [XmlText(key!)]));
    }

    if (owner != null) {
      children.add(
        XmlElement.tag(
          'Owner',
          children: (owner!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (storageClass != null) {
      children.add(
        XmlElement.tag('StorageClass', children: [XmlText(storageClass!)]),
      );
    }

    if (uploadId != null) {
      children.add(XmlElement.tag('UploadId', children: [XmlText(uploadId!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('MultipartUpload', children: children).toXmlString(),
    );
  }
}

///  A container specifying replication metrics-related settings enabling metrics and Amazon S3 events for S3 Replication Time Control (S3 RTC). Must be specified together with a ReplicationTime block.
@ZorphyValue()
abstract class $Metrics {
  ///  A container specifying the time threshold for emitting the s3:Replication:OperationMissedThreshold event.
  $ReplicationTimeValue? get eventThreshold;

  ///  Specifies whether the replication metrics are enabled.
  String? get status;
}

/// A conjunction (logical AND) of predicates, which is used in evaluating a metrics filter. The operator must have at least two predicates, and an object must match all of the predicates in order for the filter to apply.

extension MetricsXml on Metrics {
  static Metrics fromXml(XmlElement? xml) {
    ReplicationTimeValue? eventThreshold;
    String? status;
    eventThreshold = ReplicationTimeValueXml.fromXml(
      getProp(xml, 'EventThreshold'),
    );
    status = getProp(xml, 'Status')?.innerText;
    return Metrics.fromTrusted(eventThreshold: eventThreshold, status: status);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (eventThreshold != null) {
      children.add(
        XmlElement.tag(
          'EventThreshold',
          children:
              (eventThreshold!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (status != null) {
      children.add(XmlElement.tag('Status', children: [XmlText(status!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('Metrics', children: children).toXmlString(),
    );
  }
}

/// A conjunction (logical AND) of predicates, which is used in evaluating a metrics filter. The operator must have at least two predicates, and an object must match all of the predicates in order for the filter to apply.
@ZorphyValue()
abstract class $MetricsAndOperator {
  /// The prefix used when evaluating an AND predicate.
  String? get prefix;

  /// The list of tags used when evaluating an AND predicate.
  $Tag? get tags;
}

/// Specifies a metrics configuration for the CloudWatch request metrics (specified by the metrics configuration ID) from an Amazon S3 bucket. If you're updating an existing metrics configuration, note that this is a full replacement of the existing metrics configuration. If you don't include the elements you want to keep, they are erased. For more information, see PUT Bucket metrics in the Amazon Simple Storage Service API Reference.

extension MetricsAndOperatorXml on MetricsAndOperator {
  static MetricsAndOperator fromXml(XmlElement? xml) {
    String? prefix;
    Tag? tags;
    prefix = getProp(xml, 'Prefix')?.innerText;
    tags = TagXml.fromXml(getProp(xml, 'Tags'));
    return MetricsAndOperator.fromTrusted(prefix: prefix, tags: tags);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (prefix != null) {
      children.add(XmlElement.tag('Prefix', children: [XmlText(prefix!)]));
    }

    if (tags != null) {
      children.add(
        XmlElement.tag(
          'Tags',
          children: (tags!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('MetricsAndOperator', children: children).toXmlString(),
    );
  }
}

/// Specifies a metrics configuration for the CloudWatch request metrics (specified by the metrics configuration ID) from an Amazon S3 bucket. If you're updating an existing metrics configuration, note that this is a full replacement of the existing metrics configuration. If you don't include the elements you want to keep, they are erased. For more information, see PUT Bucket metrics in the Amazon Simple Storage Service API Reference.
@ZorphyValue()
abstract class $MetricsConfiguration {
  /// Specifies a metrics configuration filter. The metrics configuration will only include objects that meet the filter's criteria. A filter must be a prefix, a tag, or a conjunction (MetricsAndOperator).
  $MetricsFilter? get filter;

  /// The ID used to identify the metrics configuration.
  String? get id;
}

/// Specifies a metrics configuration filter. The metrics configuration only includes objects that meet the filter's criteria. A filter must be a prefix, a tag, or a conjunction (MetricsAndOperator).

extension MetricsConfigurationXml on MetricsConfiguration {
  static MetricsConfiguration fromXml(XmlElement? xml) {
    MetricsFilter? filter;
    String? id;
    filter = MetricsFilterXml.fromXml(getProp(xml, 'Filter'));
    id = getProp(xml, 'Id')?.innerText;
    return MetricsConfiguration.fromTrusted(filter: filter, id: id);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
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
    return XmlDocument.parse(
      XmlElement.tag('MetricsConfiguration', children: children).toXmlString(),
    );
  }
}

/// Specifies a metrics configuration filter. The metrics configuration only includes objects that meet the filter's criteria. A filter must be a prefix, a tag, or a conjunction (MetricsAndOperator).
@ZorphyValue()
abstract class $MetricsFilter {
  /// A conjunction (logical AND) of predicates, which is used in evaluating a metrics filter. The operator must have at least two predicates, and an object must match all of the predicates in order for the filter to apply.
  $MetricsAndOperator? get and;

  /// The prefix used when evaluating a metrics filter.
  String? get prefix;

  /// The tag used when evaluating a metrics filter.
  $Tag? get tag;
}

/// Container for the MultipartUpload for the Amazon S3 object.

extension MetricsFilterXml on MetricsFilter {
  static MetricsFilter fromXml(XmlElement? xml) {
    MetricsAndOperator? and;
    String? prefix;
    Tag? tag;
    and = MetricsAndOperatorXml.fromXml(getProp(xml, 'And'));
    prefix = getProp(xml, 'Prefix')?.innerText;
    tag = TagXml.fromXml(getProp(xml, 'Tag'));
    return MetricsFilter.fromTrusted(and: and, prefix: prefix, tag: tag);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (and != null) {
      children.add(
        XmlElement.tag(
          'And',
          children: (and!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (prefix != null) {
      children.add(XmlElement.tag('Prefix', children: [XmlText(prefix!)]));
    }

    if (tag != null) {
      children.add(
        XmlElement.tag(
          'Tag',
          children: (tag!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('MetricsFilter', children: children).toXmlString(),
    );
  }
}
