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
  for (final line in report.readAsLinesSync()) {
    if (line.startsWith('LF:')) found += int.parse(line.substring(3));
    if (line.startsWith('LH:')) hit += int.parse(line.substring(3));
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
