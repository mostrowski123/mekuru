// Which way the reader has epub.js lay a book's pages out. The lines of
// vertical text run right to left, so its pages do too, whatever Reading
// Direction says: that setting is for the taps, the swipes and the seek bar.
// Laid out left to right, Scroll View shows no page of vertical text.

import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/reader/data/models/book_reading_config.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/test_database.dart';
import 'recording_reader.dart';

void main() {
  late Directory tempDir;
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    tempDir = Directory.systemTemp.createTempSync('reader_page_direction_');
    db = createTestDatabase();
    InAppWebViewPlatform.instance = RecordingWebViewPlatform();
  });

  tearDown(() async {
    await db.close();
    tempDir.deleteSync(recursive: true);
  });

  testWidgets('vertical text is laid out right to left in a book read left '
      'to right', (tester) async {
    await openRecordedReader(
      tester,
      db: db,
      // A book that names English as its language is read left to right. The
      // reader has turned Vertical Text on.
      book: recordedBook(tempDir).copyWith(
        language: const Value('en'),
        overrideVerticalText: const Value(true),
      ),
      settings: const ReaderSettings(),
    );

    final viewer = readerViewer(tester);
    expect(viewer.writingModeOverride, WritingModeOverride.vertical);
    expect(viewer.direction, 'rtl');
    await closeRecordedReader(tester);
  });

  testWidgets('horizontal text is laid out left to right in a book read '
      'right to left', (tester) async {
    await openRecordedReader(
      tester,
      db: db,
      book: recordedBook(tempDir),
      settings: const ReaderSettings(),
    );

    final viewer = readerViewer(tester);
    expect(viewer.writingModeOverride, WritingModeOverride.horizontal);
    expect(viewer.direction, 'ltr');
    await closeRecordedReader(tester);
  });
}
