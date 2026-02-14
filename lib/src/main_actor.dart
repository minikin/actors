import 'dart:async';
import 'dart:isolate';
import 'actors_base.dart';

class _MainActorRequest {
  final int id;
  final Object? content;
  final SendPort replyPort;

  _MainActorRequest(this.id, this.content, this.replyPort);
}

/// A singleton actor that runs on the main isolate.
///
/// This allows worker isolates to communicate back to the main isolate.
class MainActor {
  static SendPort? _port;
  static ReceivePort? _localPort;
  static ReceivePort? _responsePort;
  static final Map<int, Completer> _pendingRequests = {};
  static int _currentId = 0;

  /// Initialize the [MainActor] with a [Handler].
  ///
  /// This must be called in the main isolate.
  static void init(Handler handler) {
    if (_localPort != null) return;
    _localPort = ReceivePort();
    _port = _localPort!.sendPort;
    Actor.setMainActorPort(_port!);
    _localPort!.listen((msg) async {
      if (msg is _MainActorRequest) {
        try {
          var result = await handler.handle(msg.content);
          msg.replyPort.send(ActorMessage(msg.id, result));
        } catch (e, stack) {
          msg.replyPort.send(ActorMessage(msg.id, e, stackTraceString: stack.toString()));
        }
      }
    });
  }

  /// Internal use only.
  static void setPort(SendPort port) => _port = port;

  /// Terminate the [MainActor].
  ///
  /// This must be called in the main isolate.
  static void terminate() {
    _localPort?.close();
    _localPort = null;
    _port = null;
    _responsePort?.close();
    _responsePort = null;
    _pendingRequests.clear();
  }

  /// Send a message to the [MainActor].
  ///
  /// This can be called from any isolate.
  static Future<A> send<M, A>(M message) {
    final port = _port;
    if (port == null) {
      throw StateError('MainActor is not initialized.');
    }
    final id = _currentId++;
    final completer = Completer<A>();
    _pendingRequests[id] = completer;

    if (_responsePort == null) {
      _responsePort = ReceivePort();
      _responsePort!.listen((msg) {
        if (msg is ActorMessage) {
          final pending = _pendingRequests.remove(msg.id);
          if (pending != null) {
            if (msg.isError) {
              pending.completeError(msg.content!, msg.stacktrace);
            } else {
              pending.complete(msg.content);
            }
          }
        }
      });
    }

    port.send(_MainActorRequest(id, message, _responsePort!.sendPort));
    return completer.future;
  }
}
