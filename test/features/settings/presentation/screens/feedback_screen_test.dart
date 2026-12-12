import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/settings/presentation/screens/feedback_screen.dart';
import 'package:mekuru/l10n/generated/app_localizations_en.dart';

import '../../../../shared/navigation_bar_view.dart';
import '../../../../test_app.dart';

void main() {
  testWidgets('the buttons stay above a 3-button navigation bar', (
    tester,
  ) async {
    drawUnderNavigationBar(tester);
    await tester.pumpWidget(
      buildLocalizedTestApp(home: const FeedbackScreen()),
    );
    await tester.pumpAndSettle();

    // Cancel is the lower of the two.
    expectAboveNavigationBar(
      tester,
      find.widgetWithText(TextButton, AppLocalizationsEn().commonCancel),
    );
  });
}
