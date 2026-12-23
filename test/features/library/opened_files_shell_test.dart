// A file another app opens in Mekuru: the library shows it coming in, and
// the book opens.
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/app.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/platform/opened_files.dart';
import 'package:mekuru/features/backup/presentation/providers/backup_providers.dart';
import 'package:mekuru/features/dictionary/presentation/screens/dictionary_search_screen.dart';
import 'package:mekuru/features/library/presentation/providers/library_providers.dart';
import 'package:mekuru/features/library/presentation/screens/library_screen.dart';
import 'package:mekuru/features/manga/presentation/providers/manga_reader_providers.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/presentation/screens/manga_reader_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/settings_screen.dart';
import 'package:mekuru/main.dart' show databaseProvider;
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/file_dialog_fakes.dart' show fakeChannel;
import '../../shared/test_database.dart';

const _channel = MethodChannel('mekuru/opened_files');

/// Adds a one-page manga for each file, without the files.
class _FakeImport extends BookImportNotifier {
  @override
  Future<Book?> importOpenedFiles(
    List<OpenedFile> files, {
    required Future<bool> Function(String epubPath) confirmEpub,
  }) async {
    final db = ref.read(databaseProvider);
    Book? last;
    for (final file in files) {
      final id = await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(title: file.name, filePath: '/${file.name}'),
          );
      last = await ref.read(bookRepositoryProvider).getBookById(id);
    }
    return files.length == 1 ? last!.copyWith(bookType: 'manga') : null;
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  late AppDatabase db;

  /// What the platform holds for the next `take`.
  late List<String> waiting;

  setUp(() {
    db = createTestDatabase();
    waiting = [];
    fakeChannel(_channel, (call) {
      final files = [
        for (final name in waiting) {'uri': 'content://$name', 'name': name},
      ];
      waiting = [];
      return files;
    });
  });
  tearDown(() => db.close());

  Future<void> pumpApp(
    WidgetTester tester, [
    Map<String, Object> prefs = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(prefs);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          autoBackupCheckerProvider.overrideWith((ref) async {}),
          bookImportProvider.overrideWith(_FakeImport.new),
          mangaPagesProvider.overrideWith(
            (ref, id) async =>
                const MokuroBook(title: '', imageDirPath: '', pages: []),
          ),
        ],
        child: const MekuruApp(),
      ),
    );
    await _settle(tester);
  }

  /// Another app opens [names] while Mekuru runs.
  Future<void> open(WidgetTester tester, List<String> names) async {
    waiting = names;
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      _channel.name,
      _channel.codec.encodeMethodCall(const MethodCall('opened')),
      (_) {},
    );
    await _settle(tester);
  }

  Finder reader(String title) => find.byWidgetPredicate(
    (widget) => widget is MangaReaderScreen && widget.book.title == title,
  );

  void appTest(String description, Future<void> Function(WidgetTester) body) =>
      testWidgets(description, (tester) async {
        await body(tester);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      });

  appTest('started with a file, Mekuru opens it and not the last book', (
    tester,
  ) async {
    await db
        .into(db.books)
        .insert(
          BooksCompanion.insert(title: 'last', filePath: '/last').copyWith(
            bookType: const Value('manga'),
            lastReadAt: Value(DateTime(2026, 12, 22)),
          ),
        );
    waiting = ['new.cbz'];
    await pumpApp(tester, {'app.startup_screen': 'lastRead'});

    expect(reader('new.cbz'), findsOneWidget);
    expect(find.byType(MangaReaderScreen, skipOffstage: false), findsOneWidget);
  });

  appTest('a file opened from another tab, over a pushed screen, opens on the '
      'library', (tester) async {
    await pumpApp(tester, {'app.startup_screen': 'dictionary'});
    expect(find.byType(DictionarySearchScreen), findsOneWidget);
    await tester.tap(find.text('You'));
    await _settle(tester);
    await tester.tap(find.text('Settings'));
    await _settle(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);

    await open(tester, ['new.cbz']);

    expect(reader('new.cbz'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await _settle(tester);
    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(find.byType(SettingsScreen, skipOffstage: false), findsNothing);
  });

  appTest('several files stay on the library', (tester) async {
    await pumpApp(tester);

    await open(tester, ['1.cbz', '2.cbz']);

    expect(find.byType(MangaReaderScreen, skipOffstage: false), findsNothing);
    expect(find.text('1.cbz'), findsWidgets);
    expect(find.text('2.cbz'), findsWidgets);
  });
}
