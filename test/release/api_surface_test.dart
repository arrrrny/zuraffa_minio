/// The public API surface golden (`api.txt`).
///
/// The package has several public libraries (the `.dart` files directly under
/// `lib/`), so `api.txt` pins the export directives of each of them, one
/// `<library>: <exported uri>` entry per line, sorted. `lib/io.dart` declares
/// no exports at all: its surface is the `createTlsHttpClient` function and
/// the `MinioX` extension, which this golden cannot see.
///
/// A change to either side is an API change: add the export and the golden in
/// the same PR, and let a reviewer see the diff. A silently dropped export is
/// a breaking change that no compiler catches for downstream packages until
/// they fail to resolve a symbol.
library;

import 'dart:io';

import 'package:test/test.dart';

const String _golden = 'api.txt';

final RegExp _export = RegExp(
  r'''^\s*export\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// The package's public libraries: the Dart files directly under `lib/`.
List<String> publicLibraries() => [
  for (final entity in Directory('lib').listSync())
    if (entity is File && entity.path.endsWith('.dart'))
      entity.uri.pathSegments.last,
]..sort();

/// The `<library>: <exported uri>` entries a library declares.
List<String> declaredExports(String library, String source) => [
  for (final match in _export.allMatches(source))
    '$library: ${match.group(1)!}',
];

/// The golden's entries: `#` comments and blank lines are documentation.
List<String> goldenEntries(String source) => [
  for (final line in source.split('\n'))
    if (line.trim().isNotEmpty && !line.trimLeft().startsWith('#')) line.trim(),
];

void main() {
  final exports = <String>[
    for (final library in publicLibraries())
      ...declaredExports(library, File('lib/$library').readAsStringSync()),
  ];
  final golden = goldenEntries(File(_golden).readAsStringSync());

  test('api.txt pins the export surface of every public library', () {
    final expected = [...exports]..sort();
    expect(
      golden,
      expected,
      reason:
          'The public API changed. If the change is intended, rewrite '
          '$_golden so it lists exactly these entries (sorted, one per '
          'line):\n${expected.map((e) => '  $e').join('\n')}\n'
          'If it is not intended, restore the missing export.',
    );
  });

  test('api.txt is sorted and duplicate-free', () {
    expect(golden, List<String>.from(golden)..sort());
    expect(golden.toSet().length, golden.length);
  });

  test('every export resolves to a library on disk', () {
    final missing = [
      for (final entry in golden)
        if (!File(
          'lib/${entry.substring(entry.indexOf(': ') + 2)}',
        ).existsSync())
          entry,
    ];
    expect(
      missing,
      isEmpty,
      reason: 'The golden names libraries that do not exist: $missing',
    );
  });
}
