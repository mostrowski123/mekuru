// A device with no room left cannot save the EPUB reader's place
// (MEKURU-37). The reader says so once per book opened, the failed saves
// never escape as uncaught errors, and a full device files no Sentry issue.

import 'dart:io';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/reader/data/models/epub_models.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/l10n/generated/app_localizations_en.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/storage_full_fakes.dart';
import '../../../shared/test_database.dart';
import 'recording_reader.dart';

final _noRoomMessage = find.text(
  AppLocalizationsEn().readerStorageFullPlaceNotSaved,
);

void main() {
  late Directory tempDir;
  late AppDatabase db;
  late List<Object> issues;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    tempDir = Directory.systemTemp.createTempSync('reader_storage_full_');
    db = createTestDatabase();
    InAppWebViewPlatform.instance = RecordingWebViewPlatform();
    issues = [];
    usageIssueSinkOverride = (error, stackTrace) => issues.add(error);
  });

  tearDown(() async {
    usageIssueSinkOverride = null;
    await db.close();
    tempDir.deleteSync(recursive: true);
  });

  /// The page reports it moved to [page], and the save debounce runs out.
  Future<void> moveTo(WidgetTester tester, int page) async {
    final cfi = 'epubcfi(/6/4!/4/$page/1:0)';
    readerViewer(tester).onRelocated!(
      EpubLocation(startCfi: cfi, endCfi: cfi, progress: 0.1),
    );
    await tester.pump(const Duration(milliseconds: 400));
    // The snack bar slides in.
    await tester.pump(const Duration(milliseconds: 750));
  }

  testWidgets('a full device: the reader says once that it cannot save '
      'your place, and files no issue', (tester) async {
    final books = FailingProgress(db, noRoomForJournal());
    await openRecordedReader(
      tester,
      db: db,
      book: recordedBook(tempDir),
      settings: const ReaderSettings(),
      books: books,
    );

    await moveTo(tester, 2);
    expect(_noRoomMessage, findsOneWidget);

    // Gone after its few seconds, and not shown again on the next page.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));
    await moveTo(tester, 4);
    expect(books.saves, 2);
    expect(_noRoomMessage, findsNothing);

    expect(issues, isEmpty);
    await closeRecordedReader(tester);
  });

  testWidgets('any other failed save files an issue and shows nothing', (
    tester,
  ) async {
    await openRecordedReader(
      tester,
      db: db,
      book: recordedBook(tempDir),
      settings: const ReaderSettings(),
      books: FailingProgress(db, StateError('boom')),
    );

    await moveTo(tester, 2);
    expect(_noRoomMessage, findsNothing);
    expect(issues, [isA<StateError>()]);
    await closeRecordedReader(tester);
  });
}
