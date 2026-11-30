This page explains the *contract* that `zuraffa_minio` makes with the users of the abandoned `minio` package: every one of the 36 open upstream issues receives an explicit disposition, every reported bug is fixed behind a test that carries the issue number, and the public behavior of the client is preserved so that migrating is an import swap. It is the reference for *why* a given fix exists, *where* it lives, and *what guarantee* stops it from regressing — not a re-derivation of the request pipeline, the signature algorithm, or the parallel transfer internals, which have their own pages linked throughout.

## The Compatibility Contract

The fork is defined by three simultaneous promises, and they are in tension: the API must be **byte-for-byte the upstream API**, the public surface may **only grow**, and the observable **behavior must not drift** except where a bug made the old behavior unusable. The specification states these as first-class requirements — FR-1 pins the class, model, error and library names, NFR-3 forbids any change of meaning to an existing call, and NFR-4 keeps the package free of any dependency on the `zuraffa` framework so it stays as light as upstream.

| Guarantee | Requirement | What it forbids | Where it is enforced |
|---|---|---|---|
| **API identity** | FR-1, FR-2 | Renaming `Minio`, moving models into the default library, dropping `lib/io.dart` | `lib/minio.dart`, `lib/models.dart`, `lib/io.dart` |
| **Additive-only surface** | NFR-3 | Changing the meaning of an existing parameter; new parameters must be optional | Constructor and method signatures in `lib/src/minio.dart` |
| **Behavioral fidelity** | FR-20, FR-22 | Switching Amazon addressing to virtual-host style; exporting a model named `Object` | `getRequestUrl`, default-library export list |
| **Correctness where upstream was broken** | FR-5 – FR-8 | Crashing on a missing header, a null region, a padded XML body | `statObject`, `getRequestUrl`, `listBuckets` |
| **No framework coupling** | NFR-4 | Importing anything from the `zuraffa` framework | `pubspec.yaml` dependency set |

The subtle part is that "behavioral fidelity" and "correctness" pull in opposite directions, and the resolution is a rule: **preserve the wire format, fix the crash**. Amazon requests keep the upstream path-style layout so the bytes on the wire do not change, while a `null` region that used to throw now resolves to `us-east-1`. The next sections show how each of the 36 issues was routed through that rule.

