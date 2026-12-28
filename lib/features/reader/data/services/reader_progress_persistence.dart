import 'dart:async';

typedef SaveReaderProgress =
    Future<void> Function(
      String cfi,
      double progress, {
      String? href,
      double? hrefProgression,
    });

class ReaderProgressPersistence {
  ReaderProgressPersistence({
    required SaveReaderProgress saveProgress,
    this.debounceDuration = const Duration(milliseconds: 350),
  }) : _saveProgress = saveProgress;

  final SaveReaderProgress _saveProgress;
  final Duration debounceDuration;

  Timer? _saveTimer;

  /// The last place queued, also when it is saved.
  ({String cfi, double progress})? _place;
  String? _href;
  double? _hrefProgression;

  /// The last place given to [_saveProgress], from the start of its save on: one
  /// queued while another's is under way has to be saved after it. Null when that
  /// save failed.
  ({String cfi, double progress})? _given;

  void queueSave(
    String cfi,
    double progress, {
    String? href,
    double? hrefProgression,
  }) {
    if (cfi.isEmpty) return;

    _place = (cfi: cfi, progress: progress);
    _href = href;
    _hrefProgression = hrefProgression;
    _saveTimer?.cancel();
    _saveTimer = Timer(debounceDuration, _flushQueuedSave);
  }

  /// Saves the last place once more, as something else has written over it.
  Future<void> saveAgain() {
    _given = null;
    return flush();
  }

  Future<void> flush() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    await _flushQueuedSave();
  }

  Future<void> dispose() async => flush();

  Future<void> _flushQueuedSave() async {
    final place = _place;
    if (place == null || place == _given) return;

    _given = place;
    try {
      await _saveProgress(
        place.cfi,
        place.progress,
        href: _href,
        hrefProgression: _hrefProgression,
      );
    } catch (_) {
      if (_given == place) _given = null;
      rethrow;
    }
  }
}
