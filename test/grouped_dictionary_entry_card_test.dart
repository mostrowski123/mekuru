import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/platform/network_status.dart';
import 'package:mekuru/features/ankidroid/data/models/ankidroid_config.dart';
import 'package:mekuru/features/ankidroid/data/services/anki_mobile_service.dart';
import 'package:mekuru/features/ankidroid/data/services/ankidroid_service.dart';
import 'package:mekuru/features/ankidroid/presentation/providers/ankidroid_providers.dart';
import 'package:mekuru/features/ankidroid/presentation/screens/anki_card_creation_screen.dart';
import 'package:mekuru/features/dictionary/data/models/dictionary_entry.dart';
import 'package:mekuru/features/dictionary/data/repositories/dictionary_repository.dart';
import 'package:mekuru/features/dictionary/data/services/dictionary_query_service.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/source_section_label.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/tappable_expression_text.dart';
import 'package:mekuru/features/reader/data/services/sentence_translation.dart';
import 'package:mekuru/features/word_audio/presentation/providers/word_audio_providers.dart';
import 'package:mekuru/main.dart' show databaseProvider, scaffoldMessengerKey;
import 'package:mekuru/shared/widgets/furigana_text.dart';
import 'package:mekuru/shared/widgets/grouped_dictionary_entry_card.dart';
import 'package:mekuru/shared/widgets/pitch_accent_diagram.dart';

import 'features/ankidroid/ankidroid_test_doubles.dart';
import 'shared/fake_download_notifiers.dart';
import 'shared/test_database.dart';
import 'shared/yomitan_glossary_fixtures.dart';
import 'test_app.dart';

DictionaryEntry _buildEntry({
  required int id,
  required String expression,
  required String reading,
  String entryKind = DictionaryEntryKinds.regular,
  String kanjiOnyomi = '',
  String kanjiKunyomi = '',
  String definitionTags = '',
  String rules = '',
  String termTags = '',
  String glossaries = '["definition"]',
  int? dictionaryId,
}) {
  return DictionaryEntry(
    id: id,
    expression: expression,
    reading: reading,
    entryKind: entryKind,
    kanjiOnyomi: kanjiOnyomi,
    kanjiKunyomi: kanjiKunyomi,
    definitionTags: definitionTags,
    rules: rules,
    termTags: termTags,
    glossaries: glossaries,
    searchText: '',
    dictionaryId: dictionaryId ?? id,
  );
}

