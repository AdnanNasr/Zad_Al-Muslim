/// Serializes changes to the same native schedule across screens and services.
/// A failed task is reported to its caller without blocking subsequent changes.
abstract final class NotificationWorkQueue {
  static final _tails = <String, Future<void>>{};

  static Future<void> run(String key, Future<void> Function() action) {
    final previous = _tails[key] ?? Future<void>.value();
    final result = previous.then((_) => action());
    final tail = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    _tails[key] = tail;
    tail.then((_) {
      if (identical(_tails[key], tail)) _tails.remove(key);
    });
    return result;
  }
}
