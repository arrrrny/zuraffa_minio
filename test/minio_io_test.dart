import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:zuraffa_minio/io.dart';
import 'package:zuraffa_minio/minio.dart';
import 'package:zuraffa_minio/models.dart' as models;
import 'package:zuraffa_minio/src/io_helpers.dart';
import 'package:zuraffa_minio/src/minio.dart';

/// A [MinioUpstream] whose metadata answers without a server and whose range request
/// fails the way a 404 or a dropped connection does.
class _FailingMinio extends MinioUpstream {
  _FailingMinio()
    : super(
        endPoint: '127.0.0.1',
        accessKey: 'accesskey',
        secretKey: 'secretkey',
        useSSL: false,
      );

  @override
  Future<models.StatObjectResult> statObject(
    String bucket,
    String object, {
    bool retrieveAcls = true,
  }) async => models.StatObjectResult(etag: 'etag', size: 10);

  @override
  Future<MinioByteStream> getPartialObject(
    String bucket,
    String object, [
    int? offset,
    int? length,
    void Function(int bytesRead, int? totalBytes)? onProgress,
  ]) async {
    throw MinioError('the range request failed');
  }
}

/// A [MinioUpstream] that answers metadata, range and upload requests from fields,
/// recording the arguments each call received.
///
/// The recorded arguments are what a call-site test asserts on: a mutant that
/// swaps two arguments of the same type produces the same types and the same
/// return value, so only the recorded order can tell it apart.
class _RecordingMinio extends MinioUpstream {
  _RecordingMinio({this.size = 10, this.payload = const <int>[]})
    : super(
        endPoint: '127.0.0.1',
        accessKey: 'accesskey',
        secretKey: 'secretkey',
        useSSL: false,
      );

  /// The size [statObject] reports for the object.
  final int size;

  /// The object's bytes; [getPartialObject] serves them from the offset on.
  final List<int> payload;

  final List<(String, String)> statCalls = [];
  final List<(String, String, int)> partialCalls = [];
  final List<int?> putSizes = [];
  final List<Map<String, String>?> putMetadata = [];
  final List<int> putBytes = [];

  @override
  Future<models.StatObjectResult> statObject(
    String bucket,
    String object, {
    bool retrieveAcls = true,
  }) async {
    statCalls.add((bucket, object));
    return models.StatObjectResult(etag: 'etag', size: size);
  }

  @override
  Future<MinioByteStream> getPartialObject(
    String bucket,
    String object, [
    int? offset,
    int? length,
    void Function(int bytesRead, int? totalBytes)? onProgress,
  ]) async {
    partialCalls.add((bucket, object, offset ?? 0));
    final from = (offset ?? 0).clamp(0, payload.length);
    final slice = payload.sublist(from);
    return MinioByteStream.fromStream(
      stream: Stream<List<int>>.value(slice),
      contentLength: slice.length,
    );
  }

  @override
  Future<String> putObject(
    String bucket,
    String object,
    Stream<Uint8List> data, {
    int? size,
    int? chunkSize,
    Map<String, String>? metadata,
    void Function(int)? onProgress,
    int maxParallelUploads = 1,
  }) async {
    putSizes.add(size);
    putMetadata.add(metadata);
    // Drain the stream: the forwarding in fPutObject is only judged when the
    // uploaded bytes are actually read.
    await for (final chunk in data) {
      putBytes.addAll(chunk);
    }
    return 'etag';
  }
}

/// An [IOSink] that records what was written and whether it was closed.
///
/// [addStream] fails when [failAddStream] is set, which is what a failed
/// download looks like to the sink: `Stream.pipe` reports the error and never
/// closes it.
class _RecordingSink implements IOSink {
  final List<int> bytes = <int>[];
  final _done = Completer<void>();

  bool closed = false;
  bool failAddStream = false;

  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    await for (final chunk in stream) {
      bytes.addAll(chunk);
    }
    if (failAddStream) throw StateError('the request failed');
  }

  @override
  void add(List<int> data) => bytes.addAll(data);

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}

  @override
  Future<void> close() async {
    closed = true;
    if (!_done.isCompleted) _done.complete();
  }

  @override
  Future<void> get done => _done.future;

  @override
  Future<void> flush() async {}

  @override
  Encoding encoding = utf8;

  @override
  void write(Object? object) {}

  @override
  void writeAll(Iterable<dynamic> objects, [String separator = '']) {}

  @override
  void writeCharCode(int charCode) {}

  @override
  void writeln([Object? object = '']) {}
}

