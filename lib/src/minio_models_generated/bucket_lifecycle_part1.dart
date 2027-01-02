part of '../minio_models_generated.dart';

/** bucket lifecycle part1 models: Zorro schema classes and their XML codecs. */

///  In terms of implementation, a Bucket is a resource. An Amazon S3 bucket name is globally unique, and the namespace is shared by all AWS accounts.
@ZorphyValue()
abstract class $Bucket {
  /// Date the bucket was created.
  DateTime? get creationDate;

  /// The name of the bucket.
  String get name;
}

/// Specifies the lifecycle configuration for objects in an Amazon S3 bucket. For more information, see Object Lifecycle Management in the Amazon Simple Storage Service Developer Guide.

extension BucketXml on Bucket {
  static Bucket fromXml(XmlElement? xml) {
    return Bucket.fromTrusted(
      creationDate: DateTime.tryParse(
        getProp(xml, 'CreationDate')?.innerText ?? '',
      ),
      name: getProp(xml, 'Name')!.innerText,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'Bucket',
      nest: () {
        if (creationDate != null) {
          builder.element(
            'CreationDate',
            nest: creationDate!.toIso8601String(),
          );
        }

        builder.element('Name', nest: name);
      },
    );
    return builder.buildDocument();
  }
}

/// Specifies the lifecycle configuration for objects in an Amazon S3 bucket. For more information, see Object Lifecycle Management in the Amazon Simple Storage Service Developer Guide.
@ZorphyValue()
abstract class $BucketLifecycleConfiguration {
  /// A lifecycle rule for individual objects in an Amazon S3 bucket.
  $LifecycleRule? get rules;
}

/// Container for logging status information.

