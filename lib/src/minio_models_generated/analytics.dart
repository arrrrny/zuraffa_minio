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
    tags = fromXmlOrNull<Tag>(xml, 'Tags', TagXml.fromXml);
    return AnalyticsAndOperator.fromTrusted(prefix: prefix, tags: tags);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'AnalyticsAndOperator',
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
    filter = fromXmlOrNull<AnalyticsFilter>(
      xml,
      'Filter',
      AnalyticsFilterXml.fromXml,
    );
    id = getProp(xml, 'Id')?.innerText;
    storageClassAnalysis = fromXmlOrNull<StorageClassAnalysis>(
      xml,
      'StorageClassAnalysis',
      StorageClassAnalysisXml.fromXml,
    );
    return AnalyticsConfiguration.fromTrusted(
      filter: filter,
      id: id,
      storageClassAnalysis: storageClassAnalysis,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'AnalyticsConfiguration',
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

        if (storageClassAnalysis != null) {
          builder.element(
            'StorageClassAnalysis',
            nest: (storageClassAnalysis!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }
      },
    );
    return builder.buildDocument();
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
    s3BucketDestination = fromXmlOrNull<AnalyticsS3BucketDestination>(
      xml,
      'S3BucketDestination',
      AnalyticsS3BucketDestinationXml.fromXml,
    );
    return AnalyticsExportDestination.fromTrusted(
      s3BucketDestination: s3BucketDestination,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'AnalyticsExportDestination',
      nest: () {
        if (s3BucketDestination != null) {
          builder.element(
            'S3BucketDestination',
            nest: (s3BucketDestination!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }
      },
    );
    return builder.buildDocument();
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
    and = fromXmlOrNull<AnalyticsAndOperator>(
      xml,
      'And',
      AnalyticsAndOperatorXml.fromXml,
    );
    prefix = getProp(xml, 'Prefix')?.innerText;
    tag = fromXmlOrNull<Tag>(xml, 'Tag', TagXml.fromXml);
    return AnalyticsFilter.fromTrusted(and: and, prefix: prefix, tag: tag);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'AnalyticsFilter',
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'AnalyticsS3BucketDestination',
      nest: () {
        if (bucket != null) {
          builder.element('Bucket', nest: bucket);
        }

        if (bucketAccountId != null) {
          builder.element('BucketAccountId', nest: bucketAccountId);
        }

        if (format != null) {
          builder.element('Format', nest: format);
        }

        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }
      },
    );
    return builder.buildDocument();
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'AbortIncompleteMultipartUpload',
      nest: () {
        if (daysAfterInitiation != null) {
          builder.element(
            'DaysAfterInitiation',
            nest: daysAfterInitiation.toString(),
          );
        }
      },
    );
    return builder.buildDocument();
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'AccelerateConfiguration',
      nest: () {
        if (status != null) {
          builder.element('Status', nest: status);
        }
      },
    );
    return builder.buildDocument();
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
    grants = fromXmlOrNull<Grant>(xml, 'Grants', GrantXml.fromXml);
    owner = fromXmlOrNull<Owner>(xml, 'Owner', OwnerXml.fromXml);
    return AccessControlPolicy.fromTrusted(grants: grants, owner: owner);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'AccessControlPolicy',
      nest: () {
        if (grants != null) {
          builder.element(
            'Grants',
            nest: (grants!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (owner != null) {
          builder.element(
            'Owner',
            nest: (owner!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'AccessControlTranslation',
      nest: () {
        if (owner != null) {
          builder.element('Owner', nest: owner);
        }
      },
    );
    return builder.buildDocument();
  }
}
