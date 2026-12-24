import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/reader/data/services/gemma_translation.dart';
import 'package:mekuru/features/reader/data/services/sentence_translation.dart';
import 'package:mekuru/features/reader/presentation/providers/gemma_download_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/platform/device_memory.dart';
import 'package:mekuru/core/platform/network_status.dart';
import 'package:mekuru/features/dictionary/data/models/dictionary_entry.dart';
import 'package:mekuru/features/dictionary/data/repositories/dictionary_repository.dart';
import 'package:mekuru/features/dictionary/data/services/dictionary_query_service.dart';
import 'package:mekuru/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/lookup_sheet.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/main.dart' show databaseProvider;
import 'package:mekuru/shared/theme/app_theme.dart';
import 'package:mekuru/shared/widgets/grouped_dictionary_entry_card.dart';
import 'package:mekuru/features/manga/data/services/model_download_job.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

import 'shared/fake_download_notifiers.dart' show mockWifiConnected;
import 'shared/file_dialog_fakes.dart' show fakeChannel;
import 'shared/select_log.dart';
import 'shared/test_database.dart';
import 'test_app.dart';

DictionaryEntry _buildEntry({
  required int id,
  required String expression,
  required String reading,
  required String glossaries,
}) {
  return DictionaryEntry(
    id: id,
    expression: expression,
    reading: reading,
    entryKind: DictionaryEntryKinds.regular,
    kanjiOnyomi: '',
    kanjiKunyomi: '',
    definitionTags: 'v1',
    rules: 'vt',
    termTags: 'P',
    glossaries: glossaries,
    searchText: '',
    dictionaryId: 1,
  );
}

final _jmdict = DictionaryMeta(
  id: 1,
  name: 'JMdict',
  isEnabled: true,
  dateImported: DateTime(2026, 10, 3),
  sortOrder: 0,
  isHidden: false,
);

class _FakeDictionaryQueryService extends DictionaryQueryService {
  _FakeDictionaryQueryService(super.db, {required this.lookupResultsByTerm});

  final Map<String, List<DictionaryEntryWithSource>> lookupResultsByTerm;
  final List<String> pitchAccentQueries = [];

  @override
  Future<List<DictionaryEntryWithSource>> searchLookupWithSource(
    String primary, [
    String? secondary,
  ]) async {
    return lookupResultsByTerm[primary] ?? const [];
  }

  @override
  Future<Map<String, List<PitchAccentResult>>> searchPitchAccentsBatch(
    Iterable<String> expressions,
  ) async {
    pitchAccentQueries.addAll(expressions);
    return const {};
  }
}

class _FixedTranslationMode extends SentenceTranslationModeNotifier {
  _FixedTranslationMode(this.mode);

  final SentenceTranslationMode mode;

  @override
  SentenceTranslationMode build() => mode;
}

class _HighQualityChosen extends TranslationModelNotifier {
  @override
  TranslationModelChoice build() => TranslationModelChoice.high;
}

/// An installed engine that prefixes "EN:", recording what it translates.
class _FakeTranslationEngine implements TranslationEngine {
  _FakeTranslationEngine({
    this.state = TranslationStatus.installed,
    this.prefix = 'EN:',
  });

  TranslationStatus state;
  final String prefix;
  final translated = <(String, String)>[];
  final downloaded = <String>[];
  bool fails = false;

  /// What a download throws, once recorded.
  Object? downloadError;

  /// Holds every translation until completed.
  Completer<void>? hold;

  @override
  Future<TranslationStatus> status(String target) async => state;

  @override
  Future<void> download(String target, NetworkConsent network) async {
    downloaded.add(target);
    if (downloadError case final error?) throw error;
  }

  @override
  Future<String> translate(String text, String target) async {
    translated.add((text, target));
    await hold?.future;
    if (fails) throw StateError('$prefix failed');
    return '$prefix$text';
  }
}

_FakeTranslationEngine _fakeTranslation({
  TranslationStatus state = TranslationStatus.installed,
}) {
  final engine = _FakeTranslationEngine(state: state);
  debugTranslationEngine = engine;
  addTearDown(() => debugTranslationEngine = null);
  return engine;
}

