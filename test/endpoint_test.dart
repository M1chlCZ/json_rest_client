import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:json_rest_client/json_rest_client.dart';
import 'package:test/test.dart';

class _TokenStore implements TokenStore {
  _TokenStore(this.token);

  final String? token;

  @override
  Future<String?> read(String key) async => token;
}

JsonRestClient clientWith(http.Client httpClient, {String? token}) {
  return JsonRestClient(
    baseUrl: 'https://api.example.com',
    client: httpClient,
    tokenStore: _TokenStore(token),
  );
}

void main() {
  test('endpoint get decodes through the decoder', () async {
    final client = clientWith(
      MockClient((request) async {
        expect(request.url.path, '/items');
        expect(request.url.queryParameters, {'page': '2'});
        return http.Response('{"items":[1,2]}', 200);
      }),
    );
    final endpoint = client.endpoint<Map<String, dynamic>>(
      '/items',
      decoder: (json) => json as Map<String, dynamic>,
    );
    final page = await endpoint.get(query: {'page': '2'});
    expect(page, {
      'items': [1, 2],
    });
  });

  test('endpoint post sends the body and the token', () async {
    late http.Request captured;
    final client = clientWith(
      MockClient((request) async {
        captured = request;
        return http.Response('{"id":7}', 201);
      }),
      token: 'secret',
    );
    final endpoint = client.endpoint<Map<String, dynamic>>(
      '/items',
      auth: true,
      decoder: (json) => json as Map<String, dynamic>,
    );
    final created = await endpoint.post({'name': 'Lamp'});
    expect(captured.method, 'POST');
    expect(captured.headers['authorization'], 'Bearer secret');
    expect(created, {'id': 7});
  });

  test('endpoint forwards put and delete', () async {
    final methods = <String>[];
    final client = clientWith(
      MockClient((request) async {
        methods.add(request.method);
        return http.Response('{}', 200);
      }),
    );
    final endpoint = client.endpoint<Map<String, dynamic>>('/items/7');

    await endpoint.put({'name': 'Updated'});
    await endpoint.delete();

    expect(methods, ['PUT', 'DELETE']);
  });

  test('endpoint headers reach the request', () async {
    late http.Request captured;
    final client = clientWith(
      MockClient((request) async {
        captured = request;
        return http.Response('{}', 200);
      }),
    );
    final endpoint = client.endpoint<Map<String, dynamic>>(
      '/items',
      headers: {'x-tenant': 'acme'},
      decoder: (json) => json as Map<String, dynamic>,
    );
    await endpoint.get();
    expect(captured.headers['x-tenant'], 'acme');
  });

  test('endpoint raw and stream calls keep the token', () async {
    final requests = <http.Request>[];
    final client = clientWith(
      MockClient((request) async {
        requests.add(request);
        return http.Response('raw', 200);
      }),
      token: 'secret',
    );
    final endpoint = client.endpoint<Map<String, dynamic>>(
      '/files',
      auth: true,
      headers: {'x-tenant': 'acme'},
    );
    final raw = await endpoint.sendRaw('PUT', body: 'payload');
    expect(raw.body, 'raw');
    final streamed = await endpoint.sendStream('GET');
    expect(await streamed.body.transform(utf8.decoder).join(), 'raw');
    expect(requests, hasLength(2));
    for (final request in requests) {
      expect(request.headers['authorization'], 'Bearer secret');
      expect(request.headers['x-tenant'], 'acme');
    }
  });

  test('endpoint get honours a cancelled token', () async {
    final client = clientWith(
      MockClient((request) async => http.Response('{}', 200)),
    );
    final token = CancelToken()..cancel();
    await expectLater(
      client.endpoint<Map<String, dynamic>>('/items').get(cancelToken: token),
      throwsA(isA<RequestCancelledException>()),
    );
  });
}
