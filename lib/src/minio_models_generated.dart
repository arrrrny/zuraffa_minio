import 'package:xml/xml.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'minio_models_generated.zorphy.dart';

XmlElement? getProp(XmlElement? xml, String name) {
  if (xml == null) return null;
  final result = xml.findElements(name);
  return result.isNotEmpty ? result.first : null;
}

/// The `<Xxxs>` element of a model holds one child element per item.
List<T>? listFromXml<T>(
  XmlElement? xml,
  String itemName,
  T Function(XmlElement? xml) parse,
) {
  if (xml == null) return null;
  final items = <T>[];
  for (final child in xml.findElements(itemName)) {
    items.add(parse(child));
  }
  return items;
}

/// The events of a notification configuration are one `<Event>` element per
/// event, directly under the configuration. A server that writes them as the
/// text of a single `<Events>` element is read as well.
List<String>? eventsFromXml(XmlElement? xml) {
  if (xml == null) return null;
  final events = <String>[];
  for (final event in xml.findElements('Event')) {
    events.add(event.innerText);
  }
  if (events.isEmpty) {
    final wrapper = getProp(xml, 'Events');
    if (wrapper != null) {
      for (final event in wrapper.findElements('Event')) {
        events.add(event.innerText);
      }
      if (events.isEmpty) {
        final text = wrapper.innerText.trim();
        if (text.isNotEmpty) {
          events.add(text);
        }
      }
    }
  }
  return events;
}

/// The configurations of a notification configuration are the direct children
/// of the `<NotificationConfiguration>` element, one element per
/// configuration.
///
/// A server that wraps them in an element of their own is read as well, so a
/// document written by an older version of this package is not lost.
List<T>? configurationsFromXml<T>(
  XmlElement? xml,
  String elementName,
  T Function(XmlElement? xml) parse, {
  String? wrapperName,
  String? wrapperItemName,
}) {
  if (xml == null) return null;
  final configurations = <T>[];
  for (final child in xml.findElements(elementName)) {
    configurations.add(parse(child));
  }
  if (configurations.isEmpty && wrapperName != null) {
    final wrapper = getProp(xml, wrapperName);
    if (wrapper != null) {
      for (final child in wrapper.findElements(
        wrapperItemName ?? elementName,
      )) {
        configurations.add(parse(child));
      }
    }
  }
  return configurations;
}

/// Specifies the days since the initiation of an incomplete multipart upload that Amazon S3 will wait before permanently removing all parts of the upload. For more information, see Aborting Incomplete Multipart Uploads Using a Bucket Lifecycle Policy in the Amazon Simple Storage Service Developer Guide.
@ZorphyValue()
abstract class $AbortIncompleteMultipartUpload {
  /// Specifies the number of days after which Amazon S3 aborts an incomplete multipart upload.
  int? get daysAfterInitiation;
}

/// Configures the transfer acceleration state for an Amazon S3 bucket. For more information, see Amazon S3 Transfer Acceleration in the Amazon Simple Storage Service Developer Guide.
@ZorphyValue()
abstract class $AccelerateConfiguration {
  /// Specifies the transfer acceleration status of the bucket.
  String? get status;
}

/// Contains the elements that set the ACL permissions for an object per grantee.
@ZorphyValue()
abstract class $AccessControlPolicy {
  /// A list of grants.
  $Grant? get grants;

  /// Container for the bucket owner's display name and ID.
  $Owner? get owner;
}

/// A container for information about access control for replicas.
@ZorphyValue()
abstract class $AccessControlTranslation {
  /// Specifies the replica ownership. For default and valid values, see PUT bucket replication in the Amazon Simple Storage Service API Reference.
  String? get owner;
}

/// A conjunction (logical AND) of predicates, which is used in evaluating a metrics filter. The operator must have at least two predicates in any combination, and an object must match all of the predicates for the filter to apply.
@ZorphyValue()
abstract class $AnalyticsAndOperator {
  /// The prefix to use when evaluating an AND predicate: The prefix that an object must have to be included in the metrics results.
  String? get prefix;

  /// The list of tags to use when evaluating an AND predicate.
  $Tag? get tags;
}

///  Specifies the configuration and any analyses for the analytics filter of an Amazon S3 bucket.
@ZorphyValue()
abstract class $AnalyticsConfiguration {
  /// The filter used to describe a set of objects for analyses. A filter must have exactly one prefix, one tag, or one conjunction (AnalyticsAndOperator). If no filter is provided, all objects will be considered in any analysis.
  $AnalyticsFilter? get filter;

  /// The ID that identifies the analytics configuration.
  String? get id;

  ///  Contains data related to access patterns to be collected and made available to analyze the tradeoffs between different storage classes.
  $StorageClassAnalysis? get storageClassAnalysis;
}

/// Where to publish the analytics results.
@ZorphyValue()
abstract class $AnalyticsExportDestination {
  /// A destination signifying output to an S3 bucket.
  $AnalyticsS3BucketDestination? get s3BucketDestination;
}

/// The filter used to describe a set of objects for analyses. A filter must have exactly one prefix, one tag, or one conjunction (AnalyticsAndOperator). If no filter is provided, all objects will be considered in any analysis.
@ZorphyValue()
abstract class $AnalyticsFilter {
  /// A conjunction (logical AND) of predicates, which is used in evaluating an analytics filter. The operator must have at least two predicates.
  $AnalyticsAndOperator? get and;

  /// The prefix to use when evaluating an analytics filter.
  String? get prefix;

  /// The tag to use when evaluating an analytics filter.
  $Tag? get tag;
}

/// Contains information about where to publish the analytics results.
@ZorphyValue()
abstract class $AnalyticsS3BucketDestination {
  /// The Amazon Resource Name (ARN) of the bucket to which data is exported.
  String? get bucket;

  /// The account ID that owns the destination bucket. If no account ID is provided, the owner will not be validated prior to exporting data.
  String? get bucketAccountId;

  /// Specifies the file format used when exporting data to Amazon S3.
  String? get format;

  /// The prefix to use when exporting data. The prefix is prepended to all results.
  String? get prefix;
}

///  In terms of implementation, a Bucket is a resource. An Amazon S3 bucket name is globally unique, and the namespace is shared by all AWS accounts.
@ZorphyValue()
abstract class $Bucket {
  /// Date the bucket was created.
  DateTime? get creationDate;

  /// The name of the bucket.
  String get name;
}

/// Specifies the lifecycle configuration for objects in an Amazon S3 bucket. For more information, see Object Lifecycle Management in the Amazon Simple Storage Service Developer Guide.
@ZorphyValue()
abstract class $BucketLifecycleConfiguration {
  /// A lifecycle rule for individual objects in an Amazon S3 bucket.
  $LifecycleRule? get rules;
}

/// Container for logging status information.
@ZorphyValue()
abstract class $BucketLoggingStatus {
  /// Describes where logs are stored and the prefix that Amazon S3 assigns to all log object keys for a bucket. For more information, see PUT Bucket logging in the Amazon Simple Storage Service API Reference.
  $LoggingEnabled? get loggingEnabled;
}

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
@ZorphyValue()
abstract class $CommonPrefix {
  /// Container for the specified common prefix.
  String? get prefix;
}

/// The container for the completed multipart upload details.
@ZorphyValue()
abstract class $CompletedMultipartUpload {
  /// Array of CompletedPart data types.
  $CompletedPart? get parts;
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
@ZorphyValue()
abstract class $Condition {
  /// The HTTP error code when the redirect is applied. In the event of an error, if the error code equals this value, then the specified redirect is applied. Required when parent element Condition is specified and sibling KeyPrefixEquals is not specified. If both are specified, then both must be true for the redirect to be applied.
  String? get httpErrorCodeReturnedEquals;

  /// The object key name prefix when the redirect is applied. For example, to redirect requests for ExamplePage.html, the key prefix will be ExamplePage.html. To redirect request for all pages with the prefix docs/, the key prefix will be /docs, which identifies all objects in the docs/ folder. Required when the parent element Condition is specified and sibling HttpErrorCodeReturnedEquals is not specified. If both conditions are specified, both must be true for the redirect to be applied.
  String? get keyPrefixEquals;
}

/// The members of this structure are context-dependent.
@ZorphyValue()
abstract class $ContinuationEvent {}

/// Container for all response elements.
@ZorphyValue()
abstract class $CopyObjectResult {
  /// Returns the ETag of the new object. The ETag reflects only changes to the contents of an object, not its metadata. The source and destination ETag is identical for a successfully copied object.
  String? get eTag;

  /// Returns the date that the object was last modified.
  DateTime? get lastModified;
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
@ZorphyValue()
abstract class $CORSConfiguration {
  /// A set of origins and methods (cross-origin access that you want to allow). You can add up to 100 rules to the configuration.
  $CORSRule? get cORSRules;
}

/// Specifies a cross-origin access rule for an Amazon S3 bucket.
@ZorphyValue()
abstract class $CORSRule {
  /// Headers that are specified in the Access-Control-Request-Headers header. These headers are allowed in a preflight OPTIONS request. In response to any preflight OPTIONS request, Amazon S3 returns any requested headers that are allowed.
  String? get allowedHeaders;

  /// An HTTP method that you allow the origin to execute. Valid values are GET, PUT, HEAD, POST, and DELETE.
  String? get allowedMethods;

  /// One or more origins you want customers to be able to access the bucket from.
  String? get allowedOrigins;

  /// One or more headers in the response that you want customers to be able to access from their applications (for example, from a JavaScript XMLHttpRequest object).
  String? get exposeHeaders;

  /// The time in seconds that your browser is to cache the preflight response for the specified resource.
  int? get maxAgeSeconds;
}

/// The configuration information for the bucket.
@ZorphyValue()
abstract class $CreateBucketConfiguration {
  /// Specifies the Region where the bucket will be created. If you don't specify a Region, the bucket is created in the US East (N. Virginia) Region (us-east-1).
  String? get locationConstraint;
}

/// Describes how an uncompressed comma-separated values (CSV)-formatted input object is formatted.
@ZorphyValue()
abstract class $CSVInput {
  /// Specifies that CSV field values may contain quoted record delimiters and such records should be allowed. Default value is FALSE. Setting this value to TRUE may lower performance.
  bool? get allowQuotedRecordDelimiter;

  /// A single character used to indicate that a row should be ignored when the character is present at the start of that row. You can specify any character to indicate a comment line.
  String? get comments;

  /// A single character used to separate individual fields in a record. You can specify an arbitrary delimiter.
  String? get fieldDelimiter;

  /// Describes the first line of input. Valid values are:
  String? get fileHeaderInfo;

  /// A single character used for escaping when the field delimiter is part of the value. For example, if the value is a, b, Amazon S3 wraps this field value in quotation marks, as follows: " a , b ".
  String? get quoteCharacter;

  /// A single character used for escaping the quotation mark character inside an already escaped value. For example, the value """ a , b """ is parsed as " a , b ".
  String? get quoteEscapeCharacter;

  /// A single character used to separate individual records in the input. Instead of the default value, you can specify an arbitrary delimiter.
  String? get recordDelimiter;
}

/// Describes how uncompressed comma-separated values (CSV)-formatted results are formatted.
@ZorphyValue()
abstract class $CSVOutput {
  /// The value used to separate individual fields in a record. You can specify an arbitrary delimiter.
  String? get fieldDelimiter;

  /// A single character used for escaping when the field delimiter is part of the value. For example, if the value is a, b, Amazon S3 wraps this field value in quotation marks, as follows: " a , b ".
  String? get quoteCharacter;

  /// The single character used for escaping the quote character inside an already escaped value.
  String? get quoteEscapeCharacter;

  /// Indicates whether to use quotation marks around output fields.
  String? get quoteFields;

  /// A single character used to separate individual records in the output. Instead of the default value, you can specify an arbitrary delimiter.
  String? get recordDelimiter;
}

/// The container element for specifying the default Object Lock retention settings for new objects placed in the specified bucket.
@ZorphyValue()
abstract class $DefaultRetention {
  /// The number of days that you want to specify for the default retention period.
  int? get days;

  /// The default Object Lock retention mode you want to apply to new objects placed in the specified bucket.
  String? get mode;

  /// The number of years that you want to specify for the default retention period.
  int? get years;
}

/// Container for the objects to delete.
@ZorphyValue()
abstract class $Delete {
  /// The objects to delete.
  List<$ObjectIdentifier> get objects;

  /// Element to enable quiet mode for the request. When you add this element, you must set its value to true.
  bool get quiet;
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
@ZorphyValue()
abstract class $DeleteMarkerReplication {
  /// Indicates whether to replicate delete markers.
  String? get status;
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
@ZorphyValue()
abstract class $EncryptionConfiguration {
  /// Specifies the ID (Key ARN or Alias ARN) of the customer managed customer master key (CMK) stored in AWS Key Management Service (KMS) for the destination bucket. Amazon S3 uses this key to encrypt replica objects. Amazon S3 only supports symmetric customer managed CMKs. For more information, see Using Symmetric and Asymmetric Keys in the AWS Key Management Service Developer Guide.
  String? get replicaKmsKeyID;
}

/// A message that indicates the request is complete and no more messages will be sent. You should not assume that the request is complete until the client receives an EndEvent.
@ZorphyValue()
abstract class $EndEvent {}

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
@ZorphyValue()
abstract class $ErrorDocument {
  /// The object key name to use when a 4XX class error occurs.
  String? get key;
}

/// Optional configuration to replicate existing source bucket objects. For more information, see Replicating Existing Objects in the Amazon S3 Developer Guide.
@ZorphyValue()
abstract class $ExistingObjectReplication {
  /// Type: String
  String? get status;
}

/// Specifies the Amazon S3 object key name to filter on and whether to filter on the suffix or prefix of the key name.
@ZorphyValue()
abstract class $FilterRule {
  /// The object key name prefix or suffix identifying one or more objects to which the filtering rule applies. The maximum length is 1,024 characters. Overlapping prefixes and suffixes are not supported. For more information, see Configuring Event Notifications in the Amazon Simple Storage Service Developer Guide.
  String? get name;

  /// The value that the filter searches for in object key names.
  String? get value;
}

/// Container for S3 Glacier job parameters.
@ZorphyValue()
abstract class $GlacierJobParameters {
  /// S3 Glacier retrieval tier at which the restore will be processed.
  String? get tier;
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
@ZorphyValue()
abstract class $IndexDocument {
  /// A suffix that is appended to a request that is for a directory on the website endpoint (for example,if the suffix is index.html and you make a request to samplebucket/images/ the data that is returned will be for the object with the key name images/index.html) The suffix must not be empty and must not include a slash character.
  String? get suffix;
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
@ZorphyValue()
abstract class $InventoryDestination {
  /// Contains the bucket name, file format, bucket owner (optional), and prefix (optional) where inventory results are published.
  $InventoryS3BucketDestination? get s3BucketDestination;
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
@ZorphyValue()
abstract class $InventoryFilter {
  /// The prefix that an object must have to be included in the inventory results.
  String? get prefix;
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
@ZorphyValue()
abstract class $InventorySchedule {
  /// Specifies how frequently inventory results are produced.
  String? get frequency;
}

/// Specifies JSON as object's input serialization format.
@ZorphyValue()
abstract class $JSONInput {
  /// The type of JSON. Valid values: Document, Lines.
  String? get type;
}

/// Specifies JSON as request's output serialization format.
@ZorphyValue()
abstract class $JSONOutput {
  /// The value used to separate individual records in the output.
  String? get recordDelimiter;
}

/// A container for specifying the configuration for AWS Lambda notifications.
@ZorphyValue()
abstract class $LambdaFunctionConfiguration {
  /// The Amazon S3 bucket event for which to invoke the AWS Lambda function. For more information, see Supported Event Types in the Amazon Simple Storage Service Developer Guide.
  List<String>? get events;

