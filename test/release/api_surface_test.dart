/// The public API surface golden (`api.txt`).
///
/// `api.txt` is the `api_summary` document (`dart run api_summary --write`):
/// one section per public library, listing the declarations and members that
/// library exposes, plus the `pubspec.yaml` metadata (SDK and dependency
/// constraints) that is part of the package's external contract. The
/// generator's own verifier is the test, so the failure message carries the
/// line diff and the exact remediation command.
///
/// The default customizer runs the hygiene report as well as the golden
/// comparison (no `allowNonPublicTypes` opt-out), so this test pins both the
/// public API surface and the public-API hygiene that
/// `dart run api_summary --check` enforces.
library;

import 'package:api_summary/api_summary.dart';
import 'package:test/test.dart';

void main() {
  test(
    'api.txt pins the public API surface',
    () => expectApiSummaryClean(),
    // The golden summary generation takes ~20s alone and longer under the
    // suite's parallel load, so it needs an explicit budget rather than the
    // 30s per-test default (matches the slow-test pattern in
    // test/minio_features_test.dart).
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
