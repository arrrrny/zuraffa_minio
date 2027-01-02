part of '../minio_models_generated.dart';

/** analytics models: Zorro schema classes and their XML codecs. */

/// A conjunction (logical AND) of predicates, which is used in evaluating a metrics filter. The operator must have at least two predicates in any combination, and an object must match all of the predicates for the filter to apply.
@ZorphyValue()
abstract class $AnalyticsAndOperator {
  /// The prefix to use when evaluating an AND predicate: The prefix that an object must have to be included in the metrics results.
  String? get prefix;

  /// The list of tags to use when evaluating an AND predicate.
  $Tag? get tags;
}

///  Specifies the configuration and any analyses for the analytics filter of an Amazon S3 bucket.

extension AnalyticsAndOperatorXml on AnalyticsAndOperator {
  static AnalyticsAndOperator fromXml(XmlElement? xml) {
    String? prefix;
    Tag? tags;
    prefix = getProp(xml, 'Prefix')?.innerText;
    tags = TagXml.fromXml(getProp(xml, 'Tags'));
    return AnalyticsAndOperator.fromTrusted(prefix: prefix, tags: tags);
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
      XmlElement.tag('AnalyticsAndOperator', children: children).toXmlString(),
    );
  }
}

///  Specifies the configuration and any analyses for the analytics filter of an Amazon S3 bucket.
@ZorphyValue()
abstract class $AnalyticsConfiguration {
  /// The filter used to describe a set of objects for analyses. A filter must have exactly one prefix, one tag, or one conjunction (AnalyticsAndOperator). If no filter is provided, all objects will be considered in any analysis.
  $AnalyticsFilter? get filter;

  /// The ID that identifies the analytics configuration.
  String? get id;

  ///  Contains data related to access patterns to be collected and made available to analyze the tradeoffs between different storage classes.
  $StorageClassAnalysis? get storageClassAnalysis;
}

/// Where to publish the analytics results.

extension AnalyticsConfigurationXml on AnalyticsConfiguration {
  static AnalyticsConfiguration fromXml(XmlElement? xml) {
    AnalyticsFilter? filter;
    String? id;
    StorageClassAnalysis? storageClassAnalysis;
    filter = AnalyticsFilterXml.fromXml(getProp(xml, 'Filter'));
    id = getProp(xml, 'Id')?.innerText;
    storageClassAnalysis = StorageClassAnalysisXml.fromXml(
      getProp(xml, 'StorageClassAnalysis'),
    );
    return AnalyticsConfiguration.fromTrusted(
      filter: filter,
      id: id,
      storageClassAnalysis: storageClassAnalysis,
    );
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

    if (storageClassAnalysis != null) {
      children.add(
        XmlElement.tag(
          'StorageClassAnalysis',
          children: (storageClassAnalysis!.toXml() as XmlDocument)
              .rootElement
              .children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'AnalyticsConfiguration',
        children: children,
      ).toXmlString(),
    );
  }
}

/// Where to publish the analytics results.
@ZorphyValue()
abstract class $AnalyticsExportDestination {
  /// A destination signifying output to an S3 bucket.
  $AnalyticsS3BucketDestination? get s3BucketDestination;
}

/// The filter used to describe a set of objects for analyses. A filter must have exactly one prefix, one tag, or one conjunction (AnalyticsAndOperator). If no filter is provided, all objects will be considered in any analysis.

extension AnalyticsExportDestinationXml on AnalyticsExportDestination {
  static AnalyticsExportDestination fromXml(XmlElement? xml) {
    AnalyticsS3BucketDestination? s3BucketDestination;
    s3BucketDestination = AnalyticsS3BucketDestinationXml.fromXml(
      getProp(xml, 'S3BucketDestination'),
    );
    return AnalyticsExportDestination.fromTrusted(
      s3BucketDestination: s3BucketDestination,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (s3BucketDestination != null) {
      children.add(
        XmlElement.tag(
          'S3BucketDestination',
          children: (s3BucketDestination!.toXml() as XmlDocument)
              .rootElement
              .children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'AnalyticsExportDestination',
        children: children,
      ).toXmlString(),
    );
  }
}

/// The filter used to describe a set of objects for analyses. A filter must have exactly one prefix, one tag, or one conjunction (AnalyticsAndOperator). If no filter is provided, all objects will be considered in any analysis.
@ZorphyValue()
abstract class $AnalyticsFilter {
  /// A conjunction (logical AND) of predicates, which is used in evaluating an analytics filter. The operator must have at least two predicates.
  $AnalyticsAndOperator? get and;

  /// The prefix to use when evaluating an analytics filter.
  String? get prefix;

  /// The tag to use when evaluating an analytics filter.
  $Tag? get tag;
}

/// Contains information about where to publish the analytics results.

extension AnalyticsFilterXml on AnalyticsFilter {
  static AnalyticsFilter fromXml(XmlElement? xml) {
    AnalyticsAndOperator? and;
    String? prefix;
    Tag? tag;
    and = AnalyticsAndOperatorXml.fromXml(getProp(xml, 'And'));
    prefix = getProp(xml, 'Prefix')?.innerText;
    tag = TagXml.fromXml(getProp(xml, 'Tag'));
    return AnalyticsFilter.fromTrusted(and: and, prefix: prefix, tag: tag);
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
      XmlElement.tag('AnalyticsFilter', children: children).toXmlString(),
    );
  }
}

/// Contains information about where to publish the analytics results.
@ZorphyValue()
abstract class $AnalyticsS3BucketDestination {
  /// The Amazon Resource Name (ARN) of the bucket to which data is exported.
  String? get bucket;

  /// The account ID that owns the destination bucket. If no account ID is provided, the owner will not be validated prior to exporting data.
  String? get bucketAccountId;

  /// Specifies the file format used when exporting data to Amazon S3.
  String? get format;

  /// The prefix to use when exporting data. The prefix is prepended to all results.
  String? get prefix;
}

///  In terms of implementation, a Bucket is a resource. An Amazon S3 bucket name is globally unique, and the namespace is shared by all AWS accounts.

extension AnalyticsS3BucketDestinationXml on AnalyticsS3BucketDestination {
  static AnalyticsS3BucketDestination fromXml(XmlElement? xml) {
    String? bucket;
    String? bucketAccountId;
    String? format;
    String? prefix;
    bucket = getProp(xml, 'Bucket')?.innerText;
    bucketAccountId = getProp(xml, 'BucketAccountId')?.innerText;
    format = getProp(xml, 'Format')?.innerText;
    prefix = getProp(xml, 'Prefix')?.innerText;
    return AnalyticsS3BucketDestination.fromTrusted(
      bucket: bucket,
      bucketAccountId: bucketAccountId,
      format: format,
      prefix: prefix,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (bucket != null) {
      children.add(XmlElement.tag('Bucket', children: [XmlText(bucket!)]));
    }

    if (bucketAccountId != null) {
      children.add(
        XmlElement.tag(
          'BucketAccountId',
          children: [XmlText(bucketAccountId!)],
        ),
      );
    }

    if (format != null) {
      children.add(XmlElement.tag('Format', children: [XmlText(format!)]));
    }

    if (prefix != null) {
      children.add(XmlElement.tag('Prefix', children: [XmlText(prefix!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'AnalyticsS3BucketDestination',
        children: children,
      ).toXmlString(),
    );
  }
}

/// Specifies the days since the initiation of an incomplete multipart upload that Amazon S3 will wait before permanently removing all parts of the upload. For more information, see Aborting Incomplete Multipart Uploads Using a Bucket Lifecycle Policy in the Amazon Simple Storage Service Developer Guide.
@ZorphyValue()
abstract class $AbortIncompleteMultipartUpload {
  /// Specifies the number of days after which Amazon S3 aborts an incomplete multipart upload.
  int? get daysAfterInitiation;
}

/// Configures the transfer acceleration state for an Amazon S3 bucket. For more information, see Amazon S3 Transfer Acceleration in the Amazon Simple Storage Service Developer Guide.

extension AbortIncompleteMultipartUploadXml on AbortIncompleteMultipartUpload {
  static AbortIncompleteMultipartUpload fromXml(XmlElement? xml) {
    int? daysAfterInitiation;
    daysAfterInitiation = int.tryParse(
      getProp(xml, 'DaysAfterInitiation')?.innerText ?? '',
    );
    return AbortIncompleteMultipartUpload.fromTrusted(
      daysAfterInitiation: daysAfterInitiation,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (daysAfterInitiation != null) {
      children.add(
        XmlElement.tag(
          'DaysAfterInitiation',
          children: [XmlText(daysAfterInitiation.toString())],
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'AbortIncompleteMultipartUpload',
        children: children,
      ).toXmlString(),
    );
  }
}

/// Configures the transfer acceleration state for an Amazon S3 bucket. For more information, see Amazon S3 Transfer Acceleration in the Amazon Simple Storage Service Developer Guide.
@ZorphyValue()
abstract class $AccelerateConfiguration {
  /// Specifies the transfer acceleration status of the bucket.
  String? get status;
}

/// Contains the elements that set the ACL permissions for an object per grantee.

extension AccelerateConfigurationXml on AccelerateConfiguration {
  static AccelerateConfiguration fromXml(XmlElement? xml) {
    String? status;
    status = getProp(xml, 'Status')?.innerText;
    return AccelerateConfiguration.fromTrusted(status: status);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (status != null) {
      children.add(XmlElement.tag('Status', children: [XmlText(status!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'AccelerateConfiguration',
        children: children,
      ).toXmlString(),
    );
  }
}

/// Contains the elements that set the ACL permissions for an object per grantee.
@ZorphyValue()
abstract class $AccessControlPolicy {
  /// A list of grants.
  $Grant? get grants;

  /// Container for the bucket owner's display name and ID.
  $Owner? get owner;
}

/// A container for information about access control for replicas.

extension AccessControlPolicyXml on AccessControlPolicy {
  static AccessControlPolicy fromXml(XmlElement? xml) {
    Grant? grants;
    Owner? owner;
    grants = GrantXml.fromXml(getProp(xml, 'Grants'));
    owner = OwnerXml.fromXml(getProp(xml, 'Owner'));
    return AccessControlPolicy.fromTrusted(grants: grants, owner: owner);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (grants != null) {
      children.add(
        XmlElement.tag(
          'Grants',
          children: (grants!.toXml() as XmlDocument).rootElement.children,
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
    return XmlDocument.parse(
      XmlElement.tag('AccessControlPolicy', children: children).toXmlString(),
    );
  }
}

/// A container for information about access control for replicas.
@ZorphyValue()
abstract class $AccessControlTranslation {
  /// Specifies the replica ownership. For default and valid values, see PUT bucket replication in the Amazon Simple Storage Service API Reference.
  String? get owner;
}

/// A conjunction (logical AND) of predicates, which is used in evaluating a metrics filter. The operator must have at least two predicates in any combination, and an object must match all of the predicates for the filter to apply.

extension AccessControlTranslationXml on AccessControlTranslation {
  static AccessControlTranslation fromXml(XmlElement? xml) {
    String? owner;
    owner = getProp(xml, 'Owner')?.innerText;
    return AccessControlTranslation.fromTrusted(owner: owner);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (owner != null) {
      children.add(XmlElement.tag('Owner', children: [XmlText(owner!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'AccessControlTranslation',
        children: children,
      ).toXmlString(),
    );
  }
}