  /// Specifies object key name filtering rules. For information about key name filtering, see Configuring Event Notifications in the Amazon Simple Storage Service Developer Guide.
  $NotificationConfigurationFilter? get filter;

  /// An optional unique identifier for configurations in a notification configuration. If you don't provide one, Amazon S3 will assign an ID.
  String? get id;

  /// The Amazon Resource Name (ARN) of the AWS Lambda function that Amazon S3 invokes when the specified event type occurs.
  String? get lambdaFunctionArn;
}

/// Container for lifecycle rules. You can add as many as 1000 rules.
@ZorphyValue()
abstract class $LifecycleConfiguration {
  /// Specifies lifecycle configuration rules for an Amazon S3 bucket.
  $Rule? get rules;
}

/// Container for the expiration for the lifecycle of the object.
@ZorphyValue()
abstract class $LifecycleExpiration {
  /// Indicates at what date the object is to be moved or deleted. Should be in GMT ISO 8601 Format.
  DateTime? get date;

  /// Indicates the lifetime, in days, of the objects that are subject to the rule. The value must be a non-zero positive integer.
  int? get days;

  /// Indicates whether Amazon S3 will remove a delete marker with no noncurrent versions. If set to true, the delete marker will be expired; if set to false the policy takes no action. This cannot be specified with Days or Date in a Lifecycle Expiration Policy.
  bool? get expiredObjectDeleteMarker;
}

/// A lifecycle rule for individual objects in an Amazon S3 bucket.
@ZorphyValue()
abstract class $LifecycleRule {
  /// Specifies the days since the initiation of an incomplete multipart upload that Amazon S3 will wait before permanently removing all parts of the upload. For more information, see Aborting Incomplete Multipart Uploads Using a Bucket Lifecycle Policy in the Amazon Simple Storage Service Developer Guide.
  $AbortIncompleteMultipartUpload? get abortIncompleteMultipartUpload;

  /// Specifies the expiration for the lifecycle of the object in the form of date, days and, whether the object has a delete marker.
  $LifecycleExpiration? get expiration;

  /// The Filter is used to identify objects that a Lifecycle Rule applies to. A Filter must have exactly one of Prefix, Tag, or And specified.
  $LifecycleRuleFilter? get filter;

  /// Unique identifier for the rule. The value cannot be longer than 255 characters.
  String? get iD;

  /// Specifies when noncurrent object versions expire. Upon expiration, Amazon S3 permanently deletes the noncurrent object versions. You set this lifecycle configuration action on a bucket that has versioning enabled (or suspended) to request that Amazon S3 delete noncurrent object versions at a specific period in the object's lifetime.
  $NoncurrentVersionExpiration? get noncurrentVersionExpiration;

  ///  Specifies the transition rule for the lifecycle rule that describes when noncurrent objects transition to a specific storage class. If your bucket is versioning-enabled (or versioning is suspended), you can set this action to request that Amazon S3 transition noncurrent object versions to a specific storage class at a set period in the object's lifetime.
  $NoncurrentVersionTransition? get noncurrentVersionTransitions;

  ///  This member has been deprecated.
  String? get prefix;

  /// If 'Enabled', the rule is currently being applied. If 'Disabled', the rule is not currently being applied.
  String? get status;

  /// Specifies when an Amazon S3 object transitions to a specified storage class.
  $Transition? get transitions;
}

/// This is used in a Lifecycle Rule Filter to apply a logical AND to two or more predicates. The Lifecycle Rule will apply to any object matching all of the predicates configured inside the And operator.
@ZorphyValue()
abstract class $LifecycleRuleAndOperator {
  /// Prefix identifying one or more objects to which the rule applies.
  String? get prefix;

  /// All of these tags must exist in the object's tag set in order for the rule to apply.
  $Tag? get tags;
}

/// The Filter is used to identify objects that a Lifecycle Rule applies to. A Filter must have exactly one of Prefix, Tag, or And specified.
@ZorphyValue()
abstract class $LifecycleRuleFilter {
  /// This is used in a Lifecycle Rule Filter to apply a logical AND to two or more predicates. The Lifecycle Rule will apply to any object matching all of the predicates configured inside the And operator.
  $LifecycleRuleAndOperator? get and;

  /// Prefix identifying one or more objects to which the rule applies.
  String? get prefix;

  /// This tag must exist in the object's tag set in order for the rule to apply.
  $Tag? get tag;
}

/// Describes where logs are stored and the prefix that Amazon S3 assigns to all log object keys for a bucket. For more information, see PUT Bucket logging in the Amazon Simple Storage Service API Reference.
@ZorphyValue()
abstract class $LoggingEnabled {
  /// Specifies the bucket where you want Amazon S3 to store server access logs. You can have your logs delivered to any bucket that you own, including the same bucket that is being logged. You can also configure multiple buckets to deliver their logs to the same target bucket. In this case, you should choose a different TargetPrefix for each source bucket so that the delivered log files can be distinguished by key.
  String? get targetBucket;

  /// Container for granting information.
  $TargetGrant? get targetGrants;

  /// A prefix for all log object keys. If you store log files from multiple Amazon S3 buckets in a single bucket, you can use a prefix to distinguish which log files came from which bucket.
  String? get targetPrefix;
}

/// A metadata key-value pair to store with an object.
@ZorphyValue()
abstract class $MetadataEntry {
  /// Name of the Object.
  String? get name;

  /// Value of the Object.
  String? get value;
}

///  A container specifying replication metrics-related settings enabling metrics and Amazon S3 events for S3 Replication Time Control (S3 RTC). Must be specified together with a ReplicationTime block.
@ZorphyValue()
abstract class $Metrics {
  ///  A container specifying the time threshold for emitting the s3:Replication:OperationMissedThreshold event.
  $ReplicationTimeValue? get eventThreshold;

  ///  Specifies whether the replication metrics are enabled.
  String? get status;
}

/// A conjunction (logical AND) of predicates, which is used in evaluating a metrics filter. The operator must have at least two predicates, and an object must match all of the predicates in order for the filter to apply.
@ZorphyValue()
abstract class $MetricsAndOperator {
  /// The prefix used when evaluating an AND predicate.
  String? get prefix;

  /// The list of tags used when evaluating an AND predicate.
  $Tag? get tags;
}

/// Specifies a metrics configuration for the CloudWatch request metrics (specified by the metrics configuration ID) from an Amazon S3 bucket. If you're updating an existing metrics configuration, note that this is a full replacement of the existing metrics configuration. If you don't include the elements you want to keep, they are erased. For more information, see PUT Bucket metrics in the Amazon Simple Storage Service API Reference.
@ZorphyValue()
abstract class $MetricsConfiguration {
  /// Specifies a metrics configuration filter. The metrics configuration will only include objects that meet the filter's criteria. A filter must be a prefix, a tag, or a conjunction (MetricsAndOperator).
  $MetricsFilter? get filter;

  /// The ID used to identify the metrics configuration.
  String? get id;
}

/// Specifies a metrics configuration filter. The metrics configuration only includes objects that meet the filter's criteria. A filter must be a prefix, a tag, or a conjunction (MetricsAndOperator).
@ZorphyValue()
abstract class $MetricsFilter {
  /// A conjunction (logical AND) of predicates, which is used in evaluating a metrics filter. The operator must have at least two predicates, and an object must match all of the predicates in order for the filter to apply.
  $MetricsAndOperator? get and;

  /// The prefix used when evaluating a metrics filter.
  String? get prefix;

  /// The tag used when evaluating a metrics filter.
  $Tag? get tag;
}

/// Container for the MultipartUpload for the Amazon S3 object.
@ZorphyValue()
abstract class $MultipartUpload {
  /// Date and time at which the multipart upload was initiated.
  DateTime? get initiated;

  /// Identifies who initiated the multipart upload.
  $Initiator? get initiator;

  /// Key of the object for which the multipart upload was initiated.
  String? get key;

  /// Specifies the owner of the object that is part of the multipart upload.
  $Owner? get owner;

  /// The class of storage used to store the object.
  String? get storageClass;

  /// Upload ID that identifies the multipart upload.
  String? get uploadId;
}

/// Specifies when noncurrent object versions expire. Upon expiration, Amazon S3 permanently deletes the noncurrent object versions. You set this lifecycle configuration action on a bucket that has versioning enabled (or suspended) to request that Amazon S3 delete noncurrent object versions at a specific period in the object's lifetime.
@ZorphyValue()
abstract class $NoncurrentVersionExpiration {
  /// Specifies the number of days an object is noncurrent before Amazon S3 can perform the associated action. For information about the noncurrent days calculations, see How Amazon S3 Calculates When an Object Became Noncurrent in the Amazon Simple Storage Service Developer Guide.
  int? get noncurrentDays;
}

/// Container for the transition rule that describes when noncurrent objects transition to the STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER, or DEEP_ARCHIVE storage class. If your bucket is versioning-enabled (or versioning is suspended), you can set this action to request that Amazon S3 transition noncurrent object versions to the STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER, or DEEP_ARCHIVE storage class at a specific period in the object's lifetime.
@ZorphyValue()
abstract class $NoncurrentVersionTransition {
  /// Specifies the number of days an object is noncurrent before Amazon S3 can perform the associated action. For information about the noncurrent days calculations, see How Amazon S3 Calculates How Long an Object Has Been Noncurrent in the Amazon Simple Storage Service Developer Guide.
  int? get noncurrentDays;

  /// The class of storage used to store the object.
  String? get storageClass;
}

/// A container for specifying the notification configuration of the bucket. If this element is empty, notifications are turned off for the bucket.
@ZorphyValue()
abstract class $NotificationConfiguration {
  /// Describes the AWS Lambda functions to invoke and the events for which to invoke them.
  List<$LambdaFunctionConfiguration>? get lambdaFunctionConfigurations;

  /// The Amazon Simple Queue Service queues to publish messages to and the events for which to publish messages.
  List<$QueueConfiguration>? get queueConfigurations;

  /// The topic to which notifications are sent and the events for which notifications are generated.
  List<$TopicConfiguration>? get topicConfigurations;
}

/// Container for specifying the AWS Lambda notification configuration.
@ZorphyValue()
abstract class $NotificationConfigurationDeprecated {
  /// Container for specifying the AWS Lambda notification configuration.
  $CloudFunctionConfiguration? get cloudFunctionConfiguration;

  /// This data type is deprecated. This data type specifies the configuration for publishing messages to an Amazon Simple Queue Service (Amazon SQS) queue when Amazon S3 detects specified events.
  $QueueConfigurationDeprecated? get queueConfiguration;

  /// This data type is deprecated. A container for specifying the configuration for publication of messages to an Amazon Simple Notification Service (Amazon SNS) topic when Amazon S3 detects specified events.
  $TopicConfigurationDeprecated? get topicConfiguration;
}

/// Specifies object key name filtering rules. For information about key name filtering, see Configuring Event Notifications in the Amazon Simple Storage Service Developer Guide.
@ZorphyValue()
abstract class $NotificationConfigurationFilter {
  /// A container for object key name prefix and suffix filtering rules.
  $S3KeyFilter? get key;
}

/// An object consists of data and its descriptive metadata.
@ZorphyValue()
abstract class $S3Object {
  /// The entity tag is an MD5 hash of the object. ETag reflects only changes to the contents of an object, not its metadata.
  String? get eTag;

  /// The name that you assign to an object. You use the object key to retrieve the object.
  String? get key;

  /// The date the Object was Last Modified
  DateTime? get lastModified;

  /// The owner of the object
  $Owner? get owner;

  /// Size in bytes of the object
  int? get size;

  /// The class of storage used to store the object.
  String? get storageClass;
}

/// Object Identifier is unique value to identify objects.
@ZorphyValue()
abstract class $ObjectIdentifier {
  /// Key name of the object to delete.
  String? get key;

  /// VersionId for the specific version of the object to delete.
  String? get versionId;
}

/// The container element for Object Lock configuration parameters.
@ZorphyValue()
abstract class $ObjectLockConfiguration {
  /// Indicates whether this bucket has an Object Lock configuration enabled.
  String? get objectLockEnabled;

  /// The Object Lock rule in place for the specified object.
  $ObjectLockRule? get rule;
}

/// A Legal Hold configuration for an object.
@ZorphyValue()
abstract class $ObjectLockLegalHold {
  /// Indicates whether the specified object has a Legal Hold in place.
  String? get status;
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
@ZorphyValue()
abstract class $ObjectLockRule {
  /// The default retention period that you want to apply to new objects placed in the specified bucket.
  $DefaultRetention? get defaultRetention;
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
@ZorphyValue()
abstract class $OutputLocation {
  /// Describes an S3 location that will receive the results of the restore request.
  $S3Location? get s3;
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
@ZorphyValue()
abstract class $Owner {
  /// Container for the display name of the owner.
  String? get displayName;

  /// Container for the ID of the owner.
  String? get iD;
}

/// Container for Parquet.
@ZorphyValue()
abstract class $ParquetInput {}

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
@ZorphyValue()
abstract class $PolicyStatus {
  /// The policy status for this bucket. TRUE indicates that this bucket is public. FALSE indicates that the bucket is not public.
  bool? get isPublic;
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
@ZorphyValue()
abstract class $ProgressEvent {
  /// The Progress event details.
  $Progress? get details;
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
@ZorphyValue()
abstract class $QueueConfiguration {
  /// A collection of bucket events for which to send notifications
  List<String>? get events;

  /// Specifies object key name filtering rules. For information about key name filtering, see Configuring Event Notifications in the Amazon Simple Storage Service Developer Guide.
  $NotificationConfigurationFilter? get filter;

  /// An optional unique identifier for configurations in a notification configuration. If you don't provide one, Amazon S3 will assign an ID.
  String? get id;

  /// The Amazon Resource Name (ARN) of the Amazon SQS queue to which Amazon S3 publishes a message when it detects events of the specified type.
  String? get queueArn;
}

/// This data type is deprecated. Use QueueConfiguration for the same purposes. This data type specifies the configuration for publishing messages to an Amazon Simple Queue Service (Amazon SQS) queue when Amazon S3 detects specified events.
@ZorphyValue()
abstract class $QueueConfigurationDeprecated {
  ///  This member has been deprecated.
  String? get event;

  /// A collection of bucket events for which to send notifications
  String? get events;

  /// An optional unique identifier for configurations in a notification configuration. If you don't provide one, Amazon S3 will assign an ID.
  String? get id;

  /// The Amazon Resource Name (ARN) of the Amazon SQS queue to which Amazon S3 publishes a message when it detects events of the specified type.
  String? get queue;
}

/// The container for the records event.
@ZorphyValue()
abstract class $RecordsEvent {
  /// The byte array of partial, one or more result records.
  String? get payload;
}

/// Specifies how requests are redirected. In the event of an error, you can specify a different error code to return.
@ZorphyValue()
abstract class $Redirect {
  /// The host name to use in the redirect request.
  String? get hostName;

  /// The HTTP redirect code to use on the response. Not required if one of the siblings is present.
  String? get httpRedirectCode;

  /// Protocol to use when redirecting requests. The default is the protocol that is used in the original request.
  String? get protocol;

