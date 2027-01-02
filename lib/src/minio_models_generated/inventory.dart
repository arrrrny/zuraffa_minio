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
    destination = fromXmlOrNull<InventoryDestination>(
      xml,
      'Destination',
      InventoryDestinationXml.fromXml,
    );
    filter = fromXmlOrNull<InventoryFilter>(
      xml,
      'Filter',
      InventoryFilterXml.fromXml,
    );
    id = getProp(xml, 'Id')?.innerText;
    includedObjectVersions = getProp(xml, 'IncludedObjectVersions')?.innerText;
    isEnabled = getProp(xml, 'IsEnabled')?.innerText.toUpperCase() == 'TRUE';
    optionalFields = getProp(xml, 'OptionalFields')?.innerText;
    schedule = fromXmlOrNull<InventorySchedule>(
      xml,
      'Schedule',
      InventoryScheduleXml.fromXml,
    );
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'InventoryConfiguration',
      nest: () {
        if (destination != null) {
          builder.element(
            'Destination',
            nest: (destination!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (filter != null) {
          builder.element(
            'Filter',
            nest: (filter!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (id != null) {
          builder.element('Id', nest: id);
        }

        if (includedObjectVersions != null) {
          builder.element(
            'IncludedObjectVersions',
            nest: includedObjectVersions,
          );
        }

        if (isEnabled != null) {
          builder.element('IsEnabled', nest: isEnabled! ? 'TRUE' : 'FALSE');
        }

        if (optionalFields != null) {
          builder.element('OptionalFields', nest: optionalFields);
        }

        if (schedule != null) {
          builder.element(
            'Schedule',
            nest: (schedule!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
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
    s3BucketDestination = fromXmlOrNull<InventoryS3BucketDestination>(
      xml,
      'S3BucketDestination',
      InventoryS3BucketDestinationXml.fromXml,
    );
    return InventoryDestination.fromTrusted(
      s3BucketDestination: s3BucketDestination,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'InventoryDestination',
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
    sSEKMS = fromXmlOrNull<SSEKMS>(xml, 'SSEKMS', SSEKMSXml.fromXml);
    sSES3 = fromXmlOrNull<S3ManagedEncryption>(
      xml,
      'SSES3',
      S3ManagedEncryptionXml.fromXml,
    );
    return InventoryEncryption.fromTrusted(sSEKMS: sSEKMS, sSES3: sSES3);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'InventoryEncryption',
      nest: () {
        if (sSEKMS != null) {
          builder.element(
            'SSEKMS',
            nest: (sSEKMS!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (sSES3 != null) {
          builder.element(
            'SSES3',
            nest: (sSES3!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'InventoryFilter',
      nest: () {
        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }
      },
    );
    return builder.buildDocument();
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
    encryption = fromXmlOrNull<InventoryEncryption>(
      xml,
      'Encryption',
      InventoryEncryptionXml.fromXml,
    );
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'InventoryS3BucketDestination',
      nest: () {
        if (accountId != null) {
          builder.element('AccountId', nest: accountId);
        }

        if (bucket != null) {
          builder.element('Bucket', nest: bucket);
        }

        if (encryption != null) {
          builder.element(
            'Encryption',
            nest: (encryption!.toXml() as XmlDocument).rootElement.children,
          );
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
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'InventorySchedule',
      nest: () {
        if (frequency != null) {
          builder.element('Frequency', nest: frequency);
        }
      },
    );
    return builder.buildDocument();
  }
}
