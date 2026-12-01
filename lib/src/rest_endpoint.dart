import 'cancel_token.dart';
import 'json_rest_client.dart';
import 'rest_stream_response.dart';

/// A typed handle for one path on a [JsonRestClient].
///
/// The handle keeps the path, the decoder, the authentication flag, and the
/// extra headers in one place:
///
/// ```dart
/// final items = client.endpoint<List<dynamic>>('/items');
/// final page = await items.get(query: {'page': '2'});
/// await items.post({'name': 'New item'});
/// ```
class RestEndpoint<T> {
  /// Creates a typed endpoint; use [JsonRestClient.endpoint] instead.
  const RestEndpoint(
    this.client,
    this.path, {
    this.decoder,
    this.auth = false,
    this.headers,
  });

  /// The client that sends the requests.
  final JsonRestClient client;

  /// Path relative to the client base URL.
  final String path;

  /// Converts the decoded JSON into [T].
  final T Function(dynamic json)? decoder;

  /// Whether calls send the token read from the token store.
  final bool auth;

  /// Headers added to every call, matched case-insensitively.
  final Map<String, String>? headers;

  /// Sends a `GET` request to [path].
  Future<T?> get({
    Map<String, String>? query,
    Duration? timeout,
    CancelToken? cancelToken,
  }) {
    return client.get<T>(
      path,
      query: query,
      headers: headers,
      auth: auth,
      timeout: timeout,
      decoder: decoder,
      cancelToken: cancelToken,
    );
  }

  /// Sends a `POST` request with a JSON [body] to [path].
  Future<T?> post(
    Object? body, {
    Map<String, String>? query,
    Duration? timeout,
    CancelToken? cancelToken,
  }) {
    return client.post<T>(
      path,
      body: body,
      query: query,
      headers: headers,
      auth: auth,
      timeout: timeout,
      decoder: decoder,
      cancelToken: cancelToken,
    );
  }

  /// Sends a `PUT` request with a JSON [body] to [path].
  Future<T?> put(
    Object? body, {
    Map<String, String>? query,
    Duration? timeout,
    CancelToken? cancelToken,
  }) {
    return client.put<T>(
      path,
      body: body,
      query: query,
      headers: headers,
      auth: auth,
      timeout: timeout,
      decoder: decoder,
      cancelToken: cancelToken,
    );
  }

  /// Sends a `PATCH` request with a JSON [body] to [path].
  Future<T?> patch(
    Object? body, {
    Map<String, String>? query,
    Duration? timeout,
    CancelToken? cancelToken,
  }) {
    return client.patch<T>(
      path,
      body: body,
      query: query,
      headers: headers,
      auth: auth,
      timeout: timeout,
      decoder: decoder,
      cancelToken: cancelToken,
    );
  }

  /// Sends a `DELETE` request to [path].
  Future<T?> delete({
    Map<String, String>? query,
    Duration? timeout,
    CancelToken? cancelToken,
  }) {
    return client.delete<T>(
      path,
      query: query,
      headers: headers,
      auth: auth,
      timeout: timeout,
      decoder: decoder,
      cancelToken: cancelToken,
    );
  }

  /// Sends one raw request to [path] and returns the response as-is.
  Future<RestResponse> sendRaw(
    String method, {
    Object? body,
    Duration? timeout,
    int? maxResponseBytes,
    CancelToken? cancelToken,
  }) {
    return client.sendRaw(
      method,
      path: path,
      body: body,
      headers: headers,
      auth: auth,
      timeout: timeout,
      maxResponseBytes: maxResponseBytes,
      cancelToken: cancelToken,
    );
  }

  /// Sends one streaming request to [path].
  Future<RestStreamResponse> sendStream(
    String method, {
    Object? body,
    Duration? timeout,
    CancelToken? cancelToken,
  }) {
    return client.sendStream(
      method,
      path: path,
      body: body,
      headers: headers,
      auth: auth,
      timeout: timeout,
      cancelToken: cancelToken,
    );
  }
}