/// Gemma, prefixing "HQ:"; its status also answers whether the model files
/// are there. [download] defaults to one that never finishes.
_FakeTranslationEngine _fakeHighQuality({
  TranslationStatus state = TranslationStatus.installed,
  Future<void> Function(
    void Function(double fraction, JobWait wait) onProgress,
    NetworkConsent network,
  )?
  download,
}) {
  final engine = _FakeTranslationEngine(state: state, prefix: 'HQ:');
  debugHighQualityEngine = engine;
  debugGemmaModelOps = (
    installed: () async => engine.state == TranslationStatus.installed,
    download: download ?? (_, _) => Completer<void>().future,
    delete: () async {},
    hasFiles: () async => false,
    cancel: () => true,
    pending: () async => false,
  );
  addTearDown(() {
    debugHighQualityEngine = null;
    debugGemmaModelOps = null;
  });
  return engine;
}

/// The engine of each `translation.shown` event.
List<Object?> _shownEngines() {
  final engines = <Object?>[];
  usageLogSinkOverride = (message, attributes, {required isWarning}) {
    if (message == 'translation.shown') {
      engines.add(attributes['engine']?.value);
    }
  };
  usageAnalyticsSinkOverride = (name, parameters) {};
  addTearDown(() {
    usageLogSinkOverride = null;
    usageAnalyticsSinkOverride = null;
  });
  return engines;
}

const _notReady = "High quality isn't ready yet; using Standard.";
const _couldNotLoad = "High quality couldn't load; using Standard.";
const _tooSlow = 'High quality is taking too long; using Standard for now.';

final _android = TargetPlatformVariant.only(TargetPlatform.android);

class _RecordingShare extends SharePlatform {
  final shared = <ShareParams>[];

  @override
  Future<ShareResult> share(ShareParams params) async {
    shared.add(params);
    return const ShareResult('', ShareResultStatus.dismissed);
  }
}

