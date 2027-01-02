part of '../minio_models_generated.dart';

/** core assorted models: Zorro schema classes and their XML codecs. */

/// Container for specifying the AWS Lambda notification configuration.
@ZorphyValue()
abstract class $CloudFunctionConfiguration {
  /// Lambda cloud function ARN that Amazon S3 can invoke when it detects events of the specified type.
  String? get cloudFunction;

  ///  This member has been deprecated.
  String? get event;

  /// Bucket events for which to send notifications.
  String? get events;

  /// An optional unique identifier for configurations in a notification configuration. If you don't provide one, Amazon S3 will assign an ID.
  String? get id;

  /// The role supporting the invocation of the Lambda function
  String? get invocationRole;
}

/// Container for all (if there are any) keys between Prefix and the next occurrence of the string specified by a delimiter. CommonPrefixes lists keys that act like subdirectories in the directory specified by Prefix. For example, if the prefix is notes/ and the delimiter is a slash (/) as in notes/summer/july, the common prefix is notes/summer/.

extension CloudFunctionConfigurationXml on CloudFunctionConfiguration {
  static CloudFunctionConfiguration fromXml(XmlElement? xml) {
    String? cloudFunction;
    String? event;
    String? events;
    String? id;
    String? invocationRole;
    cloudFunction = getProp(xml, 'CloudFunction')?.innerText;
    event = getProp(xml, 'Event')?.innerText;
    events = getProp(xml, 'Events')?.innerText;
    id = getProp(xml, 'Id')?.innerText;
    invocationRole = getProp(xml, 'InvocationRole')?.innerText;
    return CloudFunctionConfiguration.fromTrusted(
      cloudFunction: cloudFunction,
      event: event,
      events: events,
      id: id,
      invocationRole: invocationRole,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'CloudFunctionConfiguration',
      nest: () {
        if (cloudFunction != null) {
          builder.element('CloudFunction', nest: cloudFunction);
        }

        if (event != null) {
          builder.element('Event', nest: event);
        }

        if (events != null) {
          builder.element('Events', nest: events);
        }

        if (id != null) {
          builder.element('Id', nest: id);
        }

        if (invocationRole != null) {
          builder.element('InvocationRole', nest: invocationRole);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Container for all (if there are any) keys between Prefix and the next occurrence of the string specified by a delimiter. CommonPrefixes lists keys that act like subdirectories in the directory specified by Prefix. For example, if the prefix is notes/ and the delimiter is a slash (/) as in notes/summer/july, the common prefix is notes/summer/.
@ZorphyValue()
abstract class $CommonPrefix {
  /// Container for the specified common prefix.
  String? get prefix;
}

/// The container for the completed multipart upload details.

extension CommonPrefixXml on CommonPrefix {
  static CommonPrefix fromXml(XmlElement? xml) {
    String? prefix;
    prefix = getProp(xml, 'Prefix')?.innerText;
    return CommonPrefix.fromTrusted(prefix: prefix);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'CommonPrefix',
      nest: () {
        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// The container for the completed multipart upload details.
@ZorphyValue()
abstract class $CompletedMultipartUpload {
  /// Array of CompletedPart data types.
  $CompletedPart? get parts;
}

/// Details of the parts that were uploaded.

extension CompletedMultipartUploadXml on CompletedMultipartUpload {
  static CompletedMultipartUpload fromXml(XmlElement? xml) {
    CompletedPart? parts;
    parts = fromXmlOrNull<CompletedPart>(
      xml,
      'Parts',
      CompletedPartXml.fromXml,
    );
    return CompletedMultipartUpload.fromTrusted(parts: parts);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'CompletedMultipartUpload',
      nest: () {
        if (parts != null) {
          // CompletedPartXml.toXml() returns its root element (an XmlElement),
          // not the document, so accept either instead of casting to XmlDocument.
          final partXml = parts!.toXml();
          final children = partXml is XmlDocument
              ? partXml.rootElement.children
              : (partXml as XmlElement).children;
          builder.element('Parts', nest: children);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Details of the parts that were uploaded.
@ZorphyValue()
abstract class $CompletedPart {
  /// Entity tag returned when the part was uploaded.
  String? get eTag;

  /// Part number that identifies the part. This is a positive integer between 1 and 10,000.
  int? get partNumber;
}

/// A container for describing a condition that must be met for the specified redirect to apply. For example, 1. If request is for pages in the /docs folder, redirect to the /documents folder. 2. If request results in HTTP error 4xx, redirect request to another host where you might process the error.

extension CompletedPartXml on CompletedPart {
  static CompletedPart fromXml(XmlElement? xml) {
    String? eTag;
    int? partNumber;
    eTag = getProp(xml, 'ETag')?.innerText;
    partNumber = int.tryParse(getProp(xml, 'PartNumber')?.innerText ?? '');
    return CompletedPart.fromTrusted(eTag: eTag, partNumber: partNumber);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'Part',
      nest: () {
        if (eTag != null) {
          builder.element('ETag', nest: eTag);
        }

        if (partNumber != null) {
          builder.element('PartNumber', nest: partNumber.toString());
        }
      },
    );
    return builder.buildDocument().rootElement;
  }
}

/// A container for describing a condition that must be met for the specified redirect to apply. For example, 1. If request is for pages in the /docs folder, redirect to the /documents folder. 2. If request results in HTTP error 4xx, redirect request to another host where you might process the error.
@ZorphyValue()
abstract class $Condition {
  /// The HTTP error code when the redirect is applied. In the event of an error, if the error code equals this value, then the specified redirect is applied. Required when parent element Condition is specified and sibling KeyPrefixEquals is not specified. If both are specified, then both must be true for the redirect to be applied.
  String? get httpErrorCodeReturnedEquals;

  /// The object key name prefix when the redirect is applied. For example, to redirect requests for ExamplePage.html, the key prefix will be ExamplePage.html. To redirect request for all pages with the prefix docs/, the key prefix will be /docs, which identifies all objects in the docs/ folder. Required when the parent element Condition is specified and sibling HttpErrorCodeReturnedEquals is not specified. If both conditions are specified, both must be true for the redirect to be applied.
  String? get keyPrefixEquals;
}

/// The members of this structure are context-dependent.

extension ConditionXml on Condition {
  static Condition fromXml(XmlElement? xml) {
    String? httpErrorCodeReturnedEquals;
    String? keyPrefixEquals;
    httpErrorCodeReturnedEquals = getProp(
      xml,
      'HttpErrorCodeReturnedEquals',
    )?.innerText;
    keyPrefixEquals = getProp(xml, 'KeyPrefixEquals')?.innerText;
    return Condition.fromTrusted(
      httpErrorCodeReturnedEquals: httpErrorCodeReturnedEquals,
      keyPrefixEquals: keyPrefixEquals,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'Condition',
      nest: () {
        if (httpErrorCodeReturnedEquals != null) {
          builder.element(
            'HttpErrorCodeReturnedEquals',
            nest: httpErrorCodeReturnedEquals,
          );
        }

        if (keyPrefixEquals != null) {
          builder.element('KeyPrefixEquals', nest: keyPrefixEquals);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// The members of this structure are context-dependent.
@ZorphyValue()
abstract class $ContinuationEvent {}

/// Container for all response elements.

extension ContinuationEventXml on ContinuationEvent {
  static ContinuationEvent fromXml(XmlElement? xml) {
    return ContinuationEvent.fromTrusted();
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element('ContinuationEvent', nest: () {});
    return builder.buildDocument();
  }
}

/// Container for all response elements.
@ZorphyValue()
abstract class $CopyObjectResult {
  /// Returns the ETag of the new object. The ETag reflects only changes to the contents of an object, not its metadata. The source and destination ETag is identical for a successfully copied object.
  String? get eTag;

  /// Returns the date that the object was last modified.
  DateTime? get lastModified;
}

/// Container for all response elements.

extension CopyObjectResultXml on CopyObjectResult {
  static CopyObjectResult fromXml(XmlElement? xml) {
    String? eTag;
    DateTime? lastModified;
    eTag = getProp(xml, 'ETag')?.innerText;
    lastModified = DateTime.tryParse(
      getProp(xml, 'LastModified')?.innerText ?? '',
    );
    return CopyObjectResult.fromTrusted(eTag: eTag, lastModified: lastModified);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'CopyObjectResult',
      nest: () {
        if (eTag != null) {
          builder.element('ETag', nest: eTag);
        }

        if (lastModified != null) {
          builder.element(
            'LastModified',
            nest: lastModified!.toIso8601String(),
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Container for all response elements.
@ZorphyValue()
abstract class $CopyPartResult {
  /// Entity tag of the object.
  String? get eTag;

  /// Date and time at which the object was uploaded.
  DateTime? get lastModified;
}

/// Describes the cross-origin access configuration for objects in an Amazon S3 bucket. For more information, see Enabling Cross-Origin Resource Sharing in the Amazon Simple Storage Service Developer Guide.

extension CopyPartResultXml on CopyPartResult {
  static CopyPartResult fromXml(XmlElement? xml) {
    String? eTag;
    DateTime? lastModified;
    eTag = getProp(xml, 'ETag')?.innerText;
    lastModified = DateTime.tryParse(
      getProp(xml, 'LastModified')?.innerText ?? '',
    );
    return CopyPartResult.fromTrusted(eTag: eTag, lastModified: lastModified);
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'CopyPartResult',
      nest: () {
        if (eTag != null) {
          builder.element('ETag', nest: eTag);
        }

        if (lastModified != null) {
          builder.element(
            'LastModified',
            nest: lastModified!.toIso8601String(),
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Container for data related to the storage class analysis for an Amazon S3 bucket for export.
@ZorphyValue()
abstract class $StorageClassAnalysisDataExport {
  /// The place to store the data for an analysis.
  $AnalyticsExportDestination? get destination;

  /// The version of the output schema to use when exporting data. Must be V_1.
  String? get outputSchemaVersion;
}

/// A container of a key value name pair.

extension StorageClassAnalysisDataExportXml on StorageClassAnalysisDataExport {
  static StorageClassAnalysisDataExport fromXml(XmlElement? xml) {
    AnalyticsExportDestination? destination;
    String? outputSchemaVersion;
    destination = fromXmlOrNull<AnalyticsExportDestination>(
      xml,
      'Destination',
      AnalyticsExportDestinationXml.fromXml,
    );
    outputSchemaVersion = getProp(xml, 'OutputSchemaVersion')?.innerText;
    return StorageClassAnalysisDataExport.fromTrusted(
      destination: destination,
      outputSchemaVersion: outputSchemaVersion,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'StorageClassAnalysisDataExport',
      nest: () {
        if (destination != null) {
          builder.element(
            'Destination',
            nest: (destination!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (outputSchemaVersion != null) {
          builder.element('OutputSchemaVersion', nest: outputSchemaVersion);
        }
      },
    );
    return builder.buildDocument();
  }
}

/// Specifies when an object transitions to a specified storage class. For more information about Amazon S3 lifecycle configuration rules, see Transitioning Objects Using Amazon S3 Lifecycle in the Amazon Simple Storage Service Developer Guide.
@ZorphyValue()
abstract class $Transition {
  /// Indicates when objects are transitioned to the specified storage class. The date value must be in ISO 8601 format. The time is always midnight UTC.
  DateTime? get date;

  /// Indicates the number of days after creation when objects are transitioned to the specified storage class. The value must be a positive integer.
  int? get days;

  /// The storage class to which you want the object to transition.
  String? get storageClass;
}

/// Describes the versioning state of an Amazon S3 bucket. For more information, see PUT Bucket versioning in the Amazon Simple Storage Service API Reference.

extension TransitionXml on Transition {
  static Transition fromXml(XmlElement? xml) {
    DateTime? date;
    int? days;
    String? storageClass;
    date = DateTime.tryParse(getProp(xml, 'Date')?.innerText ?? '');
    days = int.tryParse(getProp(xml, 'Days')?.innerText ?? '');
    storageClass = getProp(xml, 'StorageClass')?.innerText;
    return Transition.fromTrusted(
      date: date,
      days: days,
      storageClass: storageClass,
    );
  }

  XmlNode toXml() {
    // xml <7.4 has no XmlNodeBuilder; XmlBuilder keeps the >=6.6.1 floor.
    // ignore: deprecated_member_use
    final builder = XmlBuilder();
    builder.element(
      'Transition',
      nest: () {
        if (date != null) {
          builder.element('Date', nest: date!.toIso8601String());
        }

        if (days != null) {
          builder.element('Days', nest: days.toString());
        }

        if (storageClass != null) {
          builder.element('StorageClass', nest: storageClass);
        }
      },
    );
    return builder.buildDocument();
  }
}