Sources: [spec.md](specs/002-upstream-fork/spec.md#L145-L172), [spec.md](specs/002-upstream-fork/spec.md#L196-L203), [minio.dart](lib/minio.dart#L1-L8)

## Anatomy of the Issue Sweep

Every open issue was given exactly one of five dispositions, and the distribution is the clearest statement of what the fork actually did. **Fixed** means a real code defect was repaired; **Implemented** means a feature request was built; **Added** means an example or documentation artifact was contributed; **Stale** means upstream had already fixed it and the fork verifies the fix with a test; **Answered** means the report was a usage question, answered in writing.

```mermaid
flowchart TD
    A["36 open upstream issues"] --> B{"Triage each issue"}
    B -->|code defect| C["Fixed<br/>(7)"]
    B -->|feature request| D["Implemented<br/>(12)"]
    B -->|example / docs| E["Added<br/>(2)"]
    B -->|already fixed upstream| F["Stale<br/>(4)<br/>verified by a test"]
    B -->|usage question| G["Answered<br/>(11)"]
    C --> H["fix + regression test<br/>named with the issue number"]
    D --> H
    E --> H
    F --> H
    G --> I["maintainer comment<br/>on the issue"]
```

| Disposition | Count | Representative issues | Where the outcome lives |
|---|---|---|---|
| **Fixed** | 7 | #6, #24, #38, #43, #49, #108 (+ #68 docs) | `lib/src/minio.dart`, `lib/src/minio_poller.dart`, `lib/src/minio_client.dart` |
| **Implemented** | 12 | #112, #101, #99, #98, #94, #85, #80, #45, #35, #20, #12, #4 | `lib/src/minio.dart`, `lib/src/minio_parallel.dart`, `lib/src/minio_cancellation.dart` |
| **Added** | 2 | #102 (multipart example), #64 (web upload example) | `example/` |
| **Stale** | 4 | #106, #59, #41, #3 | verified by tests, no code change |
| **Answered** | 11 | #118, #104, #100, #93, #60, #58, #56, #47, #40, #37, #33 | issue comments only |

The full 36-row table, one disposition per issue, is the authoritative record; the fork treats it as a deliverable in its own right because an issue tracker full of silence is what made the package look dead. The specification even elevates "read the tracker and find the answer" to a user story with its own independent test: every issue carries a maintainer comment naming its disposition.

Sources: [spec.md](specs/002-upstream-fork/spec.md#L33-L76), [spec.md](specs/002-upstream-fork/spec.md#L130-L139), [README.md](README.md#L30-L70)

## The Six Reported Bugs and Their Fixes

Six of the seven **Fixed** dispositions are code defects reported by users; the seventh (#68) is a documentation cleanup. Each fix is small, surgical, and — critically — each is pinned by a regression test whose name carries the issue number. The table below is the map from *symptom* to *root cause* to *fix site*.

| Issue | Symptom reported | Root cause | Fix site |
|---|---|---|---|
| **#108** | `statObject` crashes | `content-length` / `last-modified` read with a bang operator | `statObject` builds a `StatObjectResult` with nullable fields |
| **#49** | `listBuckets` throws a cast error | whitespace text nodes between `<Bucket>` elements cast to `XmlElement` | `children.whereType<XmlElement>()` before mapping |
| **#43** | "Unexpected null value" on Amazon endpoints | `getRequestUrl` read `minio.region!` without a null check | `region ?? minio.region ?? 'us-east-1'` |
| **#38** | "the region is wrong; expecting 'us-east-1'" | unknown region fell back to the global endpoint | keep the regional host; retry once with the server-named region |
| **#24** | opaque crash on a negative size | an `assert` (debug-only) guarded the size | `ArgumentError.value` in `_calculatePartSize` |
| **#6** | notification listener dies with a `FormatException` | `json.decode` called on MinIO's XML payload | `parseNotificationRecords` understands JSON and XML |

The #108 fix is the clearest illustration of the "preserve behavior, fix the crash" rule: the `StatObjectResult` fields were already nullable, so the correct answer to a missing header is a `null` field, not an exception. The #38 fix is the clearest illustration of behavioral fidelity: the regional host is kept (so the request is addressed the way AWS expects) and the recovery is a single re-sign with the region the server names, remembered for the bucket.

Sources: [minio_regressions_test.dart](test/minio_regressions_test.dart#L16-L28), [minio.dart](lib/src/minio.dart#L1648-L1686), [minio.dart](lib/src/minio.dart#L856-L873), [minio_client.dart](lib/src/minio_client.dart#L310-L384), [minio.dart](lib/src/minio.dart#L376-L395), [minio_poller.dart](lib/src/minio_poller.dart#L94-L154)

## Four More Bugs Found Along the Way

Writing the regression tests surfaced four defects nobody had reported. They are documented separately in the README and the changelog precisely because they are *not* traceable to an issue number — they are the payoff of building the test harness. Two are XML-shape bugs (`listParts` and `listIncompleteUploads` read the wrong elements and therefore always reported an empty, untruncated page; `listParts` cast the document node to `XmlElement`, a `TypeError`), one is a signature bug (`listIncompleteUploads` sent the `uploads` parameter twice, breaking the signature of every request it made), and one is a robustness bug (`listIncompleteUploads` failed as a whole when a single upload could no longer be inspected).

| Bug | Category | Fix |
|---|---|---|
| `listIncompleteUploads` sent `uploads` twice | signature | send the parameter once |
| `listParts` / `listIncompleteUploads` read the wrong XML elements | XML shape | read `ListPartsResult` / `ListMultipartUploadsResult` correctly |
| `listParts` cast the document node to `XmlElement` | type error | parse from `rootElement` |
| `listIncompleteUploads` failed on one bad upload | robustness | isolate per-upload failures |

These four are covered by the `multipart listings` group in the regression suite, which feeds a realistic `ListPartsResult` and `ListMultipartUploadsResult` through the mock client and asserts the parsed parts and uploads.

Sources: [README.md](README.md#L321-L329), [CHANGELOG.md](CHANGELOG.md#L187-L193), [minio_regressions_test.dart](test/minio_regressions_test.dart#L310-L383)

## Regression Tests as the Traceability Spine

The mechanism that makes every claim on this page checkable is a single convention: **a fix without a test named after its issue is not a fix**. The regression suite opens with a doc comment that lists the issue-to-symptom mapping, and each `group` is labeled `upstream issue #NNN`. The tests use a `MockClient` from `package:http/testing.dart`, so they run with no server at all — the hermetic half of the suite — while the integration half talks to a real MinIO server and skips itself with an explicit reason when none answers.

```mermaid
flowchart LR
    subgraph Offline["Offline (always run)"]
        R["minio_regressions_test.dart<br/>mock client, issue-numbered"]
        P["minio_parallel_test.dart<br/>semaphore + range planner"]
        M["minio_models_test.dart<br/>XML shape round-trips"]
        G["generator_test.dart / readme_test.dart"]
    end
    subgraph Live["Live (skip without a server)"]
        I["integration groups<br/>real MinIO server"]
    end
    R --> C["dart test -j 2"]
    P --> C
    M --> C
    G --> C
    I --> C
```

The mock-client helper is deliberately tiny: it builds a `Minio` with fixed credentials and a `MockClient` handler, so a test can return any canned XML or HTTP response and assert on the parsed result or the outgoing request. The #38 test, for example, records every `http.Request` and asserts that the first is signed for `ap-northeast-1` and the retry for `us-east-1` — a behavioral assertion, not just a "does not throw" assertion. The full harness design, the server probe, and the skip mechanism are covered in [Hermetic Test Suite Architecture and MinIO Server Integration](19-hermetic-test-suite-architecture-and-minio-server-integration).

Sources: [minio_regressions_test.dart](test/minio_regressions_test.dart#L29-L43), [minio_regressions_test.dart](test/minio_regressions_test.dart#L175-L217), [helpers.dart](test/helpers.dart#L97-L123), [test.yml](.github/workflows/test.yml#L54-L64)

## Behavioral Compatibility Guarantees in Practice

The hardest guarantees are the ones that look like *non-changes*. A migration must be an import swap, which means several upstream quirks have to be reproduced faithfully even though they look like bugs. The table separates what must stay identical from what was deliberately corrected.

| Area | Preserved (must not change) | Corrected (was broken) |
|---|---|---|
| **Amazon addressing** | path-style default, so the wire request is unchanged (FR-20) | virtual-host style is now one setting away (`pathStyle: false`) |
| **Constructor** | `accessKey` / `secretKey` required again, as upstream (0.2.5) | 0.2.4's optional keys silently produced anonymous requests |
| **Default library** | models are *not* exported, as upstream (FR-22) | exporting them shadowed `dart:core`'s `Object` |
| **Notification XML** | legacy wrapper forms are still *read* (FR-21) | the *written* shape is now the one the server expects |
| **Region** | a configured region is used and regionalizes the host | a `null` region no longer throws (FR-8) |
| **Presigned URLs** | signature and URL always agree | `host` / `port` / `useSSL` overrides added (FR-10) |

Two of these deserve emphasis because they were themselves breaking changes in a *patch* release. The 0.2.5 constructor restoration is breaking for 0.2.4 users, and the README handles it by explaining the version arithmetic: `^0.2.4` resolves 0.2.5 and a `dart pub upgrade` moves you onto it, so pin `0.2.4` to stay on the old constructor or depend on `^0.2.5` to adopt the new one, with the next breaking change reserved for 0.3.0. The notification shape is the inverse case: the *reader* accepts both the server shape (configurations as direct children, one `<Event>` per event, destination as `<Queue>`) and the legacy wrapper shape, while the *writer* emits only the server shape, because a wrapper element is silently ignored by the server and the configuration is lost.

Sources: [README.md](README.md#L74-L86), [minio_models_test.dart](test/minio_models_test.dart#L63-L170), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L25-L49), [minio_models_generated.dart](lib/src/minio_models_generated.dart#L2876-L2948), [CHANGELOG.md](CHANGELOG.md#L44-L81)

## The Review-Hardening Loop

The compatibility contract was not finished at 0.2.0. The automated review of the fork's pull request found sixteen issues, which the specification turned into requirements FR-17 through FR-23, and the 0.2.x patch series is the visible record of that hardening. The timeline below shows how each release closed a class of defect while keeping the API additive.

```mermaid
flowchart LR
    A["0.2.0<br/>drop-in fork"] --> B["0.2.1<br/>presign resolves provider"]
    B --> C["0.2.2<br/>semaphore handover<br/>parallel part failure"]
    C --> D["0.2.3<br/>semaphore test<br/>(fails on 0.2.1/0.2.2)"]
    D --> E["0.2.4<br/>16 review findings<br/>FR-17..FR-23"]
    E --> F["0.2.5<br/>constructor restored<br/>notification shape<br/>bounded buffer"]
```

| Release | What it hardened | Requirement |
|---|---|---|
| **0.2.1** | presigned calls resolve the `credentialsProvider` before signing | #94 follow-through |
| **0.2.2** | semaphore hands the slot over instead of giving it back; parallel upload remembers a part's failure | concurrency correctness |
| **0.2.3** | a test that fails against the 0.2.1/0.2.2 semaphore | regression coverage |
| **0.2.4** | truncated download surfaces the error; zero chunk size rejected; `uploadPart` accepts `List<int>`; `close` only closes an owned client; path-style default; notification wrapper; models not exported; generator compiles | FR-17 – FR-23 |
| **0.2.5** | constructor restored; notification shape corrected; zero chunk size rejected before the network; bounded parallel-download buffer; host override kept | FR-18, FR-19, FR-20, FR-21 |

The 0.2.4 entry is the densest: it is where the review findings became code. FR-17 (a lost range must not look like a complete download) is implemented in `fetchInParallel`, which calls `controller.addError` and refuses to close the stream normally; FR-18 (zero chunk size) is rejected both in `getObject` and in `planRanges`; FR-19 (`uploadPart` accepts a plain byte list, and `close` only closes a client the instance created) is in `uploadPart` and `close`; FR-20 (path-style default) is in `getRequestUrl`; FR-21 (notification wrapper) is in the generated models; FR-22 (no model export) is in `lib/minio.dart`; FR-23 (generator and README compile) is guarded by `generator_test.dart` and `readme_test.dart`.

Sources: [CHANGELOG.md](CHANGELOG.md#L84-L137), [spec.md](specs/002-upstream-fork/spec.md#L174-L194), [minio_parallel.dart](lib/src/minio_parallel.dart#L119-L211), [minio.dart](lib/src/minio.dart#L325-L335), [minio.dart](lib/src/minio.dart#L590-L615), [generator_test.dart](test/generator_test.dart#L1-L45), [readme_test.dart](test/readme_test.dart#L1-L40)

## How the Contract Is Enforced

The guarantees are only real if something fails when they are violated, and the repository wires four independent gates. `dart analyze` must be clean and `dart format` must change nothing (NFR-2); the upstream test suite must pass unchanged plus the new tests (NFR-1); the README snippets are compiled as whole programs by `readme_test.dart` (FR-23); and the generator's header is asserted byte-for-byte against the committed model file by `generator_test.dart` (FR-23). The regression suite is the fifth gate, and it is the one that ties every fix back to an issue number.

| Gate | Command / artifact | What a violation means |
|---|---|---|
| **Static analysis** | `dart analyze` | a broken guarantee at compile time |
| **Formatting** | `dart format` | drift from the committed style |
| **Upstream parity** | upstream suite + new tests | a behavioral regression |
| **README fidelity** | `readme_test.dart` | the documented API no longer exists |
| **Generator fidelity** | `generator_test.dart` | the committed models drift from the generator |
| **Issue traceability** | `minio_regressions_test.dart` | a fix lost its issue-numbered test |

The CI workflow that runs these gates starts a real MinIO binary (the last release that ships one, since the open-source server is archived) and runs `dart test -j 2` against it, so the integration half of the suite is exercised on every push. The local emulation of that workflow and the monorepo versioning policy that ships the whole `zuraffa` family at one version are covered in [Local CI Workflow Emulation and Monorepo Versioning Policies](20-local-ci-workflow-emulation-and-monorepo-versioning-policies); the spec-driven process that produced the requirements is covered in [Spec-Driven Development and Fleet Agent Orchestration](21-spec-driven-development-and-fleet-agent-orchestration).

Sources: [spec.md](specs/002-upstream-fork/spec.md#L196-L214), [test.yml](.github/workflows/test.yml#L1-L65), [generator_test.dart](test/generator_test.dart#L1-L45), [readme_test.dart](test/readme_test.dart#L1-L40), [CHANGELOG.md](CHANGELOG.md#L37-L43)

## Where to Go Next

The remediation map on this page is the *index*; the pages it points to are the *detail*. To understand how a fixed request is actually signed and routed, read [AWS Signature V4, Payload Hashing, and Canonical Request Construction](6-aws-signature-v4-payload-hashing-and-canonical-request-construction) and [Request Pipeline, Bucket Region Caching, and AuthorizationHeaderMalformed Recovery](7-request-pipeline-bucket-region-caching-and-authorizationheadermalformed-recovery); for the addressing rules behind the path-style guarantee, read [Endpoint Resolution, Virtual-Host vs. Path-Style Addressing, and AWS Partitions](8-endpoint-resolution-virtual-host-vs-path-style-addressing-and-aws-partitions). The implemented features each have a dedicated page: [Streaming Multipart Uploads and Bounded Parallel Part Execution](10-streaming-multipart-uploads-and-bounded-parallel-part-execution), [Parallel Range Downloads: Sliding-Window Backpressure and Ordered Stream Reassembly](11-parallel-range-downloads-sliding-window-backpressure-and-ordered-stream-reassembly), [Presigned URLs, POST Policies, and Custom Host/Port Overrides](12-presigned-urls-post-policies-and-custom-host-port-overrides), [Dynamic Credential Providers and Temporary STS Token Refresh](13-dynamic-credential-providers-and-temporary-sts-token-refresh), [Request Cancellation, Client Lifecycle Cleanup, and Custom TLS Clients](14-request-cancellation-client-lifecycle-cleanup-and-custom-tls-clients), and [Bucket Event Notification Polling: Multi-Format Parsing and Replay Deduplication](15-bucket-event-notification-polling-multi-format-parsing-and-replay-deduplication). The model and generator guarantees are detailed in [S3 Domain Models and XML Serialization Helpers](16-s3-domain-models-and-xml-serialization-helpers) and [Automated S3 Model Generation from AWS API Documentation](17-automated-s3-model-generation-from-aws-api-documentation).