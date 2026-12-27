/// Exhaustive S3 model XML round-trip and Zorphy companion checks
/// covering `REQ-07`, `REQ-08`, `REQ-09`, and `REQ-10`.
library;

import 'package:xml/xml.dart' as xml;
import 'package:zuraffa_minio/models.dart';
import 'package:zuraffa_minio_example/runner.dart';

/// REQ-07: Buckets, ACL, CORS, Website, Logging, Accelerate, Payment,
/// Public Access Block & Policy Status models.
void runReq07(CheckRunner runner) {
  final bucket = Bucket.fromTrusted(
    name: 'bkt',
    creationDate: DateTime.utc(2026, 1, 2),
  );
  expectEq(
    BucketXml.fromXml(rootOf(bucket.toXml())).name,
    'bkt',
    'Bucket round-trip',
  );
  final createCfg = CreateBucketConfiguration.fromTrusted(
    locationConstraint: 'eu-central-1',
  );
  expectEq(
    CreateBucketConfigurationXml.fromXml(rootOf(createCfg.toXml()))
        .locationConstraint,
    'eu-central-1',
    'CreateBucketConfiguration round-trip',
  );
  final grantee = Grantee.fromTrusted(
    displayName: 'alice',
    emailAddress: 'a@example.com',
    iD: 'id-1',
    type: 'CanonicalUser',
    uRI: null,
  );
  final clearedGrantee = grantee.copyWith(emailAddress: null);
  expectEq(clearedGrantee.emailAddress, null, 'Zorphy copyWith clears null');
  expect(grantee != clearedGrantee, 'Zorphy equality distinguishes null');

  final grant = Grant.fromTrusted(grantee: grantee, permission: 'FULL_CONTROL');
  final acl = AccessControlPolicy.fromTrusted(
    grants: grant,
    owner: Owner.fromTrusted(iD: 'o1', displayName: 'alice'),
  );
  expectEq(
    AccessControlPolicyXml.fromXml(rootOf(acl.toXml())).grants?.permission,
    'FULL_CONTROL',
    'AccessControlPolicy round-trip',
  );
  final targetGrant = TargetGrant.fromTrusted(
    grantee: grantee,
    permission: 'WRITE',
  );
  expectEq(
    TargetGrantXml.fromXml(rootOf(targetGrant.toXml())).permission,
    'WRITE',
    'TargetGrant round-trip',
  );

  final corsRule = CORSRule.fromTrusted(
    allowedHeaders: '*',
    allowedMethods: 'GET',
    allowedOrigins: 'https://example.com',
    exposeHeaders: 'ETag',
    maxAgeSeconds: 300,
  );
  final cors = CORSConfiguration.fromTrusted(cORSRules: corsRule);
  expectEq(
    CORSConfigurationXml.fromXml(rootOf(cors.toXml())).cORSRules?.maxAgeSeconds,
    300,
    'CORSConfiguration round-trip',
  );
  // Empty optional elements probe.
  final emptyCors = CORSConfiguration.fromTrusted(cORSRules: null);
  final emptyCorsRule = CORSConfigurationXml.fromXml(rootOf(emptyCors.toXml()))
      .cORSRules;
  // WORKAROUND(optional-xml-child-from-xml-null): https://github.com/arrrrny/zuraffa_minio/issues/69 — .workarounds/optional-xml-child-from-xml-null/workaround.md
  if (emptyCorsRule != null) {
    print(
      '  [note] empty CORSConfiguration yielded non-null $emptyCorsRule (arrrrny/zuraffa_minio#69)',
    );
    expectEq(emptyCorsRule.allowedOrigins, null, 'empty CORSRule fields null');
  }

  final website = WebsiteConfiguration.fromTrusted(
    errorDocument: ErrorDocument.fromTrusted(key: 'error.html'),
    indexDocument: IndexDocument.fromTrusted(suffix: 'index.html'),
    redirectAllRequestsTo: RedirectAllRequestsTo.fromTrusted(
      hostName: 'example.org',
      protocol: 'https',
    ),
    routingRules: RoutingRule.fromTrusted(
      condition: Condition.fromTrusted(
        httpErrorCodeReturnedEquals: '404',
        keyPrefixEquals: 'docs/',
      ),
      redirect: Redirect.fromTrusted(
        hostName: 'cdn.example.com',
        httpRedirectCode: '301',
        protocol: 'https',
        replaceKeyPrefixWith: 'archive/',
        replaceKeyWith: null,
      ),
    ),
  );
  final websiteRt = WebsiteConfigurationXml.fromXml(rootOf(website.toXml()));
  expectEq(websiteRt.indexDocument?.suffix, 'index.html', 'Website index');
  expectEq(websiteRt.errorDocument?.key, 'error.html', 'Website error');
  expectEq(
    websiteRt.routingRules?.redirect?.httpRedirectCode,
    '301',
    'Website routing rule',
  );

  final logging = BucketLoggingStatus.fromTrusted(
    loggingEnabled: LoggingEnabled.fromTrusted(
      targetBucket: 'logs',
      targetGrants: targetGrant,
      targetPrefix: 's3/',
    ),
  );
  expectEq(
    BucketLoggingStatusXml.fromXml(rootOf(logging.toXml()))
        .loggingEnabled
        ?.targetBucket,
    'logs',
    'BucketLoggingStatus round-trip',
  );
  final accel = AccelerateConfiguration.fromTrusted(status: 'Enabled');
  expectEq(
    AccelerateConfigurationXml.fromXml(rootOf(accel.toXml())).status,
    'Enabled',
    'AccelerateConfiguration round-trip',
  );
  final payer = RequestPaymentConfiguration.fromTrusted(payer: 'Requester');
  expectEq(
    RequestPaymentConfigurationXml.fromXml(rootOf(payer.toXml())).payer,
    'Requester',
    'RequestPaymentConfiguration round-trip',
  );
  final pab = PublicAccessBlockConfiguration.fromTrusted(
    blockPublicAcls: true,
    blockPublicPolicy: true,
    ignorePublicAcls: true,
    restrictPublicBuckets: true,
  );
  expectEq(
    PublicAccessBlockConfigurationXml.fromXml(rootOf(pab.toXml()))
        .blockPublicAcls,
    true,
    'PublicAccessBlockConfiguration round-trip',
  );
  final status = PolicyStatus.fromTrusted(isPublic: false);
  expectEq(
    PolicyStatusXml.fromXml(rootOf(status.toXml())).isPublic,
    false,
    'PolicyStatus round-trip',
  );

  runner.workaround(
    'REQ-07',
    'arrrrny/zuraffa_minio#69',
    'S3 models: buckets, ACL, CORS, website, logging & access control',
  );
}

/// REQ-08: Versioning, Lifecycle, Transitions, Replication & ObjectVersion.
void runReq08(CheckRunner runner) {
  final ver = VersioningConfiguration.fromTrusted(
    mFADelete: 'Disabled',
    status: 'Enabled',
  );
  expectEq(
    VersioningConfigurationXml.fromXml(rootOf(ver.toXml())).status,
    'Enabled',
    'VersioningConfiguration round-trip',
  );

  final abort = AbortIncompleteMultipartUpload.fromTrusted(
    daysAfterInitiation: 7,
  );
  final expiration = LifecycleExpiration.fromTrusted(
    date: null,
    days: 30,
    expiredObjectDeleteMarker: false,
  );
  final ncExp = NoncurrentVersionExpiration.fromTrusted(noncurrentDays: 90);
  final ncTr = NoncurrentVersionTransition.fromTrusted(
    noncurrentDays: 30,
    storageClass: 'GLACIER',
  );
  final tr = Transition.fromTrusted(
    date: null,
    days: 15,
    storageClass: 'STANDARD_IA',
  );
  final tag = Tag.fromTrusted(key: 'tier', value: 'cold');
  final lcRule = LifecycleRule.fromTrusted(
    abortIncompleteMultipartUpload: abort,
    expiration: expiration,
    filter: LifecycleRuleFilter.fromTrusted(
      and: LifecycleRuleAndOperator.fromTrusted(prefix: 'logs/', tags: tag),
      prefix: null,
      tag: null,
    ),
    iD: 'lc-1',
    noncurrentVersionExpiration: ncExp,
    noncurrentVersionTransitions: ncTr,
    prefix: null,
    status: 'Enabled',
    transitions: tr,
  );
  final bucketLc = BucketLifecycleConfiguration.fromTrusted(rules: lcRule);
  final bucketLcRt = BucketLifecycleConfigurationXml.fromXml(
    rootOf(bucketLc.toXml()),
  );
  expectEq(bucketLcRt.rules?.iD, 'lc-1', 'BucketLifecycleConfiguration ID');
  expectEq(
    bucketLcRt.rules?.filter?.and?.prefix,
    'logs/',
    'LifecycleRuleFilter.and prefix',
  );
  expectEq(
    bucketLcRt.rules?.noncurrentVersionTransitions?.storageClass,
    'GLACIER',
    'NoncurrentVersionTransition storageClass',
  );
  expectEq(
    bucketLcRt.rules?.abortIncompleteMultipartUpload?.daysAfterInitiation,
    7,
    'AbortIncompleteMultipartUpload days',
  );

  final legacyLc = LifecycleConfiguration.fromTrusted(
    rules: Rule.fromTrusted(
      abortIncompleteMultipartUpload: abort,
      expiration: expiration,
      iD: 'r-1',
      noncurrentVersionExpiration: ncExp,
      noncurrentVersionTransition: ncTr,
      prefix: 'old/',
      status: 'Enabled',
      transition: tr,
    ),
  );
  expectEq(
    LifecycleConfigurationXml.fromXml(rootOf(legacyLc.toXml())).rules?.iD,
    'r-1',
    'LifecycleConfiguration round-trip',
  );

  final repl = ReplicationConfiguration.fromTrusted(
    role: 'arn:aws:iam::123:role/repl',
    rules: ReplicationRule.fromTrusted(
      deleteMarkerReplication: DeleteMarkerReplication.fromTrusted(
        status: 'Enabled',
      ),
      destination: Destination.fromTrusted(
        accessControlTranslation: AccessControlTranslation.fromTrusted(
          owner: 'Destination',
        ),
        account: '123456789012',
        bucket: 'arn:aws:s3:::dest',
        encryptionConfiguration: EncryptionConfiguration.fromTrusted(
          replicaKmsKeyID: 'kms-1',
        ),
        metrics: Metrics.fromTrusted(
          eventThreshold: ReplicationTimeValue.fromTrusted(minutes: 15),
          status: 'Enabled',
        ),
        replicationTime: ReplicationTime.fromTrusted(
          status: 'Enabled',
          time: ReplicationTimeValue.fromTrusted(minutes: 15),
        ),
        storageClass: 'STANDARD',
      ),
      existingObjectReplication: ExistingObjectReplication.fromTrusted(
        status: 'Enabled',
      ),
      filter: ReplicationRuleFilter.fromTrusted(
        and: ReplicationRuleAndOperator.fromTrusted(prefix: 'rep/', tags: tag),
        prefix: null,
        tag: null,
      ),
      iD: 'rep-1',
      prefix: null,
      priority: 1,
      sourceSelectionCriteria: SourceSelectionCriteria.fromTrusted(
        sseKmsEncryptedObjects: SseKmsEncryptedObjects.fromTrusted(
          status: 'Enabled',
        ),
      ),
      status: 'Enabled',
    ),
  );
  final replRt = ReplicationConfigurationXml.fromXml(rootOf(repl.toXml()));
  expectEq(replRt.rules?.iD, 'rep-1', 'ReplicationConfiguration rule ID');
  expectEq(
    replRt.rules?.destination?.replicationTime?.time?.minutes,
    15,
    'ReplicationTime minutes',
  );

  final objVer = ObjectVersion.fromTrusted(
    eTag: 'etag-v1',
    isLatest: true,
    key: 'doc.pdf',
    lastModified: DateTime.utc(2026, 2, 1),
    owner: Owner.fromTrusted(iD: 'o1', displayName: 'owner'),
    size: 42,
    storageClass: 'STANDARD',
    versionId: 'v-1',
  );
  final objVerRt = ObjectVersionXml.fromXml(rootOf(objVer.toXml()));
  expectEq(objVerRt.versionId, 'v-1', 'ObjectVersion versionId');
  expectEq(objVerRt.isLatest, true, 'ObjectVersion isLatest');

  runner.pass(
    'REQ-08',
    'S3 models: versioning, lifecycle, transitions & replication',
  );
}

