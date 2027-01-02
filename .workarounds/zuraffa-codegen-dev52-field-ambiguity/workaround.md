# WORKAROUND — zuraffa_codegen 8.0.0-dev.52 ambiguous `Field` import

- **Slug**: zuraffa-codegen-dev52-field-ambiguity
- **Opened**: 2026-12-28
- **Upstream issue**: https://github.com/arrrrny/zuraffa/issues/2639 (same defect as #2628 for dev.66 and #2618 for the core barrel)
- **Repo**: arrrrny/zuraffa_minio — PR #70 branch `feat/package-example-build`

## Why (misfire + root cause)

The v8 proof job (`.github/workflows/test.yml` → job `proof`, step
"Activate the v8 proof toolchain") failed building the `zfa` executable from
`zuraffa_codegen 8.0.0-dev.52`:

```
dart pub global activate zuraffa_codegen 8.0.0-dev.52
# -> lib/src/core/builder/factories/di_bootstrap_factory.dart:23:1:
#    Error: 'Field' is imported from both
#    'package:code_builder/src/specs/field.dart' and
#    'package:zorphy_annotation/src/query/field.dart'.
#    (also testing_factory.dart, testing_factory_faults.dart,
#     testing_factory_refresh_cycle.dart, link_factory.dart, ...)
# -> exit 1
```

Expected: the tool activates and `zfa proof check` passes.
Actual: the activation step fails to build the `zfa` executable, so the proof
job fails (CI run 52198130273).

Root cause: codegen dev.52 sources import `code_builder`'s `Field` while
`zuraffa_core`'s barrel re-exports `zorphy_annotation` (whose `Field` collides —
see arrrrny/zuraffa#2618). dev.52 was not updated for that barrel change, so
pairing it with core 8.0.0-dev.70 is an ambiguous import. The same defect hit
dev.66 (arrrrny/zuraffa#2628).

## What (exact files / lines / symbols changed)

- `.github/workflows/test.yml`, job `proof`, step "Activate the v8 proof
  toolchain": `dart pub global activate zuraffa_codegen 8.0.0-dev.52` →
  `8.0.0-dev.70`. Inline `WORKAROUND(...)` marker added at the step.
- Not changed: the committed `pubspec.lock`. It does not pin zuraffa_codegen
  directly (it resolves transitively via `zuraffa_ci ^1.5.8`), and
  `dart pub upgrade zuraffa_codegen` reports "No dependencies changed" (the
  version is constrained). Nothing in `lib/`, `test/`, or `example/` imports
  zuraffa_codegen, so the lock's dev.52 is not executed by the proof job —
  the proof job uses the globally activated tool, now dev.70.

## Verification

With zuraffa_codegen 8.0.0-dev.70 activated (isolated pub cache, so the shared
global bin was not touched):

```
zfa proof check
# -> proof: OK (receipts clean, no boundary violations)
# -> PASS: zfa proof check (0 error(s), 0 warning(s), strict=false)
```

The `zfa` executable builds from dev.70 and the boundary proof passes against
the PR head (1a9d1c0).

## Proper implementation plan

1. Upstream (arrrrny/zuraffa, #2639): fix zuraffa_codegen so it builds its
   `zfa` executable with zuraffa_core 8.0.0-dev.70 — disambiguate the `Field`
   import (prefix/alias the code_builder one) or stop re-exporting
   `zorphy_annotation`'s `Field` from the core barrel — and/or bump
   `zuraffa_ci` so dev.52 stops being transitively resolved into consumer
   lockfiles.
2. When the pinned/locked zuraffa_codegen version builds clean with the current
   core, drop this workaround: revert the workflow activation to the pinned
   version and delete this `.workarounds/<slug>/` entry.

## Exit criteria

The zuraffa_codegen version that zuraffa_minio actually builds/activates (dev.52
or whatever zuraffa_ci resolves) compiles its `zfa` executable with the current
zuraffa_core and passes `zfa proof check` with 0 errors — then remove the
inline `WORKAROUND(...)` marker and this entry. Until then, keep the workaround
and track it here.
