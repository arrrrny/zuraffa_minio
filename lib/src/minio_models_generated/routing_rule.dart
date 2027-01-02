part of '../minio_models_generated.dart';

/** routing rule models: Zorro schema classes and their XML codecs. */

/// Specifies the redirect behavior and when a redirect is applied.
@ZorphyValue()
abstract class $RoutingRule {
  /// A container for describing a condition that must be met for the specified redirect to apply. For example, 1. If request is for pages in the /docs folder, redirect to the /documents folder. 2. If request results in HTTP error 4xx, redirect request to another host where you might process the error.
  $Condition? get condition;

  /// Container for redirect information. You can redirect requests to another host, to another page, or with another protocol. In the event of an error, you can specify a different error code to return.
  $Redirect? get redirect;
}

/// Specifies lifecycle rules for an Amazon S3 bucket. For more information, see Put Bucket Lifecycle Configuration in the Amazon Simple Storage Service API Reference. For examples, see Put Bucket Lifecycle Configuration Examples

extension RoutingRuleXml on RoutingRule {
  static RoutingRule fromXml(XmlElement? xml) {
    Condition? condition;
    Redirect? redirect;
    condition = ConditionXml.fromXml(getProp(xml, 'Condition'));
    redirect = RedirectXml.fromXml(getProp(xml, 'Redirect'));
    return RoutingRule.fromTrusted(condition: condition, redirect: redirect);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (condition != null) {
      children.add(
        XmlElement.tag(
          'Condition',
          children: (condition!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (redirect != null) {
      children.add(
        XmlElement.tag(
          'Redirect',
          children: (redirect!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('RoutingRule', children: children).toXmlString(),
    );
  }
}

/// Specifies lifecycle rules for an Amazon S3 bucket. For more information, see Put Bucket Lifecycle Configuration in the Amazon Simple Storage Service API Reference. For examples, see Put Bucket Lifecycle Configuration Examples
@ZorphyValue()
abstract class $Rule {
  /// Specifies the days since the initiation of an incomplete multipart upload that Amazon S3 will wait before permanently removing all parts of the upload. For more information, see Aborting Incomplete Multipart Uploads Using a Bucket Lifecycle Policy in the Amazon Simple Storage Service Developer Guide.
  $AbortIncompleteMultipartUpload? get abortIncompleteMultipartUpload;

  /// Specifies the expiration for the lifecycle of the object.
  $LifecycleExpiration? get expiration;

  /// Unique identifier for the rule. The value can't be longer than 255 characters.
  String? get iD;

  /// Specifies when noncurrent object versions expire. Upon expiration, Amazon S3 permanently deletes the noncurrent object versions. You set this lifecycle configuration action on a bucket that has versioning enabled (or suspended) to request that Amazon S3 delete noncurrent object versions at a specific period in the object's lifetime.
  $NoncurrentVersionExpiration? get noncurrentVersionExpiration;

  /// Container for the transition rule that describes when noncurrent objects transition to the STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER, or DEEP_ARCHIVE storage class. If your bucket is versioning-enabled (or versioning is suspended), you can set this action to request that Amazon S3 transition noncurrent object versions to the STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER, or DEEP_ARCHIVE storage class at a specific period in the object's lifetime.
  $NoncurrentVersionTransition? get noncurrentVersionTransition;

  /// Object key prefix that identifies one or more objects to which this rule applies.
  String? get prefix;

  /// If Enabled, the rule is currently being applied. If Disabled, the rule is not currently being applied.
  String? get status;

  /// Specifies when an object transitions to a specified storage class. For more information about Amazon S3 lifecycle configuration rules, see Transitioning Objects Using Amazon S3 Lifecycle in the Amazon Simple Storage Service Developer Guide.
  $Transition? get transition;
}

/// A container for object key name prefix and suffix filtering rules.

extension RuleXml on Rule {
  static Rule fromXml(XmlElement? xml) {
    AbortIncompleteMultipartUpload? abortIncompleteMultipartUpload;
    LifecycleExpiration? expiration;
    String? iD;
    NoncurrentVersionExpiration? noncurrentVersionExpiration;
    NoncurrentVersionTransition? noncurrentVersionTransition;
    String? prefix;
    String? status;
    Transition? transition;
    abortIncompleteMultipartUpload = AbortIncompleteMultipartUploadXml.fromXml(
      getProp(xml, 'AbortIncompleteMultipartUpload'),
    );
    expiration = LifecycleExpirationXml.fromXml(getProp(xml, 'Expiration'));
    iD = getProp(xml, 'ID')?.innerText;
    noncurrentVersionExpiration = NoncurrentVersionExpirationXml.fromXml(
      getProp(xml, 'NoncurrentVersionExpiration'),
    );
    noncurrentVersionTransition = NoncurrentVersionTransitionXml.fromXml(
      getProp(xml, 'NoncurrentVersionTransition'),
    );
    prefix = getProp(xml, 'Prefix')?.innerText;
    status = getProp(xml, 'Status')?.innerText;
    transition = TransitionXml.fromXml(getProp(xml, 'Transition'));
    return Rule.fromTrusted(
      abortIncompleteMultipartUpload: abortIncompleteMultipartUpload,
      expiration: expiration,
      iD: iD,
      noncurrentVersionExpiration: noncurrentVersionExpiration,
      noncurrentVersionTransition: noncurrentVersionTransition,
      prefix: prefix,
      status: status,
      transition: transition,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (abortIncompleteMultipartUpload != null) {
      children.add(
        XmlElement.tag(
          'AbortIncompleteMultipartUpload',
          children: (abortIncompleteMultipartUpload!.toXml() as XmlDocument)
              .rootElement
              .children,
        ),
      );
    }

    if (expiration != null) {
      children.add(
        XmlElement.tag(
          'Expiration',
          children: (expiration!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (iD != null) {
      children.add(XmlElement.tag('ID', children: [XmlText(iD!)]));
    }

    if (noncurrentVersionExpiration != null) {
      children.add(
        XmlElement.tag(
          'NoncurrentVersionExpiration',
          children: (noncurrentVersionExpiration!.toXml() as XmlDocument)
              .rootElement
              .children,
        ),
      );
    }

    if (noncurrentVersionTransition != null) {
      children.add(
        XmlElement.tag(
          'NoncurrentVersionTransition',
          children: (noncurrentVersionTransition!.toXml() as XmlDocument)
              .rootElement
              .children,
        ),
      );
    }

    if (prefix != null) {
      children.add(XmlElement.tag('Prefix', children: [XmlText(prefix!)]));
    }

    if (status != null) {
      children.add(XmlElement.tag('Status', children: [XmlText(status!)]));
    }

    if (transition != null) {
      children.add(
        XmlElement.tag(
          'Transition',
          children: (transition!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('Rule', children: children).toXmlString(),
    );
  }
}

/// A container for object key name prefix and suffix filtering rules.
@ZorphyValue()
abstract class $S3KeyFilter {
  /// A list of containers for the key-value pair that defines the criteria for the filter rule.
  $FilterRule? get filterRules;
}

/// Describes an Amazon S3 location that will receive the results of the restore request.

extension S3KeyFilterXml on S3KeyFilter {
  static S3KeyFilter fromXml(XmlElement? xml) {
    FilterRule? filterRules;
    filterRules = FilterRuleXml.fromXml(getProp(xml, 'FilterRules'));
    return S3KeyFilter.fromTrusted(filterRules: filterRules);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (filterRules != null) {
      children.add(
        XmlElement.tag(
          'FilterRules',
          children: (filterRules!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('S3KeyFilter', children: children).toXmlString(),
    );
  }
}

/// Describes an Amazon S3 location that will receive the results of the restore request.
@ZorphyValue()
abstract class $S3Location {
  /// A list of grants that control access to the staged results.
  $Grant? get accessControlList;

  /// The name of the bucket where the restore results will be placed.
  String? get bucketName;

  /// The canned ACL to apply to the restore results.
  String? get cannedACL;

  /// Contains the type of server-side encryption used.
  $Encryption? get encryption;

  /// The prefix that is prepended to the restore results for this request.
  String? get prefix;

  /// The class of storage used to store the restore results.
  String? get storageClass;

  /// The tag-set that is applied to the restore results.
  $Tagging? get tagging;

  /// A list of metadata to store with the restore results in S3.
  $MetadataEntry? get userMetadata;
}

/// Specifies the byte range of the object to get the records from. A record is processed when its first byte is contained by the range. This parameter is optional, but when specified, it must not be empty. See RFC 2616, Section 14.35.1 about how to specify the start and end of the range.

extension S3LocationXml on S3Location {
  static S3Location fromXml(XmlElement? xml) {
    Grant? accessControlList;
    String? bucketName;
    String? cannedACL;
    Encryption? encryption;
    String? prefix;
    String? storageClass;
    Tagging? tagging;
    MetadataEntry? userMetadata;
    accessControlList = GrantXml.fromXml(getProp(xml, 'AccessControlList'));
    bucketName = getProp(xml, 'BucketName')?.innerText;
    cannedACL = getProp(xml, 'CannedACL')?.innerText;
    encryption = EncryptionXml.fromXml(getProp(xml, 'Encryption'));
    prefix = getProp(xml, 'Prefix')?.innerText;
    storageClass = getProp(xml, 'StorageClass')?.innerText;
    tagging = TaggingXml.fromXml(getProp(xml, 'Tagging'));
    userMetadata = MetadataEntryXml.fromXml(getProp(xml, 'UserMetadata'));
    return S3Location.fromTrusted(
      accessControlList: accessControlList,
      bucketName: bucketName,
      cannedACL: cannedACL,
      encryption: encryption,
      prefix: prefix,
      storageClass: storageClass,
      tagging: tagging,
      userMetadata: userMetadata,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (accessControlList != null) {
      children.add(
        XmlElement.tag(
          'AccessControlList',
          children:
              (accessControlList!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (bucketName != null) {
      children.add(
        XmlElement.tag('BucketName', children: [XmlText(bucketName!)]),
      );
    }

    if (cannedACL != null) {
      children.add(
        XmlElement.tag('CannedACL', children: [XmlText(cannedACL!)]),
      );
    }

    if (encryption != null) {
      children.add(
        XmlElement.tag(
          'Encryption',
          children: (encryption!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (prefix != null) {
      children.add(XmlElement.tag('Prefix', children: [XmlText(prefix!)]));
    }

    if (storageClass != null) {
      children.add(
        XmlElement.tag('StorageClass', children: [XmlText(storageClass!)]),
      );
    }

    if (tagging != null) {
      children.add(
        XmlElement.tag(
          'Tagging',
          children: (tagging!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (userMetadata != null) {
      children.add(
        XmlElement.tag(
          'UserMetadata',
          children: (userMetadata!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('S3Location', children: children).toXmlString(),
    );
  }
}

/// Specifies the byte range of the object to get the records from. A record is processed when its first byte is contained by the range. This parameter is optional, but when specified, it must not be empty. See RFC 2616, Section 14.35.1 about how to specify the start and end of the range.
@ZorphyValue()
abstract class $ScanRange {
  /// Specifies the end of the byte range. This parameter is optional. Valid values: non-negative integers. The default value is one less than the size of the object being queried. If only the End parameter is supplied, it is interpreted to mean scan the last N bytes of the file. For example, <scanrange><end>50</end></scanrange> means scan the last 50 bytes.
  int? get end;

  /// Specifies the start of the byte range. This parameter is optional. Valid values: non-negative integers. The default value is 0. If only start is supplied, it means scan from that point to the end of the file.For example; <scanrange><start>50</start></scanrange> means scan from byte 50 until the end of the file.
  int? get start;
}

/// The container for selecting objects from a content event stream.

extension ScanRangeXml on ScanRange {
  static ScanRange fromXml(XmlElement? xml) {
    int? end;
    int? start;
    end = int.tryParse(getProp(xml, 'End')?.innerText ?? '');
    start = int.tryParse(getProp(xml, 'Start')?.innerText ?? '');
    return ScanRange.fromTrusted(end: end, start: start);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (end != null) {
      children.add(XmlElement.tag('End', children: [XmlText(end.toString())]));
    }

    if (start != null) {
      children.add(
        XmlElement.tag('Start', children: [XmlText(start.toString())]),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('ScanRange', children: children).toXmlString(),
    );
  }
}

/// The container for selecting objects from a content event stream.
@ZorphyValue()
abstract class $SelectObjectContentEventStream {
  /// The Continuation Event.
  $ContinuationEvent? get cont;

  /// The End Event.
  $EndEvent? get end;

  /// The Progress Event.
  $ProgressEvent? get progress;

  /// The Records Event.
  $RecordsEvent? get records;

  /// The Stats Event.
  $StatsEvent? get stats;
}

/// Describes the parameters for Select job types.

extension SelectObjectContentEventStreamXml on SelectObjectContentEventStream {
  static SelectObjectContentEventStream fromXml(XmlElement? xml) {
    ContinuationEvent? cont;
    EndEvent? end;
    ProgressEvent? progress;
    RecordsEvent? records;
    StatsEvent? stats;
    cont = ContinuationEventXml.fromXml(getProp(xml, 'Cont'));
    end = EndEventXml.fromXml(getProp(xml, 'End'));
    progress = ProgressEventXml.fromXml(getProp(xml, 'Progress'));
    records = RecordsEventXml.fromXml(getProp(xml, 'Records'));
    stats = StatsEventXml.fromXml(getProp(xml, 'Stats'));
    return SelectObjectContentEventStream.fromTrusted(
      cont: cont,
      end: end,
      progress: progress,
      records: records,
      stats: stats,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (cont != null) {
      children.add(
        XmlElement.tag(
          'Cont',
          children: (cont!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (end != null) {
      children.add(
        XmlElement.tag(
          'End',
          children: (end!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (progress != null) {
      children.add(
        XmlElement.tag(
          'Progress',
          children: (progress!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (records != null) {
      children.add(
        XmlElement.tag(
          'Records',
          children: (records!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (stats != null) {
      children.add(
        XmlElement.tag(
          'Stats',
          children: (stats!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'SelectObjectContentEventStream',
        children: children,
      ).toXmlString(),
    );
  }
}

/// Describes the parameters for Select job types.
@ZorphyValue()
abstract class $SelectParameters {
  /// The expression that is used to query the object.
  String? get expression;

  /// The type of the provided expression (for example, SQL).
  String? get expressionType;

  /// Describes the serialization format of the object.
  $InputSerialization? get inputSerialization;

  /// Describes how the results of the Select job are serialized.
  $OutputSerialization? get outputSerialization;
}

/// Describes the default server-side encryption to apply to new objects in the bucket. If a PUT Object request doesn't specify any server-side encryption, this default encryption will be applied. For more information, see PUT Bucket encryption in the Amazon Simple Storage Service API Reference.

extension SelectParametersXml on SelectParameters {
  static SelectParameters fromXml(XmlElement? xml) {
    String? expression;
    String? expressionType;
    InputSerialization? inputSerialization;
    OutputSerialization? outputSerialization;
    expression = getProp(xml, 'Expression')?.innerText;
    expressionType = getProp(xml, 'ExpressionType')?.innerText;
    inputSerialization = InputSerializationXml.fromXml(
      getProp(xml, 'InputSerialization'),
    );
    outputSerialization = OutputSerializationXml.fromXml(
      getProp(xml, 'OutputSerialization'),
    );
    return SelectParameters.fromTrusted(
      expression: expression,
      expressionType: expressionType,
      inputSerialization: inputSerialization,
      outputSerialization: outputSerialization,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (expression != null) {
      children.add(
        XmlElement.tag('Expression', children: [XmlText(expression!)]),
      );
    }

    if (expressionType != null) {
      children.add(
        XmlElement.tag('ExpressionType', children: [XmlText(expressionType!)]),
      );
    }

    if (inputSerialization != null) {
      children.add(
        XmlElement.tag(
          'InputSerialization',
          children:
              (inputSerialization!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (outputSerialization != null) {
      children.add(
        XmlElement.tag(
          'OutputSerialization',
          children: (outputSerialization!.toXml() as XmlDocument)
              .rootElement
              .children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('SelectParameters', children: children).toXmlString(),
    );
  }
}
