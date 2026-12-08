import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/dictionary/presentation/screens/dictionary_search_screen.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/handwriting_pad.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/kanji_strip.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';

import 'shared/test_infrastructure.dart';
import 'test_helpers.dart';

/// Handwriting through ML Kit's real recognizer on a device. Local only: the
/// first run downloads Google's Japanese model (about 20 MB). Run it on an
/// Android emulator and an iOS simulator after changing the pad or the
/// plugin:
/// `scripts/run_integration_tests.sh <device> integration_test/handwriting_model_test.dart`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late AppLocalizations l10n;

  setUp(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  Finder inStrip(String kanji) =>
      find.descendant(of: find.byType(KanjiStrip), matching: find.text(kanji));

  String searchText(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField).first).controller!.text;

  testWidgets('a kanji drawn on the pad is read by ML Kit and searched', (
    tester,
  ) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    await seedDictionaries(db);
    await tester.pumpWidget(
      buildIntegrationTestApp(db: db, home: const DictionarySearchScreen()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(l10n.dictionarySearchByHandwriting));
    await tester.pumpAndSettle();

    // The model may already be on the device from an earlier run.
    final pad = find.byKey(HandwritingPad.drawingAreaKey);
    if (pad.evaluate().isEmpty) {
      await tester.tap(find.text(l10n.commonDownload).last);
      await tester.pumpAndSettle();
      // On mobile data the app asks first.
      final confirm = find.widgetWithText(FilledButton, l10n.commonDownload);
      if (confirm.evaluate().isNotEmpty) {
        await tester.tap(confirm);
      }
      await pumpUntilVisible(
        tester,
        pad,
        timeout: const Duration(minutes: 3),
        step: const Duration(milliseconds: 500),
      );
    }

    // 十: across, then down through the middle.
    final box = tester.getRect(pad);
    Future<void> stroke(Offset from, Offset to) async {
      final gesture = await tester.startGesture(box.topLeft + from);
      for (var i = 1; i <= 10; i++) {
        await gesture.moveTo(box.topLeft + Offset.lerp(from, to, i / 10)!);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
    }

    final s = box.width;
    await stroke(Offset(s * 0.15, s * 0.45), Offset(s * 0.85, s * 0.45));
    await stroke(Offset(s * 0.5, s * 0.1), Offset(s * 0.5, s * 0.9));
    await pumpUntilVisible(tester, inStrip('十'));

    await tester.tap(inStrip('十'));
    await tester.tap(find.text(l10n.commonDone));
    await tester.pumpAndSettle();

    expect(searchText(tester), '十');
  });
}
