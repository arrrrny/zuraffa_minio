part of '../minio_models_generated.dart';

/** filter rule models: Zorro schema classes and their XML codecs. */

/// Specifies the Amazon S3 object key name to filter on and whether to filter on the suffix or prefix of the key name.
@ZorphyValue()
abstract class $FilterRule {
  /// The object key name prefix or suffix identifying one or more objects to which the filtering rule applies. The maximum length is 1,024 characters. Overlapping prefixes and suffixes are not supported. For more information, see Configuring Event Notifications in the Amazon Simple Storage Service Developer Guide.
  String? get name;

  /// The value that the filter searches for in object key names.
  String? get value;
}

/// Container for S3 Glacier job parameters.

extension FilterRuleXml on FilterRule {
  static FilterRule fromXml(XmlElement? xml) {
    String? name;
    String? value;
    name = getProp(xml, 'Name')?.innerText;
    value = getProp(xml, 'Value')?.innerText;
    return FilterRule.fromTrusted(name: name, value: value);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (name != null) {
      children.add(XmlElement.tag('Name', children: [XmlText(name!)]));
    }

    if (value != null) {
      children.add(XmlElement.tag('Value', children: [XmlText(value!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('FilterRule', children: children).toXmlString(),
    );
  }
}

/// Container for S3 Glacier job parameters.
@ZorphyValue()
abstract class $GlacierJobParameters {
  /// S3 Glacier retrieval tier at which the restore will be processed.
  String? get tier;
}

/// Container for grant information.

extension GlacierJobParametersXml on GlacierJobParameters {
  static GlacierJobParameters fromXml(XmlElement? xml) {
    String? tier;
    tier = getProp(xml, 'Tier')?.innerText;
    return GlacierJobParameters.fromTrusted(tier: tier);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (tier != null) {
      children.add(XmlElement.tag('Tier', children: [XmlText(tier!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('GlacierJobParameters', children: children).toXmlString(),
    );
  }
}

/// Container for grant information.
@ZorphyValue()
abstract class $Grant {
  /// The person being granted permissions.
  $Grantee? get grantee;

  /// Specifies the permission given to the grantee.
  String? get permission;
}

/// Container for the person being granted permissions.

extension GrantXml on Grant {
  static Grant fromXml(XmlElement? xml) {
    Grantee? grantee;
    String? permission;
    grantee = GranteeXml.fromXml(getProp(xml, 'Grantee'));
    permission = getProp(xml, 'Permission')?.innerText;
    return Grant.fromTrusted(grantee: grantee, permission: permission);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (grantee != null) {
      children.add(
        XmlElement.tag(
          'Grantee',
          children: (grantee!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (permission != null) {
      children.add(
        XmlElement.tag('Permission', children: [XmlText(permission!)]),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('Grant', children: children).toXmlString(),
    );
  }
}

/// Container for the person being granted permissions.
@ZorphyValue()
abstract class $Grantee {
  /// Screen name of the grantee.
  String? get displayName;

  /// Email address of the grantee.
  String? get emailAddress;

  /// The canonical user ID of the grantee.
  String? get iD;

  /// Type of grantee
  String? get type;

  /// URI of the grantee group.
  String? get uRI;
}

/// Container for the Suffix element.

extension GranteeXml on Grantee {
  static Grantee fromXml(XmlElement? xml) {
    String? displayName;
    String? emailAddress;
    String? iD;
    String? type;
    String? uRI;
    displayName = getProp(xml, 'DisplayName')?.innerText;
    emailAddress = getProp(xml, 'EmailAddress')?.innerText;
    iD = getProp(xml, 'ID')?.innerText;
    type = getProp(xml, 'Type')?.innerText;
    uRI = getProp(xml, 'URI')?.innerText;
    return Grantee.fromTrusted(
      displayName: displayName,
      emailAddress: emailAddress,
      iD: iD,
      type: type,
      uRI: uRI,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (displayName != null) {
      children.add(
        XmlElement.tag('DisplayName', children: [XmlText(displayName!)]),
      );
    }

    if (emailAddress != null) {
      children.add(
        XmlElement.tag('EmailAddress', children: [XmlText(emailAddress!)]),
      );
    }

    if (iD != null) {
      children.add(XmlElement.tag('ID', children: [XmlText(iD!)]));
    }

    if (type != null) {
      children.add(XmlElement.tag('Type', children: [XmlText(type!)]));
    }

    if (uRI != null) {
      children.add(XmlElement.tag('URI', children: [XmlText(uRI!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('Grantee', children: children).toXmlString(),
    );
  }
}

/// Container for the Suffix element.
@ZorphyValue()
abstract class $IndexDocument {
  /// A suffix that is appended to a request that is for a directory on the website endpoint (for example,if the suffix is index.html and you make a request to samplebucket/images/ the data that is returned will be for the object with the key name images/index.html) The suffix must not be empty and must not include a slash character.
  String? get suffix;
}

/// Container element that identifies who initiated the multipart upload.

extension IndexDocumentXml on IndexDocument {
  static IndexDocument fromXml(XmlElement? xml) {
    String? suffix;
    suffix = getProp(xml, 'Suffix')?.innerText;
    return IndexDocument.fromTrusted(suffix: suffix);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (suffix != null) {
      children.add(XmlElement.tag('Suffix', children: [XmlText(suffix!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('IndexDocument', children: children).toXmlString(),
    );
  }
}

/// Container element that identifies who initiated the multipart upload.
@ZorphyValue()
abstract class $Initiator {
  /// Name of the Principal.
  String? get displayName;

  /// If the principal is an AWS account, it provides the Canonical User ID. If the principal is an IAM User, it provides a user ARN value.
  String? get iD;
}

/// Describes the serialization format of the object.

extension InitiatorXml on Initiator {
  static Initiator fromXml(XmlElement? xml) {
    String? displayName;
    String? iD;
    displayName = getProp(xml, 'DisplayName')?.innerText;
    iD = getProp(xml, 'ID')?.innerText;
    return Initiator.fromTrusted(displayName: displayName, iD: iD);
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
      XmlElement.tag('Initiator', children: children).toXmlString(),
    );
  }
}

/// Describes the serialization format of the object.
@ZorphyValue()
abstract class $InputSerialization {
  /// Specifies object's compression format. Valid values: NONE, GZIP, BZIP2. Default Value: NONE.
  String? get compressionType;

  /// Describes the serialization of a CSV-encoded object.
  $CSVInput? get cSV;

  /// Specifies JSON as object's input serialization format.
  $JSONInput? get jSON;

  /// Specifies Parquet as object's input serialization format.
  $ParquetInput? get parquet;
}

/// Specifies the inventory configuration for an Amazon S3 bucket. For more information, see GET Bucket inventory in the Amazon Simple Storage Service API Reference.

extension InputSerializationXml on InputSerialization {
  static InputSerialization fromXml(XmlElement? xml) {
    String? compressionType;
    CSVInput? cSV;
    JSONInput? jSON;
    ParquetInput? parquet;
    compressionType = getProp(xml, 'CompressionType')?.innerText;
    cSV = CSVInputXml.fromXml(getProp(xml, 'CSV'));
    jSON = JSONInputXml.fromXml(getProp(xml, 'JSON'));
    parquet = ParquetInputXml.fromXml(getProp(xml, 'Parquet'));
    return InputSerialization.fromTrusted(
      compressionType: compressionType,
      cSV: cSV,
      jSON: jSON,
      parquet: parquet,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (compressionType != null) {
      children.add(
        XmlElement.tag(
          'CompressionType',
          children: [XmlText(compressionType!)],
        ),
      );
    }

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

    if (parquet != null) {
      children.add(
        XmlElement.tag(
          'Parquet',
          children: (parquet!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('InputSerialization', children: children).toXmlString(),
    );
  }
}
