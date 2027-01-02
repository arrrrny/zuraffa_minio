part of '../minio_models_generated.dart';

/** server side encryption models: Zorro schema classes and their XML codecs. */

/// Describes the default server-side encryption to apply to new objects in the bucket. If a PUT Object request doesn't specify any server-side encryption, this default encryption will be applied. For more information, see PUT Bucket encryption in the Amazon Simple Storage Service API Reference.
@ZorphyValue()
abstract class $ServerSideEncryptionByDefault {
  /// AWS Key Management Service (KMS) customer master key ID to use for the default encryption. This parameter is allowed if and only if SSEAlgorithm is set to aws:kms.
  String? get kMSMasterKeyID;

  /// Server-side encryption algorithm to use for the default encryption.
  String? get sSEAlgorithm;
}

/// Specifies the default server-side-encryption configuration.

extension ServerSideEncryptionByDefaultXml on ServerSideEncryptionByDefault {
  static ServerSideEncryptionByDefault fromXml(XmlElement? xml) {
    String? kMSMasterKeyID;
    String? sSEAlgorithm;
    kMSMasterKeyID = getProp(xml, 'KMSMasterKeyID')?.innerText;
    sSEAlgorithm = getProp(xml, 'SSEAlgorithm')?.innerText;
    return ServerSideEncryptionByDefault.fromTrusted(
      kMSMasterKeyID: kMSMasterKeyID,
      sSEAlgorithm: sSEAlgorithm,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ServerSideEncryptionByDefault',
      nest: () {
        if (kMSMasterKeyID != null) {
          builder.element('KMSMasterKeyID', nest: kMSMasterKeyID);
        }

        if (sSEAlgorithm != null) {
          builder.element('SSEAlgorithm', nest: sSEAlgorithm);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Specifies the default server-side-encryption configuration.
@ZorphyValue()
abstract class $ServerSideEncryptionConfiguration {
  /// Container for information about a particular server-side encryption configuration rule.
  $ServerSideEncryptionRule? get rules;
}

/// Specifies the default server-side encryption configuration.

extension ServerSideEncryptionConfigurationXml
    on ServerSideEncryptionConfiguration {
  static ServerSideEncryptionConfiguration fromXml(XmlElement? xml) {
    ServerSideEncryptionRule? rules;
    rules = fromXmlOrNull<ServerSideEncryptionRule>(
      xml,
      'Rules',
      ServerSideEncryptionRuleXml.fromXml,
    );
    return ServerSideEncryptionConfiguration.fromTrusted(rules: rules);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ServerSideEncryptionConfiguration',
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

/// Specifies the default server-side encryption configuration.
@ZorphyValue()
abstract class $ServerSideEncryptionRule {
  /// Specifies the default server-side encryption to apply to new objects in the bucket. If a PUT Object request doesn't specify any server-side encryption, this default encryption will be applied.
  $ServerSideEncryptionByDefault? get applyServerSideEncryptionByDefault;
}

/// A container that describes additional filters for identifying the source objects that you want to replicate. You can choose to enable or disable the replication of these objects. Currently, Amazon S3 supports only the filter that you can specify for objects created with server-side encryption using a customer master key (CMK) stored in AWS Key Management Service (SSE-KMS).

extension ServerSideEncryptionRuleXml on ServerSideEncryptionRule {
  static ServerSideEncryptionRule fromXml(XmlElement? xml) {
    ServerSideEncryptionByDefault? applyServerSideEncryptionByDefault;
    applyServerSideEncryptionByDefault =
        fromXmlOrNull<ServerSideEncryptionByDefault>(
          xml,
          'ApplyServerSideEncryptionByDefault',
          ServerSideEncryptionByDefaultXml.fromXml,
        );
    return ServerSideEncryptionRule.fromTrusted(
      applyServerSideEncryptionByDefault: applyServerSideEncryptionByDefault,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ServerSideEncryptionRule',
      nest: () {
        if (applyServerSideEncryptionByDefault != null) {
          builder.element(
            'ApplyServerSideEncryptionByDefault',
            nest: (applyServerSideEncryptionByDefault!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

/// A container that describes additional filters for identifying the source objects that you want to replicate. You can choose to enable or disable the replication of these objects. Currently, Amazon S3 supports only the filter that you can specify for objects created with server-side encryption using a customer master key (CMK) stored in AWS Key Management Service (SSE-KMS).
@ZorphyValue()
abstract class $SourceSelectionCriteria {
  ///  A container for filter information for the selection of Amazon S3 objects encrypted with AWS KMS. If you include SourceSelectionCriteria in the replication configuration, this element is required.
  $SseKmsEncryptedObjects? get sseKmsEncryptedObjects;
}

/// Specifies the use of SSE-KMS to encrypt delivered inventory reports.

extension SourceSelectionCriteriaXml on SourceSelectionCriteria {
  static SourceSelectionCriteria fromXml(XmlElement? xml) {
    SseKmsEncryptedObjects? sseKmsEncryptedObjects;
    sseKmsEncryptedObjects = fromXmlOrNull<SseKmsEncryptedObjects>(
      xml,
      'SseKmsEncryptedObjects',
      SseKmsEncryptedObjectsXml.fromXml,
    );
    return SourceSelectionCriteria.fromTrusted(
      sseKmsEncryptedObjects: sseKmsEncryptedObjects,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'SourceSelectionCriteria',
      nest: () {
        if (sseKmsEncryptedObjects != null) {
          builder.element(
            'SseKmsEncryptedObjects',
            nest: (sseKmsEncryptedObjects!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Specifies the use of SSE-KMS to encrypt delivered inventory reports.
@ZorphyValue()
abstract class $SSEKMS {
  /// Specifies the ID of the AWS Key Management Service (AWS KMS) symmetric customer managed customer master key (CMK) to use for encrypting inventory reports.
  String? get keyId;
}

/// A container for filter information for the selection of S3 objects encrypted with AWS KMS.

extension SSEKMSXml on SSEKMS {
  static SSEKMS fromXml(XmlElement? xml) {
    String? keyId;
    keyId = getProp(xml, 'KeyId')?.innerText;
    return SSEKMS.fromTrusted(keyId: keyId);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'SSEKMS',
      nest: () {
        if (keyId != null) {
          builder.element('KeyId', nest: keyId);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// A container for filter information for the selection of S3 objects encrypted with AWS KMS.
@ZorphyValue()
abstract class $SseKmsEncryptedObjects {
  /// Specifies whether Amazon S3 replicates objects created with server-side encryption using a customer master key (CMK) stored in AWS Key Management Service.
  String? get status;
}

/// Specifies the use of SSE-S3 to encrypt delivered inventory reports.

extension SseKmsEncryptedObjectsXml on SseKmsEncryptedObjects {
  static SseKmsEncryptedObjects fromXml(XmlElement? xml) {
    String? status;
    status = getProp(xml, 'Status')?.innerText;
    return SseKmsEncryptedObjects.fromTrusted(status: status);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'SseKmsEncryptedObjects',
      nest: () {
        if (status != null) {
          builder.element('Status', nest: status);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Specifies the use of SSE-S3 to encrypt delivered inventory reports.
@ZorphyValue()
abstract class $S3ManagedEncryption {}

/// Container for the stats details.

extension S3ManagedEncryptionXml on S3ManagedEncryption {
  static S3ManagedEncryption fromXml(XmlElement? xml) {
    return S3ManagedEncryption.fromTrusted();
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element('SSES3', nest: () {});
    return builder.buildDocument();
  }
}

/// Container for the stats details.
@ZorphyValue()
abstract class $Stats {
  /// The total number of uncompressed object bytes processed.
  int? get bytesProcessed;

  /// The total number of bytes of records payload data returned.
  int? get bytesReturned;

  /// The total number of object bytes scanned.
  int? get bytesScanned;
}

/// Container for the Stats Event.

extension StatsXml on Stats {
  static Stats fromXml(XmlElement? xml) {
    int? bytesProcessed;
    int? bytesReturned;
    int? bytesScanned;
    bytesProcessed = int.tryParse(
      getProp(xml, 'BytesProcessed')?.innerText ?? '',
    );
    bytesReturned = int.tryParse(
      getProp(xml, 'BytesReturned')?.innerText ?? '',
    );
    bytesScanned = int.tryParse(getProp(xml, 'BytesScanned')?.innerText ?? '');
    return Stats.fromTrusted(
      bytesProcessed: bytesProcessed,
      bytesReturned: bytesReturned,
      bytesScanned: bytesScanned,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'Stats',
      nest: () {
        if (bytesProcessed != null) {
          builder.element('BytesProcessed', nest: bytesProcessed.toString());
        }

        if (bytesReturned != null) {
          builder.element('BytesReturned', nest: bytesReturned.toString());
        }

        if (bytesScanned != null) {
          builder.element('BytesScanned', nest: bytesScanned.toString());
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Container for the Stats Event.
@ZorphyValue()
abstract class $StatsEvent {
  /// The Stats event details.
  $Stats? get details;
}

/// Specifies data related to access patterns to be collected and made available to analyze the tradeoffs between different storage classes for an Amazon S3 bucket.

extension StatsEventXml on StatsEvent {
  static StatsEvent fromXml(XmlElement? xml) {
    Stats? details;
    details = fromXmlOrNull<Stats>(xml, 'Details', StatsXml.fromXml);
    return StatsEvent.fromTrusted(details: details);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'StatsEvent',
      nest: () {
        if (details != null) {
          builder.element(
            'Details',
            nest: (details!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}
