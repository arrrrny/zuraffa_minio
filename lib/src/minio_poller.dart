import 'dart:async';
import 'dart:convert';

import 'package:xml/xml.dart' as xml;
import 'package:zuraffa_minio/src/minio_client.dart';

class NotificationPoller {
  NotificationPoller(
    this._client,
    this.bucket,
    this.prefix,
    this.suffix,
    this.events,
  );

  final MinioClient _client;
  final String bucket;
  final String? prefix;
  final String? suffix;
  final List<String>? events;

  final _eventStream = StreamController<Map<String, Object?>>.broadcast();
  Stream<Map<String, Object?>> get stream => _eventStream.stream;

  bool _stop = true;

  /// The subscription of the notification request in flight, if any.
  ///
  /// [stop] alone cannot interrupt a long-poll request: the loop observes
  /// [_stop] only when the next chunk arrives. [dispose] cancels this
  /// subscription so the HTTP connection is closed at once instead of
  /// outliving the poller.
  StreamSubscription<List<int>>? _request;

  /// Completes when the request in [_request] ends, errors or is cancelled.
  Completer<void>? _requestDone;

  /// The keys of the events that were delivered already.
  ///
  /// A listener re-requests the notification stream every time the server
  /// closes it, and the server happily replays the events it still has
  /// buffered — the whole batch, not only the last one of it. Without this
  /// guard every event of a replayed batch arrives twice.
  ///
  /// The set is bounded: the keys of the last [deliveredEventMemory] events
  /// are kept, which is more than a replayed batch holds.
  final Set<String> _deliveredEventKeys = <String>{};

  /// How many event keys are remembered.
  static const int deliveredEventMemory = 1000;

  bool get isStarted {
    return !_stop;
  }

  /// Starts the polling.
  Future<void> start() async {
    _stop = false;
    while (!_stop) {
      await _checkForChanges();
    }
  }

  /// Stops the polling.
  void stop() {
    _stop = true;
  }

  /// Stops the polling, cancels the request in flight and closes [stream].
  ///
  /// A broadcast controller keeps its listeners and the events it buffered
  /// until it is closed, so [stop] alone leaks the stream. A long-poll
  /// request in flight is held by its subscription, so [stop] alone leaves
  /// its HTTP connection open until the server sends data or closes it; this
  /// cancels it first. Call this when the notifications are no longer needed.
  Future<void> dispose() async {
    stop();
    final request = _request;
    final done = _requestDone;
    _request = null;
    _requestDone = null;
    await request?.cancel();
    // Wake _checkForChanges: its loop then observes _stop and exits.
    if (done != null && !done.isCompleted) done.complete();
    await _eventStream.close();
  }

  Future<void> _checkForChanges() async {
    // Don't continue if we're looping again but are cancelled.
    if (_stop) return;

    final queries = {
      if (prefix != null) 'prefix': prefix,
      if (suffix != null) 'suffix': suffix,
      if (events != null) 'events': events,
    };

    final respStream = await _client.requestStream(
      method: 'GET',
      bucket: bucket,
      queries: queries,
    );

    // dispose() ran while the request was in flight: release the response
    // instead of listening to a stream nobody wants anymore.
    if (_stop) {
      await respStream.stream.listen(null).cancel();
      return;
    }

    final done = Completer<void>();
    _requestDone = done;
    _request = respStream.stream.listen(
      (resp) {
        if (_stop) return;

        final chunk = utf8.decode(resp);
        if (chunk.trim().isEmpty) return;

        for (final record in parseNotificationRecords(chunk)) {
          final key = eventKey(record);
          if (key != null) {
            if (!_deliveredEventKeys.add(key)) continue;
            if (_deliveredEventKeys.length > deliveredEventMemory) {
              _deliveredEventKeys.remove(_deliveredEventKeys.first);
            }
          }
          _eventStream.add(record);
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!done.isCompleted) done.completeError(error, stackTrace);
      },
      onDone: () {
        if (!done.isCompleted) done.complete();
      },
      cancelOnError: true,
    );

    try {
      await done.future;
    } finally {
      final request = _request;
      _request = null;
      _requestDone = null;
      await request?.cancel();
    }
  }
}

