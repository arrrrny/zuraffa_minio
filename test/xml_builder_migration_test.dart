import 'dart:io';

import 'package:test/test.dart';

/// Issue #71: the model emitters and the hand-written codec build their XML
/// with `XmlNodeBuilder` (xml >=7.4.0). Nothing in `lib/` or `util/` may
/// reference the deprecated builder — including a local stand-in for it, whose
/// name contains the deprecated type's name. `XmlNodeBuilder` does not contain
/// that substring, so a fully migrated tree is clean while an unmigrated one
/// is not. This pins the acceptance criterion so the migration cannot regress.
void main() {
  test('no XmlBuilder reference remains in lib/ or util/', () {
    final hits = <String>[];
    for (final root in <Directory>[Directory('lib'), Directory('util')]) {
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final lines = entity.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          if (lines[i].contains('XmlBuilder')) {
            hits.add('${entity.path}:${i + 1}: ${lines[i].trim()}');
          }
        }
      }
    }
    expect(
      hits,
      isEmpty,
      reason:
          'XmlBuilder references remain (migration incomplete):\n'
          '${hits.join('\n')}',
    );
  });
}