void main() {
  late Directory dir;
  late String target;
  late String partFile;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('zuraffa_minio_io_test');
    target = '${dir.path}/object.bin';
    partFile = '$target.etag.part.minio';
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  group('fGetObject', () {
    test('a failed range request propagates and keeps the part file', () async {
      await expectLater(
        _FailingMinio().fGetObject('bucket', 'object', target),
        throwsA(isA<MinioError>()),
      );

      expect(File(partFile).existsSync(), isTrue);
      expect(File(target).existsSync(), isFalse);
    });

    test('rejects an invalid bucket and object before any request', () async {
      final minio = _RecordingMinio();

      await expectLater(
        minio.fGetObject('', 'object', target),
        throwsA(isA<MinioInvalidBucketNameError>()),
      );
      await expectLater(
        minio.fGetObject('bucket', '', target),
        throwsA(isA<MinioInvalidObjectNameError>()),
      );

      expect(minio.statCalls, isEmpty);
    });

    test('addresses the object under the bucket it was given', () async {
      final minio = _RecordingMinio(
        payload: <int>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
      );

      await minio.fGetObject('bucket-a', 'object-b', target);

      expect(minio.statCalls.single, ('bucket-a', 'object-b'));
      expect(minio.partialCalls.single, ('bucket-a', 'object-b', 0));
      expect(File(target).readAsBytesSync(), <int>[
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
      ]);
    });

    test('resumes a partial download from the part file', () async {
      final minio = _RecordingMinio(
        payload: <int>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
      );
      File(partFile)
        ..createSync(recursive: true)
        ..writeAsBytesSync(<int>[1, 2, 3, 4, 5]);

      await minio.fGetObject('bucket', 'object', target);

      expect(minio.partialCalls.single.$3, 5);
      expect(File(target).readAsBytesSync(), <int>[
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
      ]);
    });

    test(
      'a part file the size of the object is renamed, not fetched',
      () async {
        final minio = _RecordingMinio(size: 5);
        File(partFile)
          ..createSync(recursive: true)
          ..writeAsBytesSync(<int>[1, 2, 3, 4, 5]);

        await minio.fGetObject('bucket', 'object', target);

        expect(minio.partialCalls, isEmpty);
        expect(File(target).readAsBytesSync(), <int>[1, 2, 3, 4, 5]);
        expect(File(partFile).existsSync(), isFalse);
      },
    );

    test(
      'a download shorter than the object is an error, not a file',
      () async {
        final minio = _RecordingMinio(payload: <int>[1, 2, 3]);

        await expectLater(
          minio.fGetObject('bucket', 'object', target),
          throwsA(isA<MinioError>()),
        );

        expect(File(target).existsSync(), isFalse);
      },
    );
  });

  group('fPutObject', () {
    test('rejects an invalid bucket and object', () async {
      final minio = _RecordingMinio();

      await expectLater(
        minio.fPutObject('', 'object', target),
        throwsA(isA<MinioInvalidBucketNameError>()),
      );
      await expectLater(
        minio.fPutObject('bucket', '', target),
        throwsA(isA<MinioInvalidObjectNameError>()),
      );

      expect(minio.putSizes, isEmpty);
    });

    test('refuses a file over the 5 TiB object limit', () async {
      // A sparse file: the size is what fPutObject reads (stat), and no byte
      // of the hole is ever written or read.
      final file = File('${dir.path}/huge.bin');
      final handle = file.openSync(mode: FileMode.write);
      await handle.truncate(5 * 1024 * 1024 * 1024 * 1024 + 1);
      await handle.close();
      final minio = _RecordingMinio();

      await expectLater(
        minio.fPutObject('bucket', 'object', file.path),
        throwsA(isA<MinioError>()),
      );

      expect(minio.putSizes, isEmpty);
    });

    test('forwards the file stream, size and content-type metadata', () async {
      final file = File('${dir.path}/object.txt')
        ..writeAsStringSync('hello, minio');
      final minio = _RecordingMinio();

      await minio.fPutObject('bucket', 'object', file.path);

      expect(minio.putSizes.single, file.lengthSync());
      expect(minio.putBytes, file.readAsBytesSync());
      expect(
        minio.putMetadata.single,
        containsPair('content-type', startsWith('text/plain')),
      );
    });
  });

  group('pipeAndClose', () {
    test('closes the sink when the request succeeds', () async {
      final sink = _RecordingSink();

      await pipeAndClose(Stream.value(<int>[1, 2, 3]), sink);

      expect(sink.bytes, <int>[1, 2, 3]);
      expect(sink.closed, isTrue);
    });

    test('closes the sink when the request fails', () async {
      final sink = _RecordingSink()..failAddStream = true;

      await expectLater(
        pipeAndClose(Stream.value(<int>[1, 2, 3]), sink),
        throwsStateError,
      );

      expect(
        sink.closed,
        isTrue,
        reason: 'a failed download left the sink (and its file) open',
      );
    });
  });
}