  /// The object key prefix to use in the redirect request. For example, to redirect requests for all pages with prefix docs/ (objects in the docs/ folder) to documents/, you can set a condition block with KeyPrefixEquals set to docs/ and in the Redirect set ReplaceKeyPrefixWith to /documents. Not required if one of the siblings is present. Can be present only if ReplaceKeyWith is not provided.
  String? get replaceKeyPrefixWith;

  /// The specific object key to use in the redirect request. For example, redirect request to error.html. Not required if one of the siblings is present. Can be present only if ReplaceKeyPrefixWith is not provided.
  String? get replaceKeyWith;
}

/// Specifies the redirect behavior of all requests to a website endpoint of an Amazon S3 bucket.
@ZorphyValue()
abstract class $RedirectAllRequestsTo {
  /// Name of the host where requests are redirected.
  String? get hostName;

  /// Protocol to use when redirecting requests. The default is the protocol that is used in the original request.
  String? get protocol;
}

/// A container for replication rules. You can add up to 1,000 rules. The maximum size of a replication configuration is 2 MB.
@ZorphyValue()
abstract class $ReplicationConfiguration {
  /// The Amazon Resource Name (ARN) of the AWS Identity and Access Management (IAM) role that Amazon S3 assumes when replicating objects. For more information, see How to Set Up Replication in the Amazon Simple Storage Service Developer Guide.
  String? get role;

  /// A container for one or more replication rules. A replication configuration must have at least one rule and can contain a maximum of 1,000 rules.
  $ReplicationRule? get rules;
}

/// Specifies which Amazon S3 objects to replicate and where to store the replicas.
@ZorphyValue()
abstract class $ReplicationRule {
  /// Specifies whether Amazon S3 replicates the delete markers. If you specify a Filter, you must specify this element. However, in the latest version of replication configuration (when Filter is specified), Amazon S3 doesn't replicate delete markers. Therefore, the DeleteMarkerReplication element can contain only <Status>Disabled</Status>. For an example configuration, see Basic Rule Configuration.
  $DeleteMarkerReplication? get deleteMarkerReplication;

  /// A container for information about the replication destination and its configurations including enabling the S3 Replication Time Control (S3 RTC).
  $Destination? get destination;

  /// Type: ExistingObjectReplication data type
  $ExistingObjectReplication? get existingObjectReplication;

  /// A filter that identifies the subset of objects to which the replication rule applies. A Filter must specify exactly one Prefix, Tag, or an And child element.
  $ReplicationRuleFilter? get filter;

  /// A unique identifier for the rule. The maximum value is 255 characters.
  String? get iD;

  ///  This member has been deprecated.
  String? get prefix;

  /// The priority associated with the rule. If you specify multiple rules in a replication configuration, Amazon S3 prioritizes the rules to prevent conflicts when filtering. If two or more rules identify the same object based on a specified filter, the rule with higher priority takes precedence. For example:
  int? get priority;

  /// A container that describes additional filters for identifying the source objects that you want to replicate. You can choose to enable or disable the replication of these objects. Currently, Amazon S3 supports only the filter that you can specify for objects created with server-side encryption using a customer master key (CMK) stored in AWS Key Management Service (SSE-KMS).
  $SourceSelectionCriteria? get sourceSelectionCriteria;

  /// Specifies whether the rule is enabled.
  String? get status;
}

/// A container for specifying rule filters. The filters determine the subset of objects to which the rule applies. This element is required only if you specify more than one filter.
@ZorphyValue()
abstract class $ReplicationRuleAndOperator {
  /// An object key name prefix that identifies the subset of objects to which the rule applies.
  String? get prefix;

  /// An array of tags containing key and value pairs.
  $Tag? get tags;
}

/// A filter that identifies the subset of objects to which the replication rule applies. A Filter must specify exactly one Prefix, Tag, or an And child element.
@ZorphyValue()
abstract class $ReplicationRuleFilter {
  /// A container for specifying rule filters. The filters determine the subset of objects to which the rule applies. This element is required only if you specify more than one filter. For example:
  $ReplicationRuleAndOperator? get and;

  /// An object key name prefix that identifies the subset of objects to which the rule applies.
  String? get prefix;

  /// A container for specifying a tag key and value.
  $Tag? get tag;
}

///  A container specifying S3 Replication Time Control (S3 RTC) related information, including whether S3 RTC is enabled and the time when all objects and operations on objects must be replicated. Must be specified together with a Metrics block.
@ZorphyValue()
abstract class $ReplicationTime {
  ///  Specifies whether the replication time is enabled.
  String? get status;

  ///  A container specifying the time by which replication should be complete for all objects and operations on objects.
  $ReplicationTimeValue? get time;
}

///  A container specifying the time value for S3 Replication Time Control (S3 RTC) and replication metrics EventThreshold.
@ZorphyValue()
abstract class $ReplicationTimeValue {
  ///  Contains an integer specifying time in minutes.
  int? get minutes;
}

/// Container for Payer.
@ZorphyValue()
abstract class $RequestPaymentConfiguration {
  /// Specifies who pays for the download and request fees.
  String? get payer;
}

/// Container for specifying if periodic QueryProgress messages should be sent.
@ZorphyValue()
abstract class $RequestProgress {
  /// Specifies whether periodic QueryProgress frames should be sent. Valid values: TRUE, FALSE. Default value: FALSE.
  bool? get enabled;
}

/// Container for restore job parameters.
@ZorphyValue()
abstract class $RestoreRequest {
  /// Lifetime of the active copy in days. Do not use with restores that specify OutputLocation.
  int? get days;

  /// The optional description for the job.
  String? get description;

  /// S3 Glacier related parameters pertaining to this job. Do not use with restores that specify OutputLocation.
  $GlacierJobParameters? get glacierJobParameters;

  /// Describes the location where the restore job's output is stored.
  $OutputLocation? get outputLocation;

  /// Describes the parameters for Select job types.
  $SelectParameters? get selectParameters;

  /// S3 Glacier retrieval tier at which the restore will be processed.
  String? get tier;

  /// Type of restore request.
  String? get type;
}

/// Specifies the redirect behavior and when a redirect is applied.
@ZorphyValue()
abstract class $RoutingRule {
  /// A container for describing a condition that must be met for the specified redirect to apply. For example, 1. If request is for pages in the /docs folder, redirect to the /documents folder. 2. If request results in HTTP error 4xx, redirect request to another host where you might process the error.
  $Condition? get condition;

  /// Container for redirect information. You can redirect requests to another host, to another page, or with another protocol. In the event of an error, you can specify a different error code to return.
  $Redirect? get redirect;
}

/// Specifies lifecycle rules for an Amazon S3 bucket. For more information, see Put Bucket Lifecycle Configuration in the Amazon Simple Storage Service API Reference. For examples, see Put Bucket Lifecycle Configuration Examples
@ZorphyValue()
abstract class $Rule {
  /// Specifies the days since the initiation of an incomplete multipart upload that Amazon S3 will wait before permanently removing all parts of the upload. For more information, see Aborting Incomplete Multipart Uploads Using a Bucket Lifecycle Policy in the Amazon Simple Storage Service Developer Guide.
  $AbortIncompleteMultipartUpload? get abortIncompleteMultipartUpload;

  /// Specifies the expiration for the lifecycle of the object.
  $LifecycleExpiration? get expiration;

  /// Unique identifier for the rule. The value can't be longer than 255 characters.
  String? get iD;

  /// Specifies when noncurrent object versions expire. Upon expiration, Amazon S3 permanently deletes the noncurrent object versions. You set this lifecycle configuration action on a bucket that has versioning enabled (or suspended) to request that Amazon S3 delete noncurrent object versions at a specific period in the object's lifetime.
  $NoncurrentVersionExpiration? get noncurrentVersionExpiration;

  /// Container for the transition rule that describes when noncurrent objects transition to the STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER, or DEEP_ARCHIVE storage class. If your bucket is versioning-enabled (or versioning is suspended), you can set this action to request that Amazon S3 transition noncurrent object versions to the STANDARD_IA, ONEZONE_IA, INTELLIGENT_TIERING, GLACIER, or DEEP_ARCHIVE storage class at a specific period in the object's lifetime.
  $NoncurrentVersionTransition? get noncurrentVersionTransition;

  /// Object key prefix that identifies one or more objects to which this rule applies.
  String? get prefix;

  /// If Enabled, the rule is currently being applied. If Disabled, the rule is not currently being applied.
  String? get status;

  /// Specifies when an object transitions to a specified storage class. For more information about Amazon S3 lifecycle configuration rules, see Transitioning Objects Using Amazon S3 Lifecycle in the Amazon Simple Storage Service Developer Guide.
  $Transition? get transition;
}

/// A container for object key name prefix and suffix filtering rules.
@ZorphyValue()
abstract class $S3KeyFilter {
  /// A list of containers for the key-value pair that defines the criteria for the filter rule.
  $FilterRule? get filterRules;
}

/// Describes an Amazon S3 location that will receive the results of the restore request.
@ZorphyValue()
abstract class $S3Location {
  /// A list of grants that control access to the staged results.
  $Grant? get accessControlList;

  /// The name of the bucket where the restore results will be placed.
  String? get bucketName;

  /// The canned ACL to apply to the restore results.
  String? get cannedACL;

  /// Contains the type of server-side encryption used.
  $Encryption? get encryption;

  /// The prefix that is prepended to the restore results for this request.
  String? get prefix;

  /// The class of storage used to store the restore results.
  String? get storageClass;

  /// The tag-set that is applied to the restore results.
  $Tagging? get tagging;

  /// A list of metadata to store with the restore results in S3.
  $MetadataEntry? get userMetadata;
}

/// Specifies the byte range of the object to get the records from. A record is processed when its first byte is contained by the range. This parameter is optional, but when specified, it must not be empty. See RFC 2616, Section 14.35.1 about how to specify the start and end of the range.
@ZorphyValue()
abstract class $ScanRange {
  /// Specifies the end of the byte range. This parameter is optional. Valid values: non-negative integers. The default value is one less than the size of the object being queried. If only the End parameter is supplied, it is interpreted to mean scan the last N bytes of the file. For example, <scanrange><end>50</end></scanrange> means scan the last 50 bytes.
  int? get end;

  /// Specifies the start of the byte range. This parameter is optional. Valid values: non-negative integers. The default value is 0. If only start is supplied, it means scan from that point to the end of the file.For example; <scanrange><start>50</start></scanrange> means scan from byte 50 until the end of the file.
  int? get start;
}

/// The container for selecting objects from a content event stream.
@ZorphyValue()
abstract class $SelectObjectContentEventStream {
  /// The Continuation Event.
  $ContinuationEvent? get cont;

  /// The End Event.
  $EndEvent? get end;

  /// The Progress Event.
  $ProgressEvent? get progress;

  /// The Records Event.
  $RecordsEvent? get records;

  /// The Stats Event.
  $StatsEvent? get stats;
}

/// Describes the parameters for Select job types.
@ZorphyValue()
abstract class $SelectParameters {
  /// The expression that is used to query the object.
  String? get expression;

  /// The type of the provided expression (for example, SQL).
  String? get expressionType;

  /// Describes the serialization format of the object.
  $InputSerialization? get inputSerialization;

  /// Describes how the results of the Select job are serialized.
  $OutputSerialization? get outputSerialization;
}

/// Describes the default server-side encryption to apply to new objects in the bucket. If a PUT Object request doesn't specify any server-side encryption, this default encryption will be applied. For more information, see PUT Bucket encryption in the Amazon Simple Storage Service API Reference.
@ZorphyValue()
abstract class $ServerSideEncryptionByDefault {
  /// AWS Key Management Service (KMS) customer master key ID to use for the default encryption. This parameter is allowed if and only if SSEAlgorithm is set to aws:kms.
  String? get kMSMasterKeyID;

  /// Server-side encryption algorithm to use for the default encryption.
  String? get sSEAlgorithm;
}

/// Specifies the default server-side-encryption configuration.
@ZorphyValue()
abstract class $ServerSideEncryptionConfiguration {
  /// Container for information about a particular server-side encryption configuration rule.
  $ServerSideEncryptionRule? get rules;
}

/// Specifies the default server-side encryption configuration.
@ZorphyValue()
abstract class $ServerSideEncryptionRule {
  /// Specifies the default server-side encryption to apply to new objects in the bucket. If a PUT Object request doesn't specify any server-side encryption, this default encryption will be applied.
  $ServerSideEncryptionByDefault? get applyServerSideEncryptionByDefault;
}

/// A container that describes additional filters for identifying the source objects that you want to replicate. You can choose to enable or disable the replication of these objects. Currently, Amazon S3 supports only the filter that you can specify for objects created with server-side encryption using a customer master key (CMK) stored in AWS Key Management Service (SSE-KMS).
@ZorphyValue()
abstract class $SourceSelectionCriteria {
  ///  A container for filter information for the selection of Amazon S3 objects encrypted with AWS KMS. If you include SourceSelectionCriteria in the replication configuration, this element is required.
  $SseKmsEncryptedObjects? get sseKmsEncryptedObjects;
}

/// Specifies the use of SSE-KMS to encrypt delivered inventory reports.
@ZorphyValue()
abstract class $SSEKMS {
  /// Specifies the ID of the AWS Key Management Service (AWS KMS) symmetric customer managed customer master key (CMK) to use for encrypting inventory reports.
  String? get keyId;
}

/// A container for filter information for the selection of S3 objects encrypted with AWS KMS.
@ZorphyValue()
abstract class $SseKmsEncryptedObjects {
  /// Specifies whether Amazon S3 replicates objects created with server-side encryption using a customer master key (CMK) stored in AWS Key Management Service.
  String? get status;
}

/// Specifies the use of SSE-S3 to encrypt delivered inventory reports.
@ZorphyValue()
abstract class $S3ManagedEncryption {}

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
@ZorphyValue()
abstract class $StatsEvent {
  /// The Stats event details.
  $Stats? get details;
}

/// Specifies data related to access patterns to be collected and made available to analyze the tradeoffs between different storage classes for an Amazon S3 bucket.
@ZorphyValue()
abstract class $StorageClassAnalysis {
  /// Specifies how data related to the storage class analysis for an Amazon S3 bucket should be exported.
  $StorageClassAnalysisDataExport? get dataExport;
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
@ZorphyValue()
abstract class $Tag {
  /// Name of the tag.
  String? get key;

  /// Value of the tag.
  String? get value;
}

/// Container for TagSet elements.
@ZorphyValue()
abstract class $Tagging {
  /// A collection for a set of tags
  $Tag? get tagSet;
}

/// Container for granting information.
@ZorphyValue()
abstract class $TargetGrant {
  /// Container for the person being granted permissions.
  $Grantee? get grantee;

  /// Logging permissions assigned to the Grantee for the bucket.
  String? get permission;
}

/// A container for specifying the configuration for publication of messages to an Amazon Simple Notification Service (Amazon SNS) topic when Amazon S3 detects specified events.
@ZorphyValue()
abstract class $TopicConfiguration {
  /// The Amazon S3 bucket event about which to send notifications. For more information, see Supported Event Types in the Amazon Simple Storage Service Developer Guide.
  List<String>? get events;

  /// Specifies object key name filtering rules. For information about key name filtering, see Configuring Event Notifications in the Amazon Simple Storage Service Developer Guide.
  $NotificationConfigurationFilter? get filter;

