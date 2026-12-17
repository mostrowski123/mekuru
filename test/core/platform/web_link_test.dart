import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/platform/web_link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../shared/fake_url_launcher.dart';

void main() {
  final link = Uri.parse('https://example.com/page');

  test(
    'opens a link in the browser though the device says it cannot',
    () async {
      final device = useFakeUrlLauncher();

      expect(await openWebLink(link), isTrue);
      expect(device.opened, [
        ('https://example.com/page', PreferredLaunchMode.externalApplication),
      ]);
    },
  );

  for (final nothingOpensIt in [FakeLaunch.returnsFalse, FakeLaunch.throws]) {
    test(
      'says so when nothing opens the link (${nothingOpensIt.name})',
      () async {
        useFakeUrlLauncher(nothingOpensIt);

        expect(await openWebLink(link), isFalse);
      },
    );
  }
}
