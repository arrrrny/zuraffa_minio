// dart format width=80
part of 'artifact_retention.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ArtifactRetention
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ArtifactRetention.fromTrusted({this.retainUntil, this.policy});

  final DateTime? retainUntil;

  final String? policy;

  static const ArtifactRetentionLenses lenses = ArtifactRetentionLenses();

  static const ZorphyValueDescriptor<ArtifactRetention> descriptor =
      _ArtifactRetentionDescriptor._();

  static const String retainUntilPointer = '/retainUntil';

  static const String policyPointer = '/policy';

  ArtifactRetentionCopyWith get copyWith => _ArtifactRetentionCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ArtifactRetention &&
        this.retainUntil == other.retainUntil &&
        this.policy == other.policy;
  }

  @override
  int get hashCode => Object.hashAll([retainUntil, policy]);

  @override
  String toString() =>
      'ArtifactRetention(retainUntil: ${retainUntil}, policy: ${policy})';

  static ZorphyBoundaryResult<ArtifactRetention> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<ArtifactRetention>(
        targetType: 'ArtifactRetention',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'retainUntil', 'policy'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_retainUntil = rawMap['retainUntil'];
    DateTime? _retainUntil;
    if (raw_retainUntil != null) {
      _retainUntil = _boundaryDateTime(
        raw_retainUntil,
        retainUntilPointer,
        violations,
      );
    }
    final Object? raw_policy = rawMap['policy'];
    String? _policy;
    if (raw_policy != null) {
      _policy = _boundaryAs<String>(raw_policy, policyPointer, violations);
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ArtifactRetention>(
        targetType: 'ArtifactRetention',
        violations: violations,
      );
    }
    return BoundaryOk<ArtifactRetention>(
      ArtifactRetention.fromTrusted(retainUntil: _retainUntil, policy: _policy),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ArtifactRetention',
      );
    }
    final map = <String, Object?>{};
    final _retainUntil = this.retainUntil;
    if (_retainUntil != null) {
      map['retainUntil'] = _retainUntil.toIso8601String();
    }
    final _policy = this.policy;
    if (_policy != null) {
      map['policy'] = _policy;
    }
    return map;
  }

  static ZorphyBoundaryResult<ArtifactRetention> fromJson(
    Map<String, dynamic> json,
  ) {
    return ArtifactRetention.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ArtifactRetention].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ArtifactRetention, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      retainUntilPointer => ZorphyLens<ArtifactRetention, Object?>(
        path: retainUntilPointer,
        get: (root) => root.retainUntil,
        set: (root, value) => root.copyWith(retainUntil: value as DateTime?),
      ),
      policyPointer => ZorphyLens<ArtifactRetention, Object?>(
        path: policyPointer,
        get: (root) => root.policy,
        set: (root, value) => root.copyWith(policy: value as String?),
      ),
      _ => null,
    };
  }
}

abstract interface class ArtifactRetentionCopyWith {
  ArtifactRetention call({
    Object? retainUntil = _sentinel,
    Object? policy = _sentinel,
  });
}

final class _ArtifactRetentionCopyWith implements ArtifactRetentionCopyWith {
  const _ArtifactRetentionCopyWith(this._value);

  final ArtifactRetention _value;

  @override
  ArtifactRetention call({
    Object? retainUntil = _sentinel,
    Object? policy = _sentinel,
  }) {
    _value;
    return ArtifactRetention.fromTrusted(
      retainUntil: _zorphyCopyWithIdentical(retainUntil, _sentinel)
          ? _value.retainUntil
          : retainUntil as DateTime?,
      policy: _zorphyCopyWithIdentical(policy, _sentinel)
          ? _value.policy
          : policy as String?,
    );
  }
}

class ArtifactRetentionMockData {
  ArtifactRetentionMockData._();

  static ArtifactRetention single({int seed = 0, int depth = 0}) {
    return ArtifactRetention.fromTrusted(
      retainUntil: DateTime.utc(2026, 1, 1).add(Duration(hours: seed + 257)),
      policy: 'policy-${seed}',
    );
  }

