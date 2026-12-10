import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/core/utils/storage_full.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';

/// Saves where the reader is in one book. Readers save on every page turn
/// without waiting, so [save] never throws: a failure is logged (a full
/// device as the user's own, never an issue), and the first save the device
/// has no room for calls [onNoRoom]. A full device fails every save after
/// that, so those are neither logged nor reported again.
///
/// Not `saveLibraryChange`, which shows every failure: on a full device
/// that would be a message on every page turn.
class ReadingPlaceSaver {
  ReadingPlaceSaver(this._books, this._bookId, {required this.onNoRoom});

  final BookRepository _books;
  final int _bookId;
  final void Function() onNoRoom;
  var _toldNoRoom = false;

  Future<void> save(
    String position,
    double progress, {
    String? href,
    double? hrefProgression,
  }) async {
    try {
      await _books.updateProgress(
        _bookId,
        position,
        progress: progress,
        href: href,
        hrefProgression: hrefProgression,
      );
    } catch (error, stackTrace) {
      final noRoom = isStorageFull(error);
      if (noRoom && _toldNoRoom) return;
      logFailure('reader.progress_save_failed', error, stackTrace: stackTrace);
      if (noRoom) {
        _toldNoRoom = true;
        onNoRoom();
      }
    }
  }
}
