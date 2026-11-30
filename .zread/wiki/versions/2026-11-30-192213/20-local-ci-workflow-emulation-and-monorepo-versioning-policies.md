This page explains two operational guarantees that hold the `zuraffa_minio` fork together at the fleet level: how the repository reproduces its GitHub Actions gate **locally** without a second copy of the workflow, and how the **mono-version** release policy keeps every package in the zuraffa family on one version number. It is written for an intermediate developer who needs a trustworthy "is CI green?" answer on a machine that has no GitHub Actions budget, and who needs to cut a release without violating fleet versioning rules.

## Why Local CI Exists
The private repositories behind this fork have **no GitHub Actions budget**, so every hosted `ci` run terminates in roughly three seconds with zero steps executed — a red check that carries no signal. The local gate exists to give that question a real answer: it runs the *same* steps GitHub Actions would run, on the developer's own host, and exits `0` only when every executed step passed. The design constraint that shapes everything else is stated in the script header: the tool is **deliberately not a second copy** of the workflow — it reads `.github/workflows/*` at run time, selects the workflow that fires for the simulated event, and executes its jobs and steps in order, so editing the workflow changes the local run with no drift to manage.

Sources: [local_ci.sh](scripts/local_ci.sh#L1-L12), [local_ci.sh](scripts/local_ci.sh#L70-L76)

The script is a thin Bash launcher that resolves the checkout root and then `exec`s an embedded Python 3 program through a heredoc (`LOCAL_CI_PY`). Root resolution is ordered and defensive: an explicit `LOCAL_CI_ROOT`, then `git rev-parse --show-toplevel`, then the presence of `../.github/workflows`, and finally the script's own directory. This lets the same file run from an installed location or from inside a clone.

Sources: [local_ci.sh](scripts/local_ci.sh#L58-L70)

## The Single-Source-of-Truth Execution Model
The following diagram shows the runtime pipeline from argument parsing to the final summary. Read it as a top-down flow: the wrapper parses arguments, selects and parses a workflow, expands its jobs, and runs each step through a fidelity layer that decides whether a step runs, is emulated, is skipped, or fails.

```mermaid
flowchart TD
    A["local_ci.sh (bash)"] --> B["main(argv) — parse CLI flags"]
    B --> C["pick_workflow(files, event)"]
    C --> D["parse_workflow — YAML subset reader"]
    D --> E["job_order(jobs) — topological sort by needs"]
    E --> F["expand_matrix — cross product + include/exclude"]
    F --> G{"run_step: what kind?"}
    G -->|run:| H["expand expressions + env"]
    G -->|uses:| I["run_uses — checkout / toolchain / no-op"]
    G -->|apt-get| J["apt_step — presence probe"]
    H --> K["stream_command — mask secrets, capture"]
    I --> K
    J --> K
    K --> L{"exit code + path check"}
    L -->|0| M["✓ ran"]
    L -->|nonzero, gitignored paths| N["⚠ local-only"]
    L -->|nonzero| O["✗ fail / advisory"]
    M --> P["summary()"]
    N --> P
    O --> P
    P --> Q["exit 0 if no failures else 1"]
```

The Python program is self-contained: it includes its own **indentation-based YAML reader** covering mappings, sequences, flow lists/maps, block scalars (`|` and `>`), quoted and plain scalars, and comments. It is explicitly *not* a general YAML implementation — anything it cannot read raises `YamlError` with the line number rather than guessing, which is the same "never guess" principle that governs the rest of the tool.

Sources: [local_ci.sh](scripts/local_ci.sh#L114-L119), [local_ci.sh](scripts/local_ci.sh#L349-L365)

## Selecting the Right Workflow and Ordering Jobs
When no `--workflow` is given, `pick_workflow` parses every workflow file, keeps those whose `on:` triggers include the simulated event (default `pull_request`), and then disambiguates using two regular expressions. A **preferred-name** pattern (`ci`, `test`, `lint`, `analyze`, `build`, `validate`, `gate`, `pipeline`, language names) marks a file as a genuine check, while a **non-gate** pattern (`claude`, `codex`, `review`, `label`, `release`, `publish`, `deploy`, `dependabot`, `docs`, …) marks automation that would call a bot or publish rather than test the change. The chosen workflow is the preferred gate; if only automation matches, the tool says so in a printed note instead of silently running a bot.

Sources: [local_ci.sh](scripts/local_ci.sh#L1972-L2015)

Jobs run in dependency order via `job_order`, a small topological sort that repeatedly emits any job whose `needs` are already satisfied (treating a string `needs` as a one-element list). In this repository both workflows declare a single job with no `needs`, so the order is simply declaration order, but the mechanism keeps the runner faithful for workflows that do chain jobs.

Sources: [local_ci.sh](scripts/local_ci.sh#L1932-L1949), [lint.yml](.github/workflows/lint.yml#L9-L27), [test.yml](.github/workflows/test.yml#L9-L13)

## The Command-Line Surface
Every behavior of the gate is reachable through a small, explicit flag set parsed in `main`. The default event is `pull_request`, matching what a PR check would run.

| Flag | Effect | Default |
|---|---|---|
| *(none)* | Run every job of the selected workflow, in order | — |
| `--plan` / `--dry-run` | Print every step that would run; execute nothing | off |
| `--list` | List workflows, their triggers, and their jobs | — |
| `--job <id>` | Run only the named job (by job id) | all jobs |
| `--event <name>` | Simulate a different trigger (e.g. `push`) | `pull_request` |
| `--workflow <path>` | Force a specific workflow file | auto-picked |
| `--keep-going` | Do not stop at the first failure | off (stop) |
| `--strict` | Count gitignored/untracked-path failures as real | off |
| `-v` / `--verbose` | Echo each command before running it | off |
| `--allow-outside-clone` | Run steps that clone over an existing sibling checkout | off |
| `-h` / `--help` | Print the embedded documentation | — |

Sources: [local_ci.sh](scripts/local_ci.sh#L2032-L2071), [local_ci.sh](scripts/local_ci.sh#L14-L24)

## What Is Reproduced, Emulated, or Skipped
The fidelity layer is the heart of the tool, and its honesty is the point: it never runs a step with a guessed value. The `run_step` method classifies each step, and `run_uses` handles `uses:` actions. The table below summarizes the disposition of each GitHub Actions construct.

| Construct | Local behavior | Where |
|---|---|---|
| `run:` shell step | Executed via `bash -e -o pipefail -c` (or `sh -e -c`) | run_step |
| `uses: actions/checkout` | Emulated; a `with: path:` stages a self-referential symlink removed at exit | emulate_checkout |
| `uses:` cache/artifact/codecov/github-script | Noted as no-op | run_uses |
| `uses:` setup-dart / flutter / node / rust-toolchain / … | Version **assertion** against the local tool (`TOOLCHAIN_ACTIONS`) | assert_toolchain |
| Any other `uses:` action | Skipped by name | run_uses |
| `apt-get install` | Mapped to a local presence probe (`APT_EQUIVALENTS`), never silently passed | apt_step |
| `strategy.matrix` | Cross product, then `include` merges/appends and `exclude` drops | expand_matrix |
| `runs-on: windows-*` | Job skipped outright | run_combo |
| `container:` job | Runs on the host toolchain, with a printed note | run_combo |
| `continue-on-error` (step/job) | Advisory, exactly as in CI | fail |
| `${{ secrets/inputs/vars/steps/needs/github.event.* }}` | Step skipped with reason (secrets are the exception, below) | run_step |

Sources: [local_ci.sh](scripts/local_ci.sh#L1180-L1233), [local_ci.sh](scripts/local_ci.sh#L1481-L1504), [local_ci.sh](scripts/local_ci.sh#L974-L992), [local_ci.sh](scripts/local_ci.sh#L643-L675), [local_ci.sh](scripts/local_ci.sh#L1870-L1918)

A subtle but important fidelity detail lives in `ctx_for`: an `env:` entry whose value needs GitHub context is exported as the **empty string**, not as its literal `${{ … }}` text. This mirrors GitHub resolving an undefined secret to `""`, and it keeps the variable *present* so a step under `set -u` or `${VAR:?}` fails locally exactly where CI would fail — the alternative (dropping the variable) would invert the result one layer down.

Sources: [local_ci.sh](scripts/local_ci.sh#L1113-L1162)

Toolchain setup actions are converted into assertions rather than installs. `assert_toolchain` reads the version the local tool reports, compares it against the workflow's pin (a short pin like `22` matches any `22.x.y`), and reports a green check on a match or an **advisory** warning on a mismatch — a missing tool is a hard failure because CI would fail too.

Sources: [local_ci.sh](scripts/local_ci.sh#L1527-L1573), [local_ci.sh](scripts/local_ci.sh#L1841-L1850)

## Secrets You Can Supply For Real
Blanking every unresolved context is correct for most inputs, but it makes a repo whose registry credential is environment-backed impossible to pass locally. Issue #708's resolution is that the operator — who *has* the value, the whole difference between local and CI — can hand it in. Two mechanisms feed `LOCAL_SECRETS`: a direct `LOCAL_CI_SECRET_<NAME>=…` prefix, and `LOCAL_CI_SECRETS="<NAME>,…"` which reads each named variable from the ambient environment. Matching is case-insensitive, as GitHub reads secret names. A listed name with no backing value is named at startup and stays blanked — never guessed.

Sources: [local_ci.sh](scripts/local_ci.sh#L374-L412), [local_ci.sh](scripts/local_ci.sh#L415-L426)

The honesty guarantee is enforced at the output boundary: `stream_command` replaces every supplied secret value with `***` on each echoed and captured line, exactly as GitHub masks a secret in a run log. The summary reports which secrets resolved for real and which were blanked — **names only, values never**.

Sources: [local_ci.sh](scripts/local_ci.sh#L1690-L1714), [local_ci.sh](scripts/local_ci.sh#L1680-L1687)

## Local-Only Failures vs. Real CI Failures
CI checks out the *committed* tree; a local checkout also carries gitignored and untracked paths that whole-tree commands such as `dart analyze .` will see. When a step fails and every path named in its output lives under such a prefix, the runner classifies it as a **local-only** failure — reported loudly, but not counted as a red gate. `ci_absent_hits` returns a match only when *all* mentioned paths are CI-absent; a single path CI would have makes it a real failure. Passing `--strict` counts local-only failures anyway.

Sources: [local_ci.sh](scripts/local_ci.sh#L1399-L1409), [local_ci.sh](scripts/local_ci.sh#L1785-L1806), [local_ci.sh](scripts/local_ci.sh#L1717-L1753)

The gate also exports the standard GitHub runner environment to every step — `CI=true`, `GITHUB_ACTIONS=true`, `RUNNER_TEMP`, `RUNNER_OS`, `RUNNER_ARCH`, `RUNNER_TOOL_CACHE`, `GITHUB_WORKSPACE`, `GITHUB_REPOSITORY`, `GITHUB_REF_NAME`, `GITHUB_EVENT_NAME` — so a step reading either the expression spelling or the shell spelling sees one consistent value.

Sources: [local_ci.sh](scripts/local_ci.sh#L1343-L1372)

## The Workflows Being Emulated
This repository gates on two workflows, both triggered on `push` and `pull_request` against `master`, both using `actions/checkout@v7` and `dart-lang/setup-dart@v1`. The `lint` workflow runs two jobs: `analyze` (`dart pub get` then `dart analyze`) and `format` (`dart format --output=none --set-exit-if-changed .`). Because these are the canonical gate steps, `--plan` against the default `pull_request` event is the fastest way to see exactly what the local run will assert.

Sources: [lint.yml](.github/workflows/lint.yml#L1-L27)

The `test` workflow is where local emulation meets real infrastructure. Its `Start MinIO` step downloads a platform-specific MinIO binary (the last release shipping one, `RELEASE.2025-04-22T22-12-26Z`, chosen because MinIO's open-source images were archived and `dl.min.io` now answers `410`), launches the server in the background, and polls its health endpoint. The binary is selected by `uname`, so the identical workflow runs on a macOS developer machine through `local_ci.sh`. The test step then runs `dart test -j 2` with the `MINIO_*` environment pointing at `127.0.0.1:9000`.

Sources: [test.yml](.github/workflows/test.yml#L16-L65)

The concurrency cap of **2** is a fleet guard, not a local preference: one un-capped `flutter test` fan once starved the shared host's services (load 260). There is no config-file knob for `flutter test` — it ignores `dart_test.yaml` entirely — so the flag must be passed every time, and CI carries the same `-j 2` flag in the workflow.

Sources: [AGENTS.md](AGENTS.md#L217-L237), [test.yml](.github/workflows/test.yml#L56-L57)

## Mono-Version Release Policy
Every package in the zuraffa fleet shares **one version number**. The current release is `7.6.0`, declared in `pubspec.yaml`, and the policy is stated in `PUBLISH.md`: bump the whole fleet with `../zuraffa/scripts/update_fleet.sh <version>`, and — as a hard coupling — whenever a version is updated, the install guide in the repository's `README.md` **must** be updated to that release version in the same change. This is why the changelog's recent entries read as fleet alignments rather than isolated package bumps.

Sources: [pubspec.yaml](pubspec.yaml#L1-L6), [PUBLISH.md](PUBLISH.md#L1-L7), [CHANGELOG.md](CHANGELOG.md#L1-L43)

The mono-version discipline is visible in the changelog's structure: the `7.x` entries are fleet releases ("the whole zuraffa family ships at 7.3.0 together with the core", "Mono-version fleet alignment to 7.4.2"), while the `0.2.x` entries predate the alignment and document the fork's own drop-in API work. The `xml` dependency tells the same story at the constraint level — the declared range is `>=6.6.1 <8.0.0` so the package co-resolves with `vector_graphics_compiler`'s `<=7.0.1` cap (issue #8), while a fleet-wide `dependency_overrides: xml: 7.1.0` keeps the whole family on the tested 7.x line by default.

Sources: [CHANGELOG.md](CHANGELOG.md#L21-L43), [pubspec.yaml](pubspec.yaml#L20-L43)

## The Dependency-Bump Rule Before Any Release
Publishing without a dependency bump is treated as a no-op that leaves the fleet silently stale. The rule, recorded in `AGENTS.md`, is a two-step discipline: first resolve the lockfile and align every **declared** caret constraint to what actually resolved (a `pubspec.yaml` saying `^7.3.8` next to a resolved `7.4.2` only guarantees the next machine resolves to something else); then run `dart pub outdated` to see what is held back. The publish **continues as normal** — it is not blocked — but a GitHub chore issue **must** be filed for every available upgrade the release did not take, naming the packages, current and available versions, and whether a constraint or a transitive pin is holding them.

Sources: [AGENTS.md](AGENTS.md#L239-L279)

Two corollaries sharpen the rule: a `dart pub upgrade` that changes nothing is a *signal* that the constraint is the blocker (bumping it is the fix, and that is the chore issue), and a transitive hold is still chore material even though it is not this repo's constraint to widen. A repo whose publish flow already runs the lockfile dance still owes the chore issue for whatever `pub outdated` reports.

Sources: [AGENTS.md](AGENTS.md#L267-L278)

## Automated Dependency Updates
Dependabot is configured to keep both ecosystems current on a weekly cadence, grouped so that the whole set of GitHub Actions used by the workflows and the whole set of `pub` dependencies each arrive as a single reviewable bump rather than a stream of individual pull requests.

| Ecosystem | Directory | Interval | Group |
|---|---|---|---|
| `github-actions` | `/` | weekly | `github-actions` (`*`) |
| `pub` | `/` | weekly | `root-pub` (`*`) |

Sources: [dependabot.yml](.github/dependabot.yml#L1-L19)

## Putting It Together and Where to Go Next
The local gate and the versioning policy are two halves of one release contract: `local_ci.sh` gives a trustworthy green/red answer on the exact steps CI runs — lint, format, and the full test suite against a real MinIO server — while the mono-version and dependency-bump rules ensure that what you publish is the release everyone else actually resolves. A safe release loop is therefore: run `./scripts/local_ci.sh --plan` to preview, `./scripts/local_ci.sh` to verify, resolve the lockfile and file the `pub outdated` chore issue, bump the fleet version with `update_fleet.sh`, update the README install guide in the same change, and let the forklift pool drive the PR to merge.

To understand the test suite the gate executes, read [Hermetic Test Suite Architecture and MinIO Server Integration](19-hermetic-test-suite-architecture-and-minio-server-integration). For the orchestration that consumes this gate — the forklift PR pool, the `locked` dependency status, and the spec-driven workflow — continue to [Spec-Driven Development and Fleet Agent Orchestration](21-spec-driven-development-and-fleet-agent-orchestration). For the behavioral guarantees the changelog's `0.2.x` entries encode, see [Upstream Issue Remediation and Behavioral Compatibility Guarantees](22-upstream-issue-remediation-and-behavioral-compatibility-guarantees).