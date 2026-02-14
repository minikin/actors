import 'package:actors/actors.dart';
import 'package:test/test.dart';

class MainHandler with Handler<String, String> {
  @override
  String handle(String message) {
    if (message == 'throw') throw Exception('MainActor error');
    return 'Main: $message';
  }
}

void main() {
  group('MainActor', () {
    setUp(() {
      MainActor.init(MainHandler());
    });

    test('worker can communicate with MainActor', () async {
      final worker = Actor.of((String msg) async {
        return await MainActor.send<String, String>(msg);
      });
      expect(await worker.send('hello'), equals('Main: hello'));
      await worker.close();
    });

    test('errors from MainActor are propagated to worker', () async {
      final worker = Actor.of((String msg) async {
        try {
          await MainActor.send<String, String>(msg);
          return 'ok';
        } catch (e) {
          return e.toString();
        }
      });
      expect(await worker.send('throw'), contains('MainActor error'));
      await worker.close();
    });
  });
}
