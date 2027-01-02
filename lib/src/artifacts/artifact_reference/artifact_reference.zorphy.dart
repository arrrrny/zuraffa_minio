// dart format width=80
part of 'artifact_reference.dart';

// ignore_for_file: type=lint
final class _ZorphyCopyWithSentinel {
  const _ZorphyCopyWithSentinel();
}

const Object _sentinel = _ZorphyCopyWithSentinel();
bool _zorphyCopyWithIdentical(Object? a, Object? b) {
  return identical(a, b);
}

final class ArtifactReference
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const ArtifactReference.fromTrusted({
    required this.key,
    required this.size,
    this.sha256,
    this.contentType,
    this.etag,
    this.retention,
  });

  final String key;

  final int size;

  final String? sha256;

  final String? contentType;

  final String? etag;

  final ArtifactRetention? retention;

  static const ArtifactReferenceLenses lenses = ArtifactReferenceLenses();

  static const ZorphyValueDescriptor<ArtifactReference> descriptor =
      _ArtifactReferenceDescriptor._();

  static const String keyPointer = '/key';

  static const String sizePointer = '/size';

  static const String sha256Pointer = '/sha256';

  static const String contentTypePointer = '/contentType';

  static const String etagPointer = '/etag';

  static const String retentionPointer = '/retention';

  ArtifactReferenceCopyWith get copyWith => _ArtifactReferenceCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ArtifactReference &&
        this.key == other.key &&
        this.size == other.size &&
        this.sha256 == other.sha256 &&
        this.contentType == other.contentType &&
        this.etag == other.etag &&
        this.retention == other.retention;
  }

  @override
  int get hashCode =>
      Object.hashAll([key, size, sha256, contentType, etag, retention]);

  @override
  String toString() =>
      'ArtifactReference(key: ${key}, size: ${size}, sha256: ${sha256}, contentType: ${contentType}, etag: ${etag}, retention: ${retention})';

  static ZorphyBoundaryResult<ArtifactReference> fromWire(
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
      return BoundaryErr<ArtifactReference>(
        targetType: 'ArtifactReference',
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
        if (!<String>{
          'key',
          'size',
          'sha256',
          'contentType',
          'etag',
          'retention',
        }.contains(key)) {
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
    final Object? raw_key = rawMap['key'];
    final String? _key = _boundaryAs<String>(raw_key, keyPointer, violations);
    final Object? raw_size = rawMap['size'];
    final int? _size = _boundaryAs<int>(raw_size, sizePointer, violations);
    final Object? raw_sha256 = rawMap['sha256'];
    String? _sha256;
    if (raw_sha256 != null) {
      _sha256 = _boundaryAs<String>(raw_sha256, sha256Pointer, violations);
    }
    final Object? raw_contentType = rawMap['contentType'];
    String? _contentType;
    if (raw_contentType != null) {
      _contentType = _boundaryAs<String>(
        raw_contentType,
        contentTypePointer,
        violations,
      );
    }
    final Object? raw_etag = rawMap['etag'];
    String? _etag;
    if (raw_etag != null) {
      _etag = _boundaryAs<String>(raw_etag, etagPointer, violations);
    }
    final Object? raw_retention = rawMap['retention'];
    ArtifactRetention? _retention;
    if (raw_retention != null) {
      final map_retention = _boundaryObject(
        raw_retention,
        retentionPointer,
        violations,
      );
      if (map_retention != null) {
        ArtifactRetention.fromWire(
          map_retention,
          mode: mode,
          depth: depth + 1,
          maxDepth: maxDepth,
        ).fold(
          (value) {
            _retention = value;
          },
          (error) => violations.addAll(
            _boundaryPrefix(error.violations, retentionPointer),
          ),
        );
      }
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<ArtifactReference>(
        targetType: 'ArtifactReference',
        violations: violations,
      );
    }
    return BoundaryOk<ArtifactReference>(
      ArtifactReference.fromTrusted(
        key: _key!,
        size: _size!,
        sha256: _sha256,
        contentType: _contentType,
        etag: _etag,
        retention: _retention,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding ArtifactReference',
      );
    }
    final map = <String, Object?>{};
    map['key'] = this.key;
    map['size'] = this.size;
    final _sha256 = this.sha256;
    if (_sha256 != null) {
      map['sha256'] = _sha256;
    }
    final _contentType = this.contentType;
    if (_contentType != null) {
      map['contentType'] = _contentType;
    }
    final _etag = this.etag;
    if (_etag != null) {
      map['etag'] = _etag;
    }
    final _retention = this.retention;
    if (_retention != null) {
      map['retention'] = _retention.toWire(
        depth: depth + 1,
        maxDepth: maxDepth,
      );
    }
    return map;
  }

  static ZorphyBoundaryResult<ArtifactReference> fromJson(
    Map<String, dynamic> json,
  ) {
    return ArtifactReference.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ArtifactReference].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ArtifactReference, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/retention/')) {
        final nested = ArtifactRetention.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<ArtifactReference, Object?>(
          path: retentionPointer + nested.path,
          get: (root) {
            final retention = root.retention;
            return retention == null ? null : nested.get(retention);
          },
          set: (root, value) {
            final retention = root.retention;
            if (retention == null) return root;
            if (value == null) return root;
            return root.copyWith(retention: nested.set(retention, value));
          },
        );
      }
    }
    return switch (pointer) {
      keyPointer => ZorphyLens<ArtifactReference, Object?>(
        path: keyPointer,
        get: (root) => root.key,
        set: (root, value) => root.copyWith(key: value as String),
      ),
      sizePointer => ZorphyLens<ArtifactReference, Object?>(
        path: sizePointer,
        get: (root) => root.size,
        set: (root, value) => root.copyWith(size: value as int),
      ),
      sha256Pointer => ZorphyLens<ArtifactReference, Object?>(
        path: sha256Pointer,
        get: (root) => root.sha256,
        set: (root, value) => root.copyWith(sha256: value as String?),
      ),
      contentTypePointer => ZorphyLens<ArtifactReference, Object?>(
        path: contentTypePointer,
        get: (root) => root.contentType,
        set: (root, value) => root.copyWith(contentType: value as String?),
      ),
      etagPointer => ZorphyLens<ArtifactReference, Object?>(
        path: etagPointer,
        get: (root) => root.etag,
        set: (root, value) => root.copyWith(etag: value as String?),
      ),
      retentionPointer => ZorphyLens<ArtifactReference, Object?>(
        path: retentionPointer,
        get: (root) => root.retention,
        set: (root, value) =>
            root.copyWith(retention: value as ArtifactRetention?),
      ),
      _ => null,
    };
  }
}

