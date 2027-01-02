part of '../minio_models_generated.dart';

/** delete encryption error models: Zorro schema classes and their XML codecs. */

/// Container for the objects to delete.
@ZorphyValue()
abstract class $Delete {
  /// The objects to delete.
  List<$ObjectIdentifier> get objects;

  /// Element to enable quiet mode for the request. When you add this element, you must set its value to true.
  bool get quiet;
}

/// Information about the deleted object.

extension DeleteXml on Delete {
  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'Delete',
      nest: () {
        for (var object in objects) {
          builder.element('Object', nest: object.toXml().children);
        }
        builder.element('Quiet', nest: quiet ? 'TRUE' : 'FALSE');
      },
    );
    return builder.buildDocument();
  }
}

/// Information about the deleted object.
@ZorphyValue()
abstract class $DeletedObject {
  /// Specifies whether the versioned object that was permanently deleted was (true) or was not (false) a delete marker. In a simple DELETE, this header indicates whether (true) or not (false) a delete marker was created.
  bool? get deleteMarker;

  /// The version ID of the delete marker created as a result of the DELETE operation. If you delete a specific object version, the value returned by this header is the version ID of the object version deleted.
  String? get deleteMarkerVersionId;

  /// The name of the deleted object.
  String? get key;

  /// The version ID of the deleted object.
  String? get versionId;
}

/// Information about the delete marker.

