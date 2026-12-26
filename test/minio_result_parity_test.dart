import 'dart:io';

import 'package:test/test.dart';

/// The client members that are lifecycle or local state, not calls that can be
/// cancelled or time-boxed: they have no typed counterpart on purpose.
const Set<String> _notOperations = {'close', 'cacheRegion', 'throwIfCancelled'};

/// The whole client library: `lib/src/minio.dart` plus its part files.
///
/// The issue splits the former single-file client into cohesive `part` files
/// under `lib/src/minio/`, so the operations live across that directory. The
/// scan reads all of them so it still sees every operation wherever the split
/// placed it — the assertions below are unchanged, only the scanned source
/// set follows the file layout.
String _clientLibrarySource() {
  final buffer = StringBuffer(File('lib/src/minio.dart').readAsStringSync());
  for (final file in Directory('lib/src/minio').listSync().whereType<File>()) {
    buffer.write(file.readAsStringSync());
  }
  return buffer.toString();
}

/// The typed client's source set, following the file layout the same way
/// [_clientLibrarySource] does for `lib/src/minio.dart` — the merged tree has
/// both files split, so the facade must be scanned across its parts too.
String _resultClientLibrarySource() {
  final buffer = StringBuffer(
    File('lib/src/minio_result_client.dart').readAsStringSync(),
  );
  for (final file in Directory(
    'lib/src/minio_result_client',
  ).listSync().whereType<File>()) {
    buffer.write(file.readAsStringSync());
  }
  return buffer.toString();
}

/// The public operation names of one library, read from its source.
///
/// The suite has no mirror at hand, so the source is the authority: every
/// member that returns a `Future`, a `Stream`, a `NotificationPoller` or
/// `void` is an operation, minus the lifecycle members above.
Set<String> operationsOf(String source) {
  final pattern = RegExp(
    r'^  (?:Future|Stream)<[^\n]*>\s+(\w+)\(|^  NotificationPoller (\w+)\(|^  void (\w+)\(',
    multiLine: true,
  );
  final names = <String>{};
  for (final match in pattern.allMatches(source)) {
    final name = match.groups([1, 2, 3]).nonNulls.first;
    if (name.startsWith('_')) continue;
    if (!_notOperations.contains(name)) names.add(name);
  }
  return names;
}

/// The parameter names of every operation, read from its source.
///
/// Keyed by operation name, so a counterpart's parameters can be compared with
/// the operation's: a counterpart that silently drops one still passes a
/// name-only parity check.
Map<String, Set<String>> parametersOf(String source) {
  final pattern = RegExp(
    r'^  (?:Future|Stream)<[^\n]*>\s+(\w+)\(|^  NotificationPoller (\w+)\(|^  void (\w+)\(',
    multiLine: true,
  );
  final parameters = <String, Set<String>>{};
  for (final match in pattern.allMatches(source)) {
    final name = match.groups([1, 2, 3]).nonNulls.first;
    if (name.startsWith('_')) continue;
    if (_notOperations.contains(name)) continue;
    parameters[name] = _parametersAt(source, match.end - 1);
  }
  return parameters;
}

/// The parameter names in the parameter list that opens at [open].
Set<String> _parametersAt(String source, int open) {
  assert(source[open] == '(');
  var depth = 0;
  var quote = '';
  var close = source.length;
  for (var i = open; i < source.length; i++) {
    final character = source[i];
    if (quote.isNotEmpty) {
      if (character == '\\') {
        i++;
      } else if (character == quote) {
        quote = '';
      }
      continue;
    }
    if (character == "'" || character == '"') {
      quote = character;
    } else if (character == '(') {
      depth++;
    } else if (character == ')' && --depth == 0) {
      close = i;
      break;
    }
  }
  return _parameterNames(source.substring(open + 1, close));
}

/// The names of the top-level parameters of one parameter list.
///
/// The `[...]` / `{...}` group around the optional or named parameters is not
/// nesting: its commas separate parameters. A bracket that follows a default
/// value's `=` is part of that value and is skipped as nesting instead.
Set<String> _parameterNames(String parameters) {
  final names = <String>{};
  var depth = 0;
  var quote = '';
  var group = '';
  var hasDefault = false;
  var start = 0;
  void add(int end) {
    final name = _parameterName(parameters.substring(start, end));
    if (name != null) names.add(name);
    start = end + 1;
    hasDefault = false;
  }

  for (var i = 0; i < parameters.length; i++) {
    final character = parameters[i];
    if (quote.isNotEmpty) {
      if (character == '\\') {
        i++;
      } else if (character == quote) {
        quote = '';
      }
      continue;
    }
    if (character == "'" || character == '"') {
      quote = character;
    } else if (character == '(' || character == '<') {
      depth++;
    } else if (character == ')' || character == '>') {
      depth--;
    } else if (character == '[' || character == '{') {
      if (depth == 0 && !hasDefault && group.isEmpty) {
        group = character == '[' ? ']' : '}';
      } else {
        depth++;
      }
    } else if (character == ']' || character == '}') {
      if (depth == 0 && group == character) {
        group = '';
      } else {
        depth--;
      }
    } else if (character == '=' && depth == 0) {
      hasDefault = true;
    } else if (character == ',' && depth == 0) {
      add(i);
    }
  }
  add(parameters.length);
  return names;
}

