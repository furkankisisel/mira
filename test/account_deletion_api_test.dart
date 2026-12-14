import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mira/features/profile/account_deletion_api.dart';

void main() {
  test('sends the ID token and no email', () async {
    late http.Request sent;
    await requestAccountDeletion(
      'token-1',
      client: MockClient((request) async {
        sent = request;
        return http.Response('{"ok":true}', 200);
      }),
    );

    expect(sent.method, 'POST');
    expect(sent.url.path, '/deleteAccount');
    expect(sent.headers['Authorization'], 'Bearer token-1');
    expect(sent.body, isEmpty);
  });

  test('throws when the server refuses the token', () {
    expect(
      requestAccountDeletion(
        'expired',
        client: MockClient((_) async => http.Response('{}', 401)),
      ),
      throwsA(isA<http.ClientException>()),
    );
  });
}
