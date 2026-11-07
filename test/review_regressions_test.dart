import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:json_rest_client/json_rest_client.dart';
import 'package:test/test.dart';

class _TokenStore implements TokenStore {
  @override
  Future<String?> read(String key) async => null;
}

class _ErroringBodyClient extends http.BaseClient {
  _ErroringBodyClient(this.error);

  final Object error;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final controller = StreamController<List<int>>();
    controller.add(<int>[1, 2]);
    controller.addError(error);
    controller.close();
    return http.StreamedResponse(controller.stream, 200);
  }
}

JsonRestClient clientWith(http.Client httpClient, {RetryPolicy? retryPolicy}) {
  return JsonRestClient(
    baseUrl: 'https://api.example.com',
    client: httpClient,
    tokenStore: _TokenStore(),
    retryPolicy: retryPolicy,
  );
}

void main() {
  test('sendStream translates body stream client errors', () async {
    final client = clientWith(
      _ErroringBodyClient(http.ClientException('broken pipe')),
    );
    final response = await client.sendStream('GET', path: '/events');
    await expectLater(response.body.toList(), throwsA(isA<NetworkException>()));
  });

  test('sendStream translates body stream cancellations', () async {
    final client = clientWith(
      _ErroringBodyClient(http.RequestAbortedException()),
    );
    final response = await client.sendStream('GET', path: '/events');
    await expectLater(
      response.body.toList(),
      throwsA(isA<RequestCancelledException>()),
    );
  });

  test('a cancel token interrupts a retry wait', () async {
    final client = clientWith(
      MockClient(
        (request) async =>
            http.Response('busy', 500, headers: {'retry-after': '3600'}),
      ),
      retryPolicy: const RetryPolicy(maxAttempts: 3),
    );
    final token = CancelToken();
    final future = client.get<Map<String, dynamic>>(
      '/items',
      cancelToken: token,
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    token.cancel();

    await expectLater(future, throwsA(isA<RequestCancelledException>()));
  });

  test('sendStream retries a transport failure before the headers', () async {
    var requests = 0;
    final client = clientWith(
      MockClient((request) async {
        requests++;
        if (requests == 1) {
          throw http.ClientException('connection reset', request.url);
        }
        return http.Response.bytes([1, 2, 3], 200);
      }),
      retryPolicy: const RetryPolicy(
        maxAttempts: 2,
        baseDelay: Duration(milliseconds: 1),
      ),
    );

    final response = await client.sendStream('GET', path: '/events');
    final bytes = await response.body.fold<List<int>>(
      <int>[],
      (all, chunk) => all..addAll(chunk),
    );

    expect(response.statusCode, 200);
    expect(bytes, [1, 2, 3]);
    expect(requests, 2);
  });
}
