import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:json_rest_client/json_rest_client.dart';
import 'package:test/test.dart';

class _TokenStore implements TokenStore {
  @override
  Future<String?> read(String key) async => null;
}

class _HangingClient extends http.BaseClient {
  final Completer<http.StreamedResponse> _response =
      Completer<http.StreamedResponse>();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    if (request case http.Abortable(:final abortTrigger?)) {
      abortTrigger.then((_) {
        if (!_response.isCompleted) {
          _response.completeError(http.RequestAbortedException(request.url));
        }
      });
    }
    return _response.future;
  }
}

JsonRestClient clientWith(http.Client httpClient) => JsonRestClient(
  baseUrl: 'https://api.example.com',
  client: httpClient,
  tokenStore: _TokenStore(),
);

void main() {
  test('sendStream returns the status, headers and body chunks', () async {
    final client = clientWith(
      MockClient((request) async {
        return http.Response.bytes(
          utf8.encode('{"a":1}'),
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    final response = await client.sendStream('GET', path: '/items');
    expect(response.statusCode, 200);
    expect(response.headers['content-type'], 'application/json');
    final bytes = await response.body.fold<List<int>>(
      <int>[],
      (all, chunk) => all..addAll(chunk),
    );
    expect(jsonDecode(utf8.decode(bytes)), {'a': 1});
  });

  test('sendStream keeps non-success statuses', () async {
    final client = clientWith(
      MockClient((request) async => http.Response('nope', 404)),
    );
    final response = await client.sendStream('GET', path: '/missing');
    expect(response.statusCode, 404);
    await response.body.drain<void>();
  });

  test('sendStream sends a JSON body', () async {
    final requests = <http.Request>[];
    final client = clientWith(
      MockClient((request) async {
        requests.add(request);
        return http.Response('{}', 200);
      }),
    );
    await client.sendStream('POST', path: '/items', body: {'name': 'x'});
    expect(requests.single.method, 'POST');
    expect(
      requests.single.headers['content-type'],
      contains('application/json'),
    );
    expect(jsonDecode(requests.single.body), {'name': 'x'});
  });

  test('sendStream can be cancelled', () async {
    final client = clientWith(_HangingClient());
    final token = CancelToken();
    final future = client.sendStream(
      'GET',
      path: '/events',
      cancelToken: token,
    );
    token.cancel();
    await expectLater(future, throwsA(isA<RequestCancelledException>()));
  });

  test('a cancelled token fails before sending', () async {
    final token = CancelToken()..cancel();
    final client = clientWith(
      MockClient((request) async => http.Response('{}', 200)),
    );
    await expectLater(
      client.sendStream('GET', path: '/items', cancelToken: token),
      throwsA(isA<RequestCancelledException>()),
    );
  });

  test('get can be cancelled', () async {
    final client = clientWith(_HangingClient());
    final token = CancelToken();
    final future = client.get<Map<String, dynamic>>(
      '/items',
      cancelToken: token,
    );
    token.cancel();
    await expectLater(future, throwsA(isA<RequestCancelledException>()));
  });
}
