import 'dart:io';

/// Pipes [data] into [sink], and closes the sink whatever the outcome is.
///
/// `Stream.pipe` closes the sink when the source completes, but a source that
/// fails - a 404, a dropped connection - leaves it open, and with it the file
/// descriptor of the file being written. [IOSink.close] is idempotent, so
/// closing it here is safe for the successful path too.
Future<void> pipeAndClose(Stream<List<int>> data, IOSink sink) async {
  try {
    await data.pipe(sink);
  } finally {
    await sink.close();
  }
}
