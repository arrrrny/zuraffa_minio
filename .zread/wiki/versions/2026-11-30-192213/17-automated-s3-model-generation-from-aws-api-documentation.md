The 126 S3 shapes in `minio_models_generated.dart` are not written by hand and not vendored from a schema file — they are **scraped from the live AWS API reference** by a single 529-line script, `util/generate_models.dart`. This page documents that script as an architectural artifact: what it treats as source of truth, how it turns HTML definition lists into Dart classes, where its type mapping is lossy, and how the fork's hand corrections to the notification models are reconciled with a generator that would otherwise overwrite them. The scope is the *production pipeline* for the model file; the shape and semantics of the models themselves belong to [S3 Domain Models and XML Serialization Helpers](16-s3-domain-models-and-xml-serialization-helpers).

Sources: [generate_models.dart](util/generate_models.dart#L1-L16), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L1-L80)

## The Generator's Position in the Build

The generator is a **standalone script, not a build step**. Nothing in `.github/workflows/lint.yml` or `.github/workflows/test.yml` invokes it, and `util/` sits outside `lib/`, so it is neither shipped to consumers nor executed during CI. It is run manually from the repository root, and it writes to a hard-coded relative path — meaning the working directory is part of its contract. What CI *does* enforce is weaker but crucial: `test/generator_test.dart` asserts that the committed file still begins with the generator's `header` constant, so the two cannot silently drift apart between regenerations.

```mermaid
flowchart LR
    A["AWS docs<br/>API_Types_Amazon_Simple_Storage_Service.html"] -->|http.get| B["getAllModelUrls()<br/>.listitem a"]
    B -->|List&lt;String&gt; urls| C["Future.wait<br/>urls.map(getModel)"]
    C -->|per page| D["parseField()<br/>dt + dd"]
    D --> E["parseType()<br/>regex + typeMap"]
    E --> F["generateModel()<br/>String buffer"]
    G["const header<br/>helpers"] --> H["'$header\n${models.join()}'"]
    F --> H
    H -->|writeAsString| I["lib/src/minio_models_generated.dart"]
    I -->|startsWith(header)| J["test/generator_test.dart"]
```

Sources: [generate_models.dart](util/generate_models.dart#L115-L138), [generate_models.dart](util/generate_models.dart#L32-L34), [generator_test.dart](test/generator_test.dart#L117-L126), [test.yml](.github/workflows/test.yml#L1-L60)

## Harvesting the Model Index

Discovery is a two-stage scrape against a fixed base URL, `https://docs.aws.amazon.com/AmazonS3/latest/API`. The first stage fetches `API_Types_Amazon_Simple_Storage_Service.html` and selects every anchor inside a `.listitem` element, then strips the leading two characters of each `href` with `substring(2)` — the docs emit `./API_...` relative links — and re-prefixes them with the base URL. The result is a flat `List<String>` of per-type pages, with no filtering, deduplication, or allow-list: **whatever AWS documents today becomes a model**, which is precisely the property the changelog calls out when it says regenerating "adds whatever AWS documents today."

The second stage fans out with `Future.wait(urls.map(getModel))`, so all pages are fetched concurrently and the output order follows the index order. Each `getModel` extracts three things from the page: the model name from the `h1` text, the description from the first `p` inside `#main-col-body` with all whitespace runs collapsed to single spaces, and the field list from every `dt` element paired with its `nextElementSibling` as the definition body. Progress is reported with bare `print` calls (`Getting Index.`, `Getting: $url.`) rather than a logging framework, consistent with a script that is run interactively.

Sources: [generate_models.dart](util/generate_models.dart#L126-L159)

## Field Extraction and the Type Mapping Table

`parseField` reads the description from the `p` inside the `dd`, detects requiredness with a substring test for `Required: Yes`, and delegates typing to `parseType`. That function is the single point where AWS's prose type vocabulary is translated into Dart, and it is deliberately narrow:

| AWS documentation text | Dart type | Mechanism |
|---|---|---|
| `Type: String data type` | `String` | `typeMap` lookup |
| `Type: Integer data type` / `Long` | `int` | `typeMap` lookup |
| `Type: Timestamp data type` | `DateTime` | `typeMap` lookup |
| `Type: Boolean data type` | `bool` | `typeMap` lookup |
| `Type: Array of ... data type` | `List<T>` | capture group 1 sets `isArray` |
| `Type: <Name> data type` (non-scalar) | `<Name>` | group 3 sets `isObject`, name kept verbatim |
| `Type: Base64-encoded binary data object` | `String` | special-cased before the regex |
| anything else | `String` | regex miss → stderr warning, string fallback |

Two design decisions in that table carry disproportionate weight. First, the **base64 case is handled before the regex**, because "Base64-encoded binary data object" does not match the `Type: (Array of |)(\w+)( data type|)` pattern at all and would otherwise fall through to the warning path. Second, the **fallback is a warning, not an exception**: the comment states the reasoning explicitly — the generator "must not stop at the first field it does not understand: the models that follow would be missing from the file." A generator that threw on an unrecognized type would produce a truncated 5,521-line file and no signal beyond a stack trace; this one degrades one field to `String` and keeps going.

One field-level override sits outside `parseType`: `parseField` special-cases `Events` by name, replacing whatever the documentation says with a `List<String>` of non-object items, because the AWS docs do not describe the notification events as a list even though the wire format is one `<Event>` element per event.

Sources: [generate_models.dart](util/generate_models.dart#L465-L528)

## Emission: One Template, Two Directions

`generateModel` emits a fixed skeleton — doc comment, positional constructor, `fromXml(XmlElement? xml)`, `toXml()`, then one nullable mutable field per entry — and delegates the per-field read and write expressions to `readValue` and `_writeField`. Both are dispatch functions over the same type metadata, and the symmetry between them is the reason round-tripping works at all.

| Field shape | Read expression | Write expression |
|---|---|---|
| `String` | `getProp(xml, 'X')?.text` | `builder.element('X', nest: name)` |
| `int` | `int.tryParse(getProp(xml, 'X')?.text ?? '')` | `nest: name!.toString()` |
| `bool` | `...?.text.toUpperCase() == 'TRUE'` | `nest: name! ? 'TRUE' : 'FALSE'` |
| `DateTime` | `DateTime.tryParse(... ?? '')` | `nest: name!.toIso8601String()` |
| Nested object | `Model.fromXml(getProp(xml, 'X'))` | `nest: (name!.toXml() as XmlDocument).rootElement.children` |
| Array of objects | `listFromXml<Model>(getProp(xml, 'X'), 'Item', Model.fromXml)` | wrapper element, one child per item |
| Array of strings | `listFromXml<String>(getProp(xml, 'X'), 'X', (i) => i?.text ?? '')` | wrapper element, one child per item |

The nested-object row is the one that looks wrong and is not: `XmlBuilder.element` cannot accept a whole `XmlDocument` as content, so a child model is spliced in by casting to `XmlDocument` and passing `.rootElement.children`. Every write is additionally guarded by a null check, so a half-filled model emits no empty elements into a request body — the property the script's own doc comment claims for it.

Array item naming is inferred, not documented. AWS names the item *type* but not the wrapper's child element, so `itemElementName` singularizes the field name (`Objects` → `Object`) via `singularElementName`, which handles the `ies` → `y` plural before the plain trailing-`s` case, then maps the result through the wire-name override table.

Sources: [generate_models.dart](util/generate_models.dart#L167-L205), [generate_models.dart](util/generate_models.dart#L207-L275), [generate_models.dart](util/generate_models.dart#L277-L411)

## The Header as a Versioning Anchor

The generator prepends a `const String header` to every run: an `ignore_for_file` directive, the `xml` import, and four shared helpers — `getProp`, `listFromXml`, `eventsFromXml`, and `configurationsFromXml`. These are emitted as *text*, not imported from the library, which means the generated file is self-contained and the helpers are duplicated by construction. The script's comment names the consequence and its guard in the same breath: the header "is the beginning of the committed file as well, so the two cannot drift apart: `test/generator_test.dart` checks it."

The helper semantics are worth internalizing because every one of the 126 models depends on them. `getProp` returns `null` for a missing child instead of throwing, which is what makes the whole model layer tolerant of partial documents. `listFromXml` returns `null` for a null element but an empty list for an element with no matching children — a distinction that matters when distinguishing "absent" from "present but empty." `eventsFromXml` and `configurationsFromXml` exist only to serve the fork's notification corrections and are documented below.

Sources: [generate_models.dart](util/generate_models.dart#L24-L113), [generator_test.dart](test/generator_test.dart#L117-L126)

## Fork Corrections: Notification Configurations and Wire-Name Overrides

The committed file is explicitly **not** the generator's output alone. The script's library doc comment states that it "is the file of the upstream package with the changes of this fork, and the generator writes the models of the documentation." Two categories of divergence are handled in-band by the generator, and at least one is not.

The in-band corrections concern the notification configuration, where the API's document shape and its wire shape disagree. Three predicates and one table encode the fork's knowledge. `isNotificationConfigurationList` matches any array-of-object field whose name ends in `Configurations`; for those, `configurationsFromXml` reads the items as **direct children** of `<NotificationConfiguration>` and `toXml` writes them that way, with the wrapper name retained only as a read-side fallback so documents from an older version of the package are not lost. `isEventList` matches the `Events` field and routes both directions through `eventsFromXml` and a one-`<Event>`-per-event write. The `elementNames` map renames four properties on the wire: `QueueArn` → `Queue`, `TopicArn` → `Topic`, `LambdaFunctionArn` → `CloudFunction`, and `LambdaFunctionConfiguration` → `CloudFunctionConfiguration`. Reads consult the wire name first and fall back to the property name; writes always use the wire name.

The rationale is recorded in the changelog and the spec: the upstream package parsed the wrapper element itself, so "every field of a configuration came back empty," and a wrapper element is "ignored by the server," silently losing the configuration. The generator's comment on that branch is blunt about the failure mode.

```mermaid
flowchart TD
    A["field"] --> B{"isArray && isObject<br/>&& name ends<br/>'Configurations'?"}
    B -->|yes| C["configurationsFromXml<br/>direct children<br/>+ wrapper fallback"]
    B -->|no| D{"name == 'Events'<br/>&& isArray?"}
    D -->|yes| E["eventsFromXml<br/>one &lt;Event&gt; per event"]
    D -->|no| F{"isArray?"}
    F -->|object| G["listFromXml&lt;Model&gt;"]
    F -->|scalar| H["listFromXml&lt;String&gt;"]
    F -->|no| I{"type name"}
    I -->|String/int/bool/DateTime| J["scalar read"]
    I -->|other| K["Model.fromXml"]
    C --> L["elementNames override<br/>on write"]
    E --> L
    G --> L
    H --> L
    J --> L
    K --> L
```

Sources: [generate_models.dart](util/generate_models.dart#L6-L15), [generate_models.dart](util/generate_models.dart#L372-L425), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L2876-L2948), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L3713-L3763), [CHANGELOG.md](CHANGELOG.md#L73-L75), [spec.md](specs/002-upstream-fork/spec.md#L188-L193)

The out-of-band corrections are the ones a regeneration will erase. `ObjectIdentifier` in the committed file writes a `<Object>` element and returns `XmlElement` from `toXml`, whereas `generateModel` would emit `builder.element('ObjectIdentifier', ...)` returning `XmlNode`. The changelog is explicit that "the committed file carries the corrections of the notification models by hand; the generator says so," which makes regeneration a **manual merge**, not a mechanical refresh. The practical protocol is therefore: regenerate, diff, re-apply the hand corrections, and rely on the header test plus `dart analyze` to confirm nothing structural broke.

Sources: [minio_models_generated.dart](lib/src/minio_models_generated.dart#L3128-L3156), [generate_models.dart](util/generate_models.dart#L185-L193), [CHANGELOG.md](CHANGELOG.md#L108-L110)

## Verification Without a Network

`test/generator_test.dart` is the generator's entire test surface, and it is hermetic: it never touches AWS. Instead it constructs `FieldSpec` and `TypeSpec` objects by hand through a local `_field` helper and asserts on the emitted source text. The first test writes a `Sample` model plus stub declarations for the two referenced models into `test/.generated_check/sample.dart`, prepends the real `header`, and runs `dart run` on it via `Process.runSync`, asserting exit code 0 — a genuine compile check of the template rather than a string comparison. The second pins the nullable shape: `String? name;`, `if (name != null) {`, `int.tryParse(getProp(xml, 'Count')?.text ?? '')`, and the nested-model splice. The third is the header-drift guard described above. A fourth group covers the notification corrections in both directions, asserting the presence of `eventsFromXml(xml)`, `builder.element('Event', nest: event)`, `configurationsFromXml<QueueConfiguration>`, and the *absence* of `builder.element('QueueConfigurations'`.

| Test | Technique | Guards against |
|---|---|---|
| writes code that compiles | writes a temp file, `dart run`, asserts exit 0 | template emitting invalid Dart |
| nullable shape of the models | substring assertions on emitted source | regressions in null-safety or coercion |
| committed file starts with header | `startsWith(header)` on the real file | helper drift between script and committed file |
| notification configuration | substring assertions, positive and negative | wrapper elements reappearing on the write path |

Sources: [generator_test.dart](test/generator_test.dart#L1-L167)

## Archaeology: Parsed But Unused

Three pieces of the metadata model are computed and then never read during emission, which is the kind of residue that survives because removing it changes nothing observable. `FieldSpec.isRequired` is populated from the `Required: Yes` substring test but `generateModel` emits every field as nullable regardless — the generator deliberately discards AWS's requiredness information, consistent with the tolerant-parsing stance. `FieldSpec.source` stores the raw `dd` text and is never consulted. `TypeSpec.dartName` is computed in `parseType` and set in the test helper, but emission reads `TypeSpec.declaredType`, which recomputes the same string from `isArray` and `name`. None of these are bugs; they are evidence that the script was written against an earlier, richer template and simplified in place.

Sources: [generate_models.dart](util/generate_models.dart#L427-L459), [generate_models.dart](util/generate_models.dart#L471-L489), [generate_models.dart](util/generate_models.dart#L492-L528)

## Operating the Generator

Run it from the repository root so the relative output path resolves, then verify with the same gates CI uses. The `html` package it depends on for parsing is a **dev-dependency**, which is correct for a tool that never ships; `http` and `xml` are regular dependencies because the client itself uses them.

| Step | Command | Expected signal |
|---|---|---|
| Regenerate | `dart run util/generate_models.dart` | `Getting Index.` then one `Getting:` line per type page |
| Type-mapping warnings | read stderr | `unknown type "..." - read as a string` per unrecognized field |
| Static analysis | `dart analyze` | clean |
| Formatting | `dart format --output=none --set-exit-if-changed .` | no changes |
| Generator tests | `dart test test/generator_test.dart` | 4 passing groups, including the compile check |
| Full suite | `dart test -j 2` | requires a MinIO server; see [Hermetic Test Suite Architecture and MinIO Server Integration](19-hermetic-test-suite-architecture-and-minio-server-integration) |

Sources: [generate_models.dart](util/generate_models.dart#L115-L138), [generate_models.dart](util/generate_models.dart#L507-L514), [pubspec.yaml](pubspec.yaml#L15-L35), [lint.yml](.github/workflows/lint.yml#L1-L30), [AGENTS.md](AGENTS.md#L230-L234)

## Next Steps

The models this pipeline produces are consumed by the client facade and the helper layer; continue to [S3 Domain Models and XML Serialization Helpers](16-s3-domain-models-and-xml-serialization-helpers) for the shape and parsing conventions of the generated tier, then [Input Validation, Metadata Normalization, and Stream Chunking Utilities](18-input-validation-metadata-normalization-and-stream-chunking-utilities) for the surrounding helper layer. For the notification shapes in motion — the reason the fork's corrections exist — see [Bucket Event Notification Polling: Multi-Format Parsing and Replay Deduplication](15-bucket-event-notification-polling-multi-format-parsing-and-replay-deduplication). For the contract that governs this work, see [Spec-Driven Development and Fleet Agent Orchestration](21-spec-driven-development-and-fleet-agent-orchestration) and [Upstream Issue Remediation and Behavioral Compatibility Guarantees](22-upstream-issue-remediation-and-behavioral-compatibility-guarantees).