/// REQ-09: Encryption, Object Lock, Tagging, Analytics, Inventory & Metrics.
void runReq09(CheckRunner runner) {
  final sse = ServerSideEncryptionConfiguration.fromTrusted(
    rules: ServerSideEncryptionRule.fromTrusted(
      applyServerSideEncryptionByDefault:
          ServerSideEncryptionByDefault.fromTrusted(
            kMSMasterKeyID: 'arn:kms:key',
            sSEAlgorithm: 'aws:kms',
          ),
    ),
  );
  expectEq(
    ServerSideEncryptionConfigurationXml.fromXml(rootOf(sse.toXml()))
        .rules
        ?.applyServerSideEncryptionByDefault
        ?.sSEAlgorithm,
    'aws:kms',
    'ServerSideEncryptionConfiguration round-trip',
  );
  final enc = Encryption.fromTrusted(
    encryptionType: 'SSE-KMS',
    kMSContext: 'ctx',
    kMSKeyId: 'kms-1',
  );
  expectEq(
    EncryptionXml.fromXml(rootOf(enc.toXml())).kMSKeyId,
    'kms-1',
    'Encryption round-trip',
  );
  final ssekms = SSEKMS.fromTrusted(keyId: 'k-1');
  expectEq(
    SSEKMSXml.fromXml(rootOf(ssekms.toXml())).keyId,
    'k-1',
    'SSEKMS round-trip',
  );
  final s3Enc = S3ManagedEncryption.fromTrusted();
  expect(s3Enc.toXml().toString().isNotEmpty, 'S3ManagedEncryption.toXml');

  final lockCfg = ObjectLockConfiguration.fromTrusted(
    objectLockEnabled: 'Enabled',
    rule: ObjectLockRule.fromTrusted(
      defaultRetention: DefaultRetention.fromTrusted(
        days: 30,
        mode: 'GOVERNANCE',
        years: null,
      ),
    ),
  );
  expectEq(
    ObjectLockConfigurationXml.fromXml(rootOf(lockCfg.toXml()))
        .rule
        ?.defaultRetention
        ?.mode,
    'GOVERNANCE',
    'ObjectLockConfiguration round-trip',
  );
  final lockRet = ObjectLockRetention.fromTrusted(
    mode: 'COMPLIANCE',
    retainUntilDate: DateTime.utc(2028, 1, 1),
  );
  expectEq(
    ObjectLockRetentionXml.fromXml(rootOf(lockRet.toXml())).mode,
    'COMPLIANCE',
    'ObjectLockRetention round-trip',
  );
  final hold = ObjectLockLegalHold.fromTrusted(status: 'ON');
  expectEq(
    ObjectLockLegalHoldXml.fromXml(rootOf(hold.toXml())).status,
    'ON',
    'ObjectLockLegalHold round-trip',
  );

  // XML special character escaping probe in TaggingXml.
  final specialTag = Tag.fromTrusted(key: 'expr', value: 'a < b & c > d');
  final tagging = Tagging.fromTrusted(tagSet: specialTag);
  final taggingRt = TaggingXml.fromXml(rootOf(tagging.toXml()));
  expectEq(
    taggingRt.tagSet?.value,
    'a < b & c > d',
    'Tagging escapes XML special chars',
  );

  final analytics = AnalyticsConfiguration.fromTrusted(
    id: 'an-1',
    filter: AnalyticsFilter.fromTrusted(
      and: AnalyticsAndOperator.fromTrusted(prefix: 'a/', tags: specialTag),
      prefix: null,
      tag: null,
    ),
    storageClassAnalysis: StorageClassAnalysis.fromTrusted(
      dataExport: StorageClassAnalysisDataExport.fromTrusted(
        outputSchemaVersion: 'V_1',
        destination: AnalyticsExportDestination.fromTrusted(
          s3BucketDestination: AnalyticsS3BucketDestination.fromTrusted(
            bucket: 'arn:aws:s3:::an',
            bucketAccountId: '123',
            format: 'CSV',
            prefix: 'out/',
          ),
        ),
      ),
    ),
  );
  expectEq(
    AnalyticsConfigurationXml.fromXml(rootOf(analytics.toXml())).id,
    'an-1',
    'AnalyticsConfiguration round-trip',
  );

  final inventory = InventoryConfiguration.fromTrusted(
    id: 'inv-1',
    includedObjectVersions: 'Current',
    isEnabled: true,
    optionalFields: 'Size',
    filter: InventoryFilter.fromTrusted(prefix: 'data/'),
    schedule: InventorySchedule.fromTrusted(frequency: 'Daily'),
    destination: InventoryDestination.fromTrusted(
      s3BucketDestination: InventoryS3BucketDestination.fromTrusted(
        accountId: '123',
        bucket: 'arn:aws:s3:::inv',
        encryption: InventoryEncryption.fromTrusted(
          sSEKMS: ssekms,
          sSES3: s3Enc,
        ),
        format: 'CSV',
        prefix: 'inv/',
      ),
    ),
  );
  expectEq(
    InventoryConfigurationXml.fromXml(rootOf(inventory.toXml())).id,
    'inv-1',
    'InventoryConfiguration round-trip',
  );

  final metrics = MetricsConfiguration.fromTrusted(
    id: 'm-1',
    filter: MetricsFilter.fromTrusted(
      and: MetricsAndOperator.fromTrusted(prefix: 'm/', tags: specialTag),
      prefix: null,
      tag: null,
    ),
  );
  expectEq(
    MetricsConfigurationXml.fromXml(rootOf(metrics.toXml())).id,
    'm-1',
    'MetricsConfiguration round-trip',
  );

  runner.pass(
    'REQ-09',
    'S3 models: encryption, object lock, tagging, analytics, inventory & metrics',
  );
}

