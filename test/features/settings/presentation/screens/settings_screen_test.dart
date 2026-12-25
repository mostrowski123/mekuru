import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/settings/presentation/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/reader_settings_test_helpers.dart';
import '../../../../test_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpSettings(WidgetTester tester, {bool pro = false}) async {
    useTallView(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          proUnlockedProvider.overrideWith(() => FakeProUnlockedNotifier(pro)),
        ],
        child: buildLocalizedTestApp(home: const SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Analytics, 90 days to December 2026: a third to a half of the people who
  // came to Settings opened each of these.
  testWidgets('the pages people open most are the first rows', (tester) async {
    await pumpSettings(tester);

    expect(
      tester
          .widgetList<ListTile>(find.byType(ListTile))
          .take(4)
          .map((row) => (row.title! as Text).data),
      ['Reader Settings', 'Pro', 'Manage Dictionaries', 'Downloads'],
    );
  }, variant: TargetPlatformVariant.mobile());

  for (final (pro, subtitle) in [
    (false, 'Unlock auto-crop, book highlights, and manga OCR'),
    (true, 'You have Mekuru Pro'),
  ]) {
    testWidgets('the Pro row says "$subtitle"', (tester) async {
      await pumpSettings(tester, pro: pro);
      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Pro'),
          matching: find.text(subtitle),
        ),
        findsOneWidget,
      );
    });
  }
}
