import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/settings/presentation/screens/about_screen.dart';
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

  testWidgets('Privacy Policy opens on a device that hides its browser', (
    tester,
  ) async {
    final device = useFakeUrlLauncher();
    await tester.pumpWidget(buildLocalizedTestApp(home: const AboutScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();

    expect(device.opened, [
      (
        'https://mekuru.matthew.moe/privacy',
        PreferredLaunchMode.externalApplication,
      ),
    ]);
  });
}
