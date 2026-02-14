import 'package:actors/actors.dart';
import 'package:test/test.dart';

class CounterHandler with Handler<int, int> {
  int _count = 0;
  @override
  int handle(int n) => _count += n;
}

class LocalCounter extends LocalActor<int, int> {
  int _count = 0;
  @override
  int handle(int n) => _count += n;
}

void main() {
  group('MethodActor', () {
    test('maintains state across calls', () async {
      final actor = Actor(CounterHandler());
      expect(await actor.send(5), equals(5));
      expect(await actor.send(5), equals(10));
      await actor.close();
    });
  });

  group('LocalActor', () {
    test('maintains state across calls', () async {
      final actor = LocalCounter();
      expect(await actor.send(5), equals(5));
      expect(await actor.send(5), equals(10));
      await actor.close();
    });
  });
}
