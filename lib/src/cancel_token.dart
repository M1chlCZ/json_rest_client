import 'dart:async';

/// Cancels in-flight requests that were started with it.
///
/// Pass one token to several requests and call [cancel] once to stop them:
///
/// ```dart
/// final token = CancelToken();
/// final response = client.sendStream('GET', path: '/events', cancelToken: token);
/// token.cancel();
/// ```
class CancelToken {
  final Completer<void> _completer = Completer<void>();

  /// Whether [cancel] was called.
  bool get isCancelled => _completer.isCompleted;

  /// Completes when [cancel] is called.
  Future<void> get whenCancelled => _completer.future;

  /// Cancels every request that uses this token.
  ///
  /// A request that starts after this call throws a
  /// `RequestCancelledException` instead of sending.
  void cancel() {
    if (!_completer.isCompleted) {
      _completer.complete();
    }
  }
}
