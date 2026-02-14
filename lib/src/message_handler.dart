import 'dart:async';
import 'actors_base.dart';
import 'method_call.dart';

/// A [Handler] that can handle messages based on their type.
mixin MessageHandler<M, A> on Handler<M, A> {
  final Map<Type, FutureOr<A> Function(M)> _typeHandlers = {};

  /// This method must be implemented to register handlers.
  ///
  /// It is called automatically by [handle] if no handlers are registered.
  void registerHandlers();

  /// Register a handler for a specific message type.
  void on<T extends M>(FutureOr<A> Function(T) handler) {
    _typeHandlers[T] = (M m) => handler(m as T);
  }

  @override
  FutureOr<A> handle(M message) {
    if (_typeHandlers.isEmpty) {
      registerHandlers();
    }
    final handler = _typeHandlers[message.runtimeType];
    if (handler != null) {
      return handler(message);
    }
    throw Exception('No handler registered for message type ${message.runtimeType}');
  }
}

/// A [Handler] that can handle [MethodCall]s.
mixin MethodHandler on Handler<Object?, Object?> {
  final Map<Symbol, Function> _methodHandlers = {};

  /// This method must be implemented to register handlers.
  ///
  /// It is called automatically by [handle] if no handlers are registered.
  void registerHandlers();

  /// Register a handler for a specific method.
  void register(Symbol method, Function handler) {
    _methodHandlers[method] = handler;
  }

  @override
  FutureOr<Object?> handle(Object? message) {
    if (_methodHandlers.isEmpty) {
      registerHandlers();
    }
    if (message is MethodCall) {
      final handler = _methodHandlers[message.method];
      if (handler != null) {
        return Function.apply(handler, message.positionalArguments, message.namedArguments);
      }
      throw Exception('No handler registered for method ${message.method}');
    }
    throw Exception('MethodHandler can only handle MethodCall messages');
  }
}