abstract interface class ArtifactReferenceCopyWith {
  ArtifactReference call({
    String? key,
    int? size,
    Object? sha256 = _sentinel,
    Object? contentType = _sentinel,
    Object? etag = _sentinel,
    Object? retention = _sentinel,
  });
}

final class _ArtifactReferenceCopyWith implements ArtifactReferenceCopyWith {
  const _ArtifactReferenceCopyWith(this._value);

  final ArtifactReference _value;

  @override
  ArtifactReference call({
    Object? key,
    Object? size,
    Object? sha256 = _sentinel,
    Object? contentType = _sentinel,
    Object? etag = _sentinel,
    Object? retention = _sentinel,
  }) {
    _value;
    return ArtifactReference.fromTrusted(
      key: key == null ? _value.key : key as String,
      size: size == null ? _value.size : size as int,
      sha256: _zorphyCopyWithIdentical(sha256, _sentinel)
          ? _value.sha256
          : sha256 as String?,
      contentType: _zorphyCopyWithIdentical(contentType, _sentinel)
          ? _value.contentType
          : contentType as String?,
      etag: _zorphyCopyWithIdentical(etag, _sentinel)
          ? _value.etag
          : etag as String?,
      retention: _zorphyCopyWithIdentical(retention, _sentinel)
          ? _value.retention
          : retention as ArtifactRetention?,
    );
  }
}

class ArtifactReferenceMockData {
  ArtifactReferenceMockData._();

