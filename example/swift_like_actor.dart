import 'package:actors/actors.dart';

/// A Handler that can handle multiple message types using the [MessageHandler] mixin.
/// This pattern is useful for complex actors that need to perform different
/// actions based on the type of the received message.
class KVStore extends Handler<Object?, Object?> with MessageHandler {
  final Map<String, String> _store = {};

  @override
  void registerHandlers() {
    on<Store>((s) => _store[s.key] = s.value);
    on<Get>((g) => _store[g.key]);
  }
}

class Store {
  final String key;
  final String value;
  Store(this.key, this.value);
}

class Get {
  final String key;
  Get(this.key);
}

/// A Handler that simulates an object with methods using the [MethodHandler] mixin.
/// When combined with [MethodActor], it provides a very ergonomic API
/// for interacting with stateful isolates.
class BankAccount extends Handler<Object?, Object?> with MethodHandler {
  int _balance = 0;

  @override
  void registerHandlers() {
    register(#deposit, (int amount) => _balance += amount);
    register(#withdraw, (int amount) => _balance -= amount);
    register(#balance, () => _balance);
  }
}

/// A simple Handler for the [MainActor].
class Logger with Handler<String, void> {
  @override
  void handle(String message) => print('Main Isolate Log: $message');
}

void main() async {
  print('--- Example 1: MethodActor ---');
  // 1. Method-like calls
  // MethodActor makes it easy to "call" methods on an actor using Symbols.
  final account = MethodActor(BankAccount());
  await account.call(#deposit, [100]);
  await account.call(#withdraw, [30]);
  print('Balance: ${await account.call(#balance)}'); // 70
  await account.close();

  print('\n--- Example 2: MessageHandler ---');
  // 2. Multiple message types
  // MessageHandler allows an actor to dispatch messages based on their type.
  final store = Actor(KVStore());
  await store.send(Store('name', 'Dart'));
  print('Name in store: ${await store.send(Get('name'))}'); // Dart
  await store.close();

  print('\n--- Example 3: MainActor ---');
  // 3. MainActor
  // MainActor allows any worker isolate to send messages back to the main isolate.
  MainActor.init(Logger());
  final worker = Actor.of((String msg) async {
    // This runs in a worker isolate but can communicate back to the main isolate.
    await MainActor.send('Worker is processing: "$msg"');
    return msg.toUpperCase();
  });

  final result = await worker.send('hello actors');
  print('Worker result: $result');

  await worker.close();
  MainActor.terminate();
}
