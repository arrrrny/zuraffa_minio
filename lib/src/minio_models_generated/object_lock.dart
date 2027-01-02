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
    rule = fromXmlOrNull<ObjectLockRule>(
      xml,
      'Rule',
      ObjectLockRuleXml.fromXml,
    );
    return ObjectLockConfiguration.fromTrusted(
      objectLockEnabled: objectLockEnabled,
      rule: rule,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ObjectLockConfiguration',
      nest: () {
        if (objectLockEnabled != null) {
          builder.element('ObjectLockEnabled', nest: objectLockEnabled);
        }

        if (rule != null) {
          builder.element(
            'Rule',
            nest: (rule!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ObjectLockLegalHold',
      nest: () {
        if (status != null) {
          builder.element('Status', nest: status);
        }
      },
    );
    return builder.buildDocument();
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ObjectLockRetention',
      nest: () {
        if (mode != null) {
          builder.element('Mode', nest: mode);
        }

        if (retainUntilDate != null) {
          builder.element(
            'RetainUntilDate',
            nest: retainUntilDate!.toIso8601String(),
          );
        }
      },
    );
    return builder.buildDocument();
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
    defaultRetention = fromXmlOrNull<DefaultRetention>(
      xml,
      'DefaultRetention',
      DefaultRetentionXml.fromXml,
    );
    return ObjectLockRule.fromTrusted(defaultRetention: defaultRetention);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ObjectLockRule',
      nest: () {
        if (defaultRetention != null) {
          builder.element(
            'DefaultRetention',
            nest:
                (defaultRetention!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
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
    owner = fromXmlOrNull<Owner>(xml, 'Owner', OwnerXml.fromXml);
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ObjectVersion',
      nest: () {
        if (eTag != null) {
          builder.element('ETag', nest: eTag);
        }

        if (isLatest != null) {
          builder.element('IsLatest', nest: isLatest! ? 'TRUE' : 'FALSE');
        }

        if (key != null) {
          builder.element('Key', nest: key);
        }

        if (lastModified != null) {
          builder.element(
            'LastModified',
            nest: lastModified!.toIso8601String(),
          );
        }

        if (owner != null) {
          builder.element(
            'Owner',
            nest: (owner!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (size != null) {
          builder.element('Size', nest: size.toString());
        }

        if (storageClass != null) {
          builder.element('StorageClass', nest: storageClass);
        }

        if (versionId != null) {
          builder.element('VersionId', nest: versionId);
        }
      },
    );
    return builder.buildDocument();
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
    s3 = fromXmlOrNull<S3Location>(xml, 'S3', S3LocationXml.fromXml);
    return OutputLocation.fromTrusted(s3: s3);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'OutputLocation',
      nest: () {
        if (s3 != null) {
          builder.element(
            'S3',
            nest: (s3!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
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
    cSV = fromXmlOrNull<CSVOutput>(xml, 'CSV', CSVOutputXml.fromXml);
    jSON = fromXmlOrNull<JSONOutput>(xml, 'JSON', JSONOutputXml.fromXml);
    return OutputSerialization.fromTrusted(cSV: cSV, jSON: jSON);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'OutputSerialization',
      nest: () {
        if (cSV != null) {
          builder.element(
            'CSV',
            nest: (cSV!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (jSON != null) {
          builder.element(
            'JSON',
            nest: (jSON!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'Owner',
      nest: () {
        if (displayName != null) {
          builder.element('DisplayName', nest: displayName);
        }

        if (iD != null) {
          builder.element('ID', nest: iD);
        }
      },
    );
    return builder.buildDocument();
  }
}