  /// An optional unique identifier for configurations in a notification configuration. If you don't provide one, Amazon S3 will assign an ID.
  String? get id;

  /// The Amazon Resource Name (ARN) of the Amazon SNS topic to which Amazon S3 publishes a message when it detects events of the specified type.
  String? get topicArn;
}

/// A container for specifying the configuration for publication of messages to an Amazon Simple Notification Service (Amazon SNS) topic when Amazon S3 detects specified events. This data type is deprecated. Use TopicConfiguration instead.
@ZorphyValue()
abstract class $TopicConfigurationDeprecated {
  ///  This member has been deprecated.
  String? get event;

  /// A collection of events related to objects
  String? get events;

  /// An optional unique identifier for configurations in a notification configuration. If you don't provide one, Amazon S3 will assign an ID.
  String? get id;

  /// Amazon SNS topic to which Amazon S3 will publish a message to report the specified events for the bucket.
  String? get topic;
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
@ZorphyValue()
abstract class $VersioningConfiguration {
  /// Specifies whether MFA delete is enabled in the bucket versioning configuration. This element is only returned if the bucket has been configured with MFA delete. If the bucket has never been so configured, this element is not returned.
  String? get mFADelete;

  /// The versioning state of the bucket.
  String? get status;
}

/// Specifies website configuration parameters for an Amazon S3 bucket.
@ZorphyValue()
abstract class $WebsiteConfiguration {
  /// The name of the error document for the website.
  $ErrorDocument? get errorDocument;

  /// The name of the index document for the website.
  $IndexDocument? get indexDocument;

  /// The redirect behavior for every request to this bucket's website endpoint.
  $RedirectAllRequestsTo? get redirectAllRequestsTo;