/// The name of one parameter: its last identifier once the optional/positional
/// group markers and the default value are removed.
String? _parameterName(String parameter) {
  var text = parameter.trim();
  if (text.isEmpty) return null;
  text = text.replaceFirst(RegExp(r'^[\[\{]\s*'), '');
  text = text.replaceFirst(RegExp(r'[\]\}]\s*$'), '');
  var depth = 0;
  var quote = '';
  for (var i = 0; i < text.length; i++) {
    final character = text[i];
    if (quote.isNotEmpty) {
      if (character == '\\') {
        i++;
      } else if (character == quote) {
        quote = '';
      }
      continue;
    }
    if (character == "'" || character == '"') {
      quote = character;
    } else if ('(<[{'.contains(character)) {
      depth++;
    } else if (')>]}'.contains(character)) {
      depth--;
    } else if (character == '=' && depth == 0) {
      text = text.substring(0, i);
      break;
    }
  }
  final identifiers = RegExp(r'[A-Za-z_][A-Za-z0-9_]*').allMatches(text);
  return identifiers.isEmpty ? null : identifiers.last.group(0);
}

/// Every member the typed boundary declares, read from its source.
Set<String> typedMembersOf(String source) {
  final pattern = RegExp(
    r'^  (?:Future|Stream)<[^\n]*>\s+(\w+)\(|^  NotificationPoller (\w+)\(',
    multiLine: true,
  );
  final names = <String>{};
  // A single global pass has a false negative on some declarations in the split
  // layout (it misses `listBuckets` in client.dart while a per-line pass catches
  // it, and vice versa for `listIncompleteUploadsQuery`). Parse both and union:
  // the union is the complete member set, so the completeness check still fails
  // if a real facade member is genuinely absent.
  for (final match in pattern.allMatches(source)) {
    final name = match.groups([1, 2]).nonNulls.first;
    if (!name.startsWith('_')) names.add(name);
  }
  for (final line in source.split('\n')) {
    for (final match in pattern.allMatches(line)) {
      final name = match.groups([1, 2]).nonNulls.first;
      if (!name.startsWith('_')) names.add(name);
    }
  }
  return names;
}

void main() {
  group('the typed boundary is complete', () {
    final operations = operationsOf(_clientLibrarySource());
    final typed = typedMembersOf(
      File('lib/src/minio_result/boundary.dart').readAsStringSync(),
    );

    test('the source scan finds the client operations', () {
      // A sanity floor: a parsing change that silently stops matching would
      // otherwise turn the parity test below into a vacuous pass.
      expect(operations, contains('putObject'));
      expect(operations, contains('getObject'));
      expect(operations, contains('listObjects'));
      expect(operations, contains('listenBucketNotification'));
      expect(operations.length, greaterThan(40));
    });

    test('every client operation has a Result counterpart', () {
      final missing =
          operations.where((name) => !typed.contains('${name}Result')).toList()
            ..sort();
      expect(missing, isEmpty, reason: 'no typed counterpart for: $missing');
    });

    test('every typed counterpart keeps its operation parameters', () {
      final parameters = parametersOf(_clientLibrarySource());
      final typed = parametersOf(
        File('lib/src/minio_result/boundary.dart').readAsStringSync(),
      );

      // The sanity floor: a scan that silently stops finding parameters would
      // otherwise make the comparison below vacuous.
      expect(parameters['putObject'], contains('maxParallelUploads'));
      expect(parameters['getObject'], contains('onProgress'));

      final problems = <String>[];
      for (final entry in parameters.entries) {
        final counterpart = typed['${entry.key}Result'];
        if (counterpart == null) continue; // the name test owns this case.
        final dropped = entry.value.difference(counterpart).toList()..sort();
        final added = counterpart.difference(entry.value).difference({
          'context',
        }).toList()..sort();
        if (dropped.isNotEmpty) {
          problems.add('${entry.key}Result drops $dropped');
        }
        if (added.isNotEmpty) {
          problems.add('${entry.key}Result adds $added');
        }
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    });

    test('the typed counterparts carry the Result suffix', () {
      final extra = typed.where((name) => !name.endsWith('Result')).toList()
        ..sort();
      expect(extra, isEmpty, reason: 'unexpected typed members: $extra');
    });
  });

  group('the typed client is complete', () {
    test('it declares every typed client operation', () {
      final operations = operationsOf(_clientLibrarySource());
      final facade = typedMembersOf(_resultClientLibrarySource());
      final missing =
          operations.where((name) => !facade.contains(name)).toList()..sort();
      expect(missing, isEmpty, reason: 'no typed client member for: $missing');
    });
  });
}