void main() {
  testWidgets('renders part-of-speech labels in lookup sheet results', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final db = createTestDatabase();
    addTearDown(db.close);

    final entry = _buildEntry(
      id: 1,
      expression: '食べる',
      reading: 'たべる',
      glossaries: '["to eat"]',
    );
    final service = _FakeDictionaryQueryService(
      db,
      lookupResultsByTerm: {
        '食べる': [
          DictionaryEntryWithSource(entry: entry, dictionaryName: 'JMdict'),
        ],
      },
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          dictionaryQueryServiceProvider.overrideWithValue(service),
          dictionariesProvider.overrideWith((ref) => Stream.value([_jmdict])),
        ],
        child: buildLocalizedTestApp(
          home: const Scaffold(
            body: SizedBox.expand(child: LookupSheet(selectedText: '食べる')),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Ichidan verb'), findsOneWidget);
    expect(find.text('Transitive verb'), findsOneWidget);
  });

  testWidgets('a lookup joins the history, and so does a corrected one', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final db = createTestDatabase();
    addTearDown(db.close);
    DictionaryEntryWithSource result(int id, String word, String reading) =>
        DictionaryEntryWithSource(
          entry: _buildEntry(
            id: id,
            expression: word,
            reading: reading,
            glossaries: '["$reading"]',
          ),
          dictionaryName: 'JMdict',
        );
    final service = _FakeDictionaryQueryService(
      db,
      lookupResultsByTerm: {
        // The word shown first is the one looked up.
        '食べる': [result(1, '食べる', 'たべる'), result(2, '食', 'しょく')],
        '飲む': [result(3, '飲む', 'のむ')],
      },
    );
    Future<List<(String, int)>> history() async => [
      for (final word in await db.select(db.lookedUpWords).get())
        (word.expression, word.lookupCount),
    ];
    Future<void> open(LookupSheet sheet) async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            databaseProvider.overrideWithValue(db),
            dictionaryQueryServiceProvider.overrideWithValue(service),
            dictionariesProvider.overrideWith((ref) => Stream.value([_jmdict])),
          ],
          child: buildLocalizedTestApp(
            home: Scaffold(body: SizedBox.expand(child: sheet)),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await open(const LookupSheet(selectedText: '食べる', editable: true));
    expect(await history(), [('食べる', 1)]);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '飲む');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(await history(), [('食べる', 1), ('飲む', 1)]);

    // Nothing found, or opened from the history itself: nothing to count.
    await open(const LookupSheet(selectedText: 'ぬぬぬ'));
    await open(const LookupSheet(selectedText: '食べる', recordInHistory: false));
    expect(await history(), [('食べる', 1), ('飲む', 1)]);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a message from inside the sheet shows on the sheet', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final db = createTestDatabase();
    addTearDown(db.close);

    final service = _FakeDictionaryQueryService(
      db,
      lookupResultsByTerm: {
        '食べる': [
          DictionaryEntryWithSource(
            entry: _buildEntry(
              id: 1,
              expression: '食べる',
              reading: 'たべる',
              glossaries: '["to eat"]',
            ),
            dictionaryName: 'JMdict',
          ),
        ],
      },
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          dictionaryQueryServiceProvider.overrideWithValue(service),
          dictionariesProvider.overrideWith((ref) => Stream.value([_jmdict])),
        ],
        child: buildLocalizedTestApp(
          home: const Scaffold(
            body: SizedBox.expand(child: LookupSheet(selectedText: '食べる')),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byIcon(Icons.copy_outlined));
    await tester.pump();

    expect(
      find.descendant(
        of: find.byType(LookupSheet),
        matching: find.byType(SnackBar),
      ),
      findsOneWidget,
    );
  });

  testWidgets('offers a definition after the results too, and puts it '
      'first in the word\'s card', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final db = createTestDatabase();
    addTearDown(db.close);
    final jmdictId = await DictionaryRepository(db).insertDictionary('JMdict');
    await db
        .into(db.dictionaryEntries)
        .insert(
          DictionaryEntriesCompanion.insert(
            expression: '食べる',
            reading: const Value('たべる'),
            definitionTags: const Value('v1'),
            rules: const Value('vt'),
            glossaries: '["to eat"]',
            dictionaryId: jmdictId,
          ),
        );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          dictionariesProvider.overrideWith((ref) => Stream.value([_jmdict])),
        ],
        child: buildLocalizedTestApp(
          home: const Scaffold(
            body: SizedBox.expand(child: LookupSheet(selectedText: '食べる')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('Add my definition')).dy,
      greaterThan(tester.getTopLeft(find.text('JMdict')).dy),
    );
    await tester.tap(find.text('Add my definition'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, '食べる'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'たべる'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Definition'), 'eat');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.byType(GroupedDictionaryEntryHeader), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('My definitions')).dy,
      lessThan(tester.getTopLeft(find.text('JMdict')).dy),
    );
    expect(find.text('Ichidan verb'), findsOneWidget);
  });

  testWidgets('refreshes pitch accents when the lookup term changes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final db = createTestDatabase();
    addTearDown(db.close);

    final service = _FakeDictionaryQueryService(
      db,
      lookupResultsByTerm: {
        '食べる': [
          DictionaryEntryWithSource(
            entry: _buildEntry(
              id: 1,
              expression: '食べる',
              reading: 'たべる',
              glossaries: '["to eat"]',
            ),
            dictionaryName: 'JMdict',
          ),
        ],
        '走る': [
          DictionaryEntryWithSource(
            entry: _buildEntry(
              id: 2,
              expression: '走る',
              reading: 'はしる',
              glossaries: '["to run"]',
            ),
            dictionaryName: 'JMdict',
          ),
        ],
      },
    );

    Future<void> pumpLookupSheet(String selectedText) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            dictionaryQueryServiceProvider.overrideWithValue(service),
            dictionariesProvider.overrideWith((ref) => Stream.value([_jmdict])),
          ],
          child: buildLocalizedTestApp(
            home: Scaffold(
              body: SizedBox.expand(
                child: LookupSheet(selectedText: selectedText),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
    }

    await pumpLookupSheet('食べる');
    expect(find.text('to eat'), findsOneWidget);
    expect(service.pitchAccentQueries, ['食べる']);

    await pumpLookupSheet('走る');
    expect(find.text('to eat'), findsNothing);
    expect(find.text('to run'), findsOneWidget);
    expect(service.pitchAccentQueries, ['食べる', '走る']);
  });

  for (final showAtTop in [false, true]) {
    testWidgets('keeps the word header pinned while its definitions scroll '
        '(showAtTop: $showAtTop)', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = createTestDatabase();
      addTearDown(db.close);

      // Enough senses that the definitions scroll in either sheet.
      final service = _FakeDictionaryQueryService(
        db,
        lookupResultsByTerm: {
          '食べる': [
            for (var i = 1; i <= 30; i++)
              DictionaryEntryWithSource(
                entry: _buildEntry(
                  id: i,
                  expression: '食べる',
                  reading: 'たべる',
                  glossaries: '["sense $i"]',
                ),
                dictionaryName: 'JMdict',
              ),
          ],
        },
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            dictionaryQueryServiceProvider.overrideWithValue(service),
            dictionariesProvider.overrideWith((ref) => Stream.value([_jmdict])),
          ],
          child: buildLocalizedTestApp(
            home: Scaffold(
              body: SizedBox.expand(
                child: LookupSheet(selectedText: '食べる', showAtTop: showAtTop),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      final header = find.byType(GroupedDictionaryEntryHeader);
      final scrollable = find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      );
      double headerOffset() =>
          tester.getTopLeft(header).dy - tester.getTopLeft(scrollable).dy;
      expect(headerOffset(), 0);

      // The first drag grows the bottom sheet to full height; the second
      // scrolls it.
      for (var i = 0; i < 2; i++) {
        await tester.drag(scrollable, const Offset(0, -300));
        await tester.pumpAndSettle();
      }

      expect(
        tester.state<ScrollableState>(scrollable).position.pixels,
        greaterThan(100),
      );
      expect(find.text('sense 1'), findsNothing);
      expect(headerOffset(), 0);
    });
  }

  testWidgets('a sheet at the top runs its colour under the status bar and '
      'starts its content below it', (tester) async {
    const statusBar = 48.0;
    tester.view
      ..devicePixelRatio = 1.0
      ..padding = const FakeViewPadding(top: statusBar)
      ..viewPadding = const FakeViewPadding(top: statusBar);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final db = createTestDatabase();
    addTearDown(db.close);
    final theme = AppTheme.lightTheme(Colors.indigo);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          dictionaryQueryServiceProvider.overrideWithValue(
            _FakeDictionaryQueryService(db, lookupResultsByTerm: const {}),
          ),
          dictionariesProvider.overrideWith((ref) => Stream.value([_jmdict])),
        ],
        child: buildLocalizedTestApp(
          theme: theme,
          // As the readers place it.
          home: const Align(
            alignment: Alignment.topCenter,
            child: Material(
              color: Colors.transparent,
              child: LookupSheet(selectedText: '食べる', showAtTop: true),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final sheet = find
        .descendant(
          of: find.byType(LookupSheet),
          matching: find.byType(DecoratedBox),
        )
        .first;
    expect(tester.getRect(sheet).top, 0);
    expect(tester.getRect(find.text('食べる')).top, greaterThan(statusBar));
    // The colour of the same sheet at the bottom.
    expect(
      (tester.widget<DecoratedBox>(sheet).decoration as BoxDecoration).color,
      theme.colorScheme.surfaceContainerLow,
    );
  });

  testWidgets('a lookup that finds words never asks the database which '
      'dictionaries can answer one', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final selects = SelectLog();
    final db = createTestDatabase(intercept: selects);
    addTearDown(db.close);
    final entry = _buildEntry(
      id: 1,
      expression: '猫',
      reading: 'ねこ',
      glossaries: '["cat"]',
    );
    var checked = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          dictionaryQueryServiceProvider.overrideWithValue(
            _FakeDictionaryQueryService(
              db,
              lookupResultsByTerm: {
                '猫': [
                  DictionaryEntryWithSource(
                    entry: entry,
                    dictionaryName: 'JMdict',
                  ),
                ],
              },
            ),
          ),
          dictionariesProvider.overrideWith(
            (ref) =>
                Stream.value([_jmdict, _jmdict.copyWith(id: 2, name: 'JPDB')]),
          ),
          // Even a cached answer would cost the lookup a wait.
          lookupDictionariesProvider.overrideWith((ref) {
            checked = true;
            return LookupDictionaries.ready;
          }),
        ],
        child: buildLocalizedTestApp(
          home: const Scaffold(
            body: SizedBox.expand(child: LookupSheet(selectedText: '猫')),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Ichidan verb'), findsOneWidget);
    // The lookup's own queries are faked, so a read of the dictionary tables
    // can only be the check.
    expect(selects.reading(['dictionary_entries', 'frequencies']), isEmpty);
    expect(checked, isFalse);
  });

  group('when the lookup finds nothing', () {
    Future<void> pumpEmptyLookup(
      WidgetTester tester, {
      required List<DictionaryMeta> dictionaries,
      List<FrequenciesCompanion> frequencies = const [],
    }) async {
      SharedPreferences.setMockInitialValues({});
      final db = createTestDatabase();
      addTearDown(db.close);
      await DictionaryRepository(db).batchInsertFrequencies(frequencies);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            dictionaryQueryServiceProvider.overrideWithValue(
              _FakeDictionaryQueryService(db, lookupResultsByTerm: const {}),
            ),
            dictionariesProvider.overrideWith(
              (ref) => Stream.value(dictionaries),
            ),
          ],
          child: buildLocalizedTestApp(
            home: const Scaffold(
              body: SizedBox.expand(child: LookupSheet(selectedText: '猫')),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('offers the starter pack when no dictionary is installed', (
      tester,
    ) async {
      await pumpEmptyLookup(tester, dictionaries: const []);

      expect(find.text('No dictionaries imported'), findsOneWidget);
      expect(find.text('Install Starter Pack'), findsOneWidget);
    });

    testWidgets('offers the starter pack when the only dictionary ranks '
        'words', (tester) async {
      final jpdb = _jmdict.copyWith(id: 2, name: 'JPDB');
      await pumpEmptyLookup(
        tester,
        dictionaries: [jpdb],
        frequencies: [
          FrequenciesCompanion.insert(
            expression: '猫',
            frequencyRank: 2000,
            dictionaryId: jpdb.id,
          ),
        ],
      );

      expect(find.text('Install Starter Pack'), findsOneWidget);
    });

    testWidgets('says so plainly when dictionaries are installed', (
      tester,
    ) async {
      await pumpEmptyLookup(tester, dictionaries: [_jmdict]);

      expect(find.text('No results found.'), findsOneWidget);
      expect(find.text('Install Starter Pack'), findsNothing);
    });

    testWidgets('asks which dictionaries can answer once, not on every '
        'lookup', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final selects = SelectLog();
      final db = createTestDatabase(intercept: selects);
      addTearDown(db.close);
      final word = ValueNotifier('猫');
      addTearDown(word.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            dictionaryQueryServiceProvider.overrideWithValue(
              _FakeDictionaryQueryService(db, lookupResultsByTerm: const {}),
            ),
            dictionariesProvider.overrideWith((ref) => Stream.value([_jmdict])),
          ],
          child: buildLocalizedTestApp(
            home: Scaffold(
              body: ValueListenableBuilder(
                valueListenable: word,
                builder: (_, text, _) =>
                    SizedBox.expand(child: LookupSheet(selectedText: text)),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('No results found.'), findsOneWidget);
      // The lookup's own queries are faked, so a read of the frequency
      // table can only be the check.
      final asked = selects.reading(['frequencies']).length;
      expect(asked, 1);

      word.value = '犬';
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('No results found.'), findsOneWidget);
      expect(selects.reading(['frequencies']), hasLength(asked));
    });

    testWidgets('adds the user\'s own definition and shows it', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = createTestDatabase();
      addTearDown(db.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            dictionariesProvider.overrideWith((ref) => Stream.value([_jmdict])),
          ],
          child: buildLocalizedTestApp(
            home: const Scaffold(
              body: SizedBox.expand(child: LookupSheet(selectedText: 'ぴえん')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add my definition'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'ぴえん'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Definition'),
        'pleading face',
      );
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('No results found.'), findsNothing);
      expect(find.text('My definitions'), findsOneWidget);
      expect(find.byTooltip('Edit my definition'), findsOneWidget);
      final entry = (await db.select(db.dictionaryEntries).get()).single;
      expect(
        (entry.expression, entry.glossaries),
        ('ぴえん', '["pleading face"]'),
      );
    });
  });

  group('Sentence tab', () {
    late AppDatabase db;
    late _FakeDictionaryQueryService service;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      db = createTestDatabase();
      final entry = _buildEntry(
        id: 1,
        expression: '食べる',
        reading: 'たべる',
        glossaries: '["to eat"]',
      );
      service = _FakeDictionaryQueryService(
        db,
        lookupResultsByTerm: {
          for (final term in ['食べる', '飲む'])
            term: [
              DictionaryEntryWithSource(entry: entry, dictionaryName: 'JMdict'),
            ],
        },
      );
    });
    tearDown(() => db.close());

    Future<void> pumpSheet(
      WidgetTester tester,
      LookupSheet sheet, {
      SentenceTranslationMode mode = SentenceTranslationMode.shown,
      bool highQuality = false,
      bool lowRamMode = false,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            dictionaryQueryServiceProvider.overrideWithValue(service),
            dictionariesProvider.overrideWith((ref) => Stream.value([_jmdict])),
            sentenceTranslationModeProvider.overrideWith(
              () => _FixedTranslationMode(mode),
            ),
            if (highQuality)
              translationModelProvider.overrideWith(_HighQualityChosen.new),
            if (lowRamMode)
              lowRamModeProvider.overrideWithBuild((ref, notifier) => true),
          ],
          child: buildLocalizedTestApp(
            home: Scaffold(body: SizedBox.expand(child: sheet)),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<void> openSentenceTab(WidgetTester tester) async {
      await tester.tap(find.text('Sentence'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('has no tabs without a sentence', (tester) async {
      _fakeTranslation();
      await pumpSheet(tester, const LookupSheet(selectedText: '食べる'));

      expect(find.text('Sentence'), findsNothing);
      expect(find.byType(GroupedDictionaryEntryHeader), findsOneWidget);
    });

    testWidgets('has no tabs when the setting is off', (tester) async {
      _fakeTranslation();
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '朝ご飯を食べる。'),
        mode: SentenceTranslationMode.off,
      );

      expect(find.text('Sentence'), findsNothing);
    });

    testWidgets('has no tabs in Low RAM mode', (tester) async {
      _fakeTranslation();
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '朝ご飯を食べる。'),
        lowRamMode: true,
      );

      expect(find.text('Sentence'), findsNothing);
    });

    testWidgets('shows the sentence and its translation', (tester) async {
      final engine = _fakeTranslation();
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: 'パンを食べる。'),
      );
      expect(find.byType(GroupedDictionaryEntryHeader), findsOneWidget);

      await openSentenceTab(tester);

      expect(find.byType(GroupedDictionaryEntryHeader), findsNothing);
      expect(find.text('パンを食べる。', findRichText: true), findsOneWidget);
      expect(find.text('EN:パンを食べる。'), findsOneWidget);
      expect(find.text('Machine translation'), findsOneWidget);
      expect(engine.translated, [('パンを食べる。', 'en')]);
    });

    testWidgets('switching tabs keeps both instead of starting over', (
      tester,
    ) async {
      final engine = _fakeTranslation();
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '豆を食べる。'),
      );
      await openSentenceTab(tester);
      await tester.tap(find.text('Dictionary'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(GroupedDictionaryEntryHeader), findsOneWidget);

      await openSentenceTab(tester);
      expect(find.text('EN:豆を食べる。'), findsOneWidget);
      expect(engine.translated, hasLength(1));
    });

    testWidgets('hides the translation until tapped', (tester) async {
      _fakeTranslation();
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '魚を食べる。'),
        mode: SentenceTranslationMode.hidden,
      );
      await openSentenceTab(tester);

      expect(find.text('EN:魚を食べる。'), findsNothing);
      await tester.tap(find.text('Tap to show translation'));
      await tester.pump();
      expect(find.text('EN:魚を食べる。'), findsOneWidget);
    });

    testWidgets('offers the download before the model is installed', (
      tester,
    ) async {
      final engine = _fakeTranslation(state: TranslationStatus.needsDownload);
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '肉を食べる。'),
      );
      await openSentenceTab(tester);

      expect(
        find.text(
          'Download Japanese translation (55 MB) to translate sentences '
          'offline.',
        ),
        findsOneWidget,
      );
      expect(find.text('Download'), findsOneWidget);
      expect(engine.translated, isEmpty);
    });

    testWidgets('a phone low on memory is warned before the download', (
      tester,
    ) async {
      final engine = _fakeTranslation(state: TranslationStatus.needsDownload);
      debugDeviceLowOnMemory = true;
      addTearDown(() => debugDeviceLowOnMemory = null);
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '鳥を食べる。'),
      );
      await openSentenceTab(tester);

      await tester.tap(find.text('Download'));
      await tester.pumpAndSettle();
      expect(find.text('This phone may struggle'), findsOneWidget);
      expect(engine.downloaded, isEmpty);

      await tester.tap(find.text('Turn off'));
      await tester.pumpAndSettle();
      expect(engine.downloaded, isEmpty);
    });

    testWidgets('a download stopped by Wi-Fi going says so', (tester) async {
      // Started on Wi-Fi, so nothing was asked; the tab has no Download
      // button to tap again, only Retry.
      mockWifiConnected(true);
      debugDeviceLowOnMemory = false;
      addTearDown(() => debugDeviceLowOnMemory = null);
      final engine = _fakeTranslation(state: TranslationStatus.needsDownload)
        ..downloadError = const WifiLostException();
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '豆を食べる。'),
      );
      await openSentenceTab(tester);

      await tester.tap(find.text('Download'));
      await tester.pumpAndSettle();

      expect(engine.downloaded, ['en']);
      expect(find.text("Couldn't translate this sentence."), findsNothing);
      expect(
        find.text('The download stopped because Wi-Fi disconnected.'),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('a new word opens on the Dictionary tab', (tester) async {
      _fakeTranslation();
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '米を食べる。'),
      );
      await openSentenceTab(tester);
      expect(find.byType(GroupedDictionaryEntryHeader), findsNothing);

      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '飲む', sentenceContext: '水を飲む。'),
      );

      expect(find.byType(GroupedDictionaryEntryHeader), findsOneWidget);
    });

    testWidgets('copies the sentence', (tester) async {
      _fakeTranslation();
      final copied = <Object?>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text']);
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '梨を食べる。'),
      );
      await openSentenceTab(tester);

      // The sentence's button comes first; the translation has its own.
      await tester.tap(find.byTooltip('Copy').first);
      await tester.pump();

      expect(copied, ['梨を食べる。']);
    });

    group('translate in another app', () {
      /// Answers the text hand-off with [reply], recording what it was asked.
      List<MethodCall> fakeTextHandoff(Object? reply) {
        final calls = <MethodCall>[];
        fakeChannel(const MethodChannel('mekuru/text_handoff'), (call) {
          calls.add(call);
          return reply;
        });
        return calls;
      }

      const sheet = LookupSheet(selectedText: '食べる', sentenceContext: '梨を食べる。');

      testWidgets('on Android hands the sentence to the text apps', (
        tester,
      ) async {
        _fakeTranslation();
        final calls = fakeTextHandoff(true);
        await pumpSheet(tester, sheet);
        await openSentenceTab(tester);

        await tester.tap(find.byTooltip('Translate in another app'));
        await tester.pump();

        expect(calls.single.method, 'translateElsewhere');
        expect(calls.single.arguments, {
          'text': '梨を食べる。',
          'chooserTitle': 'Translate with',
        });
      }, variant: _android);

      testWidgets('on Android says so when no app can translate', (
        tester,
      ) async {
        _fakeTranslation();
        fakeTextHandoff(false);
        await pumpSheet(tester, sheet);
        await openSentenceTab(tester);

        await tester.tap(find.byTooltip('Translate in another app'));
        await tester.pump();

        expect(
          find.text('No app on this device can translate text'),
          findsOneWidget,
        );
      }, variant: _android);

      testWidgets('on iOS shares the sentence', (tester) async {
        _fakeTranslation();
        final share = _RecordingShare();
        final realShare = SharePlatform.instance;
        SharePlatform.instance = share;
        addTearDown(() => SharePlatform.instance = realShare);
        await pumpSheet(tester, sheet);
        await openSentenceTab(tester);

        await tester.tap(find.byTooltip('Share'));
        await tester.pump();

        expect(share.shared.single.text, '梨を食べる。');
        // iPad points the sheet at the button.
        expect(share.shared.single.sharePositionOrigin, isNotNull);
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
    });

    testWidgets('only an editable sheet lets the sentence be edited', (
      tester,
    ) async {
      _fakeTranslation();
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '卵を食べる。'),
      );
      await openSentenceTab(tester);

      expect(find.byTooltip('Edit sentence'), findsNothing);
    });

    testWidgets('an edited sentence is translated and saved with the word', (
      tester,
    ) async {
      final engine = _fakeTranslation();
      await pumpSheet(
        tester,
        const LookupSheet(
          selectedText: '食べる',
          sentenceContext: '卯を食べる。',
          editable: true,
        ),
      );
      await openSentenceTab(tester);

      await tester.tap(find.byTooltip('Edit sentence'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '卵を食べる！');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('EN:卵を食べる！'), findsOneWidget);
      expect(engine.translated.map((t) => t.$1), ['卯を食べる。', '卵を食べる！']);

      await tester.tap(find.text('Dictionary'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester
            .widget<GroupedDictionaryEntryHeader>(
              find.byType(GroupedDictionaryEntryHeader),
            )
            .sentenceContext,
        '卵を食べる！',
      );
    });

    Future<void> startGemmaDownload(WidgetTester tester) async {
      unawaited(
        ProviderScope.containerOf(
          tester.element(find.byType(LookupSheet)),
        ).read(gemmaDownloadProvider.notifier).start(NetworkConsent.wifiOnly),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('translates with High quality when chosen and ready', (
      tester,
    ) async {
      final engines = _shownEngines();
      final standard = _fakeTranslation();
      _fakeHighQuality();
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: 'パンを食べる。'),
        highQuality: true,
      );
      await openSentenceTab(tester);
      // Gemma's first disk check reports it installed and reloads the tab.
      await tester.pump();

      expect(find.text('HQ:パンを食べる。'), findsOneWidget);
      expect(find.text(_notReady), findsNothing);
      expect(standard.translated, isEmpty);
      expect(engines, ['gemma']);
    }, variant: _android);

    testWidgets('a High choice without its model goes back to Standard', (
      tester,
    ) async {
      final engines = _shownEngines();
      _fakeTranslation();
      _fakeHighQuality(state: TranslationStatus.needsDownload);
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '粥を食べる。'),
        highQuality: true,
      );
      await openSentenceTab(tester);
      // Gemma's first disk check finds no model, which drops the choice and
      // reloads the tab.
      await tester.pump();

      expect(find.text('EN:粥を食べる。'), findsOneWidget);
      expect(find.text(_notReady), findsNothing);
      expect(engines, everyElement('mozilla'));
      expect(
        ProviderScope.containerOf(
          tester.element(find.byType(LookupSheet)),
        ).read(translationModelProvider),
        TranslationModelChoice.standard,
      );
    }, variant: _android);

    testWidgets('says so when an installed High-quality model cannot load', (
      tester,
    ) async {
      _fakeTranslation();
      _fakeHighQuality().fails = true;
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '鮭を食べる。'),
        highQuality: true,
      );
      await openSentenceTab(tester);
      // Gemma's first disk check reports it installed and reloads the tab.
      await tester.pump();

      expect(find.text('EN:鮭を食べる。'), findsOneWidget);
      expect(find.text(_couldNotLoad), findsOneWidget);
      expect(find.text(_notReady), findsNothing);
    }, variant: _android);

    testWidgets('says High quality is starting while its model loads', (
      tester,
    ) async {
      _fakeTranslation();
      final high = _fakeHighQuality()..hold = Completer<void>();
      final loading = GemmaTranslation.instance.loading;
      addTearDown(() => loading.value = false);
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '鮪を食べる。'),
        highQuality: true,
      );
      await openSentenceTab(tester);
      await tester.pump();
      const starting =
          'Starting High quality. The first translation can take a moment.';
      expect(find.text(starting), findsNothing);

      loading.value = true;
      await tester.pump();
      expect(find.text(starting), findsOneWidget);

      loading.value = false;
      high.hold!.complete();
      await tester.pump();
      expect(find.text(starting), findsNothing);
      expect(find.text('HQ:鮪を食べる。'), findsOneWidget);
    }, variant: _android);

    testWidgets('a High quality slower than 45 seconds gives way to Standard', (
      tester,
    ) async {
      _fakeTranslation();
      final high = _fakeHighQuality()..hold = Completer<void>();
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '鯛を食べる。'),
        highQuality: true,
      );
      await openSentenceTab(tester);
      await tester.pump();
      expect(find.text('EN:鯛を食べる。'), findsNothing);

      await tester.pump(const Duration(seconds: 46));

      expect(find.text('EN:鯛を食べる。'), findsOneWidget);
      expect(find.text(_tooSlow), findsOneWidget);
      high.hold!.complete();
    }, variant: _android);

    testWidgets('offers Standard when High quality fails and it is missing', (
      tester,
    ) async {
      final standard = _fakeTranslation(state: TranslationStatus.needsDownload);
      _fakeHighQuality().fails = true;
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '鰯を食べる。'),
        highQuality: true,
      );
      await openSentenceTab(tester);
      await tester.pump();

      expect(
        find.text(
          "High quality couldn't load. Download Standard to translate this "
          'sentence.',
        ),
        findsOneWidget,
      );
      expect(find.text('Download'), findsOneWidget);
      expect(standard.translated, isEmpty);
    }, variant: _android);

    testWidgets('switches to High quality when its download finishes', (
      tester,
    ) async {
      _fakeTranslation();
      late final _FakeTranslationEngine high;
      high = _fakeHighQuality(
        state: TranslationStatus.needsDownload,
        download: (_, _) async => high.state = TranslationStatus.installed,
      );
      // Standard while the model downloads: the download chooses High.
      await pumpSheet(
        tester,
        const LookupSheet(selectedText: '食べる', sentenceContext: '餅を食べる。'),
      );
      await openSentenceTab(tester);
      expect(find.text('EN:餅を食べる。'), findsOneWidget);

      await startGemmaDownload(tester);

      expect(find.text('HQ:餅を食べる。'), findsOneWidget);
      expect(find.text(_notReady), findsNothing);
    }, variant: _android);
  });
}
