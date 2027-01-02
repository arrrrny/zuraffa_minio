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
    initiator = fromXmlOrNull<Initiator>(
      xml,
      'Initiator',
      InitiatorXml.fromXml,
    );
    key = getProp(xml, 'Key')?.innerText;
    owner = fromXmlOrNull<Owner>(xml, 'Owner', OwnerXml.fromXml);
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'MultipartUpload',
      nest: () {
        if (initiated != null) {
          builder.element('Initiated', nest: initiated!.toIso8601String());
        }

        if (initiator != null) {
          builder.element(
            'Initiator',
            nest: (initiator!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (key != null) {
          builder.element('Key', nest: key);
        }

        if (owner != null) {
          builder.element(
            'Owner',
            nest: (owner!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (storageClass != null) {
          builder.element('StorageClass', nest: storageClass);
        }

        if (uploadId != null) {
          builder.element('UploadId', nest: uploadId);
        }
      },
    );
    return builder.buildDocument();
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
    eventThreshold = fromXmlOrNull<ReplicationTimeValue>(
      xml,
      'EventThreshold',
      ReplicationTimeValueXml.fromXml,
    );
    status = getProp(xml, 'Status')?.innerText;
    return Metrics.fromTrusted(eventThreshold: eventThreshold, status: status);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'Metrics',
      nest: () {
        if (eventThreshold != null) {
          builder.element(
            'EventThreshold',
            nest: (eventThreshold!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (status != null) {
          builder.element('Status', nest: status);
        }
      },
    );
    return builder.buildDocument();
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
    tags = fromXmlOrNull<Tag>(xml, 'Tags', TagXml.fromXml);
    return MetricsAndOperator.fromTrusted(prefix: prefix, tags: tags);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'MetricsAndOperator',
      nest: () {
        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (tags != null) {
          builder.element(
            'Tags',
            nest: (tags!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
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
    filter = fromXmlOrNull<MetricsFilter>(
      xml,
      'Filter',
      MetricsFilterXml.fromXml,
    );
    id = getProp(xml, 'Id')?.innerText;
    return MetricsConfiguration.fromTrusted(filter: filter, id: id);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'MetricsConfiguration',
      nest: () {
        if (filter != null) {
          builder.element(
            'Filter',
            nest: (filter!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (id != null) {
          builder.element('Id', nest: id);
        }
      },
    );
    return builder.buildDocument();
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
    and = fromXmlOrNull<MetricsAndOperator>(
      xml,
      'And',
      MetricsAndOperatorXml.fromXml,
    );
    prefix = getProp(xml, 'Prefix')?.innerText;
    tag = fromXmlOrNull<Tag>(xml, 'Tag', TagXml.fromXml);
    return MetricsFilter.fromTrusted(and: and, prefix: prefix, tag: tag);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'MetricsFilter',
      nest: () {
        if (and != null) {
          builder.element(
            'And',
            nest: (and!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (tag != null) {
          builder.element(
            'Tag',
            nest: (tag!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}