  static ArtifactReference single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'ArtifactReferenceMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return ArtifactReference.fromTrusted(
      key: 'key-${seed}',
      size: seed % 97 + 753,
      sha256: 'sha256-${seed}',
      contentType: 'contenttype-${seed}',
      etag: 'etag-${seed}',
      retention: ArtifactRetentionMockData.maybeSingle(
        seed: seed,
        depth: depth + 1,
      ),
    );
  }

  static ArtifactReference? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ArtifactReference> list({int count = 10}) {
    return List<ArtifactReference>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ArtifactReferenceWireFixtures {
  ArtifactReferenceWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ArtifactReferenceMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('key'));
    maps.add(Map<String, Object?>.of(base)..['key'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('size'));
    maps.add(Map<String, Object?>.of(base)..['size'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..['sha256'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['contentType'] = 12345);
    maps.add(Map<String, Object?>.of(base)..['etag'] = 12345);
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

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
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

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [ArtifactReference] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ArtifactReference.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ArtifactReferenceLenses {
  const ArtifactReferenceLenses();

  ZorphyLens<ArtifactReference, String> get key =>
      const ZorphyLens<ArtifactReference, String>(
        path: ArtifactReference.keyPointer,
        get: _getKey,
        set: _setKey,
      );

  static String _getKey(ArtifactReference root) => root.key;

  static ArtifactReference _setKey(ArtifactReference root, String value) =>
      root.copyWith(key: value);

  ZorphyLens<ArtifactReference, int> get size =>
      const ZorphyLens<ArtifactReference, int>(
        path: ArtifactReference.sizePointer,
        get: _getSize,
        set: _setSize,
      );

  static int _getSize(ArtifactReference root) => root.size;

  static ArtifactReference _setSize(ArtifactReference root, int value) =>
      root.copyWith(size: value);

  ZorphyLens<ArtifactReference, String?> get sha256 =>
      const ZorphyLens<ArtifactReference, String?>(
        path: ArtifactReference.sha256Pointer,
        get: _getSha256,
        set: _setSha256,
      );

  static String? _getSha256(ArtifactReference root) => root.sha256;

  static ArtifactReference _setSha256(ArtifactReference root, String? value) =>
      root.copyWith(sha256: value);

  ZorphyLens<ArtifactReference, String?> get contentType =>
      const ZorphyLens<ArtifactReference, String?>(
        path: ArtifactReference.contentTypePointer,
        get: _getContentType,
        set: _setContentType,
      );

  static String? _getContentType(ArtifactReference root) => root.contentType;

  static ArtifactReference _setContentType(
    ArtifactReference root,
    String? value,
  ) => root.copyWith(contentType: value);

  ZorphyLens<ArtifactReference, String?> get etag =>
      const ZorphyLens<ArtifactReference, String?>(
        path: ArtifactReference.etagPointer,
        get: _getEtag,
        set: _setEtag,
      );

  static String? _getEtag(ArtifactReference root) => root.etag;

  static ArtifactReference _setEtag(ArtifactReference root, String? value) =>
      root.copyWith(etag: value);

  ZorphyLens<ArtifactReference, ArtifactRetention?> get retention =>
      const ZorphyLens<ArtifactReference, ArtifactRetention?>(
        path: ArtifactReference.retentionPointer,
        get: _getRetention,
        set: _setRetention,
      );

  static ArtifactRetention? _getRetention(ArtifactReference root) =>
      root.retention;

  static ArtifactReference _setRetention(
    ArtifactReference root,
    ArtifactRetention? value,
  ) => root.copyWith(retention: value);
}

/// Typed field descriptors over [ArtifactReference] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `ArtifactReferenceFields.all`.
abstract final class ArtifactReferenceFields {
  static const ZorphyField<ArtifactReference, String> key =
      ZorphyField<ArtifactReference, String>(
        name: 'key',
        jsonKey: 'key',
        pointer: ArtifactReference.keyPointer,
        get: _getKey,
        set: _setKey,
      );

  static const ZorphyField<ArtifactReference, int> size =
      ZorphyField<ArtifactReference, int>(
        name: 'size',
        jsonKey: 'size',
        pointer: ArtifactReference.sizePointer,
        get: _getSize,
        set: _setSize,
      );

  static const ZorphyField<ArtifactReference, String?> sha256 =
      ZorphyField<ArtifactReference, String?>(
        name: 'sha256',
        jsonKey: 'sha256',
        pointer: ArtifactReference.sha256Pointer,
        get: _getSha256,
        set: _setSha256,
      );

  static const ZorphyField<ArtifactReference, String?> contentType =
      ZorphyField<ArtifactReference, String?>(
        name: 'contentType',
        jsonKey: 'contentType',
        pointer: ArtifactReference.contentTypePointer,
        get: _getContentType,
        set: _setContentType,
      );

  static const ZorphyField<ArtifactReference, String?> etag =
      ZorphyField<ArtifactReference, String?>(
        name: 'etag',
        jsonKey: 'etag',
        pointer: ArtifactReference.etagPointer,
        get: _getEtag,
        set: _setEtag,
      );

  static const ZorphyField<ArtifactReference, ArtifactRetention?> retention =
      ZorphyField<ArtifactReference, ArtifactRetention?>(
        name: 'retention',
        jsonKey: 'retention',
        pointer: ArtifactReference.retentionPointer,
        get: _getRetention,
        set: _setRetention,
      );

  static final List<ZorphyField<ArtifactReference, Object?>> all =
      List.unmodifiable([
        key.asObject,
        size.asObject,
        sha256.asObject,
        contentType.asObject,
        etag.asObject,
        retention.asObject,
      ]);

  static String _getKey(ArtifactReference root) => root.key;

  static ArtifactReference _setKey(ArtifactReference root, String value) =>
      root.copyWith(key: value);

  static int _getSize(ArtifactReference root) => root.size;

  static ArtifactReference _setSize(ArtifactReference root, int value) =>
      root.copyWith(size: value);

  static String? _getSha256(ArtifactReference root) => root.sha256;

  static ArtifactReference _setSha256(ArtifactReference root, String? value) =>
      root.copyWith(sha256: value);

  static String? _getContentType(ArtifactReference root) => root.contentType;

  static ArtifactReference _setContentType(
    ArtifactReference root,
    String? value,
  ) => root.copyWith(contentType: value);

  static String? _getEtag(ArtifactReference root) => root.etag;

  static ArtifactReference _setEtag(ArtifactReference root, String? value) =>
      root.copyWith(etag: value);

  static ArtifactRetention? _getRetention(ArtifactReference root) =>
      root.retention;

  static ArtifactReference _setRetention(
    ArtifactReference root,
    ArtifactRetention? value,
  ) => root.copyWith(retention: value);
}

/// The reflection-free value descriptor for [ArtifactReference] (arrrrny/zorphy#1167).
final class _ArtifactReferenceDescriptor
    implements ZorphyValueDescriptor<ArtifactReference> {
  const _ArtifactReferenceDescriptor._();

  static final List<ZorphyDescriptorField<ArtifactReference, Object?>>
  _descriptorAllFields = [
    (ZorphyDescriptorField<ArtifactReference, Object?>(
      'key',
      (entity) => entity.key,
      (entity, value) => entity.copyWith(key: value as String),
    )),
    (ZorphyDescriptorField<ArtifactReference, Object?>(
      'size',
      (entity) => entity.size,
      (entity, value) => entity.copyWith(size: value as int),
    )),
    (ZorphyDescriptorField<ArtifactReference, Object?>(
      'sha256',
      (entity) => entity.sha256,
      (entity, value) => entity.copyWith(sha256: value as String?),
    )),
    (ZorphyDescriptorField<ArtifactReference, Object?>(
      'contentType',
      (entity) => entity.contentType,
      (entity, value) => entity.copyWith(contentType: value as String?),
    )),
    (ZorphyDescriptorField<ArtifactReference, Object?>(
      'etag',
      (entity) => entity.etag,
      (entity, value) => entity.copyWith(etag: value as String?),
    )),
    (ZorphyDescriptorField<ArtifactReference, Object?>(
      'retention',
      (entity) => entity.retention,
      (entity, value) =>
          entity.copyWith(retention: value as ArtifactRetention?),
    )),
  ];

  static final List<String> _descriptorPointers = [
    ArtifactReference.keyPointer,
    ArtifactReference.sizePointer,
    ArtifactReference.sha256Pointer,
    ArtifactReference.contentTypePointer,
    ArtifactReference.etagPointer,
    ArtifactReference.retentionPointer,
  ];

  static final List<String> _descriptorWirePointers = [
    ArtifactReference.keyPointer,
    ArtifactReference.sizePointer,
    ArtifactReference.sha256Pointer,
    ArtifactReference.contentTypePointer,
    ArtifactReference.etagPointer,
    ArtifactReference.retentionPointer,
  ];

  String get typeName {
    return 'ArtifactReference';
  }

  List<ZorphyDescriptorField<ArtifactReference, Object?>> get fields {
    return [
      ZorphyDescriptorField<ArtifactReference, Object?>(
        'key',
        (entity) => entity.key,
        (entity, value) => entity.copyWith(key: value as String),
      ),
      ZorphyDescriptorField<ArtifactReference, Object?>(
        'size',
        (entity) => entity.size,
        (entity, value) => entity.copyWith(size: value as int),
      ),
      ZorphyDescriptorField<ArtifactReference, Object?>(
        'sha256',
        (entity) => entity.sha256,
        (entity, value) => entity.copyWith(sha256: value as String?),
      ),
      ZorphyDescriptorField<ArtifactReference, Object?>(
        'contentType',
        (entity) => entity.contentType,
        (entity, value) => entity.copyWith(contentType: value as String?),
      ),
      ZorphyDescriptorField<ArtifactReference, Object?>(
        'etag',
        (entity) => entity.etag,
        (entity, value) => entity.copyWith(etag: value as String?),
      ),
      ZorphyDescriptorField<ArtifactReference, Object?>(
        'retention',
        (entity) => entity.retention,
        (entity, value) =>
            entity.copyWith(retention: value as ArtifactRetention?),
      ),
    ];
  }

  Map<String, Object?> toWire(ArtifactReference entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<ArtifactReference> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return ArtifactReference.fromWire(raw, mode: mode);
  }

  ZorphyDescriptorField<ArtifactReference, Object?>? fieldByPath(
    String jsonPointer,
  ) {
    return _descriptorByPointer(jsonPointer);
  }

  static ZorphyDescriptorField<ArtifactReference, Object?>?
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