extension DeletedObjectXml on DeletedObject {
  static DeletedObject fromXml(XmlElement? xml) {
    bool? deleteMarker;
    String? deleteMarkerVersionId;
    String? key;
    String? versionId;
    deleteMarker =
        getProp(xml, 'DeleteMarker')?.innerText.toUpperCase() == 'TRUE';
    deleteMarkerVersionId = getProp(xml, 'DeleteMarkerVersionId')?.innerText;
    key = getProp(xml, 'Key')?.innerText;
    versionId = getProp(xml, 'VersionId')?.innerText;
    return DeletedObject.fromTrusted(
      deleteMarker: deleteMarker,
      deleteMarkerVersionId: deleteMarkerVersionId,
      key: key,
      versionId: versionId,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'DeletedObject',
      nest: () {
        if (deleteMarker != null) {
          builder.element(
            'DeleteMarker',
            nest: deleteMarker! ? 'TRUE' : 'FALSE',
          );
        }

        if (deleteMarkerVersionId != null) {
          builder.element('DeleteMarkerVersionId', nest: deleteMarkerVersionId);
        }

        if (key != null) {
          builder.element('Key', nest: key);
        }

        if (versionId != null) {
          builder.element('VersionId', nest: versionId);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Information about the delete marker.
@ZorphyValue()
abstract class $DeleteMarkerEntry {
  /// Specifies whether the object is (true) or is not (false) the latest version of an object.
  bool? get isLatest;

  /// The object key.
  String? get key;

  /// Date and time the object was last modified.
  DateTime? get lastModified;

  /// The account that created the delete marker.>
  $Owner? get owner;

  /// Version ID of an object.
  String? get versionId;
}

/// Specifies whether Amazon S3 replicates the delete markers. If you specify a Filter, you must specify this element. However, in the latest version of replication configuration (when Filter is specified), Amazon S3 doesn't replicate delete markers. Therefore, the DeleteMarkerReplication element can contain only <Status>Disabled</Status>. For an example configuration, see Basic Rule Configuration.

extension DeleteMarkerEntryXml on DeleteMarkerEntry {
  static DeleteMarkerEntry fromXml(XmlElement? xml) {
    bool? isLatest;
    String? key;
    DateTime? lastModified;
    Owner? owner;
    String? versionId;
    isLatest = getProp(xml, 'IsLatest')?.innerText.toUpperCase() == 'TRUE';
    key = getProp(xml, 'Key')?.innerText;
    lastModified = DateTime.tryParse(
      getProp(xml, 'LastModified')?.innerText ?? '',
    );
    owner = fromXmlOrNull<Owner>(xml, 'Owner', OwnerXml.fromXml);
    versionId = getProp(xml, 'VersionId')?.innerText;
    return DeleteMarkerEntry.fromTrusted(
      isLatest: isLatest,
      key: key,
      lastModified: lastModified,
      owner: owner,
      versionId: versionId,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'DeleteMarkerEntry',
      nest: () {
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

        if (versionId != null) {
          builder.element('VersionId', nest: versionId);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Specifies whether Amazon S3 replicates the delete markers. If you specify a Filter, you must specify this element. However, in the latest version of replication configuration (when Filter is specified), Amazon S3 doesn't replicate delete markers. Therefore, the DeleteMarkerReplication element can contain only <Status>Disabled</Status>. For an example configuration, see Basic Rule Configuration.
@ZorphyValue()
abstract class $DeleteMarkerReplication {
  /// Indicates whether to replicate delete markers.
  String? get status;
}

/// Specifies information about where to publish analysis or configuration results for an Amazon S3 bucket and S3 Replication Time Control (S3 RTC).

extension DeleteMarkerReplicationXml on DeleteMarkerReplication {
  static DeleteMarkerReplication fromXml(XmlElement? xml) {
    String? status;
    status = getProp(xml, 'Status')?.innerText;
    return DeleteMarkerReplication.fromTrusted(status: status);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'DeleteMarkerReplication',
      nest: () {
        if (status != null) {
          builder.element('Status', nest: status);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Specifies information about where to publish analysis or configuration results for an Amazon S3 bucket and S3 Replication Time Control (S3 RTC).
@ZorphyValue()
abstract class $Destination {
  /// Specify this only in a cross-account scenario (where source and destination bucket owners are not the same), and you want to change replica ownership to the AWS account that owns the destination bucket. If this is not specified in the replication configuration, the replicas are owned by same AWS account that owns the source object.
  $AccessControlTranslation? get accessControlTranslation;

  /// Destination bucket owner account ID. In a cross-account scenario, if you direct Amazon S3 to change replica ownership to the AWS account that owns the destination bucket by specifying the AccessControlTranslation property, this is the account ID of the destination bucket owner. For more information, see Replication Additional Configuration: Changing the Replica Owner in the Amazon Simple Storage Service Developer Guide.
  String? get account;

  ///  The Amazon Resource Name (ARN) of the bucket where you want Amazon S3 to store the results.
  String? get bucket;

  /// A container that provides information about encryption. If SourceSelectionCriteria is specified, you must specify this element.
  $EncryptionConfiguration? get encryptionConfiguration;

  ///  A container specifying replication metrics-related settings enabling metrics and Amazon S3 events for S3 Replication Time Control (S3 RTC). Must be specified together with a ReplicationTime block.
  $Metrics? get metrics;

  ///  A container specifying S3 Replication Time Control (S3 RTC), including whether S3 RTC is enabled and the time when all objects and operations on objects must be replicated. Must be specified together with a Metrics block.
  $ReplicationTime? get replicationTime;

  ///  The storage class to use when replicating objects, such as S3 Standard or reduced redundancy. By default, Amazon S3 uses the storage class of the source object to create the object replica.
  String? get storageClass;
}

/// Contains the type of server-side encryption used.

extension DestinationXml on Destination {
  static Destination fromXml(XmlElement? xml) {
    AccessControlTranslation? accessControlTranslation;
    String? account;
    String? bucket;
    EncryptionConfiguration? encryptionConfiguration;
    Metrics? metrics;
    ReplicationTime? replicationTime;
    String? storageClass;
    accessControlTranslation = fromXmlOrNull<AccessControlTranslation>(
      xml,
      'AccessControlTranslation',
      AccessControlTranslationXml.fromXml,
    );
    account = getProp(xml, 'Account')?.innerText;
    bucket = getProp(xml, 'Bucket')?.innerText;
    encryptionConfiguration = fromXmlOrNull<EncryptionConfiguration>(
      xml,
      'EncryptionConfiguration',
      EncryptionConfigurationXml.fromXml,
    );
    metrics = fromXmlOrNull<Metrics>(xml, 'Metrics', MetricsXml.fromXml);
    replicationTime = fromXmlOrNull<ReplicationTime>(
      xml,
      'ReplicationTime',
      ReplicationTimeXml.fromXml,
    );
    storageClass = getProp(xml, 'StorageClass')?.innerText;
    return Destination.fromTrusted(
      accessControlTranslation: accessControlTranslation,
      account: account,
      bucket: bucket,
      encryptionConfiguration: encryptionConfiguration,
      metrics: metrics,
      replicationTime: replicationTime,
      storageClass: storageClass,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'Destination',
      nest: () {
        if (accessControlTranslation != null) {
          builder.element(
            'AccessControlTranslation',
            nest: (accessControlTranslation!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (account != null) {
          builder.element('Account', nest: account);
        }

        if (bucket != null) {
          builder.element('Bucket', nest: bucket);
        }

        if (encryptionConfiguration != null) {
          builder.element(
            'EncryptionConfiguration',
            nest: (encryptionConfiguration!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (metrics != null) {
          builder.element(
            'Metrics',
            nest: (metrics!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (replicationTime != null) {
          builder.element(
            'ReplicationTime',
            nest:
                (replicationTime!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (storageClass != null) {
          builder.element('StorageClass', nest: storageClass);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Contains the type of server-side encryption used.
@ZorphyValue()
abstract class $Encryption {
  /// The server-side encryption algorithm used when storing job results in Amazon S3 (for example, AES256, aws:kms).
  String? get encryptionType;

  /// If the encryption type is aws:kms, this optional value can be used to specify the encryption context for the restore results.
  String? get kMSContext;

  /// If the encryption type is aws:kms, this optional value specifies the ID of the symmetric customer managed AWS KMS CMK to use for encryption of job results. Amazon S3 only supports symmetric CMKs. For more information, see Using Symmetric and Asymmetric Keys in the AWS Key Management Service Developer Guide.
  String? get kMSKeyId;
}

/// Specifies encryption-related information for an Amazon S3 bucket that is a destination for replicated objects.

extension EncryptionXml on Encryption {
  static Encryption fromXml(XmlElement? xml) {
    String? encryptionType;
    String? kMSContext;
    String? kMSKeyId;
    encryptionType = getProp(xml, 'EncryptionType')?.innerText;
    kMSContext = getProp(xml, 'KMSContext')?.innerText;
    kMSKeyId = getProp(xml, 'KMSKeyId')?.innerText;
    return Encryption.fromTrusted(
      encryptionType: encryptionType,
      kMSContext: kMSContext,
      kMSKeyId: kMSKeyId,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'Encryption',
      nest: () {
        if (encryptionType != null) {
          builder.element('EncryptionType', nest: encryptionType);
        }

        if (kMSContext != null) {
          builder.element('KMSContext', nest: kMSContext);
        }

        if (kMSKeyId != null) {
          builder.element('KMSKeyId', nest: kMSKeyId);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Specifies encryption-related information for an Amazon S3 bucket that is a destination for replicated objects.
@ZorphyValue()
abstract class $EncryptionConfiguration {
  /// Specifies the ID (Key ARN or Alias ARN) of the customer managed customer master key (CMK) stored in AWS Key Management Service (KMS) for the destination bucket. Amazon S3 uses this key to encrypt replica objects. Amazon S3 only supports symmetric customer managed CMKs. For more information, see Using Symmetric and Asymmetric Keys in the AWS Key Management Service Developer Guide.
  String? get replicaKmsKeyID;
}

/// A message that indicates the request is complete and no more messages will be sent. You should not assume that the request is complete until the client receives an EndEvent.

extension EncryptionConfigurationXml on EncryptionConfiguration {
  static EncryptionConfiguration fromXml(XmlElement? xml) {
    String? replicaKmsKeyID;
    replicaKmsKeyID = getProp(xml, 'ReplicaKmsKeyID')?.innerText;
    return EncryptionConfiguration.fromTrusted(
      replicaKmsKeyID: replicaKmsKeyID,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'EncryptionConfiguration',
      nest: () {
        if (replicaKmsKeyID != null) {
          builder.element('ReplicaKmsKeyID', nest: replicaKmsKeyID);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// A message that indicates the request is complete and no more messages will be sent. You should not assume that the request is complete until the client receives an EndEvent.
@ZorphyValue()
abstract class $EndEvent {}

/// Container for all error elements.

extension EndEventXml on EndEvent {
  static EndEvent fromXml(XmlElement? xml) {
    return EndEvent.fromTrusted();
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element('EndEvent', nest: () {});
    return builder.buildDocument();
  }
}

/// Container for all error elements.
@ZorphyValue()
abstract class $Error {
  /// The error code is a string that uniquely identifies an error condition. It is meant to be read and understood by programs that detect and handle errors by type.
  String? get code;

  /// The error key.
  String? get key;

  /// The error message contains a generic description of the error condition in English. It is intended for a human audience. Simple programs display the message directly to the end user if they encounter an error condition they don't know how or don't care to handle. Sophisticated programs with more exhaustive error handling and proper internationalization are more likely to ignore the error message.
  String? get message;

  /// The version ID of the error.
  String? get versionId;
}

/// The error information.

extension ErrorXml on Error {
  static Error fromXml(XmlElement? xml) {
    String? code;
    String? key;
    String? message;
    String? versionId;
    code = getProp(xml, 'Code')?.innerText;
    key = getProp(xml, 'Key')?.innerText;
    message = getProp(xml, 'Message')?.innerText;
    versionId = getProp(xml, 'VersionId')?.innerText;
    return Error.fromTrusted(
      code: code,
      key: key,
      message: message,
      versionId: versionId,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'Error',
      nest: () {
        if (code != null) {
          builder.element('Code', nest: code);
        }

        if (key != null) {
          builder.element('Key', nest: key);
        }

        if (message != null) {
          builder.element('Message', nest: message);
        }

        if (versionId != null) {
          builder.element('VersionId', nest: versionId);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// The error information.
@ZorphyValue()
abstract class $ErrorDocument {
  /// The object key name to use when a 4XX class error occurs.
  String? get key;
}

/// Optional configuration to replicate existing source bucket objects. For more information, see Replicating Existing Objects in the Amazon S3 Developer Guide.

extension ErrorDocumentXml on ErrorDocument {
  static ErrorDocument fromXml(XmlElement? xml) {
    String? key;
    key = getProp(xml, 'Key')?.innerText;
    return ErrorDocument.fromTrusted(key: key);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ErrorDocument',
      nest: () {
        if (key != null) {
          builder.element('Key', nest: key);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Optional configuration to replicate existing source bucket objects. For more information, see Replicating Existing Objects in the Amazon S3 Developer Guide.
@ZorphyValue()
abstract class $ExistingObjectReplication {
  /// Type: String
  String? get status;
}

/// Specifies the Amazon S3 object key name to filter on and whether to filter on the suffix or prefix of the key name.

extension ExistingObjectReplicationXml on ExistingObjectReplication {
  static ExistingObjectReplication fromXml(XmlElement? xml) {
    String? status;
    status = getProp(xml, 'Status')?.innerText;
    return ExistingObjectReplication.fromTrusted(status: status);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'ExistingObjectReplication',
      nest: () {
        if (status != null) {
          builder.element('Status', nest: status);
        }
      },
    );
    return builder.buildDocument();
  }
}
