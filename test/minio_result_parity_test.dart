import 'dart:io';

import 'package:test/test.dart';

/// The client members that are lifecycle or local state, not calls that can be
/// cancelled or time-boxed: they have no typed counterpart on purpose.
const Set<String> _notOperations = {'close', 'cacheRegion', 'throwIfCancelled'};

/// The public operation names of one library, read from its source.
///
/// The suite has no mirror at hand, so the source is the authority: every
/// member that returns a `Future`, a `Stream`, a `NotificationPoller` or
/// `void` is an operation, minus the lifecycle members above.
Set<String> operationsOf(String path) {
  final source = File(path).readAsStringSync();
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

/// Every member the typed boundary declares, read from its source.
Set<String> typedMembersOf(String path) {
  final source = File(path).readAsStringSync();
  final pattern = RegExp(
    r'^  (?:Future|Stream)<[^\n]*>\s+(\w+)\(|^  NotificationPoller (\w+)\(',
    multiLine: true,
  );
  final names = <String>{};
  for (final match in pattern.allMatches(source)) {
    final name = match.groups([1, 2]).nonNulls.first;
    if (!name.startsWith('_')) names.add(name);
  }
  return names;
}

void main() {
  group('the typed boundary is complete', () {
    final operations = operationsOf('lib/src/minio.dart');
    final typed = typedMembersOf('lib/src/minio_result.dart');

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

    test('the typed counterparts carry the Result suffix', () {
      final extra = typed.where((name) => !name.endsWith('Result')).toList()
        ..sort();
      expect(extra, isEmpty, reason: 'unexpected typed members: $extra');
    });
  });

  group('the typed client is complete', () {
    test('it declares every typed client operation', () {
      final operations = operationsOf('lib/src/minio.dart');
      final facade = typedMembersOf('lib/src/minio_result_client.dart');
      final missing =
          operations.where((name) => !facade.contains(name)).toList()..sort();
      expect(missing, isEmpty, reason: 'no typed client member for: $missing');
    });
  });
}
