The S3 wire protocol speaks XML, but application code should not. This page documents the layer that stands between the two: **126 generated AWS S3 shapes** in `minio_models_generated.dart`, a small set of **hand-written client-facing result types** in `minio_models.dart`, and the **tolerant parsing conventions** that let one model read documents written by AWS, by MinIO, and by older versions of this package. The scope is the model layer itself — how types are shaped, how they parse and emit XML, and where the client calls into them. How those models are produced from AWS documentation belongs to [Automated S3 Model Generation from AWS API Documentation](17-automated-s3-model-generation-from-aws-api-documentation); how errors and validation helpers are built belongs to [Input Validation, Metadata Normalization, and Stream Chunking Utilities](18-input-validation-metadata-normalization-and-stream-chunking-utilities).

Sources: [models.dart](lib/models.dart#L1-L3), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L1-L80)

## Two Libraries, One Model Surface

The models live behind their own library, `package:zuraffa_minio/models.dart`, which re-exports exactly two files: the generated shapes and the hand-written helpers. They are deliberately **not** re-exported from the default entry point, and the reason is a name collision rather than layering taste — one of the generated classes is called `Object`, and exporting it would shadow `dart:core`'s `Object` in every file that imports the client. Consumers therefore opt in with a second import, exactly as they did with the upstream `minio` package.

```mermaid
flowchart TD
    A["package:zuraffa_minio/models.dart"] --> B["minio_models_generated.dart<br/>126 AWS S3 shapes"]
    A --> C["minio_models.dart<br/>client-facing results + builders"]
    D["package:zuraffa_minio/minio.dart<br/>(default entry)"] -.->|does NOT export| A
    D --> E["Minio client facade"]
    E -->|imports| C
    C -->|imports| B
    F["minio_errors.dart / minio_uploader.dart"] -->|imports| A
```

Sources: [models.dart](lib/models.dart#L1-L3), [zuraffa_minio.dart](lib/zuraffa_minio.dart#L17-L25), [minio.dart](lib/src/minio.dart#L15-L15)

## Three Tiers of Types

The model layer is not homogeneous. Reading it as one undifferentiated pile of classes is the fastest way to misjudge what is nullable, what is generated, and what may be edited by hand. Three tiers coexist, and only the first is machine-produced.

| Tier | Location | Examples | Mutability | Edited by hand |
|---|---|---|---|---|
| Generated AWS shapes | `minio_models_generated.dart` | `Object`, `Bucket`, `LifecycleRule`, `NotificationConfiguration`, `Error` | All fields nullable and mutable | No — regenerated |
| Client-facing outputs | `minio_models.dart` | `ListObjectsOutput`, `ListPartsOutput`, `ListMultipartUploadsOutput`, `StatObjectResult`, `ListObjectsResult` | Mixed; `ListObjectsResult` is final | Yes |
| Builders and value objects | `minio_models.dart` | `PostPolicy`, `CopyConditions`, `CompleteMultipartUpload`, `IncompleteUpload` | Mutable by intent | Yes |

The generated tier is a **superset** of what the client actually uses: lifecycle, replication, analytics, and inventory shapes exist and round-trip correctly, but the facade exposes no `getBucketLifecycle`-style call, so they are reachable only if you construct and serialize them yourself. The client-facing tier exists because the raw AWS shapes are awkward to consume — `ListObjectsOutput` splits a listing page into `contents`, `commonPrefixes`, `isTruncated`, and `nextMarker`, while `ListObjectsResult` flattens that into the two lists a caller actually wants, `objects` and `prefixes`.

Sources: [minio_models.dart](lib/src/minio_models.dart#L8-L94), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L3045-L3125), [minio.dart](lib/src/minio.dart#L877-L905)

## The Generated Model Contract

Every generated class follows one template with no exceptions: a positional constructor, a generative `fromXml(XmlElement? xml)` constructor, an `toXml()` method, and the AWS documentation text preserved as doc comments on each field. `AbortIncompleteMultipartUpload` is representative — one nullable `int` field, read with `int.tryParse`, written only when non-null.

```dart
AbortIncompleteMultipartUpload.fromXml(XmlElement? xml) {
  daysAfterInitiation = int.tryParse(
    getProp(xml, 'DaysAfterInitiation')?.text ?? '',
  );
}
```

Two properties of this template carry the weight. First, **the constructor parameter is `XmlElement?`, not `XmlElement`**: a model may be built from an element that is not there, and the parse yields an object whose fields are all null rather than throwing. Second, **every scalar read goes through `getProp`**, a null-safe `findElements(...).first` that returns `null` for a missing child instead of throwing a state error. The consequence is that a partial or unexpected document degrades into null fields, which is the behaviour the S3 ecosystem requires given how much servers differ.

Type coercion is uniform and worth memorising, because it determines what an absent element becomes:

| AWS type | Dart type | Read | Absent element yields |
|---|---|---|---|
| String | `String?` | `getProp(xml, 'X')?.text` | `null` |
| Integer | `int?` | `int.tryParse(... ?? '')` | `null` |
| Boolean | `bool?` | `getProp(...)?.text.toUpperCase() == 'TRUE'` | `false` |
| Timestamp | `DateTime?` | `DateTime.tryParse(...)` (ISO 8601) | `null` |
| Nested structure | `Model?` | `Model.fromXml(getProp(xml, 'X'))` | all-null instance |

The boolean row is the one to watch: because the comparison is against `'TRUE'`, a missing element produces `false` rather than `null`, so `bool?` fields are effectively non-null after parsing even though the type is nullable.

Sources: [minio_models_generated.dart](lib/src/minio_models_generated.dart#L5-L23), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L83-L110), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L2249-L2293)

## XML Emission: One Builder, Two Return Shapes

Serialization is always `XmlBuilder` plus `buildDocument()`, with each field emitted inside an `if (field != null)` guard so that absent values produce absent elements rather than empty ones. Nested structures are **spliced**, not re-nested: the child model builds its own document and the parent inserts `rootElement.children` into the wrapper element it creates. `AccessControlPolicy` shows both the wrapper and the splice for its `Grants` and `Owner` children.

The subtlety that trips up first-time readers is that `toXml()` has two return conventions, and which one a class uses is determined by whether the class is a document root or a repeated item:

| Convention | Returns | Used by | Why |
|---|---|---|---|
| Document | `buildDocument()` (`XmlNode`) | `Object`, `Owner`, `Grant`, `Part`, `NotificationConfiguration`, `Delete` | The model is a root element |
| Bare element | `buildDocument().rootElement` (`XmlElement`) | `CompletedPart`, `ObjectIdentifier` | The model is repeated inside a wrapper |

`CompletedPart.toXml()` returns the bare `<Part>` element because `CompleteMultipartUpload` maps over the parts and nests each one directly; `ObjectIdentifier.toXml()` returns a bare `<Object>` because `Delete` iterates its object list and nests each element's children under a fresh `<Object>` wrapper. Mixing the two conventions produces an extra document node in the payload, which S3 rejects.

Sources: [minio_models_generated.dart](lib/src/minio_models_generated.dart#L138-L175), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L635-L666), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L3128-L3156), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L1098-L1126)

## How Lists Are Modelled — and Why It Looks Wrong

AWS documentation describes many list shapes as a wrapper element containing repeated items (`<Grants><Grant>…</Grant></Grants>`). The generator maps that shape onto a **single nullable field of the item type**, not a `List`, and compensates at serialization time by splicing the item's children into the wrapper. So `AccessControlPolicy.grants` is a `Grant?`, `CompletedMultipartUpload.parts` is a `CompletedPart?`, and `LifecycleConfiguration.rules` is a `Rule?`. This is faithful to the documentation's structure and lossy in practice: only the first item of a multi-item wrapper survives a parse, and only one item is ever written.

A minority of shapes are modelled as real lists because the wire format genuinely repeats elements at the top level. `NotificationConfiguration` is the canonical case, holding `List<LambdaFunctionConfiguration>?`, `List<QueueConfiguration>?`, and `List<TopicConfiguration>?`.

| Aspect | Singular wrapper field | True `List<T>` field |
|---|---|---|
| Wire shape | `<Xxxs><Xxx>…</Xxx></Xxxs>` | repeated `<Xxx>` under the parent |
| Examples | `grants`, `parts`, `rules`, `tagSet` | notification configurations, `Delete.objects` |
| Parse helper | `Model.fromXml(getProp(xml, 'Xxxs'))` | `listFromXml` / `configurationsFromXml` |
| Emit | splice `rootElement.children` into wrapper | loop and emit one element per item |
| Multi-item fidelity | First item only | Full |

Three helpers in the generated header cover the list cases, and all three are null-tolerant and return `null` for an absent wrapper so that "not sent" stays distinguishable from "sent empty":

- `listFromXml<T>(xml, itemName, parse)` — the plain repeated-item case.
- `eventsFromXml(xml)` — reads one `<Event>` per event, and additionally accepts a single `<Events>` wrapper whose text holds the event, for compatibility with documents this package once wrote.
- `configurationsFromXml<T>(xml, elementName, parse, wrapperName:, wrapperItemName:)` — reads configurations as direct children first, then falls back to a named wrapper.

Sources: [minio_models_generated.dart](lib/src/minio_models_generated.dart#L11-L80), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L607-L633), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L2876-L2949), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L5214-L5240)

## Tolerant Parsing as a Compatibility Strategy

The generated file is the upstream file plus this fork's corrections, and the corrections share a single philosophy: **read what the server sends, and also read what older versions of this package wrote**. Three concrete instances define the pattern.

The first is a plain bug in element naming. `ListPartsOutput` and `ListMultipartUploadsOutput`, both hand-written, previously read an `IsLatest` element that no S3 server sends and looked for parts inside `Upload` elements; the effect was that `listParts` always reported a single empty page and incomplete-upload listings never advanced past the first page. Both now read `IsTruncated` and `Part` / `Upload` respectively.

The second is dual element naming inside generated models. A notification destination is read as `Queue` or `QueueArn`, `Topic` or `TopicArn`, `CloudFunction` or `LambdaFunctionArn`, while serialization always writes the short server-side name:

```dart
queueArn = getProp(xml, 'Queue')?.text ?? getProp(xml, 'QueueArn')?.text;
```

The third is the round-trip guarantee: whatever a model parses, `toXml()` writes in the shape a server expects — configurations as direct children rather than wrapped, one `<Event>` per event rather than an `<Events>` block, `<Queue>` rather than `<QueueConfigurations>` — and parsing that output again yields the same values. The test suite asserts this in both directions, including that a configuration is not emitted twice.

```mermaid
flowchart LR
    A["Server XML<br/>(canonical shape)"] -->|fromXml| B["Model instance"]
    C["Legacy XML<br/>(wrapper + Events + *Arn)"] -->|fromXml, fallback| B
    B -->|toXml| D["Canonical XML<br/>(what the server expects)"]
    D -->|fromXml again| E["Equal model"]
```

Sources: [minio_models.dart](lib/src/minio_models.dart#L53-L87), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L3713-L3722), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L2161-L2173), [minio_models_test.dart](test/minio_models_test.dart#L63-L206)

## Where Models Meet the Wire

Models are never parsed in a vacuum; each one has a call site in the facade that decides whether the response is a document root, a repeated element, or a bare header. This table is the practical map from an operation to its model and parse site.

| Operation | Model | Parse / emit site |
|---|---|---|
| `listObjects` / `listObjectsV2` | `Object`, `CommonPrefix` → `ListObjectsOutput` → `ListObjectsResult` | `findAllElements('Contents')` in the query method |
| `listParts` | `Part` via `ListPartsOutput` | `ListPartsOutput.fromXml(node.rootElement)` |
| `listIncompleteUploads` | `MultipartUpload` via `ListMultipartUploadsOutput`, wrapped in `IncompleteUpload` | `ListMultipartUploadsOutput.fromXml(node.rootElement)` |
| `completeMultipartUpload` | `CompleteMultipartUpload` → `List<CompletedPart>` | `toXml().toString()` as payload; `Error` read from the body |
| `removeObjects` | `Delete` + `ObjectIdentifier` | `toXml().toString()` as payload, batched by 1000 |
| `getBucketNotification` / `setBucketNotification` | `NotificationConfiguration` | `fromXml` / `toXml().toString()` |
| `getObjectACL` | `AccessControlPolicy` | `findElements('AccessControlPolicy').first` |
| `copyObject` | `CopyObjectResult`, `CopyConditions` | `fromXml(node.rootElement)`, then ETag unquoted |
| `statObject` | `StatObjectResult` | No XML — headers only, via `trimDoubleQuote` and `parseRfc7231Time` |

Note the asymmetry: `statObject` builds `StatObjectResult` entirely from headers and treats a missing `content-length` or `last-modified` as null, while the listing operations parse bodies. `getNodeProp` in `utils.dart` is a near-duplicate of the generated `getProp` that the facade uses for the two listing queries — a small redundancy that exists because the generated header cannot be imported privately without pulling in the whole model file.

Sources: [minio.dart](lib/src/minio.dart#L397-L430), [minio.dart](lib/src/minio.dart#L924-L967), [minio.dart](lib/src/minio.dart#L1096-L1119), [minio.dart](lib/src/minio.dart#L1529-L1550), [minio.dart](lib/src/minio.dart#L1627-L1687), [utils.dart](lib/src/utils.dart#L36-L39)

## Errors Are Models Too

`Error` is a generated model like any other, and it is the one the client parses most often. `validate` and `validateStreamed` in the helper layer parse a non-2xx body into `Error` and rethrow it as `MinioS3Error`, carrying the parsed model and the response along. Two defensive branches matter: an empty body, or a body that does not start with `<?xml`, falls back to a synthetic `Error` built from the HTTP reason phrase, so a proxy's HTML error page cannot turn into an XML parse exception. `completeMultipartUpload` repeats the pattern inline, because S3 can return HTTP 200 with an `<Error>` body.

Sources: [minio_models_generated.dart](lib/src/minio_models_generated.dart#L1460-L1490), [minio_helpers.dart](lib/src/minio_helpers.dart#L216-L262), [minio.dart](lib/src/minio.dart#L418-L425)

## Working With the Models

A few rules follow directly from the contract above and prevent the common mistakes. Treat every generated field as nullable and test it before dereferencing; the `!` operators in the listing loops (`resp.isTruncated!`, `e.prefix!`) are safe only because the query method guarantees those elements exist. Prefer the hand-written result types at API boundaries — `ListObjectsResult` over `ListObjectsOutput` — since they are final and stable while the generated shapes are regenerated. When you need a list that the generator models as a singular wrapper, build the wrapper yourself or use the true-list models, because multi-item fidelity is not there. And remember the `Object` shadowing rule: import `models.dart` explicitly, never rely on the default entry point to provide it.

Sources: [minio_models.dart](lib/src/minio_models.dart#L8-L35), [zuraffa_minio.dart](lib/zuraffa_minio.dart#L17-L25), [minio.dart](lib/src/minio.dart#L890-L902)

## Verification and Next Steps

The model layer is verified without a server. `minio_models_test.dart` parses literal XML strings to cover the optional-element cases (an expiration with days has no date, and vice versa), both notification shapes, the canonical output shape, and the round trip. `generator_test.dart` pins the generated file's header to the generator's own header constant, so the helpers cannot drift from the code that emits them.

Sources: [minio_models_test.dart](test/minio_models_test.dart#L21-L61), [generator_test.dart](test/generator_test.dart#L117-L125), [generate_models.dart](util/generate_models.dart#L32-L34)

From here, continue to [Automated S3 Model Generation from AWS API Documentation](17-automated-s3-model-generation-from-aws-api-documentation) for how the 126 shapes are produced, then [Input Validation, Metadata Normalization, and Stream Chunking Utilities](18-input-validation-metadata-normalization-and-stream-chunking-utilities) for the helper layer that surrounds them. For the request path that consumes these models, see [Request Pipeline, Bucket Region Caching, and AuthorizationHeaderMalformed Recovery](7-request-pipeline-bucket-region-caching-and-authorizationheadermalformed-recovery); for the notification shapes in motion, see [Bucket Event Notification Polling: Multi-Format Parsing and Replay Deduplication](15-bucket-event-notification-polling-multi-format-parsing-and-replay-deduplication).