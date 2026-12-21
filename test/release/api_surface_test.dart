/// The public API surface golden (`api.txt`).
///
/// `api.txt` is the `api_summary` document (`dart run api_summary --write`):
/// one section per public library, listing the declarations and members that
/// library exposes, plus the `pubspec.yaml` metadata (SDK and dependency
/// constraints) that is part of the package's external contract. The
/// generator's own verifier is the test, so the failure message carries the
/// line diff and the exact remediation command.
///
/// `allowNonPublicTypes` is on because this package deliberately keeps
/// `MinioUpstream`, `MinioClient` and `MinioResponse` internal, and exports
/// `S3Object` through `models.dart` rather than the primary barrel. That
/// hygiene report is `dart run api_summary --check`'s separate concern; the
/// golden is still compared exactly.
library;

import 'package:api_summary/api_summary.dart';
import 'package:test/test.dart';

void main() {
  test(
    'api.txt pins the public API surface',
    () => expectApiSummaryClean(
      customizer: const ApiSummaryCustomizer(allowNonPublicTypes: true),
    ),
  );
}
