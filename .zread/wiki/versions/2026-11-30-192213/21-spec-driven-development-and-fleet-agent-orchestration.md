This repository is governed by **two stacked layers of automation** that most visitors never see, because both live in dot-directories. The first layer is **Spec-Driven Development (SDD)**: a Spec Kit scaffold under `.specify/` plus 42 agent skills under `.kimi-code/skills/` that turn a sentence into a specification, a plan, a task list, and finally code — with review gates between every stage. The second layer is **fleet agent orchestration**: the hard rules in `AGENTS.md` that tell any agent (human or machine) how work is allowed to leave this repo, who owns the merge button, and how dependencies between repositories are expressed. This page explains both layers from first principles, then shows you the exact state of the scaffold as it exists in this checkout today.

Sources: [AGENTS.md](AGENTS.md#L1-L16), [.specify/extensions.yml](.specify/extensions.yml#L1-L11)

## Two Layers of Governance

The mental model that makes everything else on this page obvious is a **stack of three authorities**, each one narrowing what the layer below it may do. The **fleet rules** sit at the top: they are synced onto every machine in the fleet from a single source of truth and they win any disagreement with a repository's own file, unless the repository is *more* restrictive. The **repository rules** in `AGENTS.md` sit in the middle and add repo-specific hard rules (the misfire rule, the PR-pool rule, the dependency rule). The **SDD pipeline** sits at the bottom and produces the artifacts — specs, plans, tasks, assessments — that the upper layers then constrain.

```mermaid
flowchart TD
    A["Fleet rules<br/>~/.agents/AGENTS.md<br/>(synced 3x/day)"] --> B["Repo rules<br/>AGENTS.md"]
    B --> C["SDD scaffold<br/>.specify/ + .kimi-code/skills/"]
    C --> D["Artifacts<br/>specs/ · .specify/bugs/ · .specify/chores/"]
    D --> E["GitHub issues + PRs"]
    E --> F["Forklift pool<br/>review → fixes → merge"]
    F --> G["Merged to master"]
    B -. "hard rules" .-> F
```

The fleet file is not a copy of anything in this repo — it is a **pointer block** at the very top of `AGENTS.md`, delimited by `fleet-agents-pointer:begin` and `fleet-agents-pointer:end`, instructing the reader to load `~/.agents/AGENTS.md` *before* applying any rule below it. That file owns the fleet-wide hard rules: the skills-sync rule, the English-only response rule, the exact spelling of the GitHub account, and the machine bootstrap contract. Future fleet-wide changes are made once, there, never by editing every repository.

Sources: [AGENTS.md](AGENTS.md#L1-L16)

## The Spec-Driven Development Pipeline

Spec Kit's core loop is four commands long — **specify → plan → tasks → implement** — and this repository wraps that loop in a declarative workflow definition that adds explicit human review gates. The workflow is declared in YAML, not in prose, so the pipeline is data an agent can read rather than a convention it has to remember.

```mermaid
flowchart LR
    S["/speckit-specify"] --> G1{"gate<br/>review spec"}
    G1 -->|reject| X["abort"]
    G1 -->|approve| P["/speckit-plan"]
    P --> G2{"gate<br/>review plan"}
    G2 -->|reject| X
    G2 -->|approve| T["/speckit-tasks"]
    T --> I["/speckit-implement"]
    I --> C["/speckit-converge<br/>(append missing work)"]
    C --> I
```

The workflow declares `specify`, `plan`, `tasks`, and `implement` as command steps, and inserts a `type: gate` step after `specify` and after `plan`, each with `options: [approve, reject]` and `on_reject: abort`. The `requires` block pins a minimum `speckit_version` of `>=0.8.5` — the first release that resolves the `integration: "auto"` default engine-side — and lists the four core commands as an *advisory, non-exhaustive* compatibility hint rather than a closed set, so the workflow also runs against integrations the project was not initialized with.

Sources: [workflow.yml](.specify/workflows/speckit/workflow.yml#L1-L78), [workflow-registry.json](.specify/workflows/workflow-registry.json#L1-L13)

### The Core Commands

Each core command is materialized twice: once as a human-readable command document inside `.specify/`, and once as an agent **skill** under `.kimi-code/skills/<name>/SKILL.md`. The skill is what the agent actually loads; the manifest records a SHA-256 hash for each of the ten core skills so drift is detectable.

| Command | What it produces | Where it lands |
|---|---|---|
| `/speckit-constitution` | Project principles and governance constraints | `.specify/memory/constitution.md` |
| `/speckit-specify` | A feature specification with testable requirements | `specs/<NNN>-<slug>/spec.md` |
| `/speckit-clarify` | Resolved `[NEEDS CLARIFICATION]` markers | `spec.md` (in place) |
| `/speckit-plan` | Technical design, structure, complexity tracking | `specs/<NNN>-<slug>/plan.md` |
| `/speckit-tasks` | Ordered, dependency-aware task list | `specs/<NNN>-<slug>/tasks.md` |
| `/speckit-analyze` | Cross-artifact consistency report | analysis output |
| `/speckit-checklist` | Domain checklists | `specs/<NNN>-<slug>/checklists/` |
| `/speckit-implement` | Executes every task in `tasks.md` | source tree |
| `/speckit-converge` | Appends only the *unbuilt* remainder as new tasks | `tasks.md` (append-only) |
| `/speckit-taskstoissues` | One GitHub issue per task, deduplicated | GitHub |

`/speckit-specify` is the most instructive command for a beginner because it shows how much determinism the scaffold enforces on a language model. It generates a 2–4 word short name, resolves the feature directory from `SPECIFY_FEATURE_DIRECTORY` or auto-generates `<prefix>-<short-name>` under `specs/` using the `feature_numbering` key in `.specify/init-options.json`, copies the resolved `spec-template` into place, and **persists the resolved path to `.specify/feature.json`** so every downstream command can find the feature without depending on git branch names. It then caps itself at **three `[NEEDS CLARIFICATION]` markers**, prioritizes them by scope > security > user experience > technical detail, and writes a `checklists/requirements.md` quality checklist that it must iterate against up to three times.

Sources: [speckit-specify/SKILL.md](.kimi-code/skills/speckit-specify/SKILL.md#L55-L141), [speckit-specify/SKILL.md](.kimi-code/skills/speckit-specify/SKILL.md#L143-L200), [kimi.manifest.json](.specify/integrations/kimi.manifest.json#L1-L18), [init-options.json](.specify/init-options.json#L1-L9)

### How a Feature Is Located

Every command that needs the current feature runs one shell script and parses its JSON. The resolution order is fixed and worth memorizing: an explicit `SPECIFY_FEATURE_DIRECTORY` environment variable wins; otherwise the `feature_directory` key in `.specify/feature.json` is read; otherwise the command falls back to the repository's feature conventions. The script that implements this is `common.sh`, and `check-prerequisites.sh` is the thin CLI over it that commands actually invoke with `--json --require-tasks --include-tasks`.

Sources: [common.sh](.specify/scripts/bash/common.sh#L181-L206), [check-prerequisites.sh](.specify/scripts/bash/check-prerequisites.sh#L11-L19), [speckit-implement/SKILL.md](.kimi-code/skills/speckit-implement/SKILL.md#L55-L60)

## Extensions: The Hook System

The real power of the scaffold is not the four core commands — it is the **hook system** that lets extensions inject themselves into the pipeline's lifecycle. `.specify/extensions.yml` is the binding table: it lists installed extensions, sets `auto_execute_hooks: true`, and then maps named lifecycle events (`before_specify`, `after_tasks`, `before_implement`, `after_implement`, and so on) to extension commands with an `optional` flag, a `priority`, and a human-readable `prompt`.

```mermaid
flowchart LR
    subgraph Lifecycle
        E1["before_specify"] --> E2["after_specify"]
        E2 --> E3["before_plan"] --> E4["after_plan"]
        E4 --> E5["after_tasks"] --> E6["before_implement"]
        E6 --> E7["after_implement"]
    end
    E1 -.-> H1["git.feature<br/>(mandatory)"]
    E5 -.-> H2["tdd.plan<br/>(optional)"]
    E6 -.-> H3["tdd.run<br/>(MANDATORY)"]
    E6 -.-> H4["gym.gate<br/>(optional)"]
    E6 -.-> H5["git.commit<br/>(optional)"]
    E7 -.-> H6["tdd.verify<br/>(optional)"]
```

The semantics of `optional` are the single most important thing to understand here. An **optional** hook is *printed as an offer*: the command emits a block saying "Optional Pre-Hook … Prompt: … To execute: `/command`" and then continues. A **mandatory** hook (`optional: false`) emits `EXECUTE_COMMAND: <command>` and the command **must actually invoke it and wait for the result** before proceeding. The TDD extension's own manifest explains why this distinction is load-bearing: spec-kit only *waits* for a hook whose optional flag is false, so an optional pre-hook would print its offer and `/speckit.implement` would write the whole feature in the same run — which is exactly the failure the hook exists to prevent.

Sources: [extensions.yml](.specify/extensions.yml#L9-L75), [tdd/extension.yml](.specify/extensions/tdd/extension.yml#L35-L54), [speckit-implement/SKILL.md](.kimi-code/skills/speckit-implement/SKILL.md#L19-L53)

### The Installed Extension Set

Seven extensions are installed, all sourced locally, all at `priority: 10`, and each contributes commands that appear in the agent's skill directory with dots replaced by hyphens (`speckit.tdd.run` → `/skill:speckit-tdd-run`).

| Extension | Version | Commands | Role |
|---|---|---|---|
| `git` | 1.0.0 | feature, validate, remote, initialize, commit | Branch creation + auto-commit hooks |
| `tdd` | 1.1.2 | setup, plan, run, verify | Red-green-refactor loop with evidence |
| `gym` | 1.0.0 | init, run, warmup, gate, drop | Operator training + implementation gate |
| `bug` | 1.1.0 | assess, issue, fetch, fix, pr, test | Bug lifecycle under `.specify/bugs/` |
| `chore` | 1.0.0 | assess, issue, fetch, implement, pr | Maintenance work under `.specify/chores/` |
| `gh-triage` | 1.2.0 | triage, feature | Classify open issues and delegate |
| `spec-stats` | 1.2.0 | report, open, not-green, reconcile, runs | Portfolio dashboard + run history |

The `git` extension is bound to *every* lifecycle event — `before_*` and `after_*` for constitution, specify, clarify, plan, tasks, implement, checklist, analyze, and taskstoissues — which means the scaffold is designed to commit after each stage so that no work is ever lost between commands.

Sources: [.registry](.specify/extensions/.registry#L1-L128), [git/extension.yml](.specify/extensions/git/extension.yml#L42-L131), [extensions.yml](.specify/extensions.yml#L76-L211)

### A Configuration Trap Worth Knowing

There is a real, verifiable tension in this checkout that will confuse a beginner debugging "why didn't it commit?". The `git` extension's auto-commit hooks are **enabled** in `.specify/extensions.yml`, but the extension's own `git-config.yml` sets `auto_commit.default: false` and marks *every* per-command entry `enabled: false`. The `speckit-git-commit` skill resolves this by reading `git-config.yml` first and skipping when no event is enabled — so the hooks fire, the skill runs, and it correctly does nothing.

Sources: [extensions.yml](.specify/extensions.yml#L76-L200), [git-config.yml](.specify/extensions/git/git-config.yml#L25-L79), [speckit-git-commit/SKILL.md](.kimi-code/skills/speckit-git-commit/SKILL.md#L14-L23)

## Artifact Layout: Where Everything Lands

The scaffold's file layout is the contract between commands. Each *kind* of work has its **own artifact root** and its own assessment artifact, and the triage command treats that table as the single source of truth rather than re-deriving it per issue.

| Verdict | Artifact root | Assessment artifact | Assess command | Has `assessment.md`? |
|---|---|---|---|---|
| `bug` | `.specify/bugs/<slug>/` | `assessment.md` | `/speckit-bug-assess` | yes |
| `chore` | `.specify/chores/<slug>/` | `assessment.md` | `/speckit-chore-assess` | yes |
| `feature` | `specs/<n>-<slug>/` | `spec.md` (+ `plan.md`) | `/speckit-specify` | **no** |

The asymmetry in the last column is deliberate and the triage skill states it as a hard rule: **a feature has no `assessment.md`, and you must never invent one**, because for a feature `/speckit-specify` *is* the assessment — `spec.md` states the problem and the acceptance criteria, `plan.md` states the design. A visual of the resulting tree, as it exists in this repository right now:

```
.
├── AGENTS.md                     # fleet pointer + repo hard rules
├── .specify/
│   ├── extensions.yml            # installed extensions + hook bindings
│   ├── extensions/               # 7 extensions (commands, scripts, configs)
│   ├── init-options.json         # ai=kimi, sequential numbering, speckit 0.12.8
│   ├── integration.json          # active integration = kimi
│   ├── integrations/             # kimi + speckit manifests (sha256 per file)
│   ├── memory/constitution.md    # still an UNFILLED TEMPLATE
│   ├── scripts/bash/             # common.sh, check-prerequisites.sh, …
│   ├── templates/                # spec / plan / tasks / checklist / constitution
│   └── workflows/speckit/        # the 4-step SDD workflow with 2 gates
├── .kimi-code/skills/            # 42 skills = 10 core + 32 extension
└── specs/002-upstream-fork/      # spec.md only — no plan.md, no tasks.md
```

Sources: [speckit-gh-triage-triage/SKILL.md](.kimi-code/skills/speckit-gh-triage-triage/SKILL.md#L16-L52), [integration.json](.specify/integration.json#L1-L16)

## Quality Gates: GYM and TDD

Two extensions exist purely to stop bad work from reaching `implement`. They are independent, and they compose: GYM gates the *operator*, TDD gates the *code*.

### GYM — Operator Forging

GYM is a small Node.js engine that treats the agent as an athlete. A **warmup rep** is a `.mjs` module exporting `verify(ctx)`; it proves the operator can *do* something (read the tool's help, invoke a command) rather than proving the software works. A **graded exercise** exports `evaluate(sandbox)`; the runner waits for a `.submitted` marker in the sandbox, then grades whatever the operator built. The gate is a single file, `gym/.gate`, containing `open` or `closed`, and it opens **only** when every rep is grown *and* every exercise has passed.

```mermaid
stateDiagram-v2
    [*] --> Closed
    Closed --> Warmup: gym.sh run
    Warmup --> WarmupIncomplete: any rep WEAK
    WarmupIncomplete --> Closed
    Warmup --> Exercises: all reps GROWN
    Exercises --> Closed: any exercise FAILED
    Exercises --> Open: all exercises PASSED
    Warmup --> Closed: warmup_only
    Open --> [*]
    Closed --> [*]
```

Two design details make this safe to wire into automation. First, **degradation is explicit**: an empty curriculum opens the gate (there is nothing to fail), and a thrown `verify`/`evaluate` is caught and reported as a failure rather than crashing the run. Second, the gate is *queried*, not *inferred* — `gym.sh gate` prints `open` or `closed` and exits `0` or `1`, and if no run has ever happened it reports `closed`, so a fresh clone can never accidentally pass. The `before_implement` hook is bound to exactly this command, marked `optional: true`, with the description "Block implementation until the operator has cleared the GYM gate."

Sources: [gym/extension.yml](.specify/extensions/gym/extension.yml#L18-L47), [gym-runner.mjs](.specify/extensions/gym/scripts/gym-runner.mjs#L142-L215), [speckit.gym.gate.md](.specify/extensions/gym/commands/speckit.gym.gate.md#L1-L25), [01-example-rep.mjs](.specify/extensions/gym/examples/gym/01-example-rep.mjs#L1-L18)

### TDD — Red-Green-Refactor with a Deterministic Engine

The TDD extension is the one bound as a **mandatory** `before_implement` hook, and its four commands form a closed loop. `tdd.setup` detects the stack and writes `.specify/memory/tdd-profile.md` with *proven* commands — the rule is "never write a command you have not proven." `tdd.plan` derives `specs/<feature>/tdd/test-list.md` from `spec.md` and `plan.md`, splitting behaviors into outer acceptance behaviors and inner unit behaviors, each traced back to an acceptance criterion, and then **reorders `tasks.md` so every behavior has a failing test before its implementation**. `tdd.run` drives one behavior at a time and records red/green evidence in `tdd/cycle-log.md`. `tdd.verify` audits the result from cold context — test-first evidence in git history, a test-smell rubric, mutation testing on the changed files, and acceptance-criteria coverage.

The `tdd.run` skill is a good example of **graceful engine detection**. It first probes for `zfa` (the zuraffa deterministic engine) and a `.zfa.json` marker; if both are present it dispatches `zfa tdd run <feature> --timeout 25` and narrows the model's job to handling honest stops — a `verify-red` that fails to compile, a `make` that returns `generation-error`, a `refactor` that ends `not-green`. If the engine is missing it falls back to the original LLM-guided loop. Either way the rule is the same: **after fixing a stop, re-dispatch — never continue by hand past a gate.**

Sources: [tdd/extension.yml](.specify/extensions/tdd/extension.yml#L20-L54), [speckit.tdd.setup.md](.specify/extensions/tdd/commands/speckit.tdd.setup.md#L21-L71), [speckit-tdd-run/SKILL.md](.kimi-code/skills/speckit-tdd-run/SKILL.md#L27-L83)

## Fleet Agent Orchestration: The Rules Every Agent Loads First

Everything above describes how work is *specified*. The rules in `AGENTS.md` describe how work is *permitted to leave*. They are written as hard, non-negotiable constraints, and they exist because the fleet runs many agents against shared infrastructure.

### The Misfire Rule

The top rule in the file is the **Zuraffa misfire rule**, and it is deliberately placed above everything else. On *any* misfire — a test failure, a compilation error, a runtime crash, unexpected output — the agent must stop immediately, report the issue to the repository's GitHub with the failing command and expected-vs-actual output, continue with a documented workaround so the task can pass, and leave a code comment explaining the workaround. The rule covers both zuraffa-related misfires (reported to `arrrrny/zuraffa`) and repo-related ones, and it explicitly forbids skipping or rationalizing a misfire away.

Sources: [AGENTS.md](AGENTS.md#L19-L37)

### The Forklift Pool Owns the PR

This is the rule that most changes an agent's daily behavior: **never merge a pull request yourself.** Every PR in these repositories is reviewed by the forklift pool, a local PR-review pipeline that mints exactly three tasks in a fixed order, and that chain is the only sanctioned path from "PR opened" to "PR merged":

1. `PR review <repo>#<n>` — the automated review, which posts actionable findings on the PR.
2. `Apply review fixes <repo>#<n>` — one fixes round, pushed onto the PR's branch.
3. `Merge PR <repo>#<n>` — the merge itself, which refuses while reviewer findings are unaddressed.

The reason a hand merge is forbidden is subtle and worth internalizing: a hand merge lands the code while findings are still open, which causes the pool's fixes task to be killed by its closed-PR guard, and every finding the review posted is then dropped with nobody to own it. The rule therefore adds a second instruction — **read the pool for the state, not the PR page** — and gives the exact command, a loopback-only board query that returns one row per stage with a status of `queued`, `running`, `done`, `failed`, `needsInput`, `cancelled`, or `paused`. The PR is done when the `Merge PR` row reads `done`; a `failed` or `cancelled` fixes row means the PR was never reviewed-and-fixed, and relabelling that row requeues it.

Sources: [AGENTS.md](AGENTS.md#L39-L81)

### Waiting Is a Status: `locked`

The dependency rule replaces retry loops with a **state machine**. A task whose declared dependencies have not departed their last stops sits in `locked` — born locked if the hold already exists at mint, otherwise locked by a 30-second dependency sweep that stores the reason on the row. The lock is structural rather than advisory: the claim CAS wins `queued` rows only, so no agent decision, force-start marker, or settings row can put a locked row on a lane. Only two things release it — the sweep, one cycle after the dependency departs, or an operator's `POST /tasks/<id>/dependencies` with an empty list.

The practical consequence is a declaration convention: write `Depends on: owner/repo#123` in an issue body, or pass `./ingest.sh --depends-on "owner/repo#123"`, and the minted task is born locked with no window in which an agent can claim work whose prerequisite has not landed. This is the same rule that enforces **"fix it once, at the package level"** — a defect in a shared package is fixed in the package, and the consumer's task stays `locked` until the package's PR merges.

Sources: [AGENTS.md](AGENTS.md#L83-L133)

### Work in a `/tmp` Clone

Every piece of work on a PR or an issue happens in its own clone under `/tmp`, and that clone dies with the task. The rule is explicit that cloning into `~/Developer` is forbidden, because a clone left there is indistinguishable from the primary checkout, and cloning into the forklift checkout is how a stray repository ends up nested inside the repo root. The pool's lanes already mint their clones this way (`/tmp/fix-pr-<n>`, `/tmp/review-pr-<n>`, `/tmp/issue-<n>`) and remove them when the task settles.

Sources: [AGENTS.md](AGENTS.md#L135-L151)

### The Remaining Fleet Guards

Three more rules round out the file. **Test concurrency is capped at 2** — one un-capped `flutter test` fan once starved the shared host's services — and because `flutter test` ignores `dart_test.yaml` entirely, the flag is the only lever and must be passed every time. **CI is run locally** through `scripts/local_ci.sh`, which reads `.github/workflows/*` at run time so it cannot drift from CI; this repo's workflow starts a real MinIO binary and then runs `dart test -j 2`. And **publishing without a dependency bump is a no-op**: before any release the lockfile is resolved and the declared caret constraints are aligned to what actually resolved, and whatever `dart pub outdated` still reports must be filed as a GitHub chore issue rather than silently left behind.

Sources: [AGENTS.md](AGENTS.md#L153-L237), [test.yml](.github/workflows/test.yml#L54-L64)

## The Full Loop: From Issue to Merged PR

Putting the two layers together yields the end-to-end path a piece of work actually travels in this repository. The SDD layer decides *what* the work is and *where its artifacts live*; the fleet layer decides *who* may land it and *when* it is allowed to start.

```mermaid
sequenceDiagram
    participant U as Operator / Agent
    participant T as gh-triage
    participant S as SDD pipeline
    participant P as Forklift pool
    participant G as GitHub

    U->>T: /speckit-gh-triage-triage
    T->>G: fetch open issues
    T->>T: classify bug / feature / chore
    T->>S: delegate (bug.fetch · chore.fetch · specify)
    S->>S: assess → spec/plan/tasks → tdd.run → implement
    S->>G: open PR (bug.pr / chore.pr)
    G->>P: PR opened
    P->>P: PR review → Apply review fixes → Merge PR
    P->>G: merge to master
```

The triage step is where the two layers meet most visibly. `gh-triage` fetches open issues, classifies each as **bug**, **feature**, or **chore** using keyword hints against the title and body, applies the repository's configured labels, and then **delegates** — bugs to `bug.fetch` + `bug.assess` under `.specify/bugs/`, chores to `chore.fetch` + `chore.assess` under `.specify/chores/`, features to `/speckit-specify` under `specs/`. Two of its configuration flags are safety-critical and default to the safe value: `auto_fix: false` and `auto_implement: false` mean triage only *fetches and assesses* — it never edits source and never opens a PR unless an operator explicitly opts in. A third flag, `persist_assessment: true`, commits and pushes the assessment artifacts to the default branch so the next clone already inherits the root cause instead of re-deriving it.

Sources: [speckit-gh-triage-triage/SKILL.md](.kimi-code/skills/speckit-gh-triage-triage/SKILL.md#L16-L52), [gh-triage/config-template.yml](.specify/extensions/gh-triage/config-template.yml#L11-L50), [gh-triage/extension.yml](.specify/extensions/gh-triage/extension.yml#L42-L58)

## Current State of This Repository

A beginner's most common mistake is assuming the scaffold is fully operational. It is installed but **not yet exercised**: the specification for the fork exists, while everything downstream of it does not. This table is the verifiable inventory.

| Component | State | Evidence |
|---|---|---|
| Spec Kit scaffold | Present, v0.12.8, `kimi` integration | `.specify/init-options.json` |
| Extensions installed | 7 (bug, chore, gh-triage, git, gym, spec-stats, tdd) | `.specify/extensions/.registry` |
| Agent skills | 42 directories (10 core + 32 extension) | `.kimi-code/skills/` |
| Core skill hashes | 10 recorded as SHA-256 | `.specify/integrations/kimi.manifest.json` |
| Feature specs | **1 only** — `002-upstream-fork/spec.md`, status *Implemented* | `specs/` |
| `plan.md` / `tasks.md` | **Absent** for the one existing spec | `specs/002-upstream-fork/` |
| Constitution | **Unfilled template** (`[PRINCIPLE_1_NAME]`, …) | `.specify/memory/constitution.md` |
| `.specify/feature.json` | **Absent** — no active feature pinned | repository root |
| GYM curriculum | **Absent** — no `gym/`, no `exercises/` → gate reports `closed` | repository root |
| TDD stack profile | **Absent** — `tdd.setup` must run before any TDD command | `.specify/memory/` |
| `zfa` engine | **Absent** — no `.zfa.json` → `tdd.run` uses the LLM-guided fallback | repository root |
| Bug / chore / stats stores | **Absent** — `.specify/bugs`, `.specify/chores`, `.specify/stats` do not exist | `.specify/` |

Two consequences follow directly. Because the constitution is an unfilled template, `/speckit-converge` is specified to **skip constitution checks gracefully rather than fail** — the scaffold anticipates exactly this state. And because no `gym/` curriculum exists, the GYM gate resolves to `closed`, which means the optional `before_implement` hook will offer to block implementation until an operator clears a gate that currently has nothing to train against.

Sources: [constitution.md](.specify/memory/constitution.md#L1-L51), [speckit-converge/SKILL.md](.kimi-code/skills/speckit-converge/SKILL.md#L88-L91), [speckit.gym.gate.md](.specify/extensions/gym/commands/speckit.gym.gate.md#L15-L24), [spec.md](specs/002-upstream-fork/spec.md#L1-L6)

## Where to Go Next

If you want to understand the machinery that the SDD layer produces and consumes, read **[Hermetic Test Suite Architecture and MinIO Server Integration](19-hermetic-test-suite-architecture-and-minio-server-integration)** next — it explains the suite that `tdd.run` and `spec-stats.runs` actually execute. Then read **[Local CI Workflow Emulation and Monorepo Versioning Policies](20-local-ci-workflow-emulation-and-monorepo-versioning-policies)** for the gate that `scripts/local_ci.sh` mirrors and that the forklift pool's merge task depends on. To see the SDD layer's output in the concrete, read **[Upstream Issue Remediation and Behavioral Compatibility Guarantees](22-upstream-issue-remediation-and-behavioral-compatibility-guarantees)**, which walks the 36-issue sweep recorded in this repository's only spec. Finally, return to **[High-Level Architecture: From Public Facade to HTTP Transport and S3 Routing](5-high-level-architecture-from-public-facade-to-http-transport-and-s3-routing)** to connect the governance layer back to the library it governs.