  static ArtifactRetention? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ArtifactRetention> list({int count = 10}) {
    return List<ArtifactRetention>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ArtifactRetentionWireFixtures {
  ArtifactRetentionWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ArtifactRetentionMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..['retainUntil'] = 'not-a-datetime');
    maps.add(Map<String, Object?>.of(base)..['policy'] = 12345);
    return maps;
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: '$T',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

DateTime? _boundaryDateTime(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed;
    }
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'DateTime (ISO-8601 String)',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [ArtifactRetention] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ArtifactRetention.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ArtifactRetentionLenses {
  const ArtifactRetentionLenses();

  ZorphyLens<ArtifactRetention, DateTime?> get retainUntil =>
      const ZorphyLens<ArtifactRetention, DateTime?>(
        path: ArtifactRetention.retainUntilPointer,
        get: _getRetainUntil,
        set: _setRetainUntil,
      );

  static DateTime? _getRetainUntil(ArtifactRetention root) => root.retainUntil;

  static ArtifactRetention _setRetainUntil(
    ArtifactRetention root,
    DateTime? value,
  ) => root.copyWith(retainUntil: value);

  ZorphyLens<ArtifactRetention, String?> get policy =>
      const ZorphyLens<ArtifactRetention, String?>(
        path: ArtifactRetention.policyPointer,
        get: _getPolicy,
        set: _setPolicy,
      );

  static String? _getPolicy(ArtifactRetention root) => root.policy;

  static ArtifactRetention _setPolicy(ArtifactRetention root, String? value) =>
      root.copyWith(policy: value);
}

/// Typed field descriptors over [ArtifactRetention] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ArtifactRetentionFields.all`.
abstract final class ArtifactRetentionFields {
  static const ZorphyField<ArtifactRetention, DateTime?> retainUntil =
      ZorphyField<ArtifactRetention, DateTime?>(
        name: 'retainUntil',
        jsonKey: 'retainUntil',
        pointer: ArtifactRetention.retainUntilPointer,
        get: _getRetainUntil,
        set: _setRetainUntil,
      );

  static const ZorphyField<ArtifactRetention, String?> policy =
      ZorphyField<ArtifactRetention, String?>(
        name: 'policy',
        jsonKey: 'policy',
        pointer: ArtifactRetention.policyPointer,
        get: _getPolicy,
        set: _setPolicy,
      );

  static final List<ZorphyField<ArtifactRetention, Object?>> all =
      List.unmodifiable([retainUntil.asObject, policy.asObject]);

  static DateTime? _getRetainUntil(ArtifactRetention root) => root.retainUntil;

  static ArtifactRetention _setRetainUntil(
    ArtifactRetention root,
    DateTime? value,
  ) => root.copyWith(retainUntil: value);

  static String? _getPolicy(ArtifactRetention root) => root.policy;

  static ArtifactRetention _setPolicy(ArtifactRetention root, String? value) =>
      root.copyWith(policy: value);
}

/// The reflection-free value descriptor for [ArtifactRetention] (arrrrny/zorphy#1167).
final class _ArtifactRetentionDescriptor
    implements ZorphyValueDescriptor<ArtifactRetention> {
  const _ArtifactRetentionDescriptor._();

  static final List<ZorphyDescriptorField<ArtifactRetention, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ArtifactRetention, Object?>(
      'retainUntil',
      (entity) => entity.retainUntil,
      (entity, value) => entity.copyWith(retainUntil: value as DateTime?),
    )),
    (ZorphyDescriptorField<ArtifactRetention, Object?>(
      'policy',
      (entity) => entity.policy,
      (entity, value) => entity.copyWith(policy: value as String?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ArtifactRetention.retainUntilPointer,
    ArtifactRetention.policyPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ArtifactRetention.retainUntilPointer,
    ArtifactRetention.policyPointer,
  ];

  String get typeName {
    return 'ArtifactRetention';
  }

  List<ZorphyDescriptorField<ArtifactRetention, Object?>> get fields {
    return [
      ZorphyDescriptorField<ArtifactRetention, Object?>(
        'retainUntil',
        (entity) => entity.retainUntil,
        (entity, value) => entity.copyWith(retainUntil: value as DateTime?),
      ),
      ZorphyDescriptorField<ArtifactRetention, Object?>(
        'policy',
        (entity) => entity.policy,
        (entity, value) => entity.copyWith(policy: value as String?),
      ),
    ];
  }

  Map<String, Object?> toWire(ArtifactRetention entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ArtifactRetention> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ArtifactRetention.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ArtifactRetention, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ArtifactRetention, Object?>?
  _descriptorByPointer(String pointer) {
    final trimmed = pointer.startsWith('/') ? pointer.substring(1) : pointer;
    final tokens = trimmed
        .split('/')
        .map((t) => t.replaceAll('~1', '/').replaceAll('~0', '~'))
        .toList();
    final canonical = '/${tokens.join('/')}';
    for (var i = 0; i < _descriptorAllFields.length; i++) {
      if (_descriptorPointers[i] == canonical ||
          _descriptorWirePointers[i] == canonical) {
        return _descriptorAllFields[i];
      }
    }
    return null;
  }
}