Widget _buildTestApp({
  required AppDatabase db,
  required Widget child,
  double width = 320,
  List<Override> overrides = const [],
  Locale? locale,
}) {
  return ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      wordAudioProvider.overrideWithValue(FakeWordAudio()),
      ...overrides,
    ],
    child: buildLocalizedTestApp(
      locale: locale,
      // The card shows Anki's result through the app-wide messenger.
      scaffoldMessengerKey: scaffoldMessengerKey,
      home: Scaffold(
        body: Center(
          child: SizedBox(width: width, child: child),
        ),
      ),
    ),
  );
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = createTestDatabase();
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('regular entries still render furigana', (tester) async {
    await tester.pumpWidget(
      _buildTestApp(
        db: db,
        width: 520,
        child: GroupedDictionaryEntryCard(
          entries: [
            DictionaryEntryWithSource(
              entry: _buildEntry(id: 1, expression: '食べる', reading: 'たべる'),
              dictionaryName: 'JMdict',
              frequencyRank: 3000,
            ),
          ],
          pitchAccents: const [],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(FuriganaText), findsOneWidget);
    expect(find.textContaining('Onyomi:'), findsNothing);
    expect(find.textContaining('Kunyomi:'), findsNothing);
    expect(find.text('Very Common'), findsOneWidget);
  });

  testWidgets('frequency badge: none without data, localized with a rank', (
    tester,
  ) async {
    Future<void> pumpCard(int? rank, {Locale? locale}) async {
      await tester.pumpWidget(
        _buildTestApp(
          db: db,
          width: 520,
          locale: locale,
          child: GroupedDictionaryEntryCard(
            key: ValueKey(rank),
            entries: [
              DictionaryEntryWithSource(
                entry: _buildEntry(id: 1, expression: '飲む', reading: 'のむ'),
                dictionaryName: 'JMdict',
                frequencyRank: rank,
              ),
            ],
            pitchAccents: const [],
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    // No frequency dictionary covers the word: no badge, not "Rare".
    await pumpCard(null);
    for (final label in ['Very Common', 'Common', 'Uncommon', 'Rare']) {
      expect(find.text(label), findsNothing);
    }

    await pumpCard(40000);
    expect(find.text('Rare'), findsOneWidget);

    await pumpCard(20000, locale: const Locale('es'));
    expect(find.text('Poco común'), findsOneWidget);
  });

  group('header buttons', () {
    Future<void> pumpCard(
      WidgetTester tester, {
      required String expression,
      required String reading,
      required double width,
      double fontSize = 16,
      double textScale = 1,
    }) async {
      await tester.pumpWidget(
        _buildTestApp(
          db: db,
          width: width,
          child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
            child: GroupedDictionaryEntryCard(
              key: ValueKey('$expression $width $fontSize $textScale'),
              entries: [
                DictionaryEntryWithSource(
                  entry: _buildEntry(
                    id: 1,
                    expression: expression,
                    reading: reading,
                  ),
                  dictionaryName: 'JMdict',
                  frequencyRank: 3000,
                ),
              ],
              pitchAccents: const [],
              fontSize: fontSize,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    /// The header's content, inside its padding.
    Rect content(WidgetTester tester) {
      final header = find.byType(GroupedDictionaryEntryHeader);
      return tester
          .widget<GroupedDictionaryEntryHeader>(header)
          .padding
          .resolve(TextDirection.ltr)
          .deflateRect(tester.getRect(header));
    }

    /// The whole button, tap target included. Its tooltip only covers what is
    /// drawn, which is narrower.
    Rect button(WidgetTester tester, IconData icon) =>
        tester.getRect(find.widgetWithIcon(IconButton, icon));

    testWidgets('share the word\'s line on the right when both fit', (
      tester,
    ) async {
      await pumpCard(tester, expression: '猫', reading: 'ねこ', width: 400);

      final save = button(tester, Icons.bookmark_add_outlined);
      final word = tester.getRect(find.byType(FuriganaText));
      expect(save.right, moreOrLessEquals(content(tester).right));
      expect(word.left, moreOrLessEquals(content(tester).left));
      expect(save.top, lessThan(word.bottom), reason: 'on the word\'s line');
    });

    testWidgets('go under a word too long to share with, still on the right', (
      tester,
    ) async {
      for (final (width, fontSize, textScale) in [
        (300.0, 32.0, 1.0), // A long word at a large lookup font.
        (360.0, 16.0, 3.0), // Large system font.
        (264.0, 22.0, 1.0), // A small screen.
      ]) {
        await pumpCard(
          tester,
          expression: '一生懸命',
          reading: 'いっしょうけんめい',
          width: width,
          fontSize: fontSize,
          textScale: textScale,
        );

        final save = button(tester, Icons.bookmark_add_outlined);
        final word = tester.getRect(find.byType(FuriganaText));
        final copy = button(tester, Icons.copy_outlined);
        final reason = 'at $width wide';
        expect(
          save.right,
          moreOrLessEquals(content(tester).right),
          reason: reason,
        );
        expect(copy.top, greaterThanOrEqualTo(word.bottom), reason: reason);
        expect(
          word.left,
          moreOrLessEquals(content(tester).left),
          reason: reason,
        );
      }
    });

    testWidgets('stay on the right on the narrowest screens', (tester) async {
      // Narrow enough that the buttons need more than one row.
      for (final width in [240.0, 150.0]) {
        await pumpCard(
          tester,
          expression: '一生懸命',
          reading: 'いっしょうけんめい',
          width: width,
        );

        expect(
          button(tester, Icons.bookmark_add_outlined).right,
          moreOrLessEquals(content(tester).right),
        );
      }
    });

    testWidgets('sit a little closer than the default, keeping their height', (
      tester,
    ) async {
      await pumpCard(tester, expression: '猫', reading: 'ねこ', width: 400);

      final copy = button(tester, Icons.copy_outlined);
      final send = button(tester, Icons.electric_bolt_outlined);
      final save = button(tester, Icons.bookmark_add_outlined);
      expect(send.center.dx - copy.center.dx, 44);
      expect(save.center.dx - send.center.dx, 44);
      expect(copy.height, 48);
    });
  });

  testWidgets('a long word at the largest font keeps its size and wraps', (
    tester,
  ) async {
    // Feedback MEKURU-2B: the furigana headword overflowed its slot at large
    // lookup font sizes and was painted over the frequency badge. The reader
    // chose that size, so the word and badge wrap instead of shrinking.
    final tapped = <String>[];
    for (final tappable in [false, true]) {
      await tester.pumpWidget(
        _buildTestApp(
          db: db,
          width: 300,
          child: GroupedDictionaryEntryCard(
            key: ValueKey(tappable),
            entries: [
              DictionaryEntryWithSource(
                entry: _buildEntry(
                  id: 1,
                  expression: '一生懸命',
                  reading: 'いっしょうけんめい',
                ),
                dictionaryName: 'JMdict',
                frequencyRank: 3000,
              ),
            ],
            pitchAccents: const [],
            fontSize: 32,
            onWordTap: tappable ? tapped.add : null,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final word = tester.getRect(
        find.byType(tappable ? TappableExpressionText : FuriganaText),
      );
      expect(
        tester.getRect(find.text('Very Common')).top,
        greaterThanOrEqualTo(word.bottom),
        reason: 'the badge moves to its own line',
      );
    }

    // Each kanji is drawn unscaled and answers a tap where it is drawn.
    final word = tester.renderObject<RenderParagraph>(
      find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText() == '一生懸命',
      ),
    );
    final last = word
        .getBoxesForSelection(
          const TextSelection(baseOffset: 3, extentOffset: 4),
        )
        .single
        .toRect();
    expect(
      word.localToGlobal(last.bottomRight).dx -
          word.localToGlobal(last.bottomLeft).dx,
      moreOrLessEquals(last.width),
    );
    await tester.tapAt(word.localToGlobal(last.center));
    expect(tapped, ['命']);
  });

  testWidgets('a long pitch accent diagram wraps into rows in a narrow card', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 120,
            child: PitchAccentDiagram(
              reading: 'しょうがくきんせいど',
              downstepPosition: 5,
              fontSize: 30,
            ),
          ),
        ),
      ),
    );

    // The painter draws at its natural size whatever box it gets, so every
    // row must fit the line at the size the reader chose.
    final rows = tester.widgetList<SizedBox>(
      find.descendant(
        of: find.byType(PitchAccentDiagram),
        matching: find.byType(SizedBox),
      ),
    );
    expect(rows.length, greaterThan(1));
    for (final row in rows) {
      expect(row.width, lessThanOrEqualTo(120));
    }
  });

  testWidgets('renders part-of-speech chips when tags are present', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        db: db,
        width: 520,
        child: GroupedDictionaryEntryCard(
          entries: [
            DictionaryEntryWithSource(
              entry: _buildEntry(
                id: 1,
                expression: '食べる',
                reading: 'たべる',
                rules: 'v1 vt',
                termTags: 'P',
              ),
              dictionaryName: 'JMdict',
            ),
          ],
          pitchAccents: const [],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Ichidan verb'), findsOneWidget);
    expect(find.text('Transitive verb'), findsOneWidget);
    expect(find.text('P'), findsNothing);
  });

  testWidgets('omits part-of-speech chips when tags are absent', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        db: db,
        width: 420,
        child: GroupedDictionaryEntryCard(
          entries: [
            DictionaryEntryWithSource(
              entry: _buildEntry(id: 1, expression: '飲む', reading: 'のむ'),
              dictionaryName: 'JMdict',
            ),
          ],
          pitchAccents: const [],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Ichidan verb'), findsNothing);
    expect(find.text('Noun'), findsNothing);
  });

  testWidgets('kanji entries render labeled reading lines without furigana', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        db: db,
        width: 140,
        child: GroupedDictionaryEntryCard(
          entries: [
            DictionaryEntryWithSource(
              entry: _buildEntry(
                id: 1,
                expression: '日',
                reading: 'ニチ ジツ ひ か',
                entryKind: DictionaryEntryKinds.kanji,
                kanjiOnyomi: '["ニチ","ジツ"]',
                kanjiKunyomi: '["ひ","か"]',
              ),
              dictionaryName: 'KANJIDIC English',
              frequencyRank: 3000,
            ),
          ],
          pitchAccents: const [],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(FuriganaText), findsNothing);
    expect(find.textContaining('Onyomi:'), findsOneWidget);
    expect(find.textContaining('Kunyomi:'), findsOneWidget);
    expect(find.text('Very Common'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'definition sections use bottom-aligned source footers once per dictionary',
    (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          db: db,
          child: GroupedDictionaryEntryCard(
            entries: [
              DictionaryEntryWithSource(
                entry: _buildEntry(
                  id: 1,
                  expression: '日',
                  reading: 'ニチ ジツ ひ か',
                  entryKind: DictionaryEntryKinds.kanji,
                  kanjiOnyomi: '["ニチ","ジツ"]',
                  kanjiKunyomi: '["ひ","か"]',
                  glossaries: '["sun c"]',
                ),
                dictionaryName: 'Dict C',
              ),
              DictionaryEntryWithSource(
                entry: _buildEntry(
                  id: 2,
                  expression: '日',
                  reading: 'ニチ ジツ ひ か',
                  entryKind: DictionaryEntryKinds.kanji,
                  kanjiOnyomi: '["ニチ","ジツ"]',
                  kanjiKunyomi: '["ひ","か"]',
                  glossaries: '["sun a"]',
                ),
                dictionaryName: 'Dict A',
              ),
              DictionaryEntryWithSource(
                entry: _buildEntry(
                  id: 3,
                  expression: '日',
                  reading: 'ニチ ジツ ひ か',
                  entryKind: DictionaryEntryKinds.kanji,
                  kanjiOnyomi: '["ニチ","ジツ"]',
                  kanjiKunyomi: '["ひ","か"]',
                  glossaries: '["sun a second"]',
                  dictionaryId: 2,
                ),
                dictionaryName: 'Dict A',
              ),
              DictionaryEntryWithSource(
                entry: _buildEntry(
                  id: 4,
                  expression: '日',
                  reading: 'ニチ ジツ ひ か',
                  entryKind: DictionaryEntryKinds.kanji,
                  kanjiOnyomi: '["ニチ","ジツ"]',
                  kanjiKunyomi: '["ひ","か"]',
                  glossaries: '["sun b"]',
                ),
                dictionaryName: 'Dict B',
              ),
            ],
            pitchAccents: const [],
          ),
        ),
      );

      await tester.pumpAndSettle();

      final sourceLabels = tester
          .widgetList<SourceSectionLabel>(find.byType(SourceSectionLabel))
          .map((widget) => widget.label)
          .toList();

      expect(sourceLabels, ['Dict C', 'Dict A', 'Dict B']);
      expect(find.text('Dict C'), findsOneWidget);
      expect(find.text('Dict A'), findsOneWidget);
      expect(find.text('Dict B'), findsOneWidget);
      expect(find.text('1. sun a'), findsOneWidget);
      expect(find.text('2. sun a second'), findsOneWidget);

      final textWidgets = tester
          .widgetList<Text>(find.byType(Text))
          .map((widget) => widget.data)
          .whereType<String>()
          .toList();

      expect(
        textWidgets.indexOf('sun c'),
        lessThan(textWidgets.indexOf('Dict C')),
      );
      expect(
        textWidgets.indexOf('2. sun a second'),
        lessThan(textWidgets.indexOf('Dict A')),
      );
      expect(
        textWidgets.indexOf('sun b'),
        lessThan(textWidgets.indexOf('Dict B')),
      );
    },
  );

  testWidgets(
    'pitch accent sections use the same bottom-aligned source footers',
    (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          db: db,
          child: GroupedDictionaryEntryCard(
            entries: [
              DictionaryEntryWithSource(
                entry: _buildEntry(id: 1, expression: '走る', reading: 'はしる'),
                dictionaryName: 'JMdict',
              ),
            ],
            pitchAccents: const [
              PitchAccentResult(
                reading: 'はしる',
                downstepPosition: 2,
                dictionaryName: 'NHK',
                dictionaryId: 2,
              ),
              PitchAccentResult(
                reading: 'はしる',
                downstepPosition: 0,
                dictionaryName: 'OJAD',
                dictionaryId: 3,
              ),
            ],
          ),
        ),
      );

      await tester.pumpAndSettle();

      final sourceLabels = tester
          .widgetList<SourceSectionLabel>(find.byType(SourceSectionLabel))
          .map((widget) => widget.label)
          .toList();

      expect(sourceLabels, ['NHK', 'OJAD', 'JMdict']);
      expect(find.byType(PitchAccentDiagram), findsNWidgets(2));
      expect(find.text('NHK'), findsOneWidget);
      expect(find.text('OJAD'), findsOneWidget);
      expect(find.text('JMdict'), findsOneWidget);
    },
  );

  testWidgets('two dictionaries with the same name keep their own sections', (
    tester,
  ) async {
    // Shown names drop the version, so two revisions of a dictionary
    // installed side by side share one.
    await tester.pumpWidget(
      _buildTestApp(
        db: db,
        child: GroupedDictionaryEntryCard(
          entries: [
            DictionaryEntryWithSource(
              entry: _buildEntry(id: 1, expression: '走る', reading: 'はしる'),
              dictionaryName: 'JMdict',
            ),
            DictionaryEntryWithSource(
              entry: _buildEntry(id: 2, expression: '走る', reading: 'はしる'),
              dictionaryName: 'JMdict',
            ),
          ],
          pitchAccents: const [
            PitchAccentResult(
              reading: 'はしる',
              downstepPosition: 2,
              dictionaryName: 'NHK',
              dictionaryId: 3,
            ),
            PitchAccentResult(
              reading: 'はしる',
              downstepPosition: 2,
              dictionaryName: 'NHK',
              dictionaryId: 4,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final sourceLabels = tester
        .widgetList<SourceSectionLabel>(find.byType(SourceSectionLabel))
        .map((widget) => widget.label)
        .toList();
    expect(sourceLabels, ['NHK', 'NHK', 'JMdict', 'JMdict']);
  });

  testWidgets('a structured-content row is laid out, not flattened', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        db: db,
        width: 400,
        child: GroupedDictionaryEntryCard(
          entries: [
            DictionaryEntryWithSource(
              entry: _buildEntry(
                id: 1,
                expression: '食べる',
                reading: 'たべる',
                glossaries: jsonEncode([jitendexTaberu]),
              ),
              dictionaryName: 'Jitendex.org [2026-10-03]',
            ),
            DictionaryEntryWithSource(
              entry: _buildEntry(
                id: 2,
                expression: '食べる',
                reading: 'たべる',
                glossaries: '["to eat (plain)"]',
              ),
              dictionaryName: 'Plain Dict',
            ),
          ],
          pitchAccents: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1-dan'), findsOneWidget);
    expect(find.text('①'), findsOneWidget);
    expect(find.text('くだ'), findsOneWidget);
    expect(find.textContaining('▸', findRichText: true), findsNothing);
    expect(find.text('to eat (plain)'), findsOneWidget);
  });

  testWidgets('saving a Jitendex redirect saves the definitions it points to', (
    tester,
  ) async {
    final repository = DictionaryRepository(db);
    final dictionaryId = await repository.insertDictionary('Jitendex.org');
    const target = '["Minister of Labour"]';
    await repository.batchInsertEntries([
      for (final (reading, glossaries) in [
        ('ろうどうしょう', target),
        // Same spelling, another reading: not the one the link names.
        ('ろうどうそう', '["wrong reading"]'),
      ])
        DictionaryEntriesCompanion.insert(
          expression: '労働相',
          reading: Value(reading),
          glossaries: glossaries,
          dictionaryId: dictionaryId,
        ),
    ]);

    await tester.pumpWidget(
      _buildTestApp(
        db: db,
        width: 400,
        child: GroupedDictionaryEntryCard(
          entries: [
            DictionaryEntryWithSource(
              entry: _buildEntry(
                id: 10,
                expression: '労働大臣',
                reading: 'ろうどうだいじん',
                glossaries: jsonEncode([stored(jitendexRedirect)]),
                dictionaryId: dictionaryId,
              ),
              dictionaryName: 'Jitendex',
            ),
          ],
          pitchAccents: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Save to Vocabulary'));
    await tester.pumpAndSettle();

    final saved = await db.select(db.savedWords).getSingle();
    expect(saved.expression, '労働大臣');
    expect(saved.glossaries, target);
  });

  testWidgets(
    'the Anki button waits for the translation, then opens one card',
    (tester) async {
      final translation = Completer<String>();
      debugTranslationEngine = _PendingTranslation(translation.future);
      addTearDown(() => debugTranslationEngine = null);
      await tester.pumpWidget(
        _buildTestApp(
          db: db,
          width: 400,
          overrides: [
            ankidroidAvailableProvider.overrideWithValue(true),
            ankidroidServiceProvider.overrideWithValue(FakeAnkidroidService()),
            ankidroidConfigProvider.overrideWith(
              () => TestAnkidroidConfigNotifier(
                const AnkidroidConfig(
                  modelId: 5,
                  modelName: 'Basic',
                  deckId: 1,
                  deckName: 'Default',
                  fieldMapping: {
                    'Front': 'expression',
                    'Back': 'sentence_translation',
                  },
                ),
              ),
            ),
          ],
          child: GroupedDictionaryEntryCard(
            entries: [
              DictionaryEntryWithSource(
                entry: _buildEntry(id: 1, expression: '猫', reading: 'ねこ'),
                dictionaryName: 'JMdict',
              ),
            ],
            pitchAccents: const [],
            sentenceContext: '猫が窓の外で鳴いた。',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final anki = find.byIcon(Icons.electric_bolt_outlined);
      await tester.tap(anki);
      await tester.pump();
      // Busy until the translation arrives, so another tap can't open a
      // second card screen.
      expect(anki, findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      translation.complete('The cat meowed outside the window.');
      await tester.pumpAndSettle();
      expect(find.byType(AnkiCardCreationScreen), findsOneWidget);
    },
  );

  /// Sends 猫 through the card screen with [service] and returns once the
  /// card has popped. With [closeLookupFirst] the lookup is gone before the
  /// card is sent.
  Future<void> sendToAnki(
    WidgetTester tester,
    AnkidroidService service, {
    required int modelId,
    required int deckId,
    bool closeLookupFirst = false,
  }) async {
    final lookupOpen = ValueNotifier(true);
    addTearDown(lookupOpen.dispose);
    await tester.pumpWidget(
      _buildTestApp(
        db: db,
        width: 400,
        overrides: [
          ankidroidAvailableProvider.overrideWithValue(true),
          ankidroidServiceProvider.overrideWithValue(service),
          ankidroidConfigProvider.overrideWith(
            () => TestAnkidroidConfigNotifier(
              AnkidroidConfig(
                modelId: modelId,
                modelName: 'Basic',
                deckId: deckId,
                deckName: 'Default',
                fieldMapping: const {'Front': 'expression'},
              ),
            ),
          ),
        ],
        child: ValueListenableBuilder<bool>(
          valueListenable: lookupOpen,
          builder: (context, open, card) => open ? card! : const SizedBox(),
          child: GroupedDictionaryEntryCard(
            entries: [
              DictionaryEntryWithSource(
                entry: _buildEntry(id: 1, expression: '猫', reading: 'ねこ'),
                dictionaryName: 'JMdict',
              ),
            ],
            pitchAccents: const [],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.electric_bolt_outlined));
    await tester.pumpAndSettle();
    if (closeLookupFirst) {
      lookupOpen.value = false;
      await tester.pump();
      expect(
        find.byType(GroupedDictionaryEntryCard, skipOffstage: false),
        findsNothing,
      );
    }
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.byType(AnkiCardCreationScreen), findsNothing);
  }

  testWidgets('a card AnkiDroid took says it was added', (tester) async {
    await sendToAnki(tester, FakeAnkidroidService(), modelId: 5, deckId: 1);

    expect(find.text('Added "猫" to Anki'), findsOneWidget);
  });

  testWidgets('a card sent after its lookup closed still says it was added', (
    tester,
  ) async {
    await sendToAnki(
      tester,
      FakeAnkidroidService(),
      modelId: 5,
      deckId: 1,
      closeLookupFirst: true,
    );

    expect(find.text('Added "猫" to Anki'), findsOneWidget);
  });

  testWidgets('a card handed to AnkiMobile says sent, not added', (
    tester,
  ) async {
    final launched = <Uri>[];
    await sendToAnki(
      tester,
      AnkiMobileService(
        noteType: 'Basic',
        deck: 'Default',
        fieldNames: const ['Front'],
        canLaunch: (_) async => true,
        launch: (url) async {
          launched.add(url);
          return true;
        },
      ),
      modelId: AnkiMobileService.syntheticId,
      deckId: AnkiMobileService.syntheticId,
    );

    // AnkiMobile opened; whether it added the card is unknown.
    expect(launched, hasLength(1));
    expect(find.text('Sent "猫" to AnkiMobile'), findsOneWidget);
    expect(find.textContaining('Added'), findsNothing);
  });
}

/// An installed engine whose translation arrives when the test says so.
class _PendingTranslation implements TranslationEngine {
  _PendingTranslation(this.result);

  final Future<String> result;

  @override
  Future<TranslationStatus> status(String target) async =>
      TranslationStatus.installed;

  @override
  Future<void> download(String target, NetworkConsent network) async {}

  @override
  Future<String> translate(String text, String target) => result;
}