/// REQ-10: Select, Restore, Event Streams, S3Object & all 4 XML helpers.
void runReq10(CheckRunner runner) {
  final select = SelectParameters.fromTrusted(
    expression: 'SELECT * FROM S3Object',
    expressionType: 'SQL',
    inputSerialization: InputSerialization.fromTrusted(
      compressionType: 'NONE',
      cSV: CSVInput.fromTrusted(
        allowQuotedRecordDelimiter: true,
        comments: '#',
        fieldDelimiter: ',',
        fileHeaderInfo: 'USE',
        quoteCharacter: '"',
        quoteEscapeCharacter: '"',
        recordDelimiter: '\n',
      ),
      jSON: JSONInput.fromTrusted(type: 'LINES'),
      parquet: ParquetInput.fromTrusted(),
    ),
    outputSerialization: OutputSerialization.fromTrusted(
      cSV: CSVOutput.fromTrusted(
        fieldDelimiter: ',',
        quoteCharacter: '"',
        quoteEscapeCharacter: '"',
        quoteFields: 'ASNEEDED',
        recordDelimiter: '\n',
      ),
      jSON: JSONOutput.fromTrusted(recordDelimiter: '\n'),
    ),
  );
  expectEq(
    SelectParametersXml.fromXml(rootOf(select.toXml())).expressionType,
    'SQL',
    'SelectParameters round-trip',
  );

  final scan = ScanRange.fromTrusted(start: 0, end: 1024);
  expectEq(
    ScanRangeXml.fromXml(rootOf(scan.toXml())).end,
    1024,
    'ScanRange round-trip',
  );
  final reqProgress = RequestProgress.fromTrusted(enabled: true);
  expectEq(
    RequestProgressXml.fromXml(rootOf(reqProgress.toXml())).enabled,
    true,
    'RequestProgress round-trip',
  );

  final eventStream = SelectObjectContentEventStream.fromTrusted(
    cont: ContinuationEvent.fromTrusted(),
    end: EndEvent.fromTrusted(),
    progress: ProgressEvent.fromTrusted(
      details: Progress.fromTrusted(
        bytesProcessed: 10,
        bytesReturned: 5,
        bytesScanned: 20,
      ),
    ),
    records: RecordsEvent.fromTrusted(payload: 'row1'),
    stats: StatsEvent.fromTrusted(
      details: Stats.fromTrusted(
        bytesProcessed: 10,
        bytesReturned: 5,
        bytesScanned: 20,
      ),
    ),
  );
  final esRt = SelectObjectContentEventStreamXml.fromXml(
    rootOf(eventStream.toXml()),
  );
  expectEq(esRt.records?.payload, 'row1', 'SelectObjectContentEventStream');
  expectEq(esRt.stats?.details?.bytesScanned, 20, 'StatsEvent bytesScanned');

  final restore = RestoreRequest.fromTrusted(
    days: 5,
    description: 'audit',
    glacierJobParameters: GlacierJobParameters.fromTrusted(tier: 'Standard'),
    outputLocation: OutputLocation.fromTrusted(
      s3: S3Location.fromTrusted(
        accessControlList: Grant.fromTrusted(
          grantee: Grantee.fromTrusted(
            displayName: 'd',
            emailAddress: null,
            iD: 'i',
            type: 'CanonicalUser',
            uRI: null,
          ),
          permission: 'READ',
        ),
        bucketName: 'restore-bkt',
        cannedACL: 'private',
        encryption: Encryption.fromTrusted(
          encryptionType: 'AES256',
          kMSContext: null,
          kMSKeyId: null,
        ),
        prefix: 'out/',
        storageClass: 'STANDARD',
        tagging: Tagging.fromTrusted(
          tagSet: Tag.fromTrusted(key: 'k', value: 'v'),
        ),
        userMetadata: MetadataEntry.fromTrusted(name: 'n', value: 'v'),
      ),
    ),
    selectParameters: select,
    tier: 'Standard',
    type: 'SELECT',
  );
  expectEq(
    RestoreRequestXml.fromXml(rootOf(restore.toXml())).days,
    5,
    'RestoreRequest round-trip',
  );

  final cp = CommonPrefix.fromTrusted(prefix: 'sub/');
  expectEq(
    CommonPrefixXml.fromXml(rootOf(cp.toXml())).prefix,
    'sub/',
    'CommonPrefix round-trip',
  );
  final errModel = Error.fromTrusted(
    code: 'NoSuchKey',
    key: 'missing',
    message: 'Not found',
    versionId: 'v1',
  );
  expectEq(
    ErrorXml.fromXml(rootOf(errModel.toXml())).code,
    'NoSuchKey',
    'Error round-trip',
  );
  final s3Obj = S3Object.fromTrusted(
    eTag: 'e1',
    key: 'obj.txt',
    lastModified: DateTime.utc(2026, 3, 1),
    owner: Owner.fromTrusted(iD: 'o1', displayName: 'own'),
    size: 12,
    storageClass: 'STANDARD',
  );
  expectEq(
    S3ObjectXml.fromXml(rootOf(s3Obj.toXml())).key,
    'obj.txt',
    'S3Object direct models.dart round-trip',
  );

  // All 4 XML helper functions.
  final doc = xml.XmlDocument.parse(
    '<Root><Item>one</Item><Item>two</Item>'
    '<Events><Event>s3:ObjectCreated:Put</Event></Events>'
    '<QueueConfigurations><QueueConfiguration><Id>q1</Id></QueueConfiguration></QueueConfigurations>'
    '</Root>',
  ).rootElement;
  expectEq(getProp(doc, 'Missing'), null, 'getProp missing returns null');
  expectEq(getProp(doc, 'Item')?.innerText, 'one', 'getProp present');
  expectListEq(listFromXml(doc, 'Item', (e) => e?.innerText), [
    'one',
    'two',
  ], 'listFromXml');
  expectListEq(eventsFromXml(doc), ['s3:ObjectCreated:Put'], 'eventsFromXml');
  final cfgs = configurationsFromXml<String>(
    doc,
    'QueueConfiguration',
    (e) => getProp(e, 'Id')?.innerText ?? '',
    wrapperName: 'QueueConfigurations',
  );
  expectListEq(cfgs, ['q1'], 'configurationsFromXml');

  runner.pass(
    'REQ-10',
    'S3 models: select, restore, event streams, S3Object & XML helpers',
  );
}
