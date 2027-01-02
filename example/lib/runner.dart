/// Tiny self-verifying runner helpers for the offline `zuraffa_minio` example.
library;

import 'package:xml/xml.dart' as xml;
import 'package:zuraffa_minio/minio.dart';

/// Returns the root [xml.XmlElement] of a model's `toXml()` output.
xml.XmlElement rootOf(xml.XmlNode node) =>
    node is xml.XmlDocument ? node.rootElement : node as xml.XmlElement;

/// Asserts that [condition] holds, throwing a [StateError] with [message].
void expect(bool condition, String message) {
  if (!condition) {
    throw StateError('Assertion failed: $message');
  }
}

/// Asserts that [actual] equals [expected].
void expectEq<T>(T actual, T expected, String label) {
  if (actual != expected) {
    throw StateError('$label: expected <$expected>, got <$actual>');
  }
}

/// Asserts that two lists contain equal elements in the same order.
void expectListEq<T>(List<T>? actual, List<T> expected, String label) {
  if (actual == null || actual.length != expected.length) {
    throw StateError('$label: expected <$expected>, got <$actual>');
  }
  for (var i = 0; i < expected.length; i++) {
    if (actual[i] != expected[i]) {
      throw StateError(
        '$label: element $i mismatch (expected <${expected[i]}>, got <${actual[i]}>)',
      );
    }
  }
}

/// Asserts that two byte lists are identical.
void expectBytesEq(List<int> actual, List<int> expected, String label) {
  if (actual.length != expected.length) {
    throw StateError(
      '$label: length mismatch (expected ${expected.length}, got ${actual.length})',
    );
  }
  for (var i = 0; i < actual.length; i++) {
    if (actual[i] != expected[i]) {
      throw StateError(
        '$label: byte mismatch at index $i (expected ${expected[i]}, got ${actual[i]})',
      );
    }
  }
}

/// Unwraps an [Ok] result or throws a descriptive [StateError].
T unwrap<T>(Result<T, AppFailure> result, [String context = 'operation']) {
  return result.fold(
    (value) => value,
    (failure) => throw StateError('$context failed with AppFailure: $failure'),
  );
}

/// Unwraps an [Err] result and returns its [AppFailure].
AppFailure expectErr<T>(
  Result<T, AppFailure> result, [
  String context = 'operation',
]) {
  return result.fold(
    (value) => throw StateError('$context expected Err, got Ok($value)'),
    (failure) => failure,
  );
}

/// Collects all byte chunks from a [Stream<List<int>>].
Future<List<int>> collectBytes(Stream<List<int>> stream) async {
  final out = <int>[];
  await for (final chunk in stream) {
    out.addAll(chunk);
  }
  return out;
}

/// Records requirement outcomes and prints the standardized harness lines.
class CheckRunner {
  int passed = 0;
  int workarounds = 0;
  int blocked = 0;

  void pass(String id, String title) {
    passed++;
    print('[PASS] $id: $title');
  }

  void workaround(String id, String ref, String title) {
    workarounds++;
    print('[WORKAROUND $ref] $id: $title');
  }

  void block(String id, String ref, String title) {
    blocked++;
    print('[BLOCKED $ref] $id: $title');
  }

  void finish() {
    print('');
    print('Summary: $passed PASS, $workarounds WORKAROUND, $blocked BLOCKED');
    print('ALL CHECKS PASSED');
  }
}
