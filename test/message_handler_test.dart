import 'package:actors/actors.dart';
import 'package:test/test.dart';

class MyHandler with Handler<Object, Object>, MessageHandler<Object, Object> {
  @override
  void registerHandlers() {
    on<int>((n) => n * 2);
    on<String>((s) => s.toUpperCase());
  }
}

class MyMethodHandler with Handler<Object?, Object?>, MethodHandler {
  int _value = 0;
  @override
  void registerHandlers() {
    register(#set, (int v) => _value = v);
    register(#get, () => _value);
    register(#add, (int a, int b) => a + b);
    register(#named, ({required int a, int b = 0}) => a + b);
  }
}

void main() {
  group('MessageHandler', () {
    test('dispatches based on message type', () async {
      final actor = Actor(MyHandler());
      expect(await actor.send(5), equals(10));
      expect(await actor.send('hello'), equals('HELLO'));
      expect(actor.send(true), throwsException);
      await actor.close();
    });
  });

  group('MethodHandler', () {
    test('dispatches based on method name', () async {
      final actor = MethodActor(MyMethodHandler());
      await actor.call(#set, [42]);
      expect(await actor.call(#get), equals(42));
      expect(await actor.call(#add, [10, 20]), equals(30));
      expect(await actor.call(#named, [], {#a: 5, #b: 3}), equals(8));
      expect(await actor.call(#named, [], {#a: 5}), equals(5));
      expect(actor.call(#unknown), throwsException);
      await actor.close();
    });
  });
}
