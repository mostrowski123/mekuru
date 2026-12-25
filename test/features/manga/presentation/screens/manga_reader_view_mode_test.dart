import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/presentation/providers/manga_reader_providers.dart';
import 'package:mekuru/features/manga/presentation/providers/ocr_progress_provider.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/manga/presentation/screens/manga_reader_screen.dart';
import 'package:mekuru/features/manga/presentation/widgets/manga_scroll_view.dart';
import 'package:mekuru/features/manga/presentation/widgets/manga_spread_view.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/l10n/generated/app_localizations_en.dart';
import 'package:mekuru/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

import '../../../../shared/reader_settings_test_helpers.dart';
import '../../../../shared/test_database.dart';
import '../../../../test_app.dart';

final _en = AppLocalizationsEn();

/// Each manga keeps the view mode picked while reading it; the others follow
/// the setting for all manga.
void main() {
  late WakelockPlusPlatformInterface originalWakelock;
  setUp(() {
    originalWakelock = WakelockPlusPlatformInterface.instance;
    WakelockPlusPlatformInterface.instance = NoWakelock();
  });
  tearDown(() => WakelockPlusPlatformInterface.instance = originalWakelock);

  testWidgets('a view mode picked in one manga stays with it', (tester) async {
    SharedPreferences.setMockInitialValues({
      'reader.manga_view_mode': MangaViewMode.twoPageSpread.storageValue,
    });
    final db = createTestDatabase();
    addTearDown(db.close);
    final repo = BookRepository(db);
    final ids = [
      for (final title in ['Webtoon', 'Volume 1'])
        await db
            .into(db.books)
            .insert(
              BooksCompanion.insert(
                title: title,
                filePath: '/books/$title',
                bookType: const Value('manga'),
              ),
            ),
    ];
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        for (final id in ids) ...[
          mangaPagesProvider(id).overrideWith(
            (ref) async => MokuroBook(
              title: 'Manga',
              imageDirPath: '/unused',
              pages: [
                for (var i = 0; i < 4; i++)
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
          ocrProgressProvider(id).overrideWith((ref) => Stream.value(null)),
        ],
        readerBrightnessProvider.overrideWith(FakeReaderBrightnessNotifier.new),
        proUnlockedProvider.overrideWith(() => FakeProUnlockedNotifier(false)),
      ],
    );
    addTearDown(container.dispose);

    Future<void> open(int id) async {
      final book = (await repo.getBookById(id))!;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: buildLocalizedTestApp(
            home: MangaReaderScreen(key: ValueKey(id), book: book),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    // Closes the reader and lets the progress sync's debounce run out.
    Future<void> close() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    }

    await open(ids[0]);
    expect(find.byType(MangaSpreadView), findsOneWidget);

    await tester.tapAt(tester.getCenter(find.byType(MangaReaderScreen)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(_en.settingsTitle));
    await tester.pumpAndSettle();
    final scroll = find.text(_en.mangaViewModeScroll);
    await scrollSettingsTo(tester, scroll);
    await tester.tap(scroll);
    await tester.pumpAndSettle();
    expect(find.byType(MangaScrollView), findsOneWidget);
    await close();

    await open(ids[1]);
    expect(find.byType(MangaSpreadView), findsOneWidget);
    await close();

    await open(ids[0]);
    expect(find.byType(MangaScrollView), findsOneWidget);
    await close();

    // The setting for all manga is as it was, and still moves the manga
    // without a choice of its own.
    expect(
      container.read(readerSettingsProvider).mangaViewMode,
      MangaViewMode.twoPageSpread,
    );
    container
        .read(readerSettingsProvider.notifier)
        .setMangaViewMode(MangaViewMode.singlePage);
    await open(ids[1]);
    expect(find.byType(MangaSpreadView), findsNothing);
    expect(find.byType(MangaScrollView), findsNothing);
    await close();
  });
}
