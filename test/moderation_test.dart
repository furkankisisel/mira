import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mira/features/social/data/moderation.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('offensive words are starred and ordinary ones are left alone', () {
    expect(Moderation.clean('You SHIT, siktir git'), 'You ****, ****** git');
    expect(Moderation.clean('PİÇ'), '***');
    expect(Moderation.clean('Götür klasik bir dickens'),
        'Götür klasik bir dickens');
  });

  test('blocked people and hidden notes are remembered', () async {
    final moderation = Moderation.instance;
    await moderation.load();
    await moderation.setBlocked('u1', true);
    await moderation.hidePost('p1');
    await moderation.load();
    expect(moderation.isBlocked('u1'), isTrue);
    expect(moderation.isHidden('p1'), isTrue);
    await moderation.setBlocked('u1', false);
    expect(moderation.isBlocked('u1'), isFalse);
  });

  test('a report reaches the developer, and a failure is told', () async {
    Future<bool> send(int status) => Moderation.instance.report(
          reporterEmail: 'a@b.test',
          roomId: 'r',
          authorUid: 'u',
          authorName: 'n',
          content: 'text',
          client: MockClient((request) async {
            expect(request.url.path, '/sendBugReport');
            expect(request.body, contains('[CONTENT REPORT]'));
            return http.Response('', status);
          }),
        );
    expect(await send(200), isTrue);
    expect(await send(500), isFalse);
  });
}
