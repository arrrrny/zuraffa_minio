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
    rules = ReplicationRuleXml.fromXml(getProp(xml, 'Rules'));
    return ReplicationConfiguration.fromTrusted(role: role, rules: rules);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (role != null) {
      children.add(XmlElement.tag('Role', children: [XmlText(role!)]));
    }

    if (rules != null) {
      children.add(
        XmlElement.tag(
          'Rules',
          children: (rules!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'ReplicationConfiguration',
        children: children,
      ).toXmlString(),
    );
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
    deleteMarkerReplication = DeleteMarkerReplicationXml.fromXml(
      getProp(xml, 'DeleteMarkerReplication'),
    );
    destination = DestinationXml.fromXml(getProp(xml, 'Destination'));
    existingObjectReplication = ExistingObjectReplicationXml.fromXml(
      getProp(xml, 'ExistingObjectReplication'),
    );
    filter = ReplicationRuleFilterXml.fromXml(getProp(xml, 'Filter'));
    iD = getProp(xml, 'ID')?.innerText;
    prefix = getProp(xml, 'Prefix')?.innerText;
    priority = int.tryParse(getProp(xml, 'Priority')?.innerText ?? '');
    sourceSelectionCriteria = SourceSelectionCriteriaXml.fromXml(
      getProp(xml, 'SourceSelectionCriteria'),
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
    final children = <XmlNode>[];
    if (deleteMarkerReplication != null) {
      children.add(
        XmlElement.tag(
          'DeleteMarkerReplication',
          children: (deleteMarkerReplication!.toXml() as XmlDocument)
              .rootElement
              .children,
        ),
      );
    }

    if (destination != null) {
      children.add(
        XmlElement.tag(
          'Destination',
          children: (destination!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (existingObjectReplication != null) {
      children.add(
        XmlElement.tag(
          'ExistingObjectReplication',
          children: (existingObjectReplication!.toXml() as XmlDocument)
              .rootElement
              .children,
        ),
      );
    }

    if (filter != null) {
      children.add(
        XmlElement.tag(
          'Filter',
          children: (filter!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (iD != null) {
      children.add(XmlElement.tag('ID', children: [XmlText(iD!)]));
    }

    if (prefix != null) {
      children.add(XmlElement.tag('Prefix', children: [XmlText(prefix!)]));
    }

    if (priority != null) {
      children.add(
        XmlElement.tag('Priority', children: [XmlText(priority.toString())]),
      );
    }

    if (sourceSelectionCriteria != null) {
      children.add(
        XmlElement.tag(
          'SourceSelectionCriteria',
          children: (sourceSelectionCriteria!.toXml() as XmlDocument)
              .rootElement
              .children,
        ),
      );
    }

    if (status != null) {
      children.add(XmlElement.tag('Status', children: [XmlText(status!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('ReplicationRule', children: children).toXmlString(),
    );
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
    tags = TagXml.fromXml(getProp(xml, 'Tags'));
    return ReplicationRuleAndOperator.fromTrusted(prefix: prefix, tags: tags);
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
      XmlElement.tag(
        'ReplicationRuleAndOperator',
        children: children,
      ).toXmlString(),
    );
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
    and = ReplicationRuleAndOperatorXml.fromXml(getProp(xml, 'And'));
    prefix = getProp(xml, 'Prefix')?.innerText;
    tag = TagXml.fromXml(getProp(xml, 'Tag'));
    return ReplicationRuleFilter.fromTrusted(
      and: and,
      prefix: prefix,
      tag: tag,
    );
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
      XmlElement.tag('ReplicationRuleFilter', children: children).toXmlString(),
    );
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
    time = ReplicationTimeValueXml.fromXml(getProp(xml, 'Time'));
    return ReplicationTime.fromTrusted(status: status, time: time);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (status != null) {
      children.add(XmlElement.tag('Status', children: [XmlText(status!)]));
    }

    if (time != null) {
      children.add(
        XmlElement.tag(
          'Time',
          children: (time!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('ReplicationTime', children: children).toXmlString(),
    );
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
    final children = <XmlNode>[];
    if (minutes != null) {
      children.add(
        XmlElement.tag('Minutes', children: [XmlText(minutes.toString())]),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('ReplicationTimeValue', children: children).toXmlString(),
    );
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
    final children = <XmlNode>[];
    if (payer != null) {
      children.add(XmlElement.tag('Payer', children: [XmlText(payer!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'RequestPaymentConfiguration',
        children: children,
      ).toXmlString(),
    );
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
    final children = <XmlNode>[];
    if (enabled != null) {
      children.add(
        XmlElement.tag(
          'Enabled',
          children: [XmlText(enabled! ? 'TRUE' : 'FALSE')],
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('RequestProgress', children: children).toXmlString(),
    );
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
    glacierJobParameters = GlacierJobParametersXml.fromXml(
      getProp(xml, 'GlacierJobParameters'),
    );
    outputLocation = OutputLocationXml.fromXml(getProp(xml, 'OutputLocation'));
    selectParameters = SelectParametersXml.fromXml(
      getProp(xml, 'SelectParameters'),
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
    final children = <XmlNode>[];
    if (days != null) {
      children.add(
        XmlElement.tag('Days', children: [XmlText(days.toString())]),
      );
    }

    if (description != null) {
      children.add(
        XmlElement.tag('Description', children: [XmlText(description!)]),
      );
    }

    if (glacierJobParameters != null) {
      children.add(
        XmlElement.tag(
          'GlacierJobParameters',
          children: (glacierJobParameters!.toXml() as XmlDocument)
              .rootElement
              .children,
        ),
      );
    }

    if (outputLocation != null) {
      children.add(
        XmlElement.tag(
          'OutputLocation',
          children:
              (outputLocation!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (selectParameters != null) {
      children.add(
        XmlElement.tag(
          'SelectParameters',
          children:
              (selectParameters!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (tier != null) {
      children.add(XmlElement.tag('Tier', children: [XmlText(tier!)]));
    }

    if (type != null) {
      children.add(XmlElement.tag('Type', children: [XmlText(type!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('RestoreRequest', children: children).toXmlString(),
    );
  }
}
