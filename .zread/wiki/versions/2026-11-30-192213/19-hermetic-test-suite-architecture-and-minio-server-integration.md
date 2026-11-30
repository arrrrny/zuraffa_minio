The test suite of `zuraffa_minio` is built on a single architectural premise: **no test may depend on a server that the suite does not control**. Upstream pointed the suite at the public `play.min.io` demo instance with shared demo credentials; that instance now refuses writes with "Access denied. No license is installed." and its certificate does not even cover the hostname upstream used, so every request died on the TLS hostname check before reaching an assertion. The fork replaced that dependency with a three-tier isolation model in which each test file declares, by the imports it chooses, exactly how much of the world it needs — nothing, a mocked HTTP transport, or a loopback MinIO server that CI starts from a pinned binary. When the server is absent the integration tier **skips rather than fails**, which keeps `dart test` green on a laptop while still exercising the full protocol surface in CI.

Sources: [helpers.dart](test/helpers.dart#L7-L24), [test.yml](.github/workflows/test.yml#L16-L20)

## Three Tiers of Isolation

The decisive design property is that isolation is expressed through **import shadowing rather than tags or configuration files**. There is no `dart_test.yaml` in the repository and no `@Tags` annotation anywhere in the suite; a test file's tier is legible from its first ten lines. Files that need nothing import `package:test/test.dart` plainly. Files that need the live server import it with `hide setUpAll, tearDownAll, test` and then import `helpers.dart`, whose local declarations take precedence over the hidden package ones. Files that need neither a socket nor a server but do want the shared client factory hide only the three lifecycle names, keeping the package's `test`.

| Tier | Needs | Files | Registration |
|---|---|---|---|
| **A — Pure unit** | Nothing but the Dart VM | `minio_helpers_test.dart`, `minio_models_test.dart`, `utils_test.dart`, `minio_parallel_test.dart`, `generator_test.dart`, `readme_test.dart` | `package:test` directly |
| **B — Mocked transport** | No socket; a fake `http.Client` | `minio_regressions_test.dart` (mock groups), `minio_presigned_url_test.dart`, parts of `minio_features_test.dart` | `package:test` directly |
| **C — Live server** | A reachable MinIO on loopback | `minio_test.dart`, `minio_stream_test.dart`, most of `minio_features_test.dart`, the `integration` group of the regressions | `helpers.dart` wrappers, auto-skipped |

```mermaid
flowchart TD
    A["test file"] --> B{"opens a socket?"}
    B -- "no" --> C{"needs the client factory?"}
    C -- "no" --> D["Tier A: package:test as-is"]
    C -- "yes" --> E["Tier B: hide setUpAll/tearDownAll/test"]
    B -- "yes" --> F["Tier C: hide setUpAll/tearDownAll/test + helpers.dart"]
    F --> G{"detectMinioServer() answered?"}
    G -- "yes" --> H["tests run"]
    G -- "no" --> I["tests registered as skipped"]
    E --> J["always run"]
    D --> J
```

Tier A is where the purest tests live: `minio_parallel_test.dart` exercises the range planner and the counting semaphore against a hand-written `_FakeServer` that records the ranges it was asked for and the maximum number of requests in flight, so backpressure is asserted without any I/O at all. `minio_models_test.dart` feeds literal XML documents into the generated `fromXml` constructors to prove that an absent optional element does not throw. Sources: [minio_parallel_test.dart](test/minio_parallel_test.dart#L7-L44), [minio_models_test.dart](test/minio_models_test.dart#L19-L40)

## The Server-Availability Gate

The gate is a single module-level boolean, set once before any test is registered. Every integration file starts with `await detectMinioServer()`, which issues a **real signed `listBuckets()` call** with a 15-second timeout. Using a signed request rather than a TCP connect or an unauthenticated health probe is deliberate: the probe fails for exactly the reasons the integration tests would fail — wrong credentials, wrong region, wrong endpoint — so a green probe is a meaningful precondition rather than a bare port check. The flag is then consulted by the shadowed `test`, `setUpAll` and `tearDownAll` wrappers, which substitute a fixed skip reason naming the endpoint and the environment variables that configure it.

```mermaid
sequenceDiagram
    participant M as "main()"
    participant H as "helpers.dart"
    participant S as "MinIO 127.0.0.1:9000"
    participant T as "package:test"
    M->>H: detectMinioServer()
    H->>S: listBuckets() (signed, 15 s timeout)
    S-->>H: 200 / error
    H->>H: _serverAvailable = true|false
    M->>H: test('...', body)
    H->>T: test(..., skip: available ? null : reason)
    Note over T: no server → reported as skipped, suite stays green
```

Because `setUpAll` and `tearDownAll` are wrapped too, the fixture bodies never execute against a missing server — an important detail, since a `setUpAll` that calls `makeBucket` would otherwise raise an unhandled error that the `skip` on the individual tests cannot suppress. The wrappers short-circuit on the same flag and return immediately. Sources: [helpers.dart](test/helpers.dart#L97-L157), [minio_test.dart](test/minio_test.dart#L12-L31)

## Configuration Surface and the Port Sentinel

All server configuration is read once from `Platform.environment` with loopback defaults, so the suite is runnable with **zero configuration** against a locally started server and fully re-pointable at a remote one. The single subtlety is the port: upstream's `Minio` treats an omitted port as "derive 80 or 443 from the scheme", and the tests assert that behaviour. A plain `int? port = 9000` default would make it impossible to express "pass null explicitly", so the factory uses a private `_Unset` sentinel and `identical()` to distinguish the three states — omitted, explicit null, explicit value.

| Variable | Default | Meaning |
|---|---|---|
| `MINIO_ENDPOINT` | `127.0.0.1` | Host the server listens on |
| `MINIO_PORT` | `9000` | Port; parsed with `int.tryParse`, falls back to 9000 |
| `MINIO_USE_SSL` | `false` | Case-insensitive `"true"` enables TLS |
| `MINIO_ACCESS_KEY` | `minioadmin` | Access key used for signing |
| `MINIO_SECRET_KEY` | `minioadmin` | Secret key used for signing |
| `MINIO_REGION` | `us-east-1` | Region signed for |

`getMinioClient()` layers per-call overrides on top of those defaults for every field, which is what lets a single test construct a client with deliberately wrong credentials to assert the error mapping — `listBuckets()` with a bad access key must raise `MinioS3Error` with a code in `['AccessDenied', 'InvalidAccessKeyId']`, and with a bad secret in `['AccessDenied', 'SignatureDoesNotMatch']`. Sources: [helpers.dart](test/helpers.dart#L29-L95), [minio_test.dart](test/minio_test.dart#L91-L120)

## Fixture Discipline: Unique Names and Bounded Concurrency

Because the live server is a **shared singleton across test files**, fixture isolation is achieved by naming rather than by separate servers. `uniqueName()` composes `id-<microsecondsSinceEpoch>-<random 0..8191>`, so two files running concurrently at `-j 2` cannot collide on a bucket name, and every group creates its bucket in `setUpAll` and removes it in `tearDownAll`. The regression suite's integration group, which cannot rely on the wrappers because it registers through `package:test`, uses an explicit `try`/`finally` around its body so the bucket is removed even when the assertion throws.

Concurrency is capped at **2** by a fleet-wide guard: an un-capped `flutter test` fan once starved the shared host's services (load 260). The repository carries no `dart_test.yaml`, so the `-j 2` flag in the workflow is the only lever, and the same value is used locally. The cap also protects the timing-sensitive assertions — the 12 MiB parallel-upload ordering test raises its timeout to two minutes with an explicit comment that the test is about part ordering, not host speed, because the default 30-second budget is exceeded when files run concurrently. Sources: [helpers.dart](test/helpers.dart#L89-L95), [minio_regressions_test.dart](test/minio_regressions_test.dart#L385-L426), [minio_features_test.dart](test/minio_features_test.dart#L311-L349), [AGENTS.md](AGENTS.md#L217-L237)

## Provisioning a Real Server in CI

The workflow's server step is the most operationally interesting code in the suite, and every unusual line in it is a scar. MinIO's open-source server is archived: the Docker images are gone and `dl.min.io` answers 410, so CI downloads **the last release that ships a binary**, pinned to `RELEASE.2025-04-22T22-12-26Z`, selecting the asset from `uname -s`/`uname -m` across Linux x86-64, Linux arm64, macOS x86-64 and macOS arm64. The platform switch is what allows the identical step to run on a macOS runner and, through the local CI script, on a developer machine.

```mermaid
flowchart LR
    A["checkout + setup-dart"] --> B["uname → asset name"]
    B --> C["curl pinned release → /tmp/minio"]
    C --> D["chmod +x<br/>xattr -d quarantine (macOS)"]
    D --> E["rm -rf /tmp/minio-data"]
    E --> F["nohup minio server<br/>stdout → /tmp/minio.log"]
    F --> G["poll /minio/health/live<br/>30 × 1 s"]
    G -- "up" --> H["dart pub get"]
    G -- "timeout" --> I["fail the step"]
    H --> J["dart test -j 2 + MINIO_* env"]
```

Two details in that chain are non-obvious and load-bearing. The server's output is redirected to a file because **a background process that holds the step's output pipe prevents the step itself from finishing** — the step would hang after the health check succeeded. And the readiness loop polls the health endpoint for up to thirty seconds rather than sleeping a fixed interval, so a slow runner does not produce a flaky failure. The `xattr -d com.apple.quarantine` line is tolerated to fail on Linux via `|| true`, keeping one script portable. Sources: [test.yml](.github/workflows/test.yml#L21-L64)

## Hermetic Wire-Format Pinning with a Mocked Transport

The regression suite is the clearest expression of tier B: it builds clients through a local `_mockClient` helper that injects `MockClient` from `package:http/testing.dart` as the client's `httpClient`, so a test can assert how the library parses a specific response body without any server. This is how upstream issues are pinned — #49 (whitespace text nodes between `<Bucket>` elements), #108 (`statObject` on a response with no `content-length`), #43 (an Amazon endpoint without an explicit region), #24 (a negative size failing an `assert`), #6 (the poller calling `json.decode` on an XML payload), #38 (a request signed for the wrong region never being recovered). Each test name carries the upstream issue number, keeping the remediation sweep traceable. Sources: [minio_regressions_test.dart](test/minio_regressions_test.dart#L16-L46), [minio_regressions_test.dart](test/minio_regressions_test.dart#L48-L105)

The mocked tier also demonstrates the same override discipline as the live tier: `_mockClient` accepts `region` so the #38 recovery test can drive the `AuthorizationHeaderMalformed` path deterministically. And `minio_features_test.dart` mixes both registrations inside one file — its presigned-URL group uses `pkg_test.test` with a comment stating that those four tests build and sign a URL and never open a socket, while the parallel-transfer groups use the server-aware wrapper. Sources: [minio_regressions_test.dart](test/minio_regressions_test.dart#L29-L43), [minio_features_test.dart](test/minio_features_test.dart#L14-L52)

## Compile-the-Docs and Compile-the-Generator Gates

Two hermetic tests extend the definition of "test" beyond assertions, using the Dart SDK itself as the oracle via `Platform.resolvedExecutable`. `readme_test.dart` holds every whole-program README snippet and every fragment as string constants, first asserts that each still appears verbatim in `README.md` — so the documentation cannot drift from the checked examples — then writes the programs into `test/.readme_check/`, runs `dart analyze` on them, keeps only lines containing ` error - `, and deletes the directory. Fragments are wrapped in a shared `harness` that supplies the imports, a stub `Session` class and an `assumeRoleWithWebIdentity()` stand-in, with each fragment placed in its own block so two snippets may reuse a name. `generator_test.dart` applies the same technique to the model generator: it writes generated output plus stubs to `test/.generated_check/` and runs it, asserting exit code 0, and separately asserts that the committed `lib/src/minio_models_generated.dart` still starts with the generator's header so a regeneration cannot silently drop hand corrections. Sources: [readme_test.dart](test/readme_test.dart#L5-L9), [readme_test.dart](test/readme_test.dart#L147-L254), [generator_test.dart](test/generator_test.dart#L47-L126)

## Running the Suite Locally

The docstring in `helpers.dart` gives the container route — `docker run -p 9000:9000 -p 9001:9001 -e MINIO_ROOT_USER=minioadmin -e MINIO_ROOT_PASSWORD=minioadmin quay.io/minio/minio server /data` — while the workflow comment records why CI does not use it. Both routes converge on the same loopback endpoint and the same default credentials, so no environment variables are required for the local case.

| Symptom | Cause | Resolution |
|---|---|---|
| All integration tests reported skipped | No server on `MINIO_ENDPOINT:MINIO_PORT` | Start a server; the skip reason prints the exact host, port and variables |
| Skipped even though a server runs | Credentials or region rejected by the signed probe | Set `MINIO_ACCESS_KEY`/`MINIO_SECRET_KEY`/`MINIO_REGION` |
| TLS hostname error before any assertion | Endpoint served over TLS while `MINIO_USE_SSL` is false, or certificate mismatch | Set `MINIO_USE_SSL=true` or use plain HTTP on loopback |
| Timeout on the 12 MiB parallel transfer | 30 s default budget under concurrent load | Keep `-j 2`; the test already raises its own timeout to 2 min |
| Bucket name collisions | Concurrent files sharing a hardcoded name | Use `uniqueName()` for every bucket and object |

Sources: [helpers.dart](test/helpers.dart#L16-L51), [helpers.dart](test/helpers.dart#L119-L123), [test.yml](.github/workflows/test.yml#L56-L64)

## Where to Go Next

The suite is the evidence base for the rest of the wiki: [Upstream Issue Remediation and Behavioral Compatibility Guarantees](22-upstream-issue-remediation-and-behavioral-compatibility-guarantees) explains why each mocked regression test exists and what compatibility contract it locks in, while [Local CI Workflow Emulation and Monorepo Versioning Policies](20-local-ci-workflow-emulation-and-monorepo-versioning-policies) covers the script that reproduces the workflow steps — including the MinIO provisioning step — on a developer machine. For the code under test, [Automated S3 Model Generation from AWS API Documentation](17-automated-s3-model-generation-from-aws-api-documentation) details the generator that `generator_test.dart` guards, and [Parallel Range Downloads: Sliding-Window Backpressure and Ordered Stream Reassembly](11-parallel-range-downloads-sliding-window-backpressure-and-ordered-stream-reassembly) together with [Streaming Multipart Uploads and Bounded Parallel Part Execution](10-streaming-multipart-uploads-and-bounded-parallel-part-execution) explain the concurrency primitives that the `_FakeServer` and the 2-minute timeout test are probing.