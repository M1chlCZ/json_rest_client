/// A small, dependency-light JSON HTTP client with typed exceptions, pluggable auth token storage, user-agent injection, and refresh-on-401 retry with a single-flight refresh lock. The client supports backoff retry policies, per-exchange interceptor hooks, cancel tokens, streaming responses, and typed endpoint handles.
library;

export 'src/cancel_token.dart';
export 'src/errors.dart';
export 'src/json_rest_client.dart';
export 'src/rest_endpoint.dart';
export 'src/rest_stream_response.dart';
export 'src/retry_policy.dart';
export 'src/token_store.dart';
