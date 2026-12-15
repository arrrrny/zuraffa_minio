import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zuraffa_minio/io.dart';
import 'package:zuraffa_minio/minio.dart';
import 'package:zuraffa_minio/models.dart' as models;
import 'package:zuraffa_minio/src/io_helpers.dart';

/// A [Minio] whose metadata answers without a server and whose range request
/// fails the way a 404 or a dropped connection does.
class _FailingMinio extends Minio {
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
