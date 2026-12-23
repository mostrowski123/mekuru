import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/presentation/providers/manga_reader_providers.dart';
import 'package:mekuru/features/manga/presentation/providers/ocr_progress_provider.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/manga/presentation/screens/manga_reader_screen.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_page_navigation.dart';
import 'package:mekuru/l10n/generated/app_localizations_en.dart';
import 'package:mekuru/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

import '../../../../shared/reader_settings_test_helpers.dart';
import '../../../../shared/test_database.dart';
import '../../../../test_app.dart';

const _pageCount = 9;
final _en = AppLocalizationsEn();

final _book = Book(
  id: 1,
  isFavorite: false,
  title: 'Manual',
  filePath: '/unused',
  bookType: 'manga',
  totalPages: _pageCount,
  readProgress: 0,
  dateAdded: DateTime(2026, 12, 23),
);

/// Opens the book with its controls showing.
Future<void> _openReader(
  WidgetTester tester, {
  required List<MangaContentsEntry> contents,
  MangaViewMode viewMode = MangaViewMode.singlePage,
}) async {
  SharedPreferences.setMockInitialValues({
    'reader.manga_view_mode': viewMode.storageValue,
  });
  final db = createTestDatabase();
  addTearDown(db.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        mangaPagesProvider(_book.id).overrideWith(
          (ref) async => MokuroBook(
            title: 'Manual',
            imageDirPath: '/unused',
            fromPdf: true,
            contents: contents,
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
      child: buildLocalizedTestApp(home: MangaReaderScreen(book: _book)),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tapAt(tester.getCenter(find.byType(MangaReaderScreen)));
  await tester.pumpAndSettle();
}

/// Closes the reader and lets the progress sync's debounce run out.
Future<void> _closeReader(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 3));
}

String _pageLabel(WidgetTester tester) =>
    tester.widget<ReaderPageSemantics>(find.byType(ReaderPageSemantics)).label;

void main() {
  late WakelockPlusPlatformInterface originalWakelock;
  setUp(() {
    originalWakelock = WakelockPlusPlatformInterface.instance;
    WakelockPlusPlatformInterface.instance = NoWakelock();
  });
  tearDown(() => WakelockPlusPlatformInterface.instance = originalWakelock);

  for (final viewMode in MangaViewMode.values) {
    testWidgets('a chapter tapped in the contents opens its page '
        '(${viewMode.name})', (tester) async {
      await _openReader(
        tester,
        viewMode: viewMode,
        contents: const [
          MangaContentsEntry(title: '第一章', pageIndex: 0),
          MangaContentsEntry(title: '第二章', pageIndex: 5),
        ],
      );

      await tester.tap(find.byTooltip(_en.readerTableOfContents));
      await tester.pumpAndSettle();
      await tester.tap(find.text('第二章'));
      await tester.pumpAndSettle();

      expect(find.text('第二章'), findsNothing);
      expect(_pageLabel(tester), _en.readerPageOf(page: 6, total: _pageCount));
      await _closeReader(tester);
    });
  }

  testWidgets('a book without contents has no contents button', (tester) async {
    await _openReader(tester, contents: const []);

    expect(find.byTooltip(_en.settingsTitle), findsOneWidget);
    expect(find.byTooltip(_en.readerTableOfContents), findsNothing);
    await _closeReader(tester);
  });
}
