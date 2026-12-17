import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/settings/presentation/screens/attributions_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../shared/fake_url_launcher.dart';
import '../../test_app.dart';

void main() {
  setUpAll(
    () => PackageInfo.setMockInitialValues(
      appName: 'Mekuru',
      packageName: 'moe.matthew.mekuru',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    ),
  );

  Future<void> pumpScreen(WidgetTester tester) async {
    // Tall enough that the list builds every card, and wide enough for
    // the test font's titles.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 30000);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildLocalizedTestApp(home: const AttributionsScreen()),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'credits the Android translation engines on Android only',
    (tester) async {
      await pumpScreen(tester);

      final shown = defaultTargetPlatform == TargetPlatform.android
          ? findsOneWidget
          : findsNothing;
      expect(find.text('Firefox Translations'), shown);
      expect(find.text('Gemma 4'), shown);
    },
    variant: TargetPlatformVariant(const {
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets("a source's link opens on a device that hides its browser", (
    tester,
  ) async {
    final device = useFakeUrlLauncher();
    await pumpScreen(tester);

    await tester.tapOnText(find.textRange.ofSubstring('kanjivg.tagaini.net'));
    await tester.pumpAndSettle();

    expect(device.opened, [
      ('https://kanjivg.tagaini.net/', PreferredLaunchMode.externalApplication),
    ]);
  });
}
