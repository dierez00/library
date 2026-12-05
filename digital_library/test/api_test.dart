import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:digital_library/core/api.dart';

void main() {
  test('sends credentials and decodes success', () async {
    final api = Api(client: MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer token');
      expect(request.body, '{"name":"book"}');
      return http.Response('{"id":1}', 200);
    }))..token = 'token';
    expect(await api.call('POST', '/books', {'name': 'book'}), {'id': 1});
  });
  for (final status in [401, 422]) {
    test('reports HTTP $status', () async {
      final api = Api(client: MockClient((_) async => http.Response('{"message":"failure"}', status)));
      await expectLater(api.call('GET', '/books'), throwsA(predicate((e) => e.toString().contains('failure'))));
    });
  }
  test('propagates network failures', () async {
    final api = Api(client: MockClient((_) async => throw http.ClientException('offline')));
    await expectLater(api.call('GET', '/books'), throwsA(isA<http.ClientException>()));
  });
}
