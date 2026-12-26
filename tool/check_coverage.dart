/// Checks the line coverage of an lcov report against `coverage-floor.txt`.
///
/// The floor is a percentage (e.g. `87.5`) committed at the repository root;
/// CI writes the lcov report with `coverage:format_coverage` and runs this
/// script, so a drop below the floor fails the build instead of drifting
/// silently.
///
/// ```sh
/// dart run tool/check_coverage.dart coverage/lcov.info
/// ```
library;

import 'dart:io';

/// Generated sources are not hand-written, so they are not a measure of test
/// coverage: counting them makes the floor track codegen volume instead.
/// The Zorphy model output alone is ~18k lines at ~2% coverage, which dragged
/// the report far below the floor (#31/#32) while the hand-written code sits
/// above it.
bool _isGenerated(String path) {
  final name = path.split('/').last;
  // The Zorro model source lived in minio_models_generated.dart (excluded by
  // the _generated.dart suffix). Issue #42 split it into
  // lib/src/minio_models_generated/*.dart; extend the exclusion to that
  // directory so the floor keeps excluding the model source — the coverage
  // tool does not attribute hits to part files and the source is not
  // hand-written business logic — and keeps measuring the non-model code, as
  // before.
  return name.endsWith('_generated.dart') ||
      name.endsWith('.zorphy.dart') ||
      name.endsWith('.g.dart') ||
      name.endsWith('.freezed.dart') ||
      path.contains('/minio_models_generated/');
}

void main(List<String> args) {
  final report = File(args.isEmpty ? 'coverage/lcov.info' : args.first);
  final floorFile = File('coverage-floor.txt');
  if (!report.existsSync()) {
    stderr.writeln('coverage report not found: ${report.path}');
    exit(2);
  }
  if (!floorFile.existsSync()) {
    stderr.writeln('coverage floor not found: ${floorFile.path}');
    exit(2);
  }

  var hit = 0;
  var found = 0;
  var excluded = 0;
  var excludedLines = 0;
  var generated = false;
  for (final line in report.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      generated = _isGenerated(line.substring(3));
      if (generated) excluded++;
      continue;
    }
    if (generated) {
      if (line.startsWith('LF:')) excludedLines += int.parse(line.substring(3));
      continue;
    }
    if (line.startsWith('LF:')) found += int.parse(line.substring(3));
    if (line.startsWith('LH:')) hit += int.parse(line.substring(3));
  }
  if (excluded > 0) {
    stdout.writeln(
      'excluded $excluded generated file(s) ($excludedLines lines) '
      'from the floor measurement',
    );
  }

  final floor = double.parse(floorFile.readAsStringSync().trim());
  final percent = found == 0 ? 0.0 : hit * 100 / found;
  stdout.writeln(
    'coverage: ${percent.toStringAsFixed(2)}% '
    '($hit/$found lines, floor ${floor.toStringAsFixed(2)}%)',
  );
  if (percent + 1e-9 < floor) {
    stderr.writeln(
      'coverage below the floor: '
      '${percent.toStringAsFixed(2)}% < ${floor.toStringAsFixed(2)}%',
    );
    exit(1);
  }
}
