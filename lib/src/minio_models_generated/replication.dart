part of '../minio_models_generated.dart';

/** replication models: Zorro schema classes and their XML codecs. */

/// A container for replication rules. You can add up to 1,000 rules. The maximum size of a replication configuration is 2 MB.
@ZorphyValue()
abstract class $ReplicationConfiguration {
  /// The Amazon Resource Name (ARN) of the AWS Identity and Access Management (IAM) role that Amazon S3 assumes when replicating objects. For more information, see How to Set Up Replication in the Amazon Simple Storage Service Developer Guide.
  String? get role;

  /// A container for one or more replication rules. A replication configuration must have at least one rule and can contain a maximum of 1,000 rules.
  $ReplicationRule? get rules;
}

/// Specifies which Amazon S3 objects to replicate and where to store the replicas.

extension ReplicationConfigurationXml on ReplicationConfiguration {
  static ReplicationConfiguration fromXml(XmlElement? xml) {
    String? role;
    ReplicationRule? rules;
    role = getProp(xml, 'Role')?.innerText;
    rules = fromXmlOrNull<ReplicationRule>(
      xml,
      'Rules',
      ReplicationRuleXml.fromXml,
    );
    return ReplicationConfiguration.fromTrusted(role: role, rules: rules);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ReplicationConfiguration',
      nest: () {
        if (role != null) {
          builder.element('Role', nest: role);
        }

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

/// Specifies which Amazon S3 objects to replicate and where to store the replicas.
@ZorphyValue()
abstract class $ReplicationRule {
  /// Specifies whether Amazon S3 replicates the delete markers. If you specify a Filter, you must specify this element. However, in the latest version of replication configuration (when Filter is specified), Amazon S3 doesn't replicate delete markers. Therefore, the DeleteMarkerReplication element can contain only <Status>Disabled</Status>. For an example configuration, see Basic Rule Configuration.
  $DeleteMarkerReplication? get deleteMarkerReplication;

  /// A container for information about the replication destination and its configurations including enabling the S3 Replication Time Control (S3 RTC).
  $Destination? get destination;

  /// Type: ExistingObjectReplication data type
  $ExistingObjectReplication? get existingObjectReplication;

  /// A filter that identifies the subset of objects to which the replication rule applies. A Filter must specify exactly one Prefix, Tag, or an And child element.
  $ReplicationRuleFilter? get filter;

  /// A unique identifier for the rule. The maximum value is 255 characters.
  String? get iD;

  ///  This member has been deprecated.
  String? get prefix;

  /// The priority associated with the rule. If you specify multiple rules in a replication configuration, Amazon S3 prioritizes the rules to prevent conflicts when filtering. If two or more rules identify the same object based on a specified filter, the rule with higher priority takes precedence. For example:
  int? get priority;

  /// A container that describes additional filters for identifying the source objects that you want to replicate. You can choose to enable or disable the replication of these objects. Currently, Amazon S3 supports only the filter that you can specify for objects created with server-side encryption using a customer master key (CMK) stored in AWS Key Management Service (SSE-KMS).
  $SourceSelectionCriteria? get sourceSelectionCriteria;

  /// Specifies whether the rule is enabled.
  String? get status;
}

/// A container for specifying rule filters. The filters determine the subset of objects to which the rule applies. This element is required only if you specify more than one filter.

extension ReplicationRuleXml on ReplicationRule {
  static ReplicationRule fromXml(XmlElement? xml) {
    DeleteMarkerReplication? deleteMarkerReplication;
    Destination? destination;
    ExistingObjectReplication? existingObjectReplication;
    ReplicationRuleFilter? filter;
    String? iD;
    String? prefix;
    int? priority;
    SourceSelectionCriteria? sourceSelectionCriteria;
    String? status;
    deleteMarkerReplication = fromXmlOrNull<DeleteMarkerReplication>(
      xml,
      'DeleteMarkerReplication',
      DeleteMarkerReplicationXml.fromXml,
    );
    destination = fromXmlOrNull<Destination>(
      xml,
      'Destination',
      DestinationXml.fromXml,
    );
    existingObjectReplication = fromXmlOrNull<ExistingObjectReplication>(
      xml,
      'ExistingObjectReplication',
      ExistingObjectReplicationXml.fromXml,
    );
    filter = fromXmlOrNull<ReplicationRuleFilter>(
      xml,
      'Filter',
      ReplicationRuleFilterXml.fromXml,
    );
    iD = getProp(xml, 'ID')?.innerText;
    prefix = getProp(xml, 'Prefix')?.innerText;
    priority = int.tryParse(getProp(xml, 'Priority')?.innerText ?? '');
    sourceSelectionCriteria = fromXmlOrNull<SourceSelectionCriteria>(
      xml,
      'SourceSelectionCriteria',
      SourceSelectionCriteriaXml.fromXml,
    );
    status = getProp(xml, 'Status')?.innerText;
    return ReplicationRule.fromTrusted(
      deleteMarkerReplication: deleteMarkerReplication,
      destination: destination,
      existingObjectReplication: existingObjectReplication,
      filter: filter,
      iD: iD,
      prefix: prefix,
      priority: priority,
      sourceSelectionCriteria: sourceSelectionCriteria,
      status: status,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ReplicationRule',
      nest: () {
        if (deleteMarkerReplication != null) {
          builder.element(
            'DeleteMarkerReplication',
            nest: (deleteMarkerReplication!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (destination != null) {
          builder.element(
            'Destination',
            nest: (destination!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (existingObjectReplication != null) {
          builder.element(
            'ExistingObjectReplication',
            nest: (existingObjectReplication!.toXml() as XmlDocument)
                .rootElement
                .children,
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

        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (priority != null) {
          builder.element('Priority', nest: priority.toString());
        }

        if (sourceSelectionCriteria != null) {
          builder.element(
            'SourceSelectionCriteria',
            nest: (sourceSelectionCriteria!.toXml() as XmlDocument)
                .rootElement
                .children,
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

/// A container for specifying rule filters. The filters determine the subset of objects to which the rule applies. This element is required only if you specify more than one filter.
@ZorphyValue()
abstract class $ReplicationRuleAndOperator {
  /// An object key name prefix that identifies the subset of objects to which the rule applies.
  String? get prefix;

  /// An array of tags containing key and value pairs.
  $Tag? get tags;
}

/// A filter that identifies the subset of objects to which the replication rule applies. A Filter must specify exactly one Prefix, Tag, or an And child element.

extension ReplicationRuleAndOperatorXml on ReplicationRuleAndOperator {
  static ReplicationRuleAndOperator fromXml(XmlElement? xml) {
    String? prefix;
    Tag? tags;
    prefix = getProp(xml, 'Prefix')?.innerText;
    tags = fromXmlOrNull<Tag>(xml, 'Tags', TagXml.fromXml);
    return ReplicationRuleAndOperator.fromTrusted(prefix: prefix, tags: tags);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ReplicationRuleAndOperator',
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

/// A filter that identifies the subset of objects to which the replication rule applies. A Filter must specify exactly one Prefix, Tag, or an And child element.
@ZorphyValue()
abstract class $ReplicationRuleFilter {
  /// A container for specifying rule filters. The filters determine the subset of objects to which the rule applies. This element is required only if you specify more than one filter. For example:
  $ReplicationRuleAndOperator? get and;

  /// An object key name prefix that identifies the subset of objects to which the rule applies.
  String? get prefix;

  /// A container for specifying a tag key and value.
  $Tag? get tag;
}

///  A container specifying S3 Replication Time Control (S3 RTC) related information, including whether S3 RTC is enabled and the time when all objects and operations on objects must be replicated. Must be specified together with a Metrics block.

extension ReplicationRuleFilterXml on ReplicationRuleFilter {
  static ReplicationRuleFilter fromXml(XmlElement? xml) {
    ReplicationRuleAndOperator? and;
    String? prefix;
    Tag? tag;
    and = fromXmlOrNull<ReplicationRuleAndOperator>(
      xml,
      'And',
      ReplicationRuleAndOperatorXml.fromXml,
    );
    prefix = getProp(xml, 'Prefix')?.innerText;
    tag = fromXmlOrNull<Tag>(xml, 'Tag', TagXml.fromXml);
    return ReplicationRuleFilter.fromTrusted(
      and: and,
      prefix: prefix,
      tag: tag,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ReplicationRuleFilter',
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

///  A container specifying S3 Replication Time Control (S3 RTC) related information, including whether S3 RTC is enabled and the time when all objects and operations on objects must be replicated. Must be specified together with a Metrics block.
@ZorphyValue()
abstract class $ReplicationTime {
  ///  Specifies whether the replication time is enabled.
  String? get status;

  ///  A container specifying the time by which replication should be complete for all objects and operations on objects.
  $ReplicationTimeValue? get time;
}

///  A container specifying the time value for S3 Replication Time Control (S3 RTC) and replication metrics EventThreshold.

extension ReplicationTimeXml on ReplicationTime {
  static ReplicationTime fromXml(XmlElement? xml) {
    String? status;
    ReplicationTimeValue? time;
    status = getProp(xml, 'Status')?.innerText;
    time = fromXmlOrNull<ReplicationTimeValue>(
      xml,
      'Time',
      ReplicationTimeValueXml.fromXml,
    );
    return ReplicationTime.fromTrusted(status: status, time: time);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ReplicationTime',
      nest: () {
        if (status != null) {
          builder.element('Status', nest: status);
        }

        if (time != null) {
          builder.element(
            'Time',
            nest: (time!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

///  A container specifying the time value for S3 Replication Time Control (S3 RTC) and replication metrics EventThreshold.
@ZorphyValue()
abstract class $ReplicationTimeValue {
  ///  Contains an integer specifying time in minutes.
  int? get minutes;
}

/// Container for Payer.

extension ReplicationTimeValueXml on ReplicationTimeValue {
  static ReplicationTimeValue fromXml(XmlElement? xml) {
    int? minutes;
    minutes = int.tryParse(getProp(xml, 'Minutes')?.innerText ?? '');
    return ReplicationTimeValue.fromTrusted(minutes: minutes);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ReplicationTimeValue',
      nest: () {
        if (minutes != null) {
          builder.element('Minutes', nest: minutes.toString());
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Container for Payer.
@ZorphyValue()
abstract class $RequestPaymentConfiguration {
  /// Specifies who pays for the download and request fees.
  String? get payer;
}

/// Container for specifying if periodic QueryProgress messages should be sent.

extension RequestPaymentConfigurationXml on RequestPaymentConfiguration {
  static RequestPaymentConfiguration fromXml(XmlElement? xml) {
    String? payer;
    payer = getProp(xml, 'Payer')?.innerText;
    return RequestPaymentConfiguration.fromTrusted(payer: payer);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'RequestPaymentConfiguration',
      nest: () {
        if (payer != null) {
          builder.element('Payer', nest: payer);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Container for specifying if periodic QueryProgress messages should be sent.
@ZorphyValue()
abstract class $RequestProgress {
  /// Specifies whether periodic QueryProgress frames should be sent. Valid values: TRUE, FALSE. Default value: FALSE.
  bool? get enabled;
}

/// Container for restore job parameters.

extension RequestProgressXml on RequestProgress {
  static RequestProgress fromXml(XmlElement? xml) {
    bool? enabled;
    enabled = getProp(xml, 'Enabled')?.innerText.toUpperCase() == 'TRUE';
    return RequestProgress.fromTrusted(enabled: enabled);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'RequestProgress',
      nest: () {
        if (enabled != null) {
          builder.element('Enabled', nest: enabled! ? 'TRUE' : 'FALSE');
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Container for restore job parameters.
@ZorphyValue()
abstract class $RestoreRequest {
  /// Lifetime of the active copy in days. Do not use with restores that specify OutputLocation.
  int? get days;

  /// The optional description for the job.
  String? get description;

  /// S3 Glacier related parameters pertaining to this job. Do not use with restores that specify OutputLocation.
  $GlacierJobParameters? get glacierJobParameters;

  /// Describes the location where the restore job's output is stored.
  $OutputLocation? get outputLocation;

  /// Describes the parameters for Select job types.
  $SelectParameters? get selectParameters;

  /// S3 Glacier retrieval tier at which the restore will be processed.
  String? get tier;

  /// Type of restore request.
  String? get type;
}

/// Specifies the redirect behavior and when a redirect is applied.

extension RestoreRequestXml on RestoreRequest {
  static RestoreRequest fromXml(XmlElement? xml) {
    int? days;
    String? description;
    GlacierJobParameters? glacierJobParameters;
    OutputLocation? outputLocation;
    SelectParameters? selectParameters;
    String? tier;
    String? type;
    days = int.tryParse(getProp(xml, 'Days')?.innerText ?? '');
    description = getProp(xml, 'Description')?.innerText;
    glacierJobParameters = fromXmlOrNull<GlacierJobParameters>(
      xml,
      'GlacierJobParameters',
      GlacierJobParametersXml.fromXml,
    );
    outputLocation = fromXmlOrNull<OutputLocation>(
      xml,
      'OutputLocation',
      OutputLocationXml.fromXml,
    );
    selectParameters = fromXmlOrNull<SelectParameters>(
      xml,
      'SelectParameters',
      SelectParametersXml.fromXml,
    );
    tier = getProp(xml, 'Tier')?.innerText;
    type = getProp(xml, 'Type')?.innerText;
    return RestoreRequest.fromTrusted(
      days: days,
      description: description,
      glacierJobParameters: glacierJobParameters,
      outputLocation: outputLocation,
      selectParameters: selectParameters,
      tier: tier,
      type: type,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'RestoreRequest',
      nest: () {
        if (days != null) {
          builder.element('Days', nest: days.toString());
        }

        if (description != null) {
          builder.element('Description', nest: description);
        }

        if (glacierJobParameters != null) {
          builder.element(
            'GlacierJobParameters',
            nest: (glacierJobParameters!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (outputLocation != null) {
          builder.element(
            'OutputLocation',
            nest: (outputLocation!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (selectParameters != null) {
          builder.element(
            'SelectParameters',
            nest:
                (selectParameters!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (tier != null) {
          builder.element('Tier', nest: tier);
        }

        if (type != null) {
          builder.element('Type', nest: type);
        }
      },
    );
    return builder.buildDocument();
  }
}
