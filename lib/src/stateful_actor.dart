import 'dart:async';
import 'actors_base.dart';

/// A [Messenger] that runs in the local [Isolate] but provides a
/// [Handler] interface.
abstract class LocalActor<M, A> with Handler<M, A>, Messenger<M, A> {
  @override
  FutureOr<A> send(M message) {
    return Future(() => handle(message));
  }

  @override
  FutureOr close() {
    // no-op
  }
}
