part of '../minio_models_generated.dart';

/** parquet part models: Zorro schema classes and their XML codecs. */

/// Container for Parquet.
@ZorphyValue()
abstract class $ParquetInput {}

/// Container for elements related to a part.

extension ParquetInputXml on ParquetInput {
  static ParquetInput fromXml(XmlElement? xml) {
    return ParquetInput.fromTrusted();
  }

  XmlNode toXml() {
    return XmlDocument.parse(XmlElement.tag('ParquetInput').toXmlString());
  }
}

/// Container for elements related to a part.
@ZorphyValue()
abstract class $Part {
  /// Entity tag returned when the part was uploaded.
  String? get eTag;

  /// Date and time at which the part was uploaded.
  DateTime? get lastModified;

  /// Part number identifying the part. This is a positive integer between 1 and 10,000.
  int? get partNumber;

  /// Size in bytes of the uploaded part data.
  int? get size;
}

/// The container element for a bucket's policy status.

extension PartXml on Part {
  static Part fromXml(XmlElement? xml) {
    String? eTag;
    DateTime? lastModified;
    int? partNumber;
    int? size;
    eTag = getProp(xml, 'ETag')?.innerText;
    lastModified = DateTime.tryParse(
      getProp(xml, 'LastModified')?.innerText ?? '',
    );
    partNumber = int.tryParse(getProp(xml, 'PartNumber')?.innerText ?? '');
    size = int.tryParse(getProp(xml, 'Size')?.innerText ?? '');
    return Part.fromTrusted(
      eTag: eTag,
      lastModified: lastModified,
      partNumber: partNumber,
      size: size,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (eTag != null) {
      children.add(XmlElement.tag('ETag', children: [XmlText(eTag!)]));
    }

    if (lastModified != null) {
      children.add(
        XmlElement.tag(
          'LastModified',
          children: [XmlText(lastModified!.toIso8601String())],
        ),
      );
    }

    if (partNumber != null) {
      children.add(
        XmlElement.tag(
          'PartNumber',
          children: [XmlText(partNumber.toString())],
        ),
      );
    }

    if (size != null) {
      children.add(
        XmlElement.tag('Size', children: [XmlText(size.toString())]),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('Part', children: children).toXmlString(),
    );
  }
}

/// The container element for a bucket's policy status.
@ZorphyValue()
abstract class $PolicyStatus {
  /// The policy status for this bucket. TRUE indicates that this bucket is public. FALSE indicates that the bucket is not public.
  bool? get isPublic;
}

/// This data type contains information about progress of an operation.

extension PolicyStatusXml on PolicyStatus {
  static PolicyStatus fromXml(XmlElement? xml) {
    bool? isPublic;
    isPublic = getProp(xml, 'IsPublic')?.innerText.toUpperCase() == 'TRUE';
    return PolicyStatus.fromTrusted(isPublic: isPublic);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (isPublic != null) {
      children.add(
        XmlElement.tag(
          'IsPublic',
          children: [XmlText(isPublic! ? 'TRUE' : 'FALSE')],
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('PolicyStatus', children: children).toXmlString(),
    );
  }
}

/// This data type contains information about progress of an operation.
@ZorphyValue()
abstract class $Progress {
  /// The current number of uncompressed object bytes processed.
  int? get bytesProcessed;

  /// The current number of bytes of records payload data returned.
  int? get bytesReturned;

  /// The current number of object bytes scanned.
  int? get bytesScanned;
}

/// This data type contains information about the progress event of an operation.

extension ProgressXml on Progress {
  static Progress fromXml(XmlElement? xml) {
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
    return Progress.fromTrusted(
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
      XmlElement.tag('Progress', children: children).toXmlString(),
    );
  }
}

/// This data type contains information about the progress event of an operation.
@ZorphyValue()
abstract class $ProgressEvent {
  /// The Progress event details.
  $Progress? get details;
}

/// The PublicAccessBlock configuration that you want to apply to this Amazon S3 bucket. You can enable the configuration options in any combination. For more information about when Amazon S3 considers a bucket or object public, see The Meaning of "Public" in the Amazon Simple Storage Service Developer Guide.

extension ProgressEventXml on ProgressEvent {
  static ProgressEvent fromXml(XmlElement? xml) {
    Progress? details;
    details = ProgressXml.fromXml(getProp(xml, 'Details'));
    return ProgressEvent.fromTrusted(details: details);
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
      XmlElement.tag('ProgressEvent', children: children).toXmlString(),
    );
  }
}

/// The PublicAccessBlock configuration that you want to apply to this Amazon S3 bucket. You can enable the configuration options in any combination. For more information about when Amazon S3 considers a bucket or object public, see The Meaning of "Public" in the Amazon Simple Storage Service Developer Guide.
@ZorphyValue()
abstract class $PublicAccessBlockConfiguration {
  /// Specifies whether Amazon S3 should block public access control lists (ACLs) for this bucket and objects in this bucket. Setting this element to TRUE causes the following behavior:
  bool? get blockPublicAcls;

  /// Specifies whether Amazon S3 should block public bucket policies for this bucket. Setting this element to TRUE causes Amazon S3 to reject calls to PUT Bucket policy if the specified bucket policy allows public access.
  bool? get blockPublicPolicy;

  /// Specifies whether Amazon S3 should ignore public ACLs for this bucket and objects in this bucket. Setting this element to TRUE causes Amazon S3 to ignore all public ACLs on this bucket and objects in this bucket.
  bool? get ignorePublicAcls;

  /// Specifies whether Amazon S3 should restrict public bucket policies for this bucket. Setting this element to TRUE restricts access to this bucket to only AWS services and authorized users within this account if the bucket has a public policy.
  bool? get restrictPublicBuckets;
}

/// Specifies the configuration for publishing messages to an Amazon Simple Queue Service (Amazon SQS) queue when Amazon S3 detects specified events.

extension PublicAccessBlockConfigurationXml on PublicAccessBlockConfiguration {
  static PublicAccessBlockConfiguration fromXml(XmlElement? xml) {
    bool? blockPublicAcls;
    bool? blockPublicPolicy;
    bool? ignorePublicAcls;
    bool? restrictPublicBuckets;
    blockPublicAcls =
        getProp(xml, 'BlockPublicAcls')?.innerText.toUpperCase() == 'TRUE';
    blockPublicPolicy =
        getProp(xml, 'BlockPublicPolicy')?.innerText.toUpperCase() == 'TRUE';
    ignorePublicAcls =
        getProp(xml, 'IgnorePublicAcls')?.innerText.toUpperCase() == 'TRUE';
    restrictPublicBuckets =
        getProp(xml, 'RestrictPublicBuckets')?.innerText.toUpperCase() ==
        'TRUE';
    return PublicAccessBlockConfiguration.fromTrusted(
      blockPublicAcls: blockPublicAcls,
      blockPublicPolicy: blockPublicPolicy,
      ignorePublicAcls: ignorePublicAcls,
      restrictPublicBuckets: restrictPublicBuckets,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (blockPublicAcls != null) {
      children.add(
        XmlElement.tag(
          'BlockPublicAcls',
          children: [XmlText(blockPublicAcls! ? 'TRUE' : 'FALSE')],
        ),
      );
    }

    if (blockPublicPolicy != null) {
      children.add(
        XmlElement.tag(
          'BlockPublicPolicy',
          children: [XmlText(blockPublicPolicy! ? 'TRUE' : 'FALSE')],
        ),
      );
    }

    if (ignorePublicAcls != null) {
      children.add(
        XmlElement.tag(
          'IgnorePublicAcls',
          children: [XmlText(ignorePublicAcls! ? 'TRUE' : 'FALSE')],
        ),
      );
    }

    if (restrictPublicBuckets != null) {
      children.add(
        XmlElement.tag(
          'RestrictPublicBuckets',
          children: [XmlText(restrictPublicBuckets! ? 'TRUE' : 'FALSE')],
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'PublicAccessBlockConfiguration',
        children: children,
      ).toXmlString(),
    );
  }
}
