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
    final children = <XmlNode>[];
    if (kMSMasterKeyID != null) {
      children.add(
        XmlElement.tag('KMSMasterKeyID', children: [XmlText(kMSMasterKeyID!)]),
      );
    }

    if (sSEAlgorithm != null) {
      children.add(
        XmlElement.tag('SSEAlgorithm', children: [XmlText(sSEAlgorithm!)]),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'ServerSideEncryptionByDefault',
        children: children,
      ).toXmlString(),
    );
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
    rules = ServerSideEncryptionRuleXml.fromXml(getProp(xml, 'Rules'));
    return ServerSideEncryptionConfiguration.fromTrusted(rules: rules);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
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
        'ServerSideEncryptionConfiguration',
        children: children,
      ).toXmlString(),
    );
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
        ServerSideEncryptionByDefaultXml.fromXml(
          getProp(xml, 'ApplyServerSideEncryptionByDefault'),
        );
    return ServerSideEncryptionRule.fromTrusted(
      applyServerSideEncryptionByDefault: applyServerSideEncryptionByDefault,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (applyServerSideEncryptionByDefault != null) {
      children.add(
        XmlElement.tag(
          'ApplyServerSideEncryptionByDefault',
          children: (applyServerSideEncryptionByDefault!.toXml() as XmlDocument)
              .rootElement
              .children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'ServerSideEncryptionRule',
        children: children,
      ).toXmlString(),
    );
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
    sseKmsEncryptedObjects = SseKmsEncryptedObjectsXml.fromXml(
      getProp(xml, 'SseKmsEncryptedObjects'),
    );
    return SourceSelectionCriteria.fromTrusted(
      sseKmsEncryptedObjects: sseKmsEncryptedObjects,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (sseKmsEncryptedObjects != null) {
      children.add(
        XmlElement.tag(
          'SseKmsEncryptedObjects',
          children: (sseKmsEncryptedObjects!.toXml() as XmlDocument)
              .rootElement
              .children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'SourceSelectionCriteria',
        children: children,
      ).toXmlString(),
    );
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
    final children = <XmlNode>[];
    if (keyId != null) {
      children.add(XmlElement.tag('KeyId', children: [XmlText(keyId!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag('SSEKMS', children: children).toXmlString(),
    );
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
    final children = <XmlNode>[];
    if (status != null) {
      children.add(XmlElement.tag('Status', children: [XmlText(status!)]));
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'SseKmsEncryptedObjects',
        children: children,
      ).toXmlString(),
    );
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
    return XmlDocument.parse(XmlElement.tag('SSES3').toXmlString());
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
    final children = <XmlNode>[];
    if (bytesProcessed != null) {
      children.add(
        XmlElement.tag(
          'BytesProcessed',
          children: [XmlText(bytesProcessed.toString())],
        ),
      );
    }

    if (bytesReturned != null) {
      children.add(
        XmlElement.tag(
          'BytesReturned',
          children: [XmlText(bytesReturned.toString())],
        ),
      );
    }

    if (bytesScanned != null) {
      children.add(
        XmlElement.tag(
          'BytesScanned',
          children: [XmlText(bytesScanned.toString())],
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('Stats', children: children).toXmlString(),
    );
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
    details = StatsXml.fromXml(getProp(xml, 'Details'));
    return StatsEvent.fromTrusted(details: details);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (details != null) {
      children.add(
        XmlElement.tag(
          'Details',
          children: (details!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('StatsEvent', children: children).toXmlString(),
    );
  }
}
