part of '../minio_models_generated.dart';

/** cors csv models: Zorro schema classes and their XML codecs. */

/// Describes the cross-origin access configuration for objects in an Amazon S3 bucket. For more information, see Enabling Cross-Origin Resource Sharing in the Amazon Simple Storage Service Developer Guide.
@ZorphyValue()
abstract class $CORSConfiguration {
  /// A set of origins and methods (cross-origin access that you want to allow). You can add up to 100 rules to the configuration.
  $CORSRule? get cORSRules;
}

/// Specifies a cross-origin access rule for an Amazon S3 bucket.

extension CORSConfigurationXml on CORSConfiguration {
  static CORSConfiguration fromXml(XmlElement? xml) {
    CORSRule? cORSRules;
    cORSRules = CORSRuleXml.fromXml(getProp(xml, 'CORSRules'));
    return CORSConfiguration.fromTrusted(cORSRules: cORSRules);
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (cORSRules != null) {
      children.add(
        XmlElement.tag(
          'CORSRules',
          children: (cORSRules!.toXml() as XmlDocument).rootElement.children,
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('CORSConfiguration', children: children).toXmlString(),
    );
  }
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
    final children = <XmlNode>[];
    if (allowedHeaders != null) {
      children.add(
        XmlElement.tag('AllowedHeaders', children: [XmlText(allowedHeaders!)]),
      );
    }

    if (allowedMethods != null) {
      children.add(
        XmlElement.tag('AllowedMethods', children: [XmlText(allowedMethods!)]),
      );
    }

    if (allowedOrigins != null) {
      children.add(
        XmlElement.tag('AllowedOrigins', children: [XmlText(allowedOrigins!)]),
      );
    }

    if (exposeHeaders != null) {
      children.add(
        XmlElement.tag('ExposeHeaders', children: [XmlText(exposeHeaders!)]),
      );
    }

    if (maxAgeSeconds != null) {
      children.add(
        XmlElement.tag(
          'MaxAgeSeconds',
          children: [XmlText(maxAgeSeconds.toString())],
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('CORSRule', children: children).toXmlString(),
    );
  }
}

/// The configuration information for the bucket.
@ZorphyValue()
abstract class $CreateBucketConfiguration {
  /// Specifies the Region where the bucket will be created. If you don't specify a Region, the bucket is created in the US East (N. Virginia) Region (us-east-1).
  String? get locationConstraint;
}

/// Describes how an uncompressed comma-separated values (CSV)-formatted input object is formatted.

extension CreateBucketConfigurationXml on CreateBucketConfiguration {
  static CreateBucketConfiguration fromXml(XmlElement? xml) {
    String? locationConstraint;
    locationConstraint = getProp(xml, 'LocationConstraint')?.innerText;
    return CreateBucketConfiguration.fromTrusted(
      locationConstraint: locationConstraint,
    );
  }

  XmlNode toXml() {
    final children = <XmlNode>[];
    if (locationConstraint != null) {
      children.add(
        XmlElement.tag(
          'LocationConstraint',
          children: [XmlText(locationConstraint!)],
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag(
        'CreateBucketConfiguration',
        children: children,
      ).toXmlString(),
    );
  }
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
    final children = <XmlNode>[];
    if (allowQuotedRecordDelimiter != null) {
      children.add(
        XmlElement.tag(
          'AllowQuotedRecordDelimiter',
          children: [XmlText(allowQuotedRecordDelimiter! ? 'TRUE' : 'FALSE')],
        ),
      );
    }

    if (comments != null) {
      children.add(XmlElement.tag('Comments', children: [XmlText(comments!)]));
    }

    if (fieldDelimiter != null) {
      children.add(
        XmlElement.tag('FieldDelimiter', children: [XmlText(fieldDelimiter!)]),
      );
    }

    if (fileHeaderInfo != null) {
      children.add(
        XmlElement.tag('FileHeaderInfo', children: [XmlText(fileHeaderInfo!)]),
      );
    }

    if (quoteCharacter != null) {
      children.add(
        XmlElement.tag('QuoteCharacter', children: [XmlText(quoteCharacter!)]),
      );
    }

    if (quoteEscapeCharacter != null) {
      children.add(
        XmlElement.tag(
          'QuoteEscapeCharacter',
          children: [XmlText(quoteEscapeCharacter!)],
        ),
      );
    }

    if (recordDelimiter != null) {
      children.add(
        XmlElement.tag(
          'RecordDelimiter',
          children: [XmlText(recordDelimiter!)],
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('CSVInput', children: children).toXmlString(),
    );
  }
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
    final children = <XmlNode>[];
    if (fieldDelimiter != null) {
      children.add(
        XmlElement.tag('FieldDelimiter', children: [XmlText(fieldDelimiter!)]),
      );
    }

    if (quoteCharacter != null) {
      children.add(
        XmlElement.tag('QuoteCharacter', children: [XmlText(quoteCharacter!)]),
      );
    }

    if (quoteEscapeCharacter != null) {
      children.add(
        XmlElement.tag(
          'QuoteEscapeCharacter',
          children: [XmlText(quoteEscapeCharacter!)],
        ),
      );
    }

    if (quoteFields != null) {
      children.add(
        XmlElement.tag('QuoteFields', children: [XmlText(quoteFields!)]),
      );
    }

    if (recordDelimiter != null) {
      children.add(
        XmlElement.tag(
          'RecordDelimiter',
          children: [XmlText(recordDelimiter!)],
        ),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('CSVOutput', children: children).toXmlString(),
    );
  }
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
    final children = <XmlNode>[];
    if (days != null) {
      children.add(
        XmlElement.tag('Days', children: [XmlText(days.toString())]),
      );
    }

    if (mode != null) {
      children.add(XmlElement.tag('Mode', children: [XmlText(mode!)]));
    }

    if (years != null) {
      children.add(
        XmlElement.tag('Years', children: [XmlText(years.toString())]),
      );
    }
    return XmlDocument.parse(
      XmlElement.tag('DefaultRetention', children: children).toXmlString(),
    );
  }
}
