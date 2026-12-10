// A device with no room left cannot save the reader's place (MEKURU-37).
// The reader says so once per book opened, the failed saves never escape as
// uncaught errors, and a full device files no Sentry issue.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/library/presentation/providers/library_providers.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/presentation/providers/manga_reader_providers.dart';
import 'package:mekuru/features/manga/presentation/providers/ocr_progress_provider.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/manga/presentation/screens/manga_reader_screen.dart';
import 'package:mekuru/features/manga/presentation/widgets/manga_scroll_view.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/l10n/generated/app_localizations_en.dart';
import 'package:mekuru/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

import '../../../../shared/reader_settings_test_helpers.dart';
import '../../../../shared/storage_full_fakes.dart';
import '../../../../shared/test_database.dart';
import '../../../../test_app.dart';

const _pageCount = 4;
final _en = AppLocalizationsEn();
final _noRoomMessage = find.text(_en.readerStorageFullPlaceNotSaved);

final _book = Book(
  id: 1,
  isFavorite: false,
  title: 'Manga',
  filePath: '/unused',
  bookType: 'manga',
  totalPages: _pageCount,
  readProgress: 0,
  dateAdded: DateTime(2026, 12, 10),
);

/// Opens the book in [mode] over [books], read right to left with no page
/// animation.
Future<void> _openReader(
  WidgetTester tester, {
  required BookRepository Function(AppDatabase db) books,
  MangaViewMode mode = MangaViewMode.singlePage,
}) async {
  SharedPreferences.setMockInitialValues({
    'reader.manga_page_turn_animation': false,
    'reader.manga_view_mode': mode.storageValue,
  });
  final db = createTestDatabase();
  addTearDown(db.close);
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      bookRepositoryProvider.overrideWithValue(books(db)),
      mangaPagesProvider(_book.id).overrideWith(
        (ref) async => MokuroBook(
          title: 'Manga',
          imageDirPath: '/unused',
          pages: [
            for (var i = 0; i < _pageCount; i++)
              MokuroPage(
                pageIndex: i,
                imageFileName: 'p$i.png',
                imgWidth: 100,
                imgHeight: 150,
                blocks: const [],
              ),
          ],
        ),
      ),
      ocrProgressProvider(_book.id).overrideWith((ref) => Stream.value(null)),
      readerBrightnessProvider.overrideWith(FakeReaderBrightnessNotifier.new),
      proUnlockedProvider.overrideWith(() => FakeProUnlockedNotifier(false)),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: buildLocalizedTestApp(home: MangaReaderScreen(book: _book)),
    ),
  );
  await tester.pumpAndSettle();
}

/// A tap at the left edge: forward, right to left.
Future<void> _turnPage(WidgetTester tester) async {
  await tester.tapAt(const Offset(20, 300));
  await tester.pump();
  // The snack bar slides in.
  await tester.pump(const Duration(milliseconds: 750));
}

/// Closes the reader and lets its timers run out.
Future<void> _closeReader(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 3));
}

void main() {
  late WakelockPlusPlatformInterface originalWakelock;
  late List<Object> issues;
  late List<String> logged;
  setUp(() {
    originalWakelock = WakelockPlusPlatformInterface.instance;
    WakelockPlusPlatformInterface.instance = NoWakelock();
    issues = [];
    usageIssueSinkOverride = (error, stackTrace) => issues.add(error);
    logged = [];
    usageLogSinkOverride = (message, attributes, {required isWarning}) =>
        logged.add(message);
  });
  tearDown(() {
    WakelockPlusPlatformInterface.instance = originalWakelock;
    usageIssueSinkOverride = null;
    usageLogSinkOverride = null;
  });

  testWidgets('a full device: the reader says once that it cannot save '
      'your place, and files no issue', (tester) async {
    late FailingProgress books;
    await _openReader(
      tester,
      books: (db) => books = FailingProgress(db, noRoomForJournal()),
    );

    await _turnPage(tester);
    expect(_noRoomMessage, findsOneWidget);

    // Gone after its few seconds, and not shown again on the next turn.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await _turnPage(tester);
    expect(books.saves, greaterThanOrEqualTo(2));
    expect(_noRoomMessage, findsNothing);

    expect(issues, isEmpty);
    // Logged once, not on every page turn.
    expect(
      logged.where((m) => m == 'reader.progress_save_failed'),
      hasLength(1),
    );
    await _closeReader(tester);
  });

  testWidgets('a full device while scrolling: the reader says so', (
    tester,
  ) async {
    await _openReader(
      tester,
      books: (db) => FailingProgress(db, noRoomForJournal()),
      mode: MangaViewMode.scroll,
    );

    await tester.drag(find.byType(MangaScrollView), const Offset(0, -300));
    // Past the scroll view's save debounce, then the snack bar slides in.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 750));
    expect(_noRoomMessage, findsOneWidget);

    expect(issues, isEmpty);
    await _closeReader(tester);
  });

  testWidgets('any other failed save files an issue and shows nothing', (
    tester,
  ) async {
    await _openReader(
      tester,
      books: (db) => FailingProgress(db, StateError('boom')),
    );

    await _turnPage(tester);
    expect(_noRoomMessage, findsNothing);
    expect(issues, [isA<StateError>()]);
    await _closeReader(tester);
  });
}
