import 'dart:async';
import 'package:actors/actors.dart';
import 'package:test/test.dart';

class ReentrantHandler with Handler<int, int> {
  int activeCount = 0;
  int maxActiveCount = 0;

  @override
  Future<int> handle(int ms) async {
    activeCount++;
    if (activeCount > maxActiveCount) maxActiveCount = activeCount;
    await Future.delayed(Duration(milliseconds: ms));
    activeCount--;
    return maxActiveCount;
  }
}

void main() async {
  test('Actor is reentrant', () async {
    final actor = Actor(ReentrantHandler());
    final f1 = actor.send(100);
    final f2 = actor.send(100);

    final r1 = await f1;
    final r2 = await f2;

    expect(r1, equals(2));
    expect(r2, equals(2));
    await actor.close();
  });
}