extension BucketLifecycleConfigurationXml on BucketLifecycleConfiguration {
  static BucketLifecycleConfiguration fromXml(XmlElement? xml) {
    LifecycleRule? rules;
    rules = fromXmlOrNull<LifecycleRule>(
      xml,
      'Rules',
      LifecycleRuleXml.fromXml,
    );
    return BucketLifecycleConfiguration.fromTrusted(rules: rules);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'BucketLifecycleConfiguration',
      nest: () {
        if (rules != null) {
          builder.element(
            'Rules',
            nest: (rules!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Container for logging status information.
@ZorphyValue()
abstract class $BucketLoggingStatus {
  /// Describes where logs are stored and the prefix that Amazon S3 assigns to all log object keys for a bucket. For more information, see PUT Bucket logging in the Amazon Simple Storage Service API Reference.
  $LoggingEnabled? get loggingEnabled;
}

/// Container for specifying the AWS Lambda notification configuration.

extension BucketLoggingStatusXml on BucketLoggingStatus {
  static BucketLoggingStatus fromXml(XmlElement? xml) {
    LoggingEnabled? loggingEnabled;
    loggingEnabled = fromXmlOrNull<LoggingEnabled>(
      xml,
      'LoggingEnabled',
      LoggingEnabledXml.fromXml,
    );
    return BucketLoggingStatus.fromTrusted(loggingEnabled: loggingEnabled);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'BucketLoggingStatus',
      nest: () {
        if (loggingEnabled != null) {
          builder.element(
            'LoggingEnabled',
            nest: (loggingEnabled!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Container for lifecycle rules. You can add as many as 1000 rules.
@ZorphyValue()
abstract class $LifecycleConfiguration {
  /// Specifies lifecycle configuration rules for an Amazon S3 bucket.
  $Rule? get rules;
}

/// Container for the expiration for the lifecycle of the object.

extension LifecycleConfigurationXml on LifecycleConfiguration {
  static LifecycleConfiguration fromXml(XmlElement? xml) {
    Rule? rules;
    rules = fromXmlOrNull<Rule>(xml, 'Rules', RuleXml.fromXml);
    return LifecycleConfiguration.fromTrusted(rules: rules);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'LifecycleConfiguration',
      nest: () {
        if (rules != null) {
          builder.element(
            'Rules',
            nest: (rules!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Container for the expiration for the lifecycle of the object.
@ZorphyValue()
abstract class $LifecycleExpiration {
  /// Indicates at what date the object is to be moved or deleted. Should be in GMT ISO 8601 Format.
  DateTime? get date;

  /// Indicates the lifetime, in days, of the objects that are subject to the rule. The value must be a non-zero positive integer.
  int? get days;

  /// Indicates whether Amazon S3 will remove a delete marker with no noncurrent versions. If set to true, the delete marker will be expired; if set to false the policy takes no action. This cannot be specified with Days or Date in a Lifecycle Expiration Policy.
  bool? get expiredObjectDeleteMarker;
}

/// A lifecycle rule for individual objects in an Amazon S3 bucket.

extension LifecycleExpirationXml on LifecycleExpiration {
  static LifecycleExpiration fromXml(XmlElement? xml) {
    DateTime? date;
    int? days;
    bool? expiredObjectDeleteMarker;
    date = DateTime.tryParse(getProp(xml, 'Date')?.innerText ?? '');
    days = int.tryParse(getProp(xml, 'Days')?.innerText ?? '');
    expiredObjectDeleteMarker =
        getProp(xml, 'ExpiredObjectDeleteMarker')?.innerText.toUpperCase() ==
        'TRUE';
    return LifecycleExpiration.fromTrusted(
      date: date,
      days: days,
      expiredObjectDeleteMarker: expiredObjectDeleteMarker,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'LifecycleExpiration',
      nest: () {
        if (date != null) {
          builder.element('Date', nest: date!.toIso8601String());
        }

        if (days != null) {
          builder.element('Days', nest: days.toString());
        }

        if (expiredObjectDeleteMarker != null) {
          builder.element(
            'ExpiredObjectDeleteMarker',
            nest: expiredObjectDeleteMarker! ? 'TRUE' : 'FALSE',
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

/// A lifecycle rule for individual objects in an Amazon S3 bucket.
@ZorphyValue()
abstract class $LifecycleRule {
  /// Specifies the days since the initiation of an incomplete multipart upload that Amazon S3 will wait before permanently removing all parts of the upload. For more information, see Aborting Incomplete Multipart Uploads Using a Bucket Lifecycle Policy in the Amazon Simple Storage Service Developer Guide.
  $AbortIncompleteMultipartUpload? get abortIncompleteMultipartUpload;

  /// Specifies the expiration for the lifecycle of the object in the form of date, days and, whether the object has a delete marker.
  $LifecycleExpiration? get expiration;

  /// The Filter is used to identify objects that a Lifecycle Rule applies to. A Filter must have exactly one of Prefix, Tag, or And specified.
  $LifecycleRuleFilter? get filter;

  /// Unique identifier for the rule. The value cannot be longer than 255 characters.
  String? get iD;

  /// Specifies when noncurrent object versions expire. Upon expiration, Amazon S3 permanently deletes the noncurrent object versions. You set this lifecycle configuration action on a bucket that has versioning enabled (or suspended) to request that Amazon S3 delete noncurrent object versions at a specific period in the object's lifetime.
  $NoncurrentVersionExpiration? get noncurrentVersionExpiration;

  ///  Specifies the transition rule for the lifecycle rule that describes when noncurrent objects transition to a specific storage class. If your bucket is versioning-enabled (or versioning is suspended), you can set this action to request that Amazon S3 transition noncurrent object versions to a specific storage class at a set period in the object's lifetime.
  $NoncurrentVersionTransition? get noncurrentVersionTransitions;

  ///  This member has been deprecated.
  String? get prefix;

  /// If 'Enabled', the rule is currently being applied. If 'Disabled', the rule is not currently being applied.
  String? get status;

  /// Specifies when an Amazon S3 object transitions to a specified storage class.
  $Transition? get transitions;
}

/// This is used in a Lifecycle Rule Filter to apply a logical AND to two or more predicates. The Lifecycle Rule will apply to any object matching all of the predicates configured inside the And operator.

extension LifecycleRuleXml on LifecycleRule {
  static LifecycleRule fromXml(XmlElement? xml) {
    AbortIncompleteMultipartUpload? abortIncompleteMultipartUpload;
    LifecycleExpiration? expiration;
    LifecycleRuleFilter? filter;
    String? iD;
    NoncurrentVersionExpiration? noncurrentVersionExpiration;
    NoncurrentVersionTransition? noncurrentVersionTransitions;
    String? prefix;
    String? status;
    Transition? transitions;
    abortIncompleteMultipartUpload =
        fromXmlOrNull<AbortIncompleteMultipartUpload>(
          xml,
          'AbortIncompleteMultipartUpload',
          AbortIncompleteMultipartUploadXml.fromXml,
        );
    expiration = fromXmlOrNull<LifecycleExpiration>(
      xml,
      'Expiration',
      LifecycleExpirationXml.fromXml,
    );
    filter = fromXmlOrNull<LifecycleRuleFilter>(
      xml,
      'Filter',
      LifecycleRuleFilterXml.fromXml,
    );
    iD = getProp(xml, 'ID')?.innerText;
    noncurrentVersionExpiration = fromXmlOrNull<NoncurrentVersionExpiration>(
      xml,
      'NoncurrentVersionExpiration',
      NoncurrentVersionExpirationXml.fromXml,
    );
    noncurrentVersionTransitions = fromXmlOrNull<NoncurrentVersionTransition>(
      xml,
      'NoncurrentVersionTransitions',
      NoncurrentVersionTransitionXml.fromXml,
    );
    prefix = getProp(xml, 'Prefix')?.innerText;
    status = getProp(xml, 'Status')?.innerText;
    transitions = fromXmlOrNull<Transition>(
      xml,
      'Transitions',
      TransitionXml.fromXml,
    );
    return LifecycleRule.fromTrusted(
      abortIncompleteMultipartUpload: abortIncompleteMultipartUpload,
      expiration: expiration,
      filter: filter,
      iD: iD,
      noncurrentVersionExpiration: noncurrentVersionExpiration,
      noncurrentVersionTransitions: noncurrentVersionTransitions,
      prefix: prefix,
      status: status,
      transitions: transitions,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'LifecycleRule',
      nest: () {
        if (abortIncompleteMultipartUpload != null) {
          builder.element(
            'AbortIncompleteMultipartUpload',
            nest: (abortIncompleteMultipartUpload!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (expiration != null) {
          builder.element(
            'Expiration',
            nest: (expiration!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (filter != null) {
          builder.element(
            'Filter',
            nest: (filter!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (iD != null) {
          builder.element('ID', nest: iD);
        }

        if (noncurrentVersionExpiration != null) {
          builder.element(
            'NoncurrentVersionExpiration',
            nest: (noncurrentVersionExpiration!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (noncurrentVersionTransitions != null) {
          builder.element(
            'NoncurrentVersionTransitions',
            nest: (noncurrentVersionTransitions!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (status != null) {
          builder.element('Status', nest: status);
        }

        if (transitions != null) {
          builder.element(
            'Transitions',
            nest: (transitions!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

/// This is used in a Lifecycle Rule Filter to apply a logical AND to two or more predicates. The Lifecycle Rule will apply to any object matching all of the predicates configured inside the And operator.
@ZorphyValue()
abstract class $LifecycleRuleAndOperator {
  /// Prefix identifying one or more objects to which the rule applies.
  String? get prefix;

  /// All of these tags must exist in the object's tag set in order for the rule to apply.
  $Tag? get tags;
}

/// The Filter is used to identify objects that a Lifecycle Rule applies to. A Filter must have exactly one of Prefix, Tag, or And specified.

extension LifecycleRuleAndOperatorXml on LifecycleRuleAndOperator {
  static LifecycleRuleAndOperator fromXml(XmlElement? xml) {
    String? prefix;
    Tag? tags;
    prefix = getProp(xml, 'Prefix')?.innerText;
    tags = fromXmlOrNull<Tag>(xml, 'Tags', TagXml.fromXml);
    return LifecycleRuleAndOperator.fromTrusted(prefix: prefix, tags: tags);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'LifecycleRuleAndOperator',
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

/// The Filter is used to identify objects that a Lifecycle Rule applies to. A Filter must have exactly one of Prefix, Tag, or And specified.
@ZorphyValue()
abstract class $LifecycleRuleFilter {
  /// This is used in a Lifecycle Rule Filter to apply a logical AND to two or more predicates. The Lifecycle Rule will apply to any object matching all of the predicates configured inside the And operator.
  $LifecycleRuleAndOperator? get and;

  /// Prefix identifying one or more objects to which the rule applies.
  String? get prefix;

  /// This tag must exist in the object's tag set in order for the rule to apply.
  $Tag? get tag;
}

/// Describes where logs are stored and the prefix that Amazon S3 assigns to all log object keys for a bucket. For more information, see PUT Bucket logging in the Amazon Simple Storage Service API Reference.

extension LifecycleRuleFilterXml on LifecycleRuleFilter {
  static LifecycleRuleFilter fromXml(XmlElement? xml) {
    LifecycleRuleAndOperator? and;
    String? prefix;
    Tag? tag;
    and = fromXmlOrNull<LifecycleRuleAndOperator>(
      xml,
      'And',
      LifecycleRuleAndOperatorXml.fromXml,
    );
    prefix = getProp(xml, 'Prefix')?.innerText;
    tag = fromXmlOrNull<Tag>(xml, 'Tag', TagXml.fromXml);
    return LifecycleRuleFilter.fromTrusted(and: and, prefix: prefix, tag: tag);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'LifecycleRuleFilter',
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

/// Specifies when noncurrent object versions expire. Upon expiration, Amazon S3 permanently deletes the noncurrent object versions. You set this lifecycle configuration action on a bucket that has versioning enabled (or suspended) to request that Amazon S3 delete noncurrent object versions at a specific period in the object's lifetime.
@ZorphyValue()
abstract class $NoncurrentVersionExpiration {
  /// Specifies the number of days an object is noncurrent before Amazon S3 can perform the associated action. For information about the noncurrent days calculations, see How Amazon S3 Calculates When an Object Became Noncurrent in the Amazon Simple Storage Service Developer Guide.
  int? get noncurrentDays;
}

/// Container for the transition rule that describes when noncurrent objects transition to the STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER, or DEEP_ARCHIVE storage class. If your bucket is versioning-enabled (or versioning is suspended), you can set this action to request that Amazon S3 transition noncurrent object versions to the STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER, or DEEP_ARCHIVE storage class at a specific period in the object's lifetime.

extension NoncurrentVersionExpirationXml on NoncurrentVersionExpiration {
  static NoncurrentVersionExpiration fromXml(XmlElement? xml) {
    int? noncurrentDays;
    noncurrentDays = int.tryParse(
      getProp(xml, 'NoncurrentDays')?.innerText ?? '',
    );
    return NoncurrentVersionExpiration.fromTrusted(
      noncurrentDays: noncurrentDays,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'NoncurrentVersionExpiration',
      nest: () {
        if (noncurrentDays != null) {
          builder.element('NoncurrentDays', nest: noncurrentDays.toString());
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Container for the transition rule that describes when noncurrent objects transition to the STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER, or DEEP_ARCHIVE storage class. If your bucket is versioning-enabled (or versioning is suspended), you can set this action to request that Amazon S3 transition noncurrent object versions to the STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER, or DEEP_ARCHIVE storage class at a specific period in the object's lifetime.
@ZorphyValue()
abstract class $NoncurrentVersionTransition {
  /// Specifies the number of days an object is noncurrent before Amazon S3 can perform the associated action. For information about the noncurrent days calculations, see How Amazon S3 Calculates How Long an Object Has Been Noncurrent in the Amazon Simple Storage Service Developer Guide.
  int? get noncurrentDays;

  /// The class of storage used to store the object.
  String? get storageClass;
}

/// A container for specifying the notification configuration of the bucket. If this element is empty, notifications are turned off for the bucket.

extension NoncurrentVersionTransitionXml on NoncurrentVersionTransition {
  static NoncurrentVersionTransition fromXml(XmlElement? xml) {
    int? noncurrentDays;
    String? storageClass;
    noncurrentDays = int.tryParse(
      getProp(xml, 'NoncurrentDays')?.innerText ?? '',
    );
    storageClass = getProp(xml, 'StorageClass')?.innerText;
    return NoncurrentVersionTransition.fromTrusted(
      noncurrentDays: noncurrentDays,
      storageClass: storageClass,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'NoncurrentVersionTransition',
      nest: () {
        if (noncurrentDays != null) {
          builder.element('NoncurrentDays', nest: noncurrentDays.toString());
        }

        if (storageClass != null) {
          builder.element('StorageClass', nest: storageClass);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Specifies data related to access patterns to be collected and made available to analyze the tradeoffs between different storage classes for an Amazon S3 bucket.
@ZorphyValue()
abstract class $StorageClassAnalysis {
  /// Specifies how data related to the storage class analysis for an Amazon S3 bucket should be exported.
  $StorageClassAnalysisDataExport? get dataExport;
}

/// Container for data related to the storage class analysis for an Amazon S3 bucket for export.

extension StorageClassAnalysisXml on StorageClassAnalysis {
  static StorageClassAnalysis fromXml(XmlElement? xml) {
    StorageClassAnalysisDataExport? dataExport;
    dataExport = fromXmlOrNull<StorageClassAnalysisDataExport>(
      xml,
      'DataExport',
      StorageClassAnalysisDataExportXml.fromXml,
    );
    return StorageClassAnalysis.fromTrusted(dataExport: dataExport);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'StorageClassAnalysis',
      nest: () {
        if (dataExport != null) {
          builder.element(
            'DataExport',
            nest: (dataExport!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}
