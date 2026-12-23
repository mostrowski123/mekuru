import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/platform/file_pick.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/vocabulary/presentation/providers/lookup_history_providers.dart';
import 'package:mekuru/features/vocabulary/presentation/providers/vocabulary_providers.dart';
import 'package:mekuru/features/vocabulary/presentation/screens/vocabulary_screen.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';

import '../../../../test_app.dart';

Widget _app(
  List<SavedWord> words, {
  List<Override> overrides = const [],
  Locale? locale,
}) => ProviderScope(
  overrides: [
    vocabularyListProvider.overrideWith((ref) => Stream.value(words)),
    hasLookupHistoryProvider.overrideWith((ref) => Stream.value(false)),
    ...overrides,
  ],
  child: buildLocalizedTestApp(locale: locale, home: const VocabularyScreen()),
);

final _ja = lookupAppLocalizations(const Locale('ja'));

final _taberu = SavedWord(
  id: 7,
  expression: '食べる',
  reading: 'たべる',
  glossaries: '["to eat"]',
  sentenceContext: '',
  dateAdded: DateTime(2026, 10, 7),
);

/// Answers each CSV export with the next of [answers]: what the save dialog
/// came back with, or an error to throw.
Override _exportAnswering(List<Object> answers, List<Set<int>?> calls) =>
    exportVocabularyProvider.overrideWith(
      (ref) => ({Set<int>? selectedIds}) async {
        calls.add({...?selectedIds});
        final answer = answers.removeAt(0);
        if (answer is Exception) throw answer;
        return answer as FileDialogResult<void>;
      },
    );

Future<void> _selectAndExport(WidgetTester tester) async {
  if (find.byType(Checkbox).evaluate().isEmpty) {
    await tester.tap(find.byTooltip('Export CSV'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.byTooltip('Export selected'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a definition with a note and senses shows in full', (
    tester,
  ) async {
    // Jitendex's shape for 円柱: a bracketed note, then one line per sense.
    final word = SavedWord(
      id: 1,
      expression: '円柱',
      reading: 'えんちゅう',
      glossaries: jsonEncode([
        {
          'type': 'structured-content',
          'content': [
            '〔',
            {'tag': 'span', 'content': '円柱'},
            ' only〕',
            {'tag': 'div', 'content': 'column; cylinder'},
            {'tag': 'div', 'content': 'round pillar'},
          ],
        },
      ]),
      sentenceContext: '',
      dateAdded: DateTime(2026, 10, 7),
    );
    await tester.pumpWidget(_app([word]));
    await tester.pumpAndSettle();

    // The one-line preview, not just "〔".
    expect(
      find.text('えんちゅう - 〔円柱 only〕; column; cylinder; round pillar'),
      findsOneWidget,
    );

    await tester.tap(find.text('円柱'));
    await tester.pumpAndSettle();
    // Expanded: the whole definition, also when it is the only one.
    expect(
      find.text('〔円柱 only〕\ncolumn; cylinder\nround pillar'),
      findsOneWidget,
    );
  });

  testWidgets('tapping outside the search field dismisses the keyboard', (
    tester,
  ) async {
    await tester.pumpWidget(_app([_taberu]));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
    await tester.pump();
    final focusNode = tester
        .widget<EditableText>(find.byType(EditableText))
        .focusNode;
    expect(focusNode.hasFocus, isTrue);

    await tester.tapAt(const Offset(400, 500));
    await tester.pump();
    expect(focusNode.hasFocus, isFalse);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('a saved CSV export confirms and leaves selection mode', (
    tester,
  ) async {
    final calls = <Set<int>?>[];
    await tester.pumpWidget(
      _app(
        [_taberu],
        overrides: [
          _exportAnswering([
            const FileDialogCancelled<void>(),
            const FileDialogDone<void>(null),
          ], calls),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Cancelled in the save dialog: nothing to say, the selection stays.
    await _selectAndExport(tester);
    expect(find.text('1 selected'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await _selectAndExport(tester);
    expect(calls, [
      {7},
      {7},
    ]);
    expect(find.text('CSV exported'), findsOneWidget);
    expect(find.text('1 selected'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
  });

  testWidgets('a device with no save dialog says so and keeps the selection', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        [_taberu],
        overrides: [
          _exportAnswering([
            const FileDialogFailed<void>(FileDialogFailure.noSaveDialog),
          ], []),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await _selectAndExport(tester);
    expect(
      find.text(
        "This device has no file picker, so Mekuru can't save files to storage here.",
      ),
      findsOneWidget,
    );
    expect(find.text('1 selected'), findsOneWidget);
  });

  testWidgets('a failed CSV export says it did not export, in Japanese, and '
      'keeps the selection', (tester) async {
    await tester.pumpWidget(
      _app(
        [_taberu],
        locale: const Locale('ja'),
        overrides: [
          _exportAnswering([Exception('disk full')], []),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(_ja.vocabularyExportCsvTooltip));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(_ja.vocabularyExportSelectedTooltip));
    await tester.pumpAndSettle();

    expect(find.textContaining('Exception'), findsNothing);
    expect(find.textContaining('disk full'), findsNothing);
    expect(find.text(_ja.commonExportFailed(format: 'CSV')), findsOneWidget);
    expect(find.text(_ja.vocabularySelectedCount(count: 1)), findsOneWidget);
  });

  testWidgets('a word list that cannot be read says so in Japanese', (
    tester,
  ) async {
    final logs = <String>[];
    usageLogSinkOverride = (message, _, {required isWarning}) =>
        logs.add(message);
    usageAnalyticsSinkOverride = (_, _) {};
    addTearDown(() {
      usageLogSinkOverride = null;
      usageAnalyticsSinkOverride = null;
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vocabularyListProvider.overrideWith(
            (ref) =>
                Stream.error(Exception('database disk image is malformed')),
          ),
          hasLookupHistoryProvider.overrideWith((ref) => Stream.value(false)),
        ],
        child: buildLocalizedTestApp(
          locale: const Locale('ja'),
          home: const VocabularyScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Exception'), findsNothing);
    expect(find.text(_ja.commonLoadFailed), findsOneWidget);
    expect(logs, contains('vocabulary.list_load_failed'));
  });
}
