/// A streaming HTTP response returned by `JsonRestClient.sendStream`.
///
/// The status and headers arrive with the response; the body is read chunk by
/// chunk from [body]. Every status is returned as-is, like
/// `JsonRestClient.sendRaw`.
class RestStreamResponse {
  /// Creates a stream response from its [statusCode], [headers], and [body].
  const RestStreamResponse({
    required this.statusCode,
    required this.headers,
    required this.body,
  });

  /// HTTP status code of the response.
  final int statusCode;

  /// Response headers with lowercased names, as provided by `package:http`.
  final Map<String, String> headers;

  /// The raw response body chunks, exactly as received.
  final Stream<List<int>> body;
}
