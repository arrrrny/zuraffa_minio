part of '../minio_models_generated.dart';

/** inventory models: Zorro schema classes and their XML codecs. */

/// Specifies the inventory configuration for an Amazon S3 bucket. For more information, see GET Bucket inventory in the Amazon Simple Storage Service API Reference.
@ZorphyValue()
abstract class $InventoryConfiguration {
  /// Contains information about where to publish the inventory results.
  $InventoryDestination? get destination;

  /// Specifies an inventory filter. The inventory only includes objects that meet the filter's criteria.
  $InventoryFilter? get filter;

  /// The ID used to identify the inventory configuration.
  String? get id;

  /// Object versions to include in the inventory list. If set to All, the list includes all the object versions, which adds the version-related fields VersionId, IsLatest, and DeleteMarker to the list. If set to Current, the list does not contain these version-related fields.
  String? get includedObjectVersions;

  /// Specifies whether the inventory is enabled or disabled. If set to True, an inventory list is generated. If set to False, no inventory list is generated.
  bool? get isEnabled;

  /// Contains the optional fields that are included in the inventory results.
  String? get optionalFields;

  /// Specifies the schedule for generating inventory results.
  $InventorySchedule? get schedule;
}

/// Specifies the inventory configuration for an Amazon S3 bucket.

