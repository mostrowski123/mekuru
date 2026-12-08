import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/ankidroid/data/models/anki_note_data.dart';
import 'package:mekuru/features/ankidroid/data/models/ankidroid_config.dart';
import 'package:mekuru/features/ankidroid/presentation/providers/ankidroid_providers.dart';
import 'package:mekuru/features/ankidroid/presentation/screens/ankidroid_settings_screen.dart';
import 'package:mekuru/features/word_audio/presentation/providers/word_audio_providers.dart';

import '../../../../shared/fake_download_notifiers.dart';
import '../../../../test_app.dart';
import '../../ankidroid_test_doubles.dart';

void main() {
  const configWithStaleField = AnkidroidConfig(
    modelId: 5,
    modelName: 'Basic',
    deckId: 1,
    deckName: 'Default',
    fieldMapping: {'Front': 'expression', 'Word': 'reading'},
  );
  const cat = AnkiNoteData(
    expression: '猫',
    reading: 'ねこ',
    glossaries: '["cat"]',
    dictionaryName: 'JMdict',
  );

  late FakeAnkidroidService fakeService;

  Future<void> pumpScreen(
    WidgetTester tester, {
    required AnkidroidConfig config,
    void Function(FakeAnkidroidService service)? setUpService,
    AnkiNoteData? previewNote,
    bool wordListInstalled = true,
  }) async {
    fakeService = FakeAnkidroidService()
      // The configured note type kept "Word" but lost "Front".
      ..fieldList = ['Word', 'Meaning']
      ..deckList = {1: 'Default'};
    setUpService?.call(fakeService);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ankidroidServiceProvider.overrideWithValue(fakeService),
          ankidroidConfigProvider.overrideWith(
            () => TestAnkidroidConfigNotifier(config),
          ),
          wordAudioProvider.overrideWithValue(
            FakeWordAudio(isInstalled: wordListInstalled),
          ),
        ],
        child: buildLocalizedTestApp(
          home: AnkidroidSettingsScreen(previewNote: previewNote),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Map<String, String> currentMapping(WidgetTester tester) {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AnkidroidSettingsScreen)),
    );
    return container.read(ankidroidConfigProvider).fieldMapping;
  }

  testWidgets('flags a note type that no longer exists in Anki', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      config: configWithStaleField,
      setUpService: (s) => s.fieldList = [],
    );

    expect(
      find.textContaining('Basic — no longer exists in Anki'),
      findsOneWidget,
    );
  });

  testWidgets('flags a deck that no longer exists in Anki', (tester) async {
    await pumpScreen(
      tester,
      config: configWithStaleField,
      setUpService: (s) => s.deckList = {9: 'Other'},
    );

    expect(
      find.textContaining('Default — no longer exists in Anki'),
      findsOneWidget,
    );
  });

  testWidgets('a failed read shows the connect error, not a deletion claim', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      config: configWithStaleField,
      setUpService: (s) => s.fieldList = null,
    );

    expect(find.textContaining('Could not connect'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('no longer exists'), findsNothing);
  });

  testWidgets('lists a stale mapped field with its data source', (
    tester,
  ) async {
    await pumpScreen(tester, config: configWithStaleField);

    expect(find.text('Front'), findsOneWidget);
    expect(find.textContaining('mapped to Expression'), findsOneWidget);
  });

  testWidgets('removing a stale mapping drops it from the config', (
    tester,
  ) async {
    await pumpScreen(tester, config: configWithStaleField);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Front'), findsNothing);
    expect(currentMapping(tester), {'Word': 'reading'});
  });

  testWidgets('re-assigning a stale mapping moves its data source to an '
      'existing field', (tester) async {
    await pumpScreen(tester, config: configWithStaleField);

    await tester.tap(find.text('Front'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Move "Expression" to'), findsOneWidget);

    await tester.tap(find.text('Meaning').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('no longer exists'), findsNothing);
    expect(currentMapping(tester), {
      'Word': 'reading',
      'Meaning': 'expression',
    });
  });

  /// Opens the mapping sheet for "Word", tall enough to show every option.
  Future<void> openWordSheet(
    WidgetTester tester, {
    AnkiNoteData? previewNote,
    bool wordListInstalled = true,
  }) async {
    await tester.binding.setSurfaceSize(const Size(800, 2000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpScreen(
      tester,
      config: configWithStaleField,
      previewNote: previewNote,
      wordListInstalled: wordListInstalled,
    );
    await tester.tap(find.text('Word'));
    await tester.pumpAndSettle();
  }

  testWidgets('the mapping sheet previews each source with an example word', (
    tester,
  ) async {
    await openWordSheet(tester);

    expect(find.textContaining('example word "食べる"'), findsOneWidget);
    expect(find.text('食べる'), findsOneWidget);
    expect(find.text('食[た]べる'), findsOneWidget);
    expect(find.text('to eat'), findsOneWidget);
  });

  Finder sourcePreview(String source, String text) => find.descendant(
    of: find.widgetWithText(ListTile, source),
    matching: find.text(text),
  );

  testWidgets('the mapping sheet previews the word the user came from', (
    tester,
  ) async {
    await openWordSheet(tester, previewNote: cat);

    expect(find.textContaining('"猫", the word you looked up'), findsOneWidget);
    expect(find.text('cat'), findsOneWidget);
    expect(find.text('食べる'), findsNothing);
    // A source this word has no value for previews as empty.
    expect(sourcePreview('Sentence Context', '(Empty)'), findsOneWidget);
  });

  testWidgets('the mapping sheet previews Pitch Accent as a graph, not as '
      'its markup', (tester) async {
    await openWordSheet(tester);

    expect(
      sourcePreview('Pitch Accent', 'Pitch graph for たべる'),
      findsOneWidget,
    );
    expect(find.textContaining('<svg'), findsNothing);
  });

  group('the mapping sheet previews Word Audio', () {
    testWidgets('as audio for a word with a clip, not as its sound tag', (
      tester,
    ) async {
      await openWordSheet(tester);

      expect(
        sourcePreview('Word Audio', 'Audio for this word'),
        findsOneWidget,
      );
      expect(find.textContaining('[sound:'), findsNothing);
    });

    testWidgets('as empty for a word the word list has no clip for', (
      tester,
    ) async {
      await openWordSheet(tester, previewNote: cat);

      expect(sourcePreview('Word Audio', '(Empty)'), findsOneWidget);
    });

    testWidgets('as audio when there is no word list to rule it out yet', (
      tester,
    ) async {
      await openWordSheet(tester, previewNote: cat, wordListInstalled: false);

      expect(
        sourcePreview('Word Audio', 'Audio for this word'),
        findsOneWidget,
      );
    });
  });

  testWidgets('a failed field query while picking a note type keeps the '
      'previous selection and mapping', (tester) async {
    await pumpScreen(tester, config: configWithStaleField);

    // The field query starts failing after the screen loaded.
    fakeService.fieldList = null;
    await tester.tap(find.text('Anki Note Type'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Basic').last);
    await tester.pumpAndSettle();

    final config = ProviderScope.containerOf(
      tester.element(find.byType(AnkidroidSettingsScreen)),
    ).read(ankidroidConfigProvider);
    expect(config.fieldMapping, configWithStaleField.fieldMapping);
    expect(config.modelName, 'Basic');
  });

  testWidgets('asks for the AnkiConnect address on iOS only', (tester) async {
    const ankiConnectConfig = AnkidroidConfig(
      modelId: 5,
      modelName: 'Basic',
      deckId: 1,
      deckName: 'Default',
      useAnkiMobile: false,
    );
    await pumpScreen(tester, config: ankiConnectConfig);
    expect(find.text('AnkiConnect address'), findsNothing);
    expect(find.text('AnkiDroid Integration'), findsOneWidget);

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await tester.pumpWidget(const SizedBox());
      await pumpScreen(tester, config: ankiConnectConfig);

      expect(find.text('AnkiConnect address'), findsOneWidget);
      expect(find.text('Anki Integration'), findsOneWidget);

      // A bad address is rejected without touching the config.
      await tester.enterText(find.byType(TextField).first, '192.168.1.20');
      await tester.tap(find.byTooltip('Connect'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Enter an address like'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField).first,
        'http://192.168.1.20:8765',
      );
      await tester.tap(find.byTooltip('Connect'));
      await tester.pumpAndSettle();
      final config = ProviderScope.containerOf(
        tester.element(find.byType(AnkidroidSettingsScreen)),
      ).read(ankidroidConfigProvider);
      expect(config.ankiConnectUrl, 'http://192.168.1.20:8765');
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('offers the backend choice and the AnkiMobile names on iOS '
      'only', (tester) async {
    await pumpScreen(tester, config: const AnkidroidConfig());
    expect(find.text('Send cards to'), findsNothing);
    expect(find.text('AnkiMobile (this device)'), findsNothing);
    expect(find.text('Field names, separated by commas'), findsNothing);
    expect(find.text('Anki Note Type'), findsOneWidget);

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await tester.pumpWidget(const SizedBox());
      await pumpScreen(tester, config: const AnkidroidConfig());

      expect(find.text('Send cards to'), findsOneWidget);
      // The current choice and the section it opens.
      expect(find.text('AnkiMobile (this device)'), findsNWidgets(2));
      expect(find.text('AnkiConnect address'), findsNothing);
      expect(find.widgetWithText(TextField, 'Note type'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Deck'), findsOneWidget);
      expect(
        find.widgetWithText(TextField, 'Field names, separated by commas'),
        findsOneWidget,
      );

      // An incomplete form is rejected without touching the config.
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.textContaining('at least one field name'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Note type'),
        'Basic',
      );
      await tester.enterText(find.widgetWithText(TextField, 'Deck'), 'Mining');
      await tester.enterText(
        find.widgetWithText(TextField, 'Field names, separated by commas'),
        'Word, Meaning',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(AnkidroidSettingsScreen)),
      );
      final config = container.read(ankidroidConfigProvider);
      expect(config.ankiMobileFields, ['Word', 'Meaning']);
      expect(config.isConfigured, isTrue);
      expect(config.modelName, 'Basic');
      // The mapping UI now runs from getFieldList, without the pickers.
      expect(find.text('Field Mapping'), findsOneWidget);
      // Below the fold of the test viewport.
      expect(find.text('Meaning', skipOffstage: false), findsOneWidget);
      expect(find.text('Anki Note Type'), findsNothing);

      // The other backend is one tap away.
      await tester.tap(find.text('AnkiMobile (this device)').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Anki on a computer (AnkiConnect)'));
      await tester.pumpAndSettle();
      expect(container.read(ankidroidConfigProvider).useAnkiMobile, isFalse);
      expect(find.text('AnkiConnect address'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