/// Parses the payload of a bucket notification into event records.
///
/// Two wire formats are in the wild and both have to be understood:
///
/// * JSON - `{"Records": [ ... ]}` - what current MinIO servers send.
/// * XML - `<Notification><Event> ... </Event></Notification>` - what older
///   MinIO servers sent and what the reporter of upstream issue #6 ran into.
///   Upstream called `json.decode` on that payload and died with
///   `FormatException: Unexpected character (at character 1)`.
///
/// The XML variant comes in two flavours: the event itself is JSON inside an
/// `<Event>` element, or the event fields are plain XML child elements. Both
/// are handled.
List<Map<String, Object?>> parseNotificationRecords(String payload) {
  final trimmed = payload.trim();
  if (trimmed.isEmpty) return const [];

  if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
    final decoded = _tryDecodeJson(trimmed);
    if (decoded != null) return _recordsFrom(decoded);
  }

  final xml.XmlDocument document;
  try {
    document = xml.XmlDocument.parse(trimmed);
  } on xml.XmlException {
    return const [];
  }

  final records = <Map<String, Object?>>[];
  for (final event in document.findAllElements('Event')) {
    // Only the outermost event element carries the payload.
    final parent = event.parent;
    if (parent is xml.XmlElement && parent.name.local == 'Event') continue;

    final inner = event.innerText.trim();
    if (inner.isNotEmpty) {
      final decoded = _tryDecodeJson(inner);
      if (decoded != null) {
        records.addAll(_recordsFrom(decoded));
        continue;
      }
    }

    var found = false;
    for (final nested in event.findAllElements('Event')) {
      final text = nested.innerText.trim();
      if (text.isEmpty) continue;
      final decoded = _tryDecodeJson(text);
      if (decoded == null) continue;
      records.addAll(_recordsFrom(decoded));
      found = true;
    }
    if (found) continue;

    final map = _elementToMap(event);
    if (map.isNotEmpty) records.add(map);
  }

  return records;
}

/// A key that identifies an event, used to drop the replays a listener
/// receives when it re-opens the notification stream.
String? eventKey(Map<String, Object?> record) {
  final s3 = record['s3'];
  if (s3 is Map) {
    final object = s3['object'];
    if (object is Map) {
      final sequencer = object['sequencer'];
      if (sequencer is String && sequencer.isNotEmpty) {
        return '${record['eventName']}/$sequencer';
      }
    }
  }
  final eventTime = record['eventTime'];
  if (eventTime is String && eventTime.isNotEmpty) {
    return '${record['eventName']}/$eventTime';
  }
  return null;
}

Object? _tryDecodeJson(String text) {
  try {
    return json.decode(text);
  } on FormatException {
    return null;
  }
}

List<Map<String, Object?>> _recordsFrom(Object? decoded) {
  if (decoded is Map<String, Object?>) {
    final records = decoded['Records'];
    if (records is List) {
      return records
          .whereType<Map<String, Object?>>()
          .map(_asStringKeys)
          .toList();
    }
    return [_asStringKeys(decoded)];
  }
  if (decoded is List) {
    return decoded
        .whereType<Map<String, Object?>>()
        .map(_asStringKeys)
        .toList();
  }
  return const [];
}

Map<String, Object?> _asStringKeys(Map<String, Object?> value) {
  return <String, Object?>{
    for (final entry in value.entries) entry.key.toString(): entry.value,
  };
}

Map<String, Object?> _elementToMap(xml.XmlElement element) {
  final map = <String, Object?>{};
  for (final child in element.children.whereType<xml.XmlElement>()) {
    final hasChildren = child.children.whereType<xml.XmlElement>().isNotEmpty;
    map[child.name.local] = hasChildren
        ? _elementToMap(child)
        : child.innerText.trim();
  }
  if (map.isEmpty) {
    return {element.name.local: element.innerText.trim()};
  }
  return map;
}