extension InventoryConfigurationXml on InventoryConfiguration {
  static InventoryConfiguration fromXml(XmlElement? xml) {
    InventoryDestination? destination;
    InventoryFilter? filter;
    String? id;
    String? includedObjectVersions;
    bool? isEnabled;
    String? optionalFields;
    InventorySchedule? schedule;
    destination = InventoryDestinationXml.fromXml(getProp(xml, 'Destination'));
    filter = InventoryFilterXml.fromXml(getProp(xml, 'Filter'));
    id = getProp(xml, 'Id')?.innerText;
    includedObjectVersions = getProp(xml, 'IncludedObjectVersions')?.innerText;
    isEnabled = getProp(xml, 'IsEnabled')?.innerText.toUpperCase() == 'TRUE';
    optionalFields = getProp(xml, 'OptionalFields')?.innerText;
    schedule = InventoryScheduleXml.fromXml(getProp(xml, 'Schedule'));
    return InventoryConfiguration.fromTrusted(
      destination: destination,
      filter: filter,
      id: id,
      includedObjectVersions: includedObjectVersions,
      isEnabled: isEnabled,
      optionalFields: optionalFields,
      schedule: schedule,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (destination != null) {
      children.add(
        XmlElement.tag(
          'Destination',
          children: (destination!.toXml() as XmlDocument).rootElement.children,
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

    if (id != null) {
      children.add(XmlElement.tag('Id', children: [XmlText(id!)]));
    }

    if (includedObjectVersions != null) {
      children.add(
        XmlElement.tag(
          'IncludedObjectVersions',
          children: [XmlText(includedObjectVersions!)],
        ),
      );
    }

    if (isEnabled != null) {
      children.add(
        XmlElement.tag(
          'IsEnabled',
          children: [XmlText(isEnabled! ? 'TRUE' : 'FALSE')],
        ),
      );
    }

    if (optionalFields != null) {
      children.add(
        XmlElement.tag('OptionalFields', children: [XmlText(optionalFields!)]),
      );
    }

    if (schedule != null) {
      children.add(
        XmlElement.tag(
          'Schedule',
          children: (schedule!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'InventoryConfiguration',
        children: children,
      ).toXmlString(),
    );
  }
}

/// Specifies the inventory configuration for an Amazon S3 bucket.
@ZorphyValue()
abstract class $InventoryDestination {
  /// Contains the bucket name, file format, bucket owner (optional), and prefix (optional) where inventory results are published.
  $InventoryS3BucketDestination? get s3BucketDestination;
}

/// Contains the type of server-side encryption used to encrypt the inventory results.

extension InventoryDestinationXml on InventoryDestination {
  static InventoryDestination fromXml(XmlElement? xml) {
    InventoryS3BucketDestination? s3BucketDestination;
    s3BucketDestination = InventoryS3BucketDestinationXml.fromXml(
      getProp(xml, 'S3BucketDestination'),
    );
    return InventoryDestination.fromTrusted(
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
      XmlElement.tag('InventoryDestination', children: children).toXmlString(),
    );
  }
}

/// Contains the type of server-side encryption used to encrypt the inventory results.
@ZorphyValue()
abstract class $InventoryEncryption {
  /// Specifies the use of SSE-KMS to encrypt delivered inventory reports.
  $SSEKMS? get sSEKMS;

  /// Specifies the use of SSE-S3 to encrypt delivered inventory reports.
  $S3ManagedEncryption? get sSES3;
}

/// Specifies an inventory filter. The inventory only includes objects that meet the filter's criteria.

extension InventoryEncryptionXml on InventoryEncryption {
  static InventoryEncryption fromXml(XmlElement? xml) {
    SSEKMS? sSEKMS;
    S3ManagedEncryption? sSES3;
    sSEKMS = SSEKMSXml.fromXml(getProp(xml, 'SSEKMS'));
    sSES3 = S3ManagedEncryptionXml.fromXml(getProp(xml, 'SSES3'));
    return InventoryEncryption.fromTrusted(sSEKMS: sSEKMS, sSES3: sSES3);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (sSEKMS != null) {
      children.add(
        XmlElement.tag(
          'SSEKMS',
          children: (sSEKMS!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }

    if (sSES3 != null) {
      children.add(
        XmlElement.tag(
          'SSES3',
          children: (sSES3!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('InventoryEncryption', children: children).toXmlString(),
    );
  }
}

/// Specifies an inventory filter. The inventory only includes objects that meet the filter's criteria.
@ZorphyValue()
abstract class $InventoryFilter {
  /// The prefix that an object must have to be included in the inventory results.
  String? get prefix;
}

/// Contains the bucket name, file format, bucket owner (optional), and prefix (optional) where inventory results are published.

extension InventoryFilterXml on InventoryFilter {
  static InventoryFilter fromXml(XmlElement? xml) {
    String? prefix;
    prefix = getProp(xml, 'Prefix')?.innerText;
    return InventoryFilter.fromTrusted(prefix: prefix);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (prefix != null) {
      children.add(XmlElement.tag('Prefix', children: [XmlText(prefix!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('InventoryFilter', children: children).toXmlString(),
    );
  }
}

/// Contains the bucket name, file format, bucket owner (optional), and prefix (optional) where inventory results are published.
@ZorphyValue()
abstract class $InventoryS3BucketDestination {
  /// The ID of the account that owns the destination bucket. Although optional, we recommend that the value be set to prevent problems if the destination bucket ownership changes.
  String? get accountId;

  /// The Amazon Resource Name (ARN) of the bucket where inventory results will be published.
  String? get bucket;

  /// Contains the type of server-side encryption used to encrypt the inventory results.
  $InventoryEncryption? get encryption;

  /// Specifies the output format of the inventory results.
  String? get format;

  /// The prefix that is prepended to all inventory results.
  String? get prefix;
}

/// Specifies the schedule for generating inventory results.

extension InventoryS3BucketDestinationXml on InventoryS3BucketDestination {
  static InventoryS3BucketDestination fromXml(XmlElement? xml) {
    String? accountId;
    String? bucket;
    InventoryEncryption? encryption;
    String? format;
    String? prefix;
    accountId = getProp(xml, 'AccountId')?.innerText;
    bucket = getProp(xml, 'Bucket')?.innerText;
    encryption = InventoryEncryptionXml.fromXml(getProp(xml, 'Encryption'));
    format = getProp(xml, 'Format')?.innerText;
    prefix = getProp(xml, 'Prefix')?.innerText;
    return InventoryS3BucketDestination.fromTrusted(
      accountId: accountId,
      bucket: bucket,
      encryption: encryption,
      format: format,
      prefix: prefix,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (accountId != null) {
      children.add(
        XmlElement.tag('AccountId', children: [XmlText(accountId!)]),
      );
    }

    if (bucket != null) {
      children.add(XmlElement.tag('Bucket', children: [XmlText(bucket!)]));
    }

    if (encryption != null) {
      children.add(
        XmlElement.tag(
          'Encryption',
          children: (encryption!.toXml() as XmlDocument).rootElement.children,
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
        'InventoryS3BucketDestination',
        children: children,
      ).toXmlString(),
    );
  }
}

/// Specifies the schedule for generating inventory results.
@ZorphyValue()
abstract class $InventorySchedule {
  /// Specifies how frequently inventory results are produced.
  String? get frequency;
}

/// Specifies JSON as object's input serialization format.

extension InventoryScheduleXml on InventorySchedule {
  static InventorySchedule fromXml(XmlElement? xml) {
    String? frequency;
    frequency = getProp(xml, 'Frequency')?.innerText;
    return InventorySchedule.fromTrusted(frequency: frequency);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (frequency != null) {
      children.add(
        XmlElement.tag('Frequency', children: [XmlText(frequency!)]),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('InventorySchedule', children: children).toXmlString(),
    );
  }
}
