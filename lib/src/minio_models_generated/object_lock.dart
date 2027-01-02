part of '../minio_models_generated.dart';

/** object lock models: Zorro schema classes and their XML codecs. */

/// The container element for Object Lock configuration parameters.
@ZorphyValue()
abstract class $ObjectLockConfiguration {
  /// Indicates whether this bucket has an Object Lock configuration enabled.
  String? get objectLockEnabled;

  /// The Object Lock rule in place for the specified object.
  $ObjectLockRule? get rule;
}

/// A Legal Hold configuration for an object.

extension ObjectLockConfigurationXml on ObjectLockConfiguration {
  static ObjectLockConfiguration fromXml(XmlElement? xml) {
    String? objectLockEnabled;
    ObjectLockRule? rule;
    objectLockEnabled = getProp(xml, 'ObjectLockEnabled')?.innerText;
    rule = ObjectLockRuleXml.fromXml(getProp(xml, 'Rule'));
    return ObjectLockConfiguration.fromTrusted(
      objectLockEnabled: objectLockEnabled,
      rule: rule,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (objectLockEnabled != null) {
      children.add(
        XmlElement.tag(
          'ObjectLockEnabled',
          children: [XmlText(objectLockEnabled!)],
        ),
      );
    }

    if (rule != null) {
      children.add(
        XmlElement.tag(
          'Rule',
          children: (rule!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'ObjectLockConfiguration',
        children: children,
      ).toXmlString(),
    );
  }
}

/// A Legal Hold configuration for an object.
@ZorphyValue()
abstract class $ObjectLockLegalHold {
  /// Indicates whether the specified object has a Legal Hold in place.
  String? get status;
}

/// A Retention configuration for an object.

extension ObjectLockLegalHoldXml on ObjectLockLegalHold {
  static ObjectLockLegalHold fromXml(XmlElement? xml) {
    String? status;
    status = getProp(xml, 'Status')?.innerText;
    return ObjectLockLegalHold.fromTrusted(status: status);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (status != null) {
      children.add(XmlElement.tag('Status', children: [XmlText(status!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('ObjectLockLegalHold', children: children).toXmlString(),
    );
  }
}

/// A Retention configuration for an object.
@ZorphyValue()
abstract class $ObjectLockRetention {
  /// Indicates the Retention mode for the specified object.
  String? get mode;

  /// The date on which this Object Lock Retention will expire.
  DateTime? get retainUntilDate;
}

/// The container element for an Object Lock rule.

extension ObjectLockRetentionXml on ObjectLockRetention {
  static ObjectLockRetention fromXml(XmlElement? xml) {
    String? mode;
    DateTime? retainUntilDate;
    mode = getProp(xml, 'Mode')?.innerText;
    retainUntilDate = DateTime.tryParse(
      getProp(xml, 'RetainUntilDate')?.innerText ?? '',
    );
    return ObjectLockRetention.fromTrusted(
      mode: mode,
      retainUntilDate: retainUntilDate,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (mode != null) {
      children.add(XmlElement.tag('Mode', children: [XmlText(mode!)]));
    }

    if (retainUntilDate != null) {
      children.add(
        XmlElement.tag(
          'RetainUntilDate',
          children: [XmlText(retainUntilDate!.toIso8601String())],
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('ObjectLockRetention', children: children).toXmlString(),
    );
  }
}

/// The container element for an Object Lock rule.
@ZorphyValue()
abstract class $ObjectLockRule {
  /// The default retention period that you want to apply to new objects placed in the specified bucket.
  $DefaultRetention? get defaultRetention;
}

/// The version of an object.

extension ObjectLockRuleXml on ObjectLockRule {
  static ObjectLockRule fromXml(XmlElement? xml) {
    DefaultRetention? defaultRetention;
    defaultRetention = DefaultRetentionXml.fromXml(
      getProp(xml, 'DefaultRetention'),
    );
    return ObjectLockRule.fromTrusted(defaultRetention: defaultRetention);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (defaultRetention != null) {
      children.add(
        XmlElement.tag(
          'DefaultRetention',
          children:
              (defaultRetention!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('ObjectLockRule', children: children).toXmlString(),
    );
  }
}

/// The version of an object.
@ZorphyValue()
abstract class $ObjectVersion {
  /// The entity tag is an MD5 hash of that version of the object.
  String? get eTag;

  /// Specifies whether the object is (true) or is not (false) the latest version of an object.
  bool? get isLatest;

  /// The object key.
  String? get key;

  /// Date and time the object was last modified.
  DateTime? get lastModified;

  /// Specifies the owner of the object.
  $Owner? get owner;

  /// Size in bytes of the object.
  int? get size;

  /// The class of storage used to store the object.
  String? get storageClass;

  /// Version ID of an object.
  String? get versionId;
}

/// Describes the location where the restore job's output is stored.

extension ObjectVersionXml on ObjectVersion {
  static ObjectVersion fromXml(XmlElement? xml) {
    String? eTag;
    bool? isLatest;
    String? key;
    DateTime? lastModified;
    Owner? owner;
    int? size;
    String? storageClass;
    String? versionId;
    eTag = getProp(xml, 'ETag')?.innerText;
    isLatest = getProp(xml, 'IsLatest')?.innerText.toUpperCase() == 'TRUE';
    key = getProp(xml, 'Key')?.innerText;
    lastModified = DateTime.tryParse(
      getProp(xml, 'LastModified')?.innerText ?? '',
    );
    owner = OwnerXml.fromXml(getProp(xml, 'Owner'));
    size = int.tryParse(getProp(xml, 'Size')?.innerText ?? '');
    storageClass = getProp(xml, 'StorageClass')?.innerText;
    versionId = getProp(xml, 'VersionId')?.innerText;
    return ObjectVersion.fromTrusted(
      eTag: eTag,
      isLatest: isLatest,
      key: key,
      lastModified: lastModified,
      owner: owner,
      size: size,
      storageClass: storageClass,
      versionId: versionId,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (eTag != null) {
      children.add(XmlElement.tag('ETag', children: [XmlText(eTag!)]));
    }

    if (isLatest != null) {
      children.add(
        XmlElement.tag(
          'IsLatest',
          children: [XmlText(isLatest! ? 'TRUE' : 'FALSE')],
        ),
      );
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

    if (versionId != null) {
      children.add(
        XmlElement.tag('VersionId', children: [XmlText(versionId!)]),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('ObjectVersion', children: children).toXmlString(),
    );
  }
}

/// Describes the location where the restore job's output is stored.
@ZorphyValue()
abstract class $OutputLocation {
  /// Describes an S3 location that will receive the results of the restore request.
  $S3Location? get s3;
}

/// Describes how results of the Select job are serialized.

extension OutputLocationXml on OutputLocation {
  static OutputLocation fromXml(XmlElement? xml) {
    S3Location? s3;
    s3 = S3LocationXml.fromXml(getProp(xml, 'S3'));
    return OutputLocation.fromTrusted(s3: s3);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (s3 != null) {
      children.add(
        XmlElement.tag(
          'S3',
          children: (s3!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('OutputLocation', children: children).toXmlString(),
    );
  }
}

/// Describes how results of the Select job are serialized.
@ZorphyValue()
abstract class $OutputSerialization {
  /// Describes the serialization of CSV-encoded Select results.
  $CSVOutput? get cSV;

  /// Specifies JSON as request's output serialization format.
  $JSONOutput? get jSON;
}

/// Container for the owner's display name and ID.

extension OutputSerializationXml on OutputSerialization {
  static OutputSerialization fromXml(XmlElement? xml) {
    CSVOutput? cSV;
    JSONOutput? jSON;
    cSV = CSVOutputXml.fromXml(getProp(xml, 'CSV'));
    jSON = JSONOutputXml.fromXml(getProp(xml, 'JSON'));
    return OutputSerialization.fromTrusted(cSV: cSV, jSON: jSON);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (cSV != null) {
      children.add(
        XmlElement.tag(
          'CSV',
          children: (cSV!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (jSON != null) {
      children.add(
        XmlElement.tag(
          'JSON',
          children: (jSON!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('OutputSerialization', children: children).toXmlString(),
    );
  }
}

/// Container for the owner's display name and ID.
@ZorphyValue()
abstract class $Owner {
  /// Container for the display name of the owner.
  String? get displayName;

  /// Container for the ID of the owner.
  String? get iD;
}

/// Container for Parquet.

extension OwnerXml on Owner {
  static Owner fromXml(XmlElement? xml) {
    String? displayName;
    String? iD;
    displayName = getProp(xml, 'DisplayName')?.innerText;
    iD = getProp(xml, 'ID')?.innerText;
    return Owner.fromTrusted(displayName: displayName, iD: iD);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (displayName != null) {
      children.add(
        XmlElement.tag('DisplayName', children: [XmlText(displayName!)]),
      );
    }

    if (iD != null) {
      children.add(XmlElement.tag('ID', children: [XmlText(iD!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('Owner', children: children).toXmlString(),
    );
  }
}
