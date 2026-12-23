import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/dictionary/data/services/dictionary_query_service.dart';
import 'package:mekuru/features/dictionary/data/services/radical_index.dart';
import 'package:mekuru/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:mekuru/features/dictionary/presentation/providers/radical_providers.dart';
import 'package:mekuru/features/dictionary/presentation/screens/dictionary_search_screen.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/radical_picker.dart';
import 'package:mekuru/features/reader/presentation/widgets/lookup_sheet.dart';
import 'package:mekuru/main.dart' show databaseProvider;
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/navigation_bar_view.dart';
import '../../shared/test_database.dart';
import '../../test_app.dart';

/// A RADKFILE in miniature: 語 and 話 contain both 言 and 口, 読 only 言;
/// 舌 is only in 話 and 五 only in 語.
final _index = RadicalIndex.parse(
  jsonEncode({
    'kanji': '口言話語読',
    'radicals': [
      {
        'display': '口',
        'strokes': 3,
        'kanji': [0, 2, 3],
      },
      {
        'display': '言',
        'strokes': 7,
        'kanji': [1, 2, 3, 4],
      },
      {
        'display': '舌',
        'strokes': 6,
        'kanji': [2],
      },
      {
        'display': '五',
        'strokes': 4,
        'kanji': [3],
      },
    ],
  }),
);

/// More parts than the picker shows at once, so its chart scrolls.
final _manyParts = RadicalIndex.parse(
  jsonEncode({
    'kanji': '口',
    'radicals': [
      for (var i = 0; i < 300; i++)
        {
          'display': String.fromCharCode(0x4E00 + i),
          'strokes': 1 + i ~/ 20,
          'kanji': [0],
        },
    ],
  }),
);

final _jmdict = DictionaryMeta(
  id: 1,
  name: 'JMdict',
  isEnabled: true,
  dateImported: DateTime(2026, 12, 8),
  sortOrder: 0,
  isHidden: false,
);

class _RecordingQueryService extends DictionaryQueryService {
  _RecordingQueryService(super.db);

  final searched = <String>[];
  final lookedUp = <String>[];

  @override
  Future<List<DictionaryEntryWithSource>> fuzzySearchWithSource(
    String term, {
    bool hideEnglishHeadwords = false,
  }) async {
    searched.add(term);
    return const [];
  }

  @override
  Future<List<DictionaryEntryWithSource>> searchLookupWithSource(
    String primary, [
    String? secondary,
  ]) async {
    lookedUp.add(primary);
    return const [];
  }

  @override
  Future<Map<String, List<PitchAccentResult>>> searchPitchAccentsBatch(
    Iterable<String> expressions,
  ) async => const {};
}

Future<_RecordingQueryService> _pump(
  WidgetTester tester,
  Widget home, {
  RadicalIndex? index,
}) async {
  SharedPreferences.setMockInitialValues({});
  final db = createTestDatabase();
  addTearDown(db.close);
  final service = _RecordingQueryService(db);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        dictionaryQueryServiceProvider.overrideWithValue(service),
        dictionariesProvider.overrideWith((ref) => Stream.value([_jmdict])),
        radicalIndexProvider.overrideWith((ref) async => index ?? _index),
      ],
      child: buildLocalizedTestApp(home: home),
    ),
  );
  await tester.pump();
  return service;
}

/// Picks 言 then 口 in an open picker.
Future<void> _pickWordAndMouth(WidgetTester tester) async {
  await tester.tap(find.text('言'));
  await tester.pump();
  expect(find.text('4 matching kanji'), findsOneWidget);
  // 言 is now a chip too; 口 is only in the grid.
  await tester.tap(find.text('口'));
  await tester.pump();
  expect(find.text('2 matching kanji'), findsOneWidget);
}

void main() {
  testWidgets('parts narrow the kanji, a part that leads nowhere does '
      'nothing, and a tapped kanji is handed over', (tester) async {
    final picked = <String>[];
    await _pump(
      tester,
      Scaffold(
        body: RadicalPicker(onPicked: picked.add, onDone: () {}),
      ),
    );
    expect(find.text('Tap the parts you can see in the kanji'), findsOneWidget);

    await tester.tap(find.text('舌'));
    await tester.pump();
    expect(find.text('1 matching kanji'), findsOneWidget);
    // 話 has no 五.
    await tester.tap(find.text('五'));
    await tester.pump();
    expect(find.text('1 matching kanji'), findsOneWidget);

    await tester.tap(find.text('話'));
    expect(picked, ['話']);
  });

  testWidgets('a kanji picked on the search screen goes into the field and '
      'is searched', (tester) async {
    final service = await _pump(tester, const DictionarySearchScreen());

    await tester.tap(find.byTooltip('Search by radical'));
    await tester.pumpAndSettle();
    await _pickWordAndMouth(tester);
    await tester.tap(find.text('語'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '語',
    );
    expect(service.searched, ['語']);
    // Lets the pause-to-save-history timer run out.
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('on the search screen the last parts scroll clear of a '
      '3-button navigation bar', (tester) async {
    drawUnderNavigationBar(tester);
    await _pump(tester, const DictionarySearchScreen(), index: _manyParts);

    await tester.tap(find.byTooltip('Search by radical'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(RadicalPicker), const Offset(0, -20000));
    await tester.pumpAndSettle();

    expectAboveNavigationBar(
      tester,
      find.text(String.fromCharCode(0x4E00 + 299)),
    );
  });

  testWidgets('in the lookup sheet the picker replaces the results and Done '
      'looks the edited word up', (tester) async {
    final submitted = <String>[];
    final service = await _pump(
      tester,
      Scaffold(
        body: SizedBox.expand(
          child: LookupSheet(
            selectedText: '食べる',
            editable: true,
            onTermSubmitted: submitted.add,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('食べる'));
    await tester.pump();
    await tester.tap(find.byTooltip('Search by radical'));
    await tester.pump();
    expect(find.byType(RadicalPicker), findsOneWidget);
    await tester.pump(); // the index loads
    await _pickWordAndMouth(tester);
    // The headword was all selected, so the kanji replaces it.
    await tester.tap(find.text('話'));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pump();

    expect(submitted, ['話']);
    expect(service.lookedUp.last, '話');
    expect(find.text('4 matching kanji'), findsNothing);
  });
}