  /// Rules that define when a redirect is applied and the redirect behavior.
  $RoutingRule? get routingRules;
}

extension AbortIncompleteMultipartUploadXml on AbortIncompleteMultipartUpload {
  static AbortIncompleteMultipartUpload fromXml(XmlElement? xml) {
    int? daysAfterInitiation;
    daysAfterInitiation = int.tryParse(
      getProp(xml, 'DaysAfterInitiation')?.innerText ?? '',
    );
    return AbortIncompleteMultipartUpload.fromTrusted(
      daysAfterInitiation: daysAfterInitiation,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'AbortIncompleteMultipartUpload',
      nest: () {
        if (daysAfterInitiation != null) {
          builder.element(
            'DaysAfterInitiation',
            nest: daysAfterInitiation.toString(),
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension AccelerateConfigurationXml on AccelerateConfiguration {
  static AccelerateConfiguration fromXml(XmlElement? xml) {
    String? status;
    status = getProp(xml, 'Status')?.innerText;
    return AccelerateConfiguration.fromTrusted(status: status);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'AccelerateConfiguration',
      nest: () {
        if (status != null) {
          builder.element('Status', nest: status);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension AccessControlPolicyXml on AccessControlPolicy {
  static AccessControlPolicy fromXml(XmlElement? xml) {
    Grant? grants;
    Owner? owner;
    grants = GrantXml.fromXml(getProp(xml, 'Grants'));
    owner = OwnerXml.fromXml(getProp(xml, 'Owner'));
    return AccessControlPolicy.fromTrusted(grants: grants, owner: owner);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'AccessControlPolicy',
      nest: () {
        if (grants != null) {
          builder.element(
            'Grants',
            nest: (grants!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (owner != null) {
          builder.element(
            'Owner',
            nest: (owner!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension AccessControlTranslationXml on AccessControlTranslation {
  static AccessControlTranslation fromXml(XmlElement? xml) {
    String? owner;
    owner = getProp(xml, 'Owner')?.innerText;
    return AccessControlTranslation.fromTrusted(owner: owner);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'AccessControlTranslation',
      nest: () {
        if (owner != null) {
          builder.element('Owner', nest: owner);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension AnalyticsAndOperatorXml on AnalyticsAndOperator {
  static AnalyticsAndOperator fromXml(XmlElement? xml) {
    String? prefix;
    Tag? tags;
    prefix = getProp(xml, 'Prefix')?.innerText;
    tags = TagXml.fromXml(getProp(xml, 'Tags'));
    return AnalyticsAndOperator.fromTrusted(prefix: prefix, tags: tags);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'AnalyticsAndOperator',
      nest: () {
        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (tags != null) {
          builder.element(
            'Tags',
            nest: (tags!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension AnalyticsConfigurationXml on AnalyticsConfiguration {
  static AnalyticsConfiguration fromXml(XmlElement? xml) {
    AnalyticsFilter? filter;
    String? id;
    StorageClassAnalysis? storageClassAnalysis;
    filter = AnalyticsFilterXml.fromXml(getProp(xml, 'Filter'));
    id = getProp(xml, 'Id')?.innerText;
    storageClassAnalysis = StorageClassAnalysisXml.fromXml(
      getProp(xml, 'StorageClassAnalysis'),
    );
    return AnalyticsConfiguration.fromTrusted(
      filter: filter,
      id: id,
      storageClassAnalysis: storageClassAnalysis,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'AnalyticsConfiguration',
      nest: () {
        if (filter != null) {
          builder.element(
            'Filter',
            nest: (filter!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (id != null) {
          builder.element('Id', nest: id);
        }

        if (storageClassAnalysis != null) {
          builder.element(
            'StorageClassAnalysis',
            nest: (storageClassAnalysis!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension AnalyticsExportDestinationXml on AnalyticsExportDestination {
  static AnalyticsExportDestination fromXml(XmlElement? xml) {
    AnalyticsS3BucketDestination? s3BucketDestination;
    s3BucketDestination = AnalyticsS3BucketDestinationXml.fromXml(
      getProp(xml, 'S3BucketDestination'),
    );
    return AnalyticsExportDestination.fromTrusted(
      s3BucketDestination: s3BucketDestination,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'AnalyticsExportDestination',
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

extension AnalyticsFilterXml on AnalyticsFilter {
  static AnalyticsFilter fromXml(XmlElement? xml) {
    AnalyticsAndOperator? and;
    String? prefix;
    Tag? tag;
    and = AnalyticsAndOperatorXml.fromXml(getProp(xml, 'And'));
    prefix = getProp(xml, 'Prefix')?.innerText;
    tag = TagXml.fromXml(getProp(xml, 'Tag'));
    return AnalyticsFilter.fromTrusted(and: and, prefix: prefix, tag: tag);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'AnalyticsFilter',
      nest: () {
        if (and != null) {
          builder.element(
            'And',
            nest: (and!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (tag != null) {
          builder.element(
            'Tag',
            nest: (tag!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension AnalyticsS3BucketDestinationXml on AnalyticsS3BucketDestination {
  static AnalyticsS3BucketDestination fromXml(XmlElement? xml) {
    String? bucket;
    String? bucketAccountId;
    String? format;
    String? prefix;
    bucket = getProp(xml, 'Bucket')?.innerText;
    bucketAccountId = getProp(xml, 'BucketAccountId')?.innerText;
    format = getProp(xml, 'Format')?.innerText;
    prefix = getProp(xml, 'Prefix')?.innerText;
    return AnalyticsS3BucketDestination.fromTrusted(
      bucket: bucket,
      bucketAccountId: bucketAccountId,
      format: format,
      prefix: prefix,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'AnalyticsS3BucketDestination',
      nest: () {
        if (bucket != null) {
          builder.element('Bucket', nest: bucket);
        }

        if (bucketAccountId != null) {
          builder.element('BucketAccountId', nest: bucketAccountId);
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

extension BucketXml on Bucket {
  static Bucket fromXml(XmlElement? xml) {
    return Bucket.fromTrusted(
      creationDate: DateTime.tryParse(
        getProp(xml, 'CreationDate')?.innerText ?? '',
      ),
      name: getProp(xml, 'Name')!.innerText,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'Bucket',
      nest: () {
        if (creationDate != null) {
          builder.element(
            'CreationDate',
            nest: creationDate!.toIso8601String(),
          );
        }

        builder.element('Name', nest: name);
      },
    );
    return builder.buildDocument();
  }
}

extension BucketLifecycleConfigurationXml on BucketLifecycleConfiguration {
  static BucketLifecycleConfiguration fromXml(XmlElement? xml) {
    LifecycleRule? rules;
    rules = LifecycleRuleXml.fromXml(getProp(xml, 'Rules'));
    return BucketLifecycleConfiguration.fromTrusted(rules: rules);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'BucketLifecycleConfiguration',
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

extension BucketLoggingStatusXml on BucketLoggingStatus {
  static BucketLoggingStatus fromXml(XmlElement? xml) {
    LoggingEnabled? loggingEnabled;
    loggingEnabled = LoggingEnabledXml.fromXml(getProp(xml, 'LoggingEnabled'));
    return BucketLoggingStatus.fromTrusted(loggingEnabled: loggingEnabled);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'BucketLoggingStatus',
      nest: () {
        if (loggingEnabled != null) {
          builder.element(
            'LoggingEnabled',
            nest: (loggingEnabled!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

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

extension CommonPrefixXml on CommonPrefix {
  static CommonPrefix fromXml(XmlElement? xml) {
    String? prefix;
    prefix = getProp(xml, 'Prefix')?.innerText;
    return CommonPrefix.fromTrusted(prefix: prefix);
  }

  XmlNode toXml() {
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

extension CompletedMultipartUploadXml on CompletedMultipartUpload {
  static CompletedMultipartUpload fromXml(XmlElement? xml) {
    CompletedPart? parts;
    parts = CompletedPartXml.fromXml(getProp(xml, 'Parts'));
    return CompletedMultipartUpload.fromTrusted(parts: parts);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'CompletedMultipartUpload',
      nest: () {
        if (parts != null) {
          builder.element(
            'Parts',
            nest: (parts!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension CompletedPartXml on CompletedPart {
  static CompletedPart fromXml(XmlElement? xml) {
    String? eTag;
    int? partNumber;
    eTag = getProp(xml, 'ETag')?.innerText;
    partNumber = int.tryParse(getProp(xml, 'PartNumber')?.innerText ?? '');
    return CompletedPart.fromTrusted(eTag: eTag, partNumber: partNumber);
  }

  XmlNode toXml() {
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

extension ContinuationEventXml on ContinuationEvent {
  static ContinuationEvent fromXml(XmlElement? xml) {
    return ContinuationEvent.fromTrusted();
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element('ContinuationEvent', nest: () {});
    return builder.buildDocument();
  }
}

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

extension CORSConfigurationXml on CORSConfiguration {
  static CORSConfiguration fromXml(XmlElement? xml) {
    CORSRule? cORSRules;
    cORSRules = CORSRuleXml.fromXml(getProp(xml, 'CORSRules'));
    return CORSConfiguration.fromTrusted(cORSRules: cORSRules);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'CORSConfiguration',
      nest: () {
        if (cORSRules != null) {
          builder.element(
            'CORSRules',
            nest: (cORSRules!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension CORSRuleXml on CORSRule {
  static CORSRule fromXml(XmlElement? xml) {
    String? allowedHeaders;
    String? allowedMethods;
    String? allowedOrigins;
    String? exposeHeaders;
    int? maxAgeSeconds;
    allowedHeaders = getProp(xml, 'AllowedHeaders')?.innerText;
    allowedMethods = getProp(xml, 'AllowedMethods')?.innerText;
    allowedOrigins = getProp(xml, 'AllowedOrigins')?.innerText;
    exposeHeaders = getProp(xml, 'ExposeHeaders')?.innerText;
    maxAgeSeconds = int.tryParse(
      getProp(xml, 'MaxAgeSeconds')?.innerText ?? '',
    );
    return CORSRule.fromTrusted(
      allowedHeaders: allowedHeaders,
      allowedMethods: allowedMethods,
      allowedOrigins: allowedOrigins,
      exposeHeaders: exposeHeaders,
      maxAgeSeconds: maxAgeSeconds,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'CORSRule',
      nest: () {
        if (allowedHeaders != null) {
          builder.element('AllowedHeaders', nest: allowedHeaders);
        }

        if (allowedMethods != null) {
          builder.element('AllowedMethods', nest: allowedMethods);
        }

        if (allowedOrigins != null) {
          builder.element('AllowedOrigins', nest: allowedOrigins);
        }

        if (exposeHeaders != null) {
          builder.element('ExposeHeaders', nest: exposeHeaders);
        }

        if (maxAgeSeconds != null) {
          builder.element('MaxAgeSeconds', nest: maxAgeSeconds.toString());
        }
      },
    );
    return builder.buildDocument();
  }
}

extension CreateBucketConfigurationXml on CreateBucketConfiguration {
  static CreateBucketConfiguration fromXml(XmlElement? xml) {
    String? locationConstraint;
    locationConstraint = getProp(xml, 'LocationConstraint')?.innerText;
    return CreateBucketConfiguration.fromTrusted(
      locationConstraint: locationConstraint,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'CreateBucketConfiguration',
      nest: () {
        if (locationConstraint != null) {
          builder.element('LocationConstraint', nest: locationConstraint);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension CSVInputXml on CSVInput {
  static CSVInput fromXml(XmlElement? xml) {
    bool? allowQuotedRecordDelimiter;
    String? comments;
    String? fieldDelimiter;
    String? fileHeaderInfo;
    String? quoteCharacter;
    String? quoteEscapeCharacter;
    String? recordDelimiter;
    allowQuotedRecordDelimiter =
        getProp(xml, 'AllowQuotedRecordDelimiter')?.innerText.toUpperCase() ==
        'TRUE';
    comments = getProp(xml, 'Comments')?.innerText;
    fieldDelimiter = getProp(xml, 'FieldDelimiter')?.innerText;
    fileHeaderInfo = getProp(xml, 'FileHeaderInfo')?.innerText;
    quoteCharacter = getProp(xml, 'QuoteCharacter')?.innerText;
    quoteEscapeCharacter = getProp(xml, 'QuoteEscapeCharacter')?.innerText;
    recordDelimiter = getProp(xml, 'RecordDelimiter')?.innerText;
    return CSVInput.fromTrusted(
      allowQuotedRecordDelimiter: allowQuotedRecordDelimiter,
      comments: comments,
      fieldDelimiter: fieldDelimiter,
      fileHeaderInfo: fileHeaderInfo,
      quoteCharacter: quoteCharacter,
      quoteEscapeCharacter: quoteEscapeCharacter,
      recordDelimiter: recordDelimiter,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'CSVInput',
      nest: () {
        if (allowQuotedRecordDelimiter != null) {
          builder.element(
            'AllowQuotedRecordDelimiter',
            nest: allowQuotedRecordDelimiter! ? 'TRUE' : 'FALSE',
          );
        }

        if (comments != null) {
          builder.element('Comments', nest: comments);
        }

        if (fieldDelimiter != null) {
          builder.element('FieldDelimiter', nest: fieldDelimiter);
        }

        if (fileHeaderInfo != null) {
          builder.element('FileHeaderInfo', nest: fileHeaderInfo);
        }

        if (quoteCharacter != null) {
          builder.element('QuoteCharacter', nest: quoteCharacter);
        }

        if (quoteEscapeCharacter != null) {
          builder.element('QuoteEscapeCharacter', nest: quoteEscapeCharacter);
        }

        if (recordDelimiter != null) {
          builder.element('RecordDelimiter', nest: recordDelimiter);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension CSVOutputXml on CSVOutput {
  static CSVOutput fromXml(XmlElement? xml) {
    String? fieldDelimiter;
    String? quoteCharacter;
    String? quoteEscapeCharacter;
    String? quoteFields;
    String? recordDelimiter;
    fieldDelimiter = getProp(xml, 'FieldDelimiter')?.innerText;
    quoteCharacter = getProp(xml, 'QuoteCharacter')?.innerText;
    quoteEscapeCharacter = getProp(xml, 'QuoteEscapeCharacter')?.innerText;
    quoteFields = getProp(xml, 'QuoteFields')?.innerText;
    recordDelimiter = getProp(xml, 'RecordDelimiter')?.innerText;
    return CSVOutput.fromTrusted(
      fieldDelimiter: fieldDelimiter,
      quoteCharacter: quoteCharacter,
      quoteEscapeCharacter: quoteEscapeCharacter,
      quoteFields: quoteFields,
      recordDelimiter: recordDelimiter,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'CSVOutput',
      nest: () {
        if (fieldDelimiter != null) {
          builder.element('FieldDelimiter', nest: fieldDelimiter);
        }

        if (quoteCharacter != null) {
          builder.element('QuoteCharacter', nest: quoteCharacter);
        }

        if (quoteEscapeCharacter != null) {
          builder.element('QuoteEscapeCharacter', nest: quoteEscapeCharacter);
        }

        if (quoteFields != null) {
          builder.element('QuoteFields', nest: quoteFields);
        }

        if (recordDelimiter != null) {
          builder.element('RecordDelimiter', nest: recordDelimiter);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension DefaultRetentionXml on DefaultRetention {
  static DefaultRetention fromXml(XmlElement? xml) {
    int? days;
    String? mode;
    int? years;
    days = int.tryParse(getProp(xml, 'Days')?.innerText ?? '');
    mode = getProp(xml, 'Mode')?.innerText;
    years = int.tryParse(getProp(xml, 'Years')?.innerText ?? '');
    return DefaultRetention.fromTrusted(days: days, mode: mode, years: years);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'DefaultRetention',
      nest: () {
        if (days != null) {
          builder.element('Days', nest: days.toString());
        }

        if (mode != null) {
          builder.element('Mode', nest: mode);
        }

        if (years != null) {
          builder.element('Years', nest: years.toString());
        }
      },
    );
    return builder.buildDocument();
  }
}

extension DeleteXml on Delete {
  XmlNode toXml() {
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
    owner = OwnerXml.fromXml(getProp(xml, 'Owner'));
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

extension DeleteMarkerReplicationXml on DeleteMarkerReplication {
  static DeleteMarkerReplication fromXml(XmlElement? xml) {
    String? status;
    status = getProp(xml, 'Status')?.innerText;
    return DeleteMarkerReplication.fromTrusted(status: status);
  }

  XmlNode toXml() {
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

extension DestinationXml on Destination {
  static Destination fromXml(XmlElement? xml) {
    AccessControlTranslation? accessControlTranslation;
    String? account;
    String? bucket;
    EncryptionConfiguration? encryptionConfiguration;
    Metrics? metrics;
    ReplicationTime? replicationTime;
    String? storageClass;
    accessControlTranslation = AccessControlTranslationXml.fromXml(
      getProp(xml, 'AccessControlTranslation'),
    );
    account = getProp(xml, 'Account')?.innerText;
    bucket = getProp(xml, 'Bucket')?.innerText;
    encryptionConfiguration = EncryptionConfigurationXml.fromXml(
      getProp(xml, 'EncryptionConfiguration'),
    );
    metrics = MetricsXml.fromXml(getProp(xml, 'Metrics'));
    replicationTime = ReplicationTimeXml.fromXml(
      getProp(xml, 'ReplicationTime'),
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

extension EncryptionConfigurationXml on EncryptionConfiguration {
  static EncryptionConfiguration fromXml(XmlElement? xml) {
    String? replicaKmsKeyID;
    replicaKmsKeyID = getProp(xml, 'ReplicaKmsKeyID')?.innerText;
    return EncryptionConfiguration.fromTrusted(
      replicaKmsKeyID: replicaKmsKeyID,
    );
  }

  XmlNode toXml() {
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

extension EndEventXml on EndEvent {
  static EndEvent fromXml(XmlElement? xml) {
    return EndEvent.fromTrusted();
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element('EndEvent', nest: () {});
    return builder.buildDocument();
  }
}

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

extension ErrorDocumentXml on ErrorDocument {
  static ErrorDocument fromXml(XmlElement? xml) {
    String? key;
    key = getProp(xml, 'Key')?.innerText;
    return ErrorDocument.fromTrusted(key: key);
  }

  XmlNode toXml() {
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

extension ExistingObjectReplicationXml on ExistingObjectReplication {
  static ExistingObjectReplication fromXml(XmlElement? xml) {
    String? status;
    status = getProp(xml, 'Status')?.innerText;
    return ExistingObjectReplication.fromTrusted(status: status);
  }

  XmlNode toXml() {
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

extension FilterRuleXml on FilterRule {
  static FilterRule fromXml(XmlElement? xml) {
    String? name;
    String? value;
    name = getProp(xml, 'Name')?.innerText;
    value = getProp(xml, 'Value')?.innerText;
    return FilterRule.fromTrusted(name: name, value: value);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'FilterRule',
      nest: () {
        if (name != null) {
          builder.element('Name', nest: name);
        }

        if (value != null) {
          builder.element('Value', nest: value);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension GlacierJobParametersXml on GlacierJobParameters {
  static GlacierJobParameters fromXml(XmlElement? xml) {
    String? tier;
    tier = getProp(xml, 'Tier')?.innerText;
    return GlacierJobParameters.fromTrusted(tier: tier);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'GlacierJobParameters',
      nest: () {
        if (tier != null) {
          builder.element('Tier', nest: tier);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension GrantXml on Grant {
  static Grant fromXml(XmlElement? xml) {
    Grantee? grantee;
    String? permission;
    grantee = GranteeXml.fromXml(getProp(xml, 'Grantee'));
    permission = getProp(xml, 'Permission')?.innerText;
    return Grant.fromTrusted(grantee: grantee, permission: permission);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'Grant',
      nest: () {
        if (grantee != null) {
          builder.element(
            'Grantee',
            nest: (grantee!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (permission != null) {
          builder.element('Permission', nest: permission);
        }
      },
    );
    return builder.buildDocument();
  }
}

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
    final builder = XmlBuilder();
    builder.element(
      'Grantee',
      nest: () {
        if (displayName != null) {
          builder.element('DisplayName', nest: displayName);
        }

        if (emailAddress != null) {
          builder.element('EmailAddress', nest: emailAddress);
        }

        if (iD != null) {
          builder.element('ID', nest: iD);
        }

        if (type != null) {
          builder.element('Type', nest: type);
        }

        if (uRI != null) {
          builder.element('URI', nest: uRI);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension IndexDocumentXml on IndexDocument {
  static IndexDocument fromXml(XmlElement? xml) {
    String? suffix;
    suffix = getProp(xml, 'Suffix')?.innerText;
    return IndexDocument.fromTrusted(suffix: suffix);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'IndexDocument',
      nest: () {
        if (suffix != null) {
          builder.element('Suffix', nest: suffix);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension InitiatorXml on Initiator {
  static Initiator fromXml(XmlElement? xml) {
    String? displayName;
    String? iD;
    displayName = getProp(xml, 'DisplayName')?.innerText;
    iD = getProp(xml, 'ID')?.innerText;
    return Initiator.fromTrusted(displayName: displayName, iD: iD);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'Initiator',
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
    final builder = XmlBuilder();
    builder.element(
      'InputSerialization',
      nest: () {
        if (compressionType != null) {
          builder.element('CompressionType', nest: compressionType);
        }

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

        if (parquet != null) {
          builder.element(
            'Parquet',
            nest: (parquet!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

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

extension InventoryEncryptionXml on InventoryEncryption {
  static InventoryEncryption fromXml(XmlElement? xml) {
    SSEKMS? sSEKMS;
    S3ManagedEncryption? sSES3;
    sSEKMS = SSEKMSXml.fromXml(getProp(xml, 'SSEKMS'));
    sSES3 = S3ManagedEncryptionXml.fromXml(getProp(xml, 'SSES3'));
    return InventoryEncryption.fromTrusted(sSEKMS: sSEKMS, sSES3: sSES3);
  }

  XmlNode toXml() {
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

extension InventoryFilterXml on InventoryFilter {
  static InventoryFilter fromXml(XmlElement? xml) {
    String? prefix;
    prefix = getProp(xml, 'Prefix')?.innerText;
    return InventoryFilter.fromTrusted(prefix: prefix);
  }

  XmlNode toXml() {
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

extension InventoryScheduleXml on InventorySchedule {
  static InventorySchedule fromXml(XmlElement? xml) {
    String? frequency;
    frequency = getProp(xml, 'Frequency')?.innerText;
    return InventorySchedule.fromTrusted(frequency: frequency);
  }

  XmlNode toXml() {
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

extension JSONInputXml on JSONInput {
  static JSONInput fromXml(XmlElement? xml) {
    String? type;
    type = getProp(xml, 'Type')?.innerText;
    return JSONInput.fromTrusted(type: type);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'JSONInput',
      nest: () {
        if (type != null) {
          builder.element('Type', nest: type);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension JSONOutputXml on JSONOutput {
  static JSONOutput fromXml(XmlElement? xml) {
    String? recordDelimiter;
    recordDelimiter = getProp(xml, 'RecordDelimiter')?.innerText;
    return JSONOutput.fromTrusted(recordDelimiter: recordDelimiter);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'JSONOutput',
      nest: () {
        if (recordDelimiter != null) {
          builder.element('RecordDelimiter', nest: recordDelimiter);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension LambdaFunctionConfigurationXml on LambdaFunctionConfiguration {
  static LambdaFunctionConfiguration fromXml(XmlElement? xml) {
    List<String>? events;
    NotificationConfigurationFilter? filter;
    String? id;
    String? lambdaFunctionArn;
    events = eventsFromXml(xml);
    filter = NotificationConfigurationFilterXml.fromXml(getProp(xml, 'Filter'));
    id = getProp(xml, 'Id')?.innerText;
    lambdaFunctionArn =
        getProp(xml, 'CloudFunction')?.innerText ??
        getProp(xml, 'LambdaFunctionArn')?.innerText;
    return LambdaFunctionConfiguration.fromTrusted(
      events: events,
      filter: filter,
      id: id,
      lambdaFunctionArn: lambdaFunctionArn,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'LambdaFunctionConfiguration',
      nest: () {
        if (events != null) {
          for (final event in events!) {
            builder.element('Event', nest: event);
          }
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

        if (lambdaFunctionArn != null) {
          builder.element('CloudFunction', nest: lambdaFunctionArn);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension LifecycleConfigurationXml on LifecycleConfiguration {
  static LifecycleConfiguration fromXml(XmlElement? xml) {
    Rule? rules;
    rules = RuleXml.fromXml(getProp(xml, 'Rules'));
    return LifecycleConfiguration.fromTrusted(rules: rules);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'LifecycleConfiguration',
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

extension LifecycleExpirationXml on LifecycleExpiration {
  static LifecycleExpiration fromXml(XmlElement? xml) {
    DateTime? date;
    int? days;
    bool? expiredObjectDeleteMarker;
    date = DateTime.tryParse(getProp(xml, 'Date')?.innerText ?? '');
    days = int.tryParse(getProp(xml, 'Days')?.innerText ?? '');
    expiredObjectDeleteMarker =
        getProp(xml, 'ExpiredObjectDeleteMarker')?.innerText.toUpperCase() ==
        'TRUE';
    return LifecycleExpiration.fromTrusted(
      date: date,
      days: days,
      expiredObjectDeleteMarker: expiredObjectDeleteMarker,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'LifecycleExpiration',
      nest: () {
        if (date != null) {
          builder.element('Date', nest: date!.toIso8601String());
        }

        if (days != null) {
          builder.element('Days', nest: days.toString());
        }

        if (expiredObjectDeleteMarker != null) {
          builder.element(
            'ExpiredObjectDeleteMarker',
            nest: expiredObjectDeleteMarker! ? 'TRUE' : 'FALSE',
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension LifecycleRuleXml on LifecycleRule {
  static LifecycleRule fromXml(XmlElement? xml) {
    AbortIncompleteMultipartUpload? abortIncompleteMultipartUpload;
    LifecycleExpiration? expiration;
    LifecycleRuleFilter? filter;
    String? iD;
    NoncurrentVersionExpiration? noncurrentVersionExpiration;
    NoncurrentVersionTransition? noncurrentVersionTransitions;
    String? prefix;
    String? status;
    Transition? transitions;
    abortIncompleteMultipartUpload = AbortIncompleteMultipartUploadXml.fromXml(
      getProp(xml, 'AbortIncompleteMultipartUpload'),
    );
    expiration = LifecycleExpirationXml.fromXml(getProp(xml, 'Expiration'));
    filter = LifecycleRuleFilterXml.fromXml(getProp(xml, 'Filter'));
    iD = getProp(xml, 'ID')?.innerText;
    noncurrentVersionExpiration = NoncurrentVersionExpirationXml.fromXml(
      getProp(xml, 'NoncurrentVersionExpiration'),
    );
    noncurrentVersionTransitions = NoncurrentVersionTransitionXml.fromXml(
      getProp(xml, 'NoncurrentVersionTransitions'),
    );
    prefix = getProp(xml, 'Prefix')?.innerText;
    status = getProp(xml, 'Status')?.innerText;
    transitions = TransitionXml.fromXml(getProp(xml, 'Transitions'));
    return LifecycleRule.fromTrusted(
      abortIncompleteMultipartUpload: abortIncompleteMultipartUpload,
      expiration: expiration,
      filter: filter,
      iD: iD,
      noncurrentVersionExpiration: noncurrentVersionExpiration,
      noncurrentVersionTransitions: noncurrentVersionTransitions,
      prefix: prefix,
      status: status,
      transitions: transitions,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'LifecycleRule',
      nest: () {
        if (abortIncompleteMultipartUpload != null) {
          builder.element(
            'AbortIncompleteMultipartUpload',
            nest: (abortIncompleteMultipartUpload!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (expiration != null) {
          builder.element(
            'Expiration',
            nest: (expiration!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (filter != null) {
          builder.element(
            'Filter',
            nest: (filter!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (iD != null) {
          builder.element('ID', nest: iD);
        }

        if (noncurrentVersionExpiration != null) {
          builder.element(
            'NoncurrentVersionExpiration',
            nest: (noncurrentVersionExpiration!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (noncurrentVersionTransitions != null) {
          builder.element(
            'NoncurrentVersionTransitions',
            nest: (noncurrentVersionTransitions!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (status != null) {
          builder.element('Status', nest: status);
        }

        if (transitions != null) {
          builder.element(
            'Transitions',
            nest: (transitions!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension LifecycleRuleAndOperatorXml on LifecycleRuleAndOperator {
  static LifecycleRuleAndOperator fromXml(XmlElement? xml) {
    String? prefix;
    Tag? tags;
    prefix = getProp(xml, 'Prefix')?.innerText;
    tags = TagXml.fromXml(getProp(xml, 'Tags'));
    return LifecycleRuleAndOperator.fromTrusted(prefix: prefix, tags: tags);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'LifecycleRuleAndOperator',
      nest: () {
        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (tags != null) {
          builder.element(
            'Tags',
            nest: (tags!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension LifecycleRuleFilterXml on LifecycleRuleFilter {
  static LifecycleRuleFilter fromXml(XmlElement? xml) {
    LifecycleRuleAndOperator? and;
    String? prefix;
    Tag? tag;
    and = LifecycleRuleAndOperatorXml.fromXml(getProp(xml, 'And'));
    prefix = getProp(xml, 'Prefix')?.innerText;
    tag = TagXml.fromXml(getProp(xml, 'Tag'));
    return LifecycleRuleFilter.fromTrusted(and: and, prefix: prefix, tag: tag);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'LifecycleRuleFilter',
      nest: () {
        if (and != null) {
          builder.element(
            'And',
            nest: (and!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (tag != null) {
          builder.element(
            'Tag',
            nest: (tag!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension LoggingEnabledXml on LoggingEnabled {
  static LoggingEnabled fromXml(XmlElement? xml) {
    String? targetBucket;
    TargetGrant? targetGrants;
    String? targetPrefix;
    targetBucket = getProp(xml, 'TargetBucket')?.innerText;
    targetGrants = TargetGrantXml.fromXml(getProp(xml, 'TargetGrants'));
    targetPrefix = getProp(xml, 'TargetPrefix')?.innerText;
    return LoggingEnabled.fromTrusted(
      targetBucket: targetBucket,
      targetGrants: targetGrants,
      targetPrefix: targetPrefix,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'LoggingEnabled',
      nest: () {
        if (targetBucket != null) {
          builder.element('TargetBucket', nest: targetBucket);
        }

        if (targetGrants != null) {
          builder.element(
            'TargetGrants',
            nest: (targetGrants!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (targetPrefix != null) {
          builder.element('TargetPrefix', nest: targetPrefix);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension MetadataEntryXml on MetadataEntry {
  static MetadataEntry fromXml(XmlElement? xml) {
    String? name;
    String? value;
    name = getProp(xml, 'Name')?.innerText;
    value = getProp(xml, 'Value')?.innerText;
    return MetadataEntry.fromTrusted(name: name, value: value);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'MetadataEntry',
      nest: () {
        if (name != null) {
          builder.element('Name', nest: name);
        }

        if (value != null) {
          builder.element('Value', nest: value);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension MetricsXml on Metrics {
  static Metrics fromXml(XmlElement? xml) {
    ReplicationTimeValue? eventThreshold;
    String? status;
    eventThreshold = ReplicationTimeValueXml.fromXml(
      getProp(xml, 'EventThreshold'),
    );
    status = getProp(xml, 'Status')?.innerText;
    return Metrics.fromTrusted(eventThreshold: eventThreshold, status: status);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'Metrics',
      nest: () {
        if (eventThreshold != null) {
          builder.element(
            'EventThreshold',
            nest: (eventThreshold!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (status != null) {
          builder.element('Status', nest: status);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension MetricsAndOperatorXml on MetricsAndOperator {
  static MetricsAndOperator fromXml(XmlElement? xml) {
    String? prefix;
    Tag? tags;
    prefix = getProp(xml, 'Prefix')?.innerText;
    tags = TagXml.fromXml(getProp(xml, 'Tags'));
    return MetricsAndOperator.fromTrusted(prefix: prefix, tags: tags);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'MetricsAndOperator',
      nest: () {
        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (tags != null) {
          builder.element(
            'Tags',
            nest: (tags!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension MetricsConfigurationXml on MetricsConfiguration {
  static MetricsConfiguration fromXml(XmlElement? xml) {
    MetricsFilter? filter;
    String? id;
    filter = MetricsFilterXml.fromXml(getProp(xml, 'Filter'));
    id = getProp(xml, 'Id')?.innerText;
    return MetricsConfiguration.fromTrusted(filter: filter, id: id);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'MetricsConfiguration',
      nest: () {
        if (filter != null) {
          builder.element(
            'Filter',
            nest: (filter!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (id != null) {
          builder.element('Id', nest: id);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension MetricsFilterXml on MetricsFilter {
  static MetricsFilter fromXml(XmlElement? xml) {
    MetricsAndOperator? and;
    String? prefix;
    Tag? tag;
    and = MetricsAndOperatorXml.fromXml(getProp(xml, 'And'));
    prefix = getProp(xml, 'Prefix')?.innerText;
    tag = TagXml.fromXml(getProp(xml, 'Tag'));
    return MetricsFilter.fromTrusted(and: and, prefix: prefix, tag: tag);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'MetricsFilter',
      nest: () {
        if (and != null) {
          builder.element(
            'And',
            nest: (and!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (tag != null) {
          builder.element(
            'Tag',
            nest: (tag!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension MultipartUploadXml on MultipartUpload {
  static MultipartUpload fromXml(XmlElement? xml) {
    DateTime? initiated;
    Initiator? initiator;
    String? key;
    Owner? owner;
    String? storageClass;
    String? uploadId;
    initiated = DateTime.tryParse(getProp(xml, 'Initiated')?.innerText ?? '');
    initiator = InitiatorXml.fromXml(getProp(xml, 'Initiator'));
    key = getProp(xml, 'Key')?.innerText;
    owner = OwnerXml.fromXml(getProp(xml, 'Owner'));
    storageClass = getProp(xml, 'StorageClass')?.innerText;
    uploadId = getProp(xml, 'UploadId')?.innerText;
    return MultipartUpload.fromTrusted(
      initiated: initiated,
      initiator: initiator,
      key: key,
      owner: owner,
      storageClass: storageClass,
      uploadId: uploadId,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'MultipartUpload',
      nest: () {
        if (initiated != null) {
          builder.element('Initiated', nest: initiated!.toIso8601String());
        }

        if (initiator != null) {
          builder.element(
            'Initiator',
            nest: (initiator!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (key != null) {
          builder.element('Key', nest: key);
        }

        if (owner != null) {
          builder.element(
            'Owner',
            nest: (owner!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (storageClass != null) {
          builder.element('StorageClass', nest: storageClass);
        }

        if (uploadId != null) {
          builder.element('UploadId', nest: uploadId);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension NoncurrentVersionExpirationXml on NoncurrentVersionExpiration {
  static NoncurrentVersionExpiration fromXml(XmlElement? xml) {
    int? noncurrentDays;
    noncurrentDays = int.tryParse(
      getProp(xml, 'NoncurrentDays')?.innerText ?? '',
    );
    return NoncurrentVersionExpiration.fromTrusted(
      noncurrentDays: noncurrentDays,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'NoncurrentVersionExpiration',
      nest: () {
        if (noncurrentDays != null) {
          builder.element('NoncurrentDays', nest: noncurrentDays.toString());
        }
      },
    );
    return builder.buildDocument();
  }
}

extension NoncurrentVersionTransitionXml on NoncurrentVersionTransition {
  static NoncurrentVersionTransition fromXml(XmlElement? xml) {
    int? noncurrentDays;
    String? storageClass;
    noncurrentDays = int.tryParse(
      getProp(xml, 'NoncurrentDays')?.innerText ?? '',
    );
    storageClass = getProp(xml, 'StorageClass')?.innerText;
    return NoncurrentVersionTransition.fromTrusted(
      noncurrentDays: noncurrentDays,
      storageClass: storageClass,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'NoncurrentVersionTransition',
      nest: () {
        if (noncurrentDays != null) {
          builder.element('NoncurrentDays', nest: noncurrentDays.toString());
        }

        if (storageClass != null) {
          builder.element('StorageClass', nest: storageClass);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension NotificationConfigurationXml on NotificationConfiguration {
  static NotificationConfiguration fromXml(XmlElement? xml) {
    List<LambdaFunctionConfiguration>? lambdaFunctionConfigurations;
    List<QueueConfiguration>? queueConfigurations;
    List<TopicConfiguration>? topicConfigurations;
    lambdaFunctionConfigurations =
        configurationsFromXml<LambdaFunctionConfiguration>(
          xml,
          'CloudFunctionConfiguration',
          LambdaFunctionConfigurationXml.fromXml,
          wrapperName: 'LambdaFunctionConfigurations',
          wrapperItemName: 'LambdaFunctionConfiguration',
        );
    queueConfigurations = configurationsFromXml<QueueConfiguration>(
      xml,
      'QueueConfiguration',
      QueueConfigurationXml.fromXml,
      wrapperName: 'QueueConfigurations',
    );
    topicConfigurations = configurationsFromXml<TopicConfiguration>(
      xml,
      'TopicConfiguration',
      TopicConfigurationXml.fromXml,
      wrapperName: 'TopicConfigurations',
    );
    return NotificationConfiguration.fromTrusted(
      lambdaFunctionConfigurations: lambdaFunctionConfigurations,
      queueConfigurations: queueConfigurations,
      topicConfigurations: topicConfigurations,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'NotificationConfiguration',
      nest: () {
        if (lambdaFunctionConfigurations != null) {
          for (final configuration in lambdaFunctionConfigurations!) {
            builder.element(
              'CloudFunctionConfiguration',
              nest: (configuration.toXml() as XmlDocument).rootElement.children,
            );
          }
        }
        if (queueConfigurations != null) {
          for (final configuration in queueConfigurations!) {
            builder.element(
              'QueueConfiguration',
              nest: (configuration.toXml() as XmlDocument).rootElement.children,
            );
          }
        }
        if (topicConfigurations != null) {
          for (final configuration in topicConfigurations!) {
            builder.element(
              'TopicConfiguration',
              nest: (configuration.toXml() as XmlDocument).rootElement.children,
            );
          }
        }
      },
    );
    return builder.buildDocument();
  }
}

extension NotificationConfigurationDeprecatedXml
    on NotificationConfigurationDeprecated {
  static NotificationConfigurationDeprecated fromXml(XmlElement? xml) {
    CloudFunctionConfiguration? cloudFunctionConfiguration;
    QueueConfigurationDeprecated? queueConfiguration;
    TopicConfigurationDeprecated? topicConfiguration;
    cloudFunctionConfiguration = CloudFunctionConfigurationXml.fromXml(
      getProp(xml, 'CloudFunctionConfiguration'),
    );
    queueConfiguration = QueueConfigurationDeprecatedXml.fromXml(
      getProp(xml, 'QueueConfiguration'),
    );
    topicConfiguration = TopicConfigurationDeprecatedXml.fromXml(
      getProp(xml, 'TopicConfiguration'),
    );
    return NotificationConfigurationDeprecated.fromTrusted(
      cloudFunctionConfiguration: cloudFunctionConfiguration,
      queueConfiguration: queueConfiguration,
      topicConfiguration: topicConfiguration,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'NotificationConfigurationDeprecated',
      nest: () {
        if (cloudFunctionConfiguration != null) {
          builder.element(
            'CloudFunctionConfiguration',
            nest: (cloudFunctionConfiguration!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (queueConfiguration != null) {
          builder.element(
            'QueueConfiguration',
            nest: (queueConfiguration!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (topicConfiguration != null) {
          builder.element(
            'TopicConfiguration',
            nest: (topicConfiguration!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension NotificationConfigurationFilterXml
    on NotificationConfigurationFilter {
  static NotificationConfigurationFilter fromXml(XmlElement? xml) {
    S3KeyFilter? key;
    key = S3KeyFilterXml.fromXml(getProp(xml, 'Key'));
    return NotificationConfigurationFilter.fromTrusted(key: key);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'NotificationConfigurationFilter',
      nest: () {
        if (key != null) {
          builder.element(
            'Key',
            nest: (key!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension S3ObjectXml on S3Object {
  static S3Object fromXml(XmlElement? xml) {
    String? eTag;
    String? key;
    DateTime? lastModified;
    Owner? owner;
    int? size;
    String? storageClass;
    eTag = getProp(xml, 'ETag')?.innerText;
    key = getProp(xml, 'Key')?.innerText;
    lastModified = DateTime.tryParse(
      getProp(xml, 'LastModified')?.innerText ?? '',
    );
    owner = OwnerXml.fromXml(getProp(xml, 'Owner'));
    size = int.tryParse(getProp(xml, 'Size')?.innerText ?? '');
    storageClass = getProp(xml, 'StorageClass')?.innerText;
    return S3Object.fromTrusted(
      eTag: eTag,
      key: key,
      lastModified: lastModified,
      owner: owner,
      size: size,
      storageClass: storageClass,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'Object',
      nest: () {
        if (eTag != null) {
          builder.element('ETag', nest: eTag);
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
      },
    );
    return builder.buildDocument();
  }
}

extension ObjectIdentifierXml on ObjectIdentifier {
  static ObjectIdentifier fromXml(XmlElement? xml) {
    String? key;
    String? versionId;
    key = getProp(xml, 'Key')?.innerText;
    versionId = getProp(xml, 'VersionId')?.innerText;
    return ObjectIdentifier.fromTrusted(key: key, versionId: versionId);
  }

  XmlElement toXml() {
    final builder = XmlBuilder();
    builder.element(
      'Object',
      nest: () {
        builder.element('Key', nest: key);
        if (versionId != null) {
          builder.element('VersionId', nest: versionId);
        }
      },
    );
    return (builder.buildDocument()).rootElement;
  }
}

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

extension ObjectLockLegalHoldXml on ObjectLockLegalHold {
  static ObjectLockLegalHold fromXml(XmlElement? xml) {
    String? status;
    status = getProp(xml, 'Status')?.innerText;
    return ObjectLockLegalHold.fromTrusted(status: status);
  }

  XmlNode toXml() {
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

extension ObjectLockRuleXml on ObjectLockRule {
  static ObjectLockRule fromXml(XmlElement? xml) {
    DefaultRetention? defaultRetention;
    defaultRetention = DefaultRetentionXml.fromXml(
      getProp(xml, 'DefaultRetention'),
    );
    return ObjectLockRule.fromTrusted(defaultRetention: defaultRetention);
  }

  XmlNode toXml() {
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

extension OutputLocationXml on OutputLocation {
  static OutputLocation fromXml(XmlElement? xml) {
    S3Location? s3;
    s3 = S3LocationXml.fromXml(getProp(xml, 'S3'));
    return OutputLocation.fromTrusted(s3: s3);
  }

  XmlNode toXml() {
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

extension OutputSerializationXml on OutputSerialization {
  static OutputSerialization fromXml(XmlElement? xml) {
    CSVOutput? cSV;
    JSONOutput? jSON;
    cSV = CSVOutputXml.fromXml(getProp(xml, 'CSV'));
    jSON = JSONOutputXml.fromXml(getProp(xml, 'JSON'));
    return OutputSerialization.fromTrusted(cSV: cSV, jSON: jSON);
  }

  XmlNode toXml() {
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

extension OwnerXml on Owner {
  static Owner fromXml(XmlElement? xml) {
    String? displayName;
    String? iD;
    displayName = getProp(xml, 'DisplayName')?.innerText;
    iD = getProp(xml, 'ID')?.innerText;
    return Owner.fromTrusted(displayName: displayName, iD: iD);
  }

  XmlNode toXml() {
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

extension ParquetInputXml on ParquetInput {
  static ParquetInput fromXml(XmlElement? xml) {
    return ParquetInput.fromTrusted();
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element('ParquetInput', nest: () {});
    return builder.buildDocument();
  }
}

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
    final builder = XmlBuilder();
    builder.element(
      'Part',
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

        if (partNumber != null) {
          builder.element('PartNumber', nest: partNumber.toString());
        }

        if (size != null) {
          builder.element('Size', nest: size.toString());
        }
      },
    );
    return builder.buildDocument();
  }
}

extension PolicyStatusXml on PolicyStatus {
  static PolicyStatus fromXml(XmlElement? xml) {
    bool? isPublic;
    isPublic = getProp(xml, 'IsPublic')?.innerText.toUpperCase() == 'TRUE';
    return PolicyStatus.fromTrusted(isPublic: isPublic);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'PolicyStatus',
      nest: () {
        if (isPublic != null) {
          builder.element('IsPublic', nest: isPublic! ? 'TRUE' : 'FALSE');
        }
      },
    );
    return builder.buildDocument();
  }
}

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
    final builder = XmlBuilder();
    builder.element(
      'Progress',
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

extension ProgressEventXml on ProgressEvent {
  static ProgressEvent fromXml(XmlElement? xml) {
    Progress? details;
    details = ProgressXml.fromXml(getProp(xml, 'Details'));
    return ProgressEvent.fromTrusted(details: details);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'ProgressEvent',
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
    final builder = XmlBuilder();
    builder.element(
      'PublicAccessBlockConfiguration',
      nest: () {
        if (blockPublicAcls != null) {
          builder.element(
            'BlockPublicAcls',
            nest: blockPublicAcls! ? 'TRUE' : 'FALSE',
          );
        }

        if (blockPublicPolicy != null) {
          builder.element(
            'BlockPublicPolicy',
            nest: blockPublicPolicy! ? 'TRUE' : 'FALSE',
          );
        }

        if (ignorePublicAcls != null) {
          builder.element(
            'IgnorePublicAcls',
            nest: ignorePublicAcls! ? 'TRUE' : 'FALSE',
          );
        }

        if (restrictPublicBuckets != null) {
          builder.element(
            'RestrictPublicBuckets',
            nest: restrictPublicBuckets! ? 'TRUE' : 'FALSE',
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension QueueConfigurationXml on QueueConfiguration {
  static QueueConfiguration fromXml(XmlElement? xml) {
    List<String>? events;
    NotificationConfigurationFilter? filter;
    String? id;
    String? queueArn;
    events = eventsFromXml(xml);
    filter = NotificationConfigurationFilterXml.fromXml(getProp(xml, 'Filter'));
    id = getProp(xml, 'Id')?.innerText;
    queueArn =
        getProp(xml, 'Queue')?.innerText ?? getProp(xml, 'QueueArn')?.innerText;
    return QueueConfiguration.fromTrusted(
      events: events,
      filter: filter,
      id: id,
      queueArn: queueArn,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'QueueConfiguration',
      nest: () {
        if (events != null) {
          for (final event in events!) {
            builder.element('Event', nest: event);
          }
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

        if (queueArn != null) {
          builder.element('Queue', nest: queueArn);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension QueueConfigurationDeprecatedXml on QueueConfigurationDeprecated {
  static QueueConfigurationDeprecated fromXml(XmlElement? xml) {
    String? event;
    String? events;
    String? id;
    String? queue;
    event = getProp(xml, 'Event')?.innerText;
    events = getProp(xml, 'Events')?.innerText;
    id = getProp(xml, 'Id')?.innerText;
    queue = getProp(xml, 'Queue')?.innerText;
    return QueueConfigurationDeprecated.fromTrusted(
      event: event,
      events: events,
      id: id,
      queue: queue,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'QueueConfigurationDeprecated',
      nest: () {
        if (event != null) {
          builder.element('Event', nest: event);
        }

        if (events != null) {
          builder.element('Events', nest: events);
        }

        if (id != null) {
          builder.element('Id', nest: id);
        }

        if (queue != null) {
          builder.element('Queue', nest: queue);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension RecordsEventXml on RecordsEvent {
  static RecordsEvent fromXml(XmlElement? xml) {
    String? payload;
    payload = getProp(xml, 'Payload')?.innerText;
    return RecordsEvent.fromTrusted(payload: payload);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'RecordsEvent',
      nest: () {
        if (payload != null) {
          builder.element('Payload', nest: payload);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension RedirectXml on Redirect {
  static Redirect fromXml(XmlElement? xml) {
    String? hostName;
    String? httpRedirectCode;
    String? protocol;
    String? replaceKeyPrefixWith;
    String? replaceKeyWith;
    hostName = getProp(xml, 'HostName')?.innerText;
    httpRedirectCode = getProp(xml, 'HttpRedirectCode')?.innerText;
    protocol = getProp(xml, 'Protocol')?.innerText;
    replaceKeyPrefixWith = getProp(xml, 'ReplaceKeyPrefixWith')?.innerText;
    replaceKeyWith = getProp(xml, 'ReplaceKeyWith')?.innerText;
    return Redirect.fromTrusted(
      hostName: hostName,
      httpRedirectCode: httpRedirectCode,
      protocol: protocol,
      replaceKeyPrefixWith: replaceKeyPrefixWith,
      replaceKeyWith: replaceKeyWith,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'Redirect',
      nest: () {
        if (hostName != null) {
          builder.element('HostName', nest: hostName);
        }

        if (httpRedirectCode != null) {
          builder.element('HttpRedirectCode', nest: httpRedirectCode);
        }

        if (protocol != null) {
          builder.element('Protocol', nest: protocol);
        }

        if (replaceKeyPrefixWith != null) {
          builder.element('ReplaceKeyPrefixWith', nest: replaceKeyPrefixWith);
        }

        if (replaceKeyWith != null) {
          builder.element('ReplaceKeyWith', nest: replaceKeyWith);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension RedirectAllRequestsToXml on RedirectAllRequestsTo {
  static RedirectAllRequestsTo fromXml(XmlElement? xml) {
    String? hostName;
    String? protocol;
    hostName = getProp(xml, 'HostName')?.innerText;
    protocol = getProp(xml, 'Protocol')?.innerText;
    return RedirectAllRequestsTo.fromTrusted(
      hostName: hostName,
      protocol: protocol,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'RedirectAllRequestsTo',
      nest: () {
        if (hostName != null) {
          builder.element('HostName', nest: hostName);
        }

        if (protocol != null) {
          builder.element('Protocol', nest: protocol);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension ReplicationConfigurationXml on ReplicationConfiguration {
  static ReplicationConfiguration fromXml(XmlElement? xml) {
    String? role;
    ReplicationRule? rules;
    role = getProp(xml, 'Role')?.innerText;
    rules = ReplicationRuleXml.fromXml(getProp(xml, 'Rules'));
    return ReplicationConfiguration.fromTrusted(role: role, rules: rules);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'ReplicationConfiguration',
      nest: () {
        if (role != null) {
          builder.element('Role', nest: role);
        }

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

extension ReplicationRuleXml on ReplicationRule {
  static ReplicationRule fromXml(XmlElement? xml) {
    DeleteMarkerReplication? deleteMarkerReplication;
    Destination? destination;
    ExistingObjectReplication? existingObjectReplication;
    ReplicationRuleFilter? filter;
    String? iD;
    String? prefix;
    int? priority;
    SourceSelectionCriteria? sourceSelectionCriteria;
    String? status;
    deleteMarkerReplication = DeleteMarkerReplicationXml.fromXml(
      getProp(xml, 'DeleteMarkerReplication'),
    );
    destination = DestinationXml.fromXml(getProp(xml, 'Destination'));
    existingObjectReplication = ExistingObjectReplicationXml.fromXml(
      getProp(xml, 'ExistingObjectReplication'),
    );
    filter = ReplicationRuleFilterXml.fromXml(getProp(xml, 'Filter'));
    iD = getProp(xml, 'ID')?.innerText;
    prefix = getProp(xml, 'Prefix')?.innerText;
    priority = int.tryParse(getProp(xml, 'Priority')?.innerText ?? '');
    sourceSelectionCriteria = SourceSelectionCriteriaXml.fromXml(
      getProp(xml, 'SourceSelectionCriteria'),
    );
    status = getProp(xml, 'Status')?.innerText;
    return ReplicationRule.fromTrusted(
      deleteMarkerReplication: deleteMarkerReplication,
      destination: destination,
      existingObjectReplication: existingObjectReplication,
      filter: filter,
      iD: iD,
      prefix: prefix,
      priority: priority,
      sourceSelectionCriteria: sourceSelectionCriteria,
      status: status,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'ReplicationRule',
      nest: () {
        if (deleteMarkerReplication != null) {
          builder.element(
            'DeleteMarkerReplication',
            nest: (deleteMarkerReplication!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (destination != null) {
          builder.element(
            'Destination',
            nest: (destination!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (existingObjectReplication != null) {
          builder.element(
            'ExistingObjectReplication',
            nest: (existingObjectReplication!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (filter != null) {
          builder.element(
            'Filter',
            nest: (filter!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (iD != null) {
          builder.element('ID', nest: iD);
        }

        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (priority != null) {
          builder.element('Priority', nest: priority.toString());
        }

        if (sourceSelectionCriteria != null) {
          builder.element(
            'SourceSelectionCriteria',
            nest: (sourceSelectionCriteria!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (status != null) {
          builder.element('Status', nest: status);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension ReplicationRuleAndOperatorXml on ReplicationRuleAndOperator {
  static ReplicationRuleAndOperator fromXml(XmlElement? xml) {
    String? prefix;
    Tag? tags;
    prefix = getProp(xml, 'Prefix')?.innerText;
    tags = TagXml.fromXml(getProp(xml, 'Tags'));
    return ReplicationRuleAndOperator.fromTrusted(prefix: prefix, tags: tags);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'ReplicationRuleAndOperator',
      nest: () {
        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (tags != null) {
          builder.element(
            'Tags',
            nest: (tags!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension ReplicationRuleFilterXml on ReplicationRuleFilter {
  static ReplicationRuleFilter fromXml(XmlElement? xml) {
    ReplicationRuleAndOperator? and;
    String? prefix;
    Tag? tag;
    and = ReplicationRuleAndOperatorXml.fromXml(getProp(xml, 'And'));
    prefix = getProp(xml, 'Prefix')?.innerText;
    tag = TagXml.fromXml(getProp(xml, 'Tag'));
    return ReplicationRuleFilter.fromTrusted(
      and: and,
      prefix: prefix,
      tag: tag,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'ReplicationRuleFilter',
      nest: () {
        if (and != null) {
          builder.element(
            'And',
            nest: (and!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (tag != null) {
          builder.element(
            'Tag',
            nest: (tag!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension ReplicationTimeXml on ReplicationTime {
  static ReplicationTime fromXml(XmlElement? xml) {
    String? status;
    ReplicationTimeValue? time;
    status = getProp(xml, 'Status')?.innerText;
    time = ReplicationTimeValueXml.fromXml(getProp(xml, 'Time'));
    return ReplicationTime.fromTrusted(status: status, time: time);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'ReplicationTime',
      nest: () {
        if (status != null) {
          builder.element('Status', nest: status);
        }

        if (time != null) {
          builder.element(
            'Time',
            nest: (time!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension ReplicationTimeValueXml on ReplicationTimeValue {
  static ReplicationTimeValue fromXml(XmlElement? xml) {
    int? minutes;
    minutes = int.tryParse(getProp(xml, 'Minutes')?.innerText ?? '');
    return ReplicationTimeValue.fromTrusted(minutes: minutes);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'ReplicationTimeValue',
      nest: () {
        if (minutes != null) {
          builder.element('Minutes', nest: minutes.toString());
        }
      },
    );
    return builder.buildDocument();
  }
}

extension RequestPaymentConfigurationXml on RequestPaymentConfiguration {
  static RequestPaymentConfiguration fromXml(XmlElement? xml) {
    String? payer;
    payer = getProp(xml, 'Payer')?.innerText;
    return RequestPaymentConfiguration.fromTrusted(payer: payer);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'RequestPaymentConfiguration',
      nest: () {
        if (payer != null) {
          builder.element('Payer', nest: payer);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension RequestProgressXml on RequestProgress {
  static RequestProgress fromXml(XmlElement? xml) {
    bool? enabled;
    enabled = getProp(xml, 'Enabled')?.innerText.toUpperCase() == 'TRUE';
    return RequestProgress.fromTrusted(enabled: enabled);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'RequestProgress',
      nest: () {
        if (enabled != null) {
          builder.element('Enabled', nest: enabled! ? 'TRUE' : 'FALSE');
        }
      },
    );
    return builder.buildDocument();
  }
}

extension RestoreRequestXml on RestoreRequest {
  static RestoreRequest fromXml(XmlElement? xml) {
    int? days;
    String? description;
    GlacierJobParameters? glacierJobParameters;
    OutputLocation? outputLocation;
    SelectParameters? selectParameters;
    String? tier;
    String? type;
    days = int.tryParse(getProp(xml, 'Days')?.innerText ?? '');
    description = getProp(xml, 'Description')?.innerText;
    glacierJobParameters = GlacierJobParametersXml.fromXml(
      getProp(xml, 'GlacierJobParameters'),
    );
    outputLocation = OutputLocationXml.fromXml(getProp(xml, 'OutputLocation'));
    selectParameters = SelectParametersXml.fromXml(
      getProp(xml, 'SelectParameters'),
    );
    tier = getProp(xml, 'Tier')?.innerText;
    type = getProp(xml, 'Type')?.innerText;
    return RestoreRequest.fromTrusted(
      days: days,
      description: description,
      glacierJobParameters: glacierJobParameters,
      outputLocation: outputLocation,
      selectParameters: selectParameters,
      tier: tier,
      type: type,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'RestoreRequest',
      nest: () {
        if (days != null) {
          builder.element('Days', nest: days.toString());
        }

        if (description != null) {
          builder.element('Description', nest: description);
        }

        if (glacierJobParameters != null) {
          builder.element(
            'GlacierJobParameters',
            nest: (glacierJobParameters!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (outputLocation != null) {
          builder.element(
            'OutputLocation',
            nest: (outputLocation!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (selectParameters != null) {
          builder.element(
            'SelectParameters',
            nest:
                (selectParameters!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (tier != null) {
          builder.element('Tier', nest: tier);
        }

        if (type != null) {
          builder.element('Type', nest: type);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension RoutingRuleXml on RoutingRule {
  static RoutingRule fromXml(XmlElement? xml) {
    Condition? condition;
    Redirect? redirect;
    condition = ConditionXml.fromXml(getProp(xml, 'Condition'));
    redirect = RedirectXml.fromXml(getProp(xml, 'Redirect'));
    return RoutingRule.fromTrusted(condition: condition, redirect: redirect);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'RoutingRule',
      nest: () {
        if (condition != null) {
          builder.element(
            'Condition',
            nest: (condition!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (redirect != null) {
          builder.element(
            'Redirect',
            nest: (redirect!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension RuleXml on Rule {
  static Rule fromXml(XmlElement? xml) {
    AbortIncompleteMultipartUpload? abortIncompleteMultipartUpload;
    LifecycleExpiration? expiration;
    String? iD;
    NoncurrentVersionExpiration? noncurrentVersionExpiration;
    NoncurrentVersionTransition? noncurrentVersionTransition;
    String? prefix;
    String? status;
    Transition? transition;
    abortIncompleteMultipartUpload = AbortIncompleteMultipartUploadXml.fromXml(
      getProp(xml, 'AbortIncompleteMultipartUpload'),
    );
    expiration = LifecycleExpirationXml.fromXml(getProp(xml, 'Expiration'));
    iD = getProp(xml, 'ID')?.innerText;
    noncurrentVersionExpiration = NoncurrentVersionExpirationXml.fromXml(
      getProp(xml, 'NoncurrentVersionExpiration'),
    );
    noncurrentVersionTransition = NoncurrentVersionTransitionXml.fromXml(
      getProp(xml, 'NoncurrentVersionTransition'),
    );
    prefix = getProp(xml, 'Prefix')?.innerText;
    status = getProp(xml, 'Status')?.innerText;
    transition = TransitionXml.fromXml(getProp(xml, 'Transition'));
    return Rule.fromTrusted(
      abortIncompleteMultipartUpload: abortIncompleteMultipartUpload,
      expiration: expiration,
      iD: iD,
      noncurrentVersionExpiration: noncurrentVersionExpiration,
      noncurrentVersionTransition: noncurrentVersionTransition,
      prefix: prefix,
      status: status,
      transition: transition,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'Rule',
      nest: () {
        if (abortIncompleteMultipartUpload != null) {
          builder.element(
            'AbortIncompleteMultipartUpload',
            nest: (abortIncompleteMultipartUpload!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (expiration != null) {
          builder.element(
            'Expiration',
            nest: (expiration!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (iD != null) {
          builder.element('ID', nest: iD);
        }

        if (noncurrentVersionExpiration != null) {
          builder.element(
            'NoncurrentVersionExpiration',
            nest: (noncurrentVersionExpiration!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (noncurrentVersionTransition != null) {
          builder.element(
            'NoncurrentVersionTransition',
            nest: (noncurrentVersionTransition!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (status != null) {
          builder.element('Status', nest: status);
        }

        if (transition != null) {
          builder.element(
            'Transition',
            nest: (transition!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension S3KeyFilterXml on S3KeyFilter {
  static S3KeyFilter fromXml(XmlElement? xml) {
    FilterRule? filterRules;
    filterRules = FilterRuleXml.fromXml(getProp(xml, 'FilterRules'));
    return S3KeyFilter.fromTrusted(filterRules: filterRules);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'S3KeyFilter',
      nest: () {
        if (filterRules != null) {
          builder.element(
            'FilterRules',
            nest: (filterRules!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension S3LocationXml on S3Location {
  static S3Location fromXml(XmlElement? xml) {
    Grant? accessControlList;
    String? bucketName;
    String? cannedACL;
    Encryption? encryption;
    String? prefix;
    String? storageClass;
    Tagging? tagging;
    MetadataEntry? userMetadata;
    accessControlList = GrantXml.fromXml(getProp(xml, 'AccessControlList'));
    bucketName = getProp(xml, 'BucketName')?.innerText;
    cannedACL = getProp(xml, 'CannedACL')?.innerText;
    encryption = EncryptionXml.fromXml(getProp(xml, 'Encryption'));
    prefix = getProp(xml, 'Prefix')?.innerText;
    storageClass = getProp(xml, 'StorageClass')?.innerText;
    tagging = TaggingXml.fromXml(getProp(xml, 'Tagging'));
    userMetadata = MetadataEntryXml.fromXml(getProp(xml, 'UserMetadata'));
    return S3Location.fromTrusted(
      accessControlList: accessControlList,
      bucketName: bucketName,
      cannedACL: cannedACL,
      encryption: encryption,
      prefix: prefix,
      storageClass: storageClass,
      tagging: tagging,
      userMetadata: userMetadata,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'S3Location',
      nest: () {
        if (accessControlList != null) {
          builder.element(
            'AccessControlList',
            nest: (accessControlList!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (bucketName != null) {
          builder.element('BucketName', nest: bucketName);
        }

        if (cannedACL != null) {
          builder.element('CannedACL', nest: cannedACL);
        }

        if (encryption != null) {
          builder.element(
            'Encryption',
            nest: (encryption!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (prefix != null) {
          builder.element('Prefix', nest: prefix);
        }

        if (storageClass != null) {
          builder.element('StorageClass', nest: storageClass);
        }

        if (tagging != null) {
          builder.element(
            'Tagging',
            nest: (tagging!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (userMetadata != null) {
          builder.element(
            'UserMetadata',
            nest: (userMetadata!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension ScanRangeXml on ScanRange {
  static ScanRange fromXml(XmlElement? xml) {
    int? end;
    int? start;
    end = int.tryParse(getProp(xml, 'End')?.innerText ?? '');
    start = int.tryParse(getProp(xml, 'Start')?.innerText ?? '');
    return ScanRange.fromTrusted(end: end, start: start);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'ScanRange',
      nest: () {
        if (end != null) {
          builder.element('End', nest: end.toString());
        }

        if (start != null) {
          builder.element('Start', nest: start.toString());
        }
      },
    );
    return builder.buildDocument();
  }
}

extension SelectObjectContentEventStreamXml on SelectObjectContentEventStream {
  static SelectObjectContentEventStream fromXml(XmlElement? xml) {
    ContinuationEvent? cont;
    EndEvent? end;
    ProgressEvent? progress;
    RecordsEvent? records;
    StatsEvent? stats;
    cont = ContinuationEventXml.fromXml(getProp(xml, 'Cont'));
    end = EndEventXml.fromXml(getProp(xml, 'End'));
    progress = ProgressEventXml.fromXml(getProp(xml, 'Progress'));
    records = RecordsEventXml.fromXml(getProp(xml, 'Records'));
    stats = StatsEventXml.fromXml(getProp(xml, 'Stats'));
    return SelectObjectContentEventStream.fromTrusted(
      cont: cont,
      end: end,
      progress: progress,
      records: records,
      stats: stats,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'SelectObjectContentEventStream',
      nest: () {
        if (cont != null) {
          builder.element(
            'Cont',
            nest: (cont!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (end != null) {
          builder.element(
            'End',
            nest: (end!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (progress != null) {
          builder.element(
            'Progress',
            nest: (progress!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (records != null) {
          builder.element(
            'Records',
            nest: (records!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (stats != null) {
          builder.element(
            'Stats',
            nest: (stats!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension SelectParametersXml on SelectParameters {
  static SelectParameters fromXml(XmlElement? xml) {
    String? expression;
    String? expressionType;
    InputSerialization? inputSerialization;
    OutputSerialization? outputSerialization;
    expression = getProp(xml, 'Expression')?.innerText;
    expressionType = getProp(xml, 'ExpressionType')?.innerText;
    inputSerialization = InputSerializationXml.fromXml(
      getProp(xml, 'InputSerialization'),
    );
    outputSerialization = OutputSerializationXml.fromXml(
      getProp(xml, 'OutputSerialization'),
    );
    return SelectParameters.fromTrusted(
      expression: expression,
      expressionType: expressionType,
      inputSerialization: inputSerialization,
      outputSerialization: outputSerialization,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'SelectParameters',
      nest: () {
        if (expression != null) {
          builder.element('Expression', nest: expression);
        }

        if (expressionType != null) {
          builder.element('ExpressionType', nest: expressionType);
        }

        if (inputSerialization != null) {
          builder.element(
            'InputSerialization',
            nest: (inputSerialization!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (outputSerialization != null) {
          builder.element(
            'OutputSerialization',
            nest: (outputSerialization!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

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

extension ServerSideEncryptionConfigurationXml
    on ServerSideEncryptionConfiguration {
  static ServerSideEncryptionConfiguration fromXml(XmlElement? xml) {
    ServerSideEncryptionRule? rules;
    rules = ServerSideEncryptionRuleXml.fromXml(getProp(xml, 'Rules'));
    return ServerSideEncryptionConfiguration.fromTrusted(rules: rules);
  }

  XmlNode toXml() {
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

extension SSEKMSXml on SSEKMS {
  static SSEKMS fromXml(XmlElement? xml) {
    String? keyId;
    keyId = getProp(xml, 'KeyId')?.innerText;
    return SSEKMS.fromTrusted(keyId: keyId);
  }

  XmlNode toXml() {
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

extension SseKmsEncryptedObjectsXml on SseKmsEncryptedObjects {
  static SseKmsEncryptedObjects fromXml(XmlElement? xml) {
    String? status;
    status = getProp(xml, 'Status')?.innerText;
    return SseKmsEncryptedObjects.fromTrusted(status: status);
  }

  XmlNode toXml() {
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

extension S3ManagedEncryptionXml on S3ManagedEncryption {
  static S3ManagedEncryption fromXml(XmlElement? xml) {
    return S3ManagedEncryption.fromTrusted();
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element('SSES3', nest: () {});
    return builder.buildDocument();
  }
}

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

extension StatsEventXml on StatsEvent {
  static StatsEvent fromXml(XmlElement? xml) {
    Stats? details;
    details = StatsXml.fromXml(getProp(xml, 'Details'));
    return StatsEvent.fromTrusted(details: details);
  }

  XmlNode toXml() {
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

extension StorageClassAnalysisXml on StorageClassAnalysis {
  static StorageClassAnalysis fromXml(XmlElement? xml) {
    StorageClassAnalysisDataExport? dataExport;
    dataExport = StorageClassAnalysisDataExportXml.fromXml(
      getProp(xml, 'DataExport'),
    );
    return StorageClassAnalysis.fromTrusted(dataExport: dataExport);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'StorageClassAnalysis',
      nest: () {
        if (dataExport != null) {
          builder.element(
            'DataExport',
            nest: (dataExport!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension StorageClassAnalysisDataExportXml on StorageClassAnalysisDataExport {
  static StorageClassAnalysisDataExport fromXml(XmlElement? xml) {
    AnalyticsExportDestination? destination;
    String? outputSchemaVersion;
    destination = AnalyticsExportDestinationXml.fromXml(
      getProp(xml, 'Destination'),
    );
    outputSchemaVersion = getProp(xml, 'OutputSchemaVersion')?.innerText;
    return StorageClassAnalysisDataExport.fromTrusted(
      destination: destination,
      outputSchemaVersion: outputSchemaVersion,
    );
  }

  XmlNode toXml() {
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

extension TagXml on Tag {
  static Tag fromXml(XmlElement? xml) {
    String? key;
    String? value;
    key = getProp(xml, 'Key')?.innerText;
    value = getProp(xml, 'Value')?.innerText;
    return Tag.fromTrusted(key: key, value: value);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'Tag',
      nest: () {
        if (key != null) {
          builder.element('Key', nest: key);
        }

        if (value != null) {
          builder.element('Value', nest: value);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension TaggingXml on Tagging {
  static Tagging fromXml(XmlElement? xml) {
    Tag? tagSet;
    tagSet = TagXml.fromXml(getProp(xml, 'TagSet'));
    return Tagging.fromTrusted(tagSet: tagSet);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'Tagging',
      nest: () {
        if (tagSet != null) {
          builder.element(
            'TagSet',
            nest: (tagSet!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}

extension TargetGrantXml on TargetGrant {
  static TargetGrant fromXml(XmlElement? xml) {
    Grantee? grantee;
    String? permission;
    grantee = GranteeXml.fromXml(getProp(xml, 'Grantee'));
    permission = getProp(xml, 'Permission')?.innerText;
    return TargetGrant.fromTrusted(grantee: grantee, permission: permission);
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'TargetGrant',
      nest: () {
        if (grantee != null) {
          builder.element(
            'Grantee',
            nest: (grantee!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (permission != null) {
          builder.element('Permission', nest: permission);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension TopicConfigurationXml on TopicConfiguration {
  static TopicConfiguration fromXml(XmlElement? xml) {
    List<String>? events;
    NotificationConfigurationFilter? filter;
    String? id;
    String? topicArn;
    events = eventsFromXml(xml);
    filter = NotificationConfigurationFilterXml.fromXml(getProp(xml, 'Filter'));
    id = getProp(xml, 'Id')?.innerText;
    topicArn =
        getProp(xml, 'Topic')?.innerText ?? getProp(xml, 'TopicArn')?.innerText;
    return TopicConfiguration.fromTrusted(
      events: events,
      filter: filter,
      id: id,
      topicArn: topicArn,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'TopicConfiguration',
      nest: () {
        if (events != null) {
          for (final event in events!) {
            builder.element('Event', nest: event);
          }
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

        if (topicArn != null) {
          builder.element('Topic', nest: topicArn);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension TopicConfigurationDeprecatedXml on TopicConfigurationDeprecated {
  static TopicConfigurationDeprecated fromXml(XmlElement? xml) {
    String? event;
    String? events;
    String? id;
    String? topic;
    event = getProp(xml, 'Event')?.innerText;
    events = getProp(xml, 'Events')?.innerText;
    id = getProp(xml, 'Id')?.innerText;
    topic = getProp(xml, 'Topic')?.innerText;
    return TopicConfigurationDeprecated.fromTrusted(
      event: event,
      events: events,
      id: id,
      topic: topic,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'TopicConfigurationDeprecated',
      nest: () {
        if (event != null) {
          builder.element('Event', nest: event);
        }

        if (events != null) {
          builder.element('Events', nest: events);
        }

        if (id != null) {
          builder.element('Id', nest: id);
        }

        if (topic != null) {
          builder.element('Topic', nest: topic);
        }
      },
    );
    return builder.buildDocument();
  }
}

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

extension VersioningConfigurationXml on VersioningConfiguration {
  static VersioningConfiguration fromXml(XmlElement? xml) {
    String? mFADelete;
    String? status;
    mFADelete = getProp(xml, 'MFADelete')?.innerText;
    status = getProp(xml, 'Status')?.innerText;
    return VersioningConfiguration.fromTrusted(
      mFADelete: mFADelete,
      status: status,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'VersioningConfiguration',
      nest: () {
        if (mFADelete != null) {
          builder.element('MFADelete', nest: mFADelete);
        }

        if (status != null) {
          builder.element('Status', nest: status);
        }
      },
    );
    return builder.buildDocument();
  }
}

extension WebsiteConfigurationXml on WebsiteConfiguration {
  static WebsiteConfiguration fromXml(XmlElement? xml) {
    ErrorDocument? errorDocument;
    IndexDocument? indexDocument;
    RedirectAllRequestsTo? redirectAllRequestsTo;
    RoutingRule? routingRules;
    errorDocument = ErrorDocumentXml.fromXml(getProp(xml, 'ErrorDocument'));
    indexDocument = IndexDocumentXml.fromXml(getProp(xml, 'IndexDocument'));
    redirectAllRequestsTo = RedirectAllRequestsToXml.fromXml(
      getProp(xml, 'RedirectAllRequestsTo'),
    );
    routingRules = RoutingRuleXml.fromXml(getProp(xml, 'RoutingRules'));
    return WebsiteConfiguration.fromTrusted(
      errorDocument: errorDocument,
      indexDocument: indexDocument,
      redirectAllRequestsTo: redirectAllRequestsTo,
      routingRules: routingRules,
    );
  }

  XmlNode toXml() {
    final builder = XmlBuilder();
    builder.element(
      'WebsiteConfiguration',
      nest: () {
        if (errorDocument != null) {
          builder.element(
            'ErrorDocument',
            nest: (errorDocument!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (indexDocument != null) {
          builder.element(
            'IndexDocument',
            nest: (indexDocument!.toXml() as XmlDocument).rootElement.children,
          );
        }

        if (redirectAllRequestsTo != null) {
          builder.element(
            'RedirectAllRequestsTo',
            nest: (redirectAllRequestsTo!.toXml() as XmlDocument)
                .rootElement
                .children,
          );
        }

        if (routingRules != null) {
          builder.element(
            'RoutingRules',
            nest: (routingRules!.toXml() as XmlDocument).rootElement.children,
          );
        }
      },
    );
    return builder.buildDocument();
  }
}
