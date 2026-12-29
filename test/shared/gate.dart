import 'dart:async';

/// A hook for a fake to await: a test sees that the code has [reached] it, and
/// lets it go on with [open].
class Gate {
  final _reached = Completer<void>();
  final _opened = Completer<void>();

  /// Fails after 30 seconds, rather than hang the suite.
  Future<void> get reached => _reached.future.timeout(_limit);
  static const _limit = Duration(seconds: 30);

  void open() => _opened.complete();

  Future<void> call() {
    if (!_reached.isCompleted) _reached.complete();
    return _opened.future;
  }
}
