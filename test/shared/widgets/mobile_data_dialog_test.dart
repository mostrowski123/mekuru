import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/platform/network_status.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:mekuru/shared/widgets/mobile_data_dialog.dart';

import '../../test_app.dart';
import '../fake_download_notifiers.dart';

void main() {
  /// Every answer [askNetwork] gave, in order.
  late List<NetworkConsent?> answers;

  Future<void> pumpAsker(WidgetTester tester, {Locale? locale}) async {
    answers = [];
    await tester.pumpWidget(
      buildLocalizedTestApp(
        locale: locale,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => answers.add(
              await askNetwork(
                context,
                size: '55 MB',
                body: (size) => 'Mobile body $size',
              ),
            ),
            child: const Text('Ask'),
          ),
        ),
      ),
    );
  }

  Future<void> ask(WidgetTester tester) async {
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
  }

  Future<void> answer(WidgetTester tester, String button) async {
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(button),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('on Wi-Fi it asks nothing: Wi-Fi only', (tester) async {
    mockWifiConnected(true);
    await pumpAsker(tester);
    await ask(tester);

    expect(find.byType(AlertDialog), findsNothing);
    expect(answers, [NetworkConsent.wifiOnly]);
  });

  testWidgets('off Wi-Fi it asks about mobile data', (tester) async {
    mockWifiConnected(false);
    await pumpAsker(tester);
    await ask(tester);

    expect(find.text('Download over mobile data?'), findsOneWidget);
    expect(find.text('Mobile body 55 MB'), findsOneWidget);
  });

  testWidgets('Download allows mobile data for that download only; Cancel '
      'and Back start nothing', (tester) async {
    mockWifiConnected(false);
    await pumpAsker(tester);

    await ask(tester);
    await answer(tester, 'Download');
    // Nothing is remembered: the next download asks again.
    await ask(tester);
    expect(find.text('Download over mobile data?'), findsOneWidget);
    await answer(tester, 'Cancel');
    await ask(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(answers, [NetworkConsent.mobileData, null, null]);
  });

  testWidgets('in Japanese, with no network at all it asks nothing, says '
      'there is no connection, and starts nothing', (tester) async {
    final ja = lookupAppLocalizations(const Locale('ja'));
    mockWifiConnected(false, offline: true);
    await pumpAsker(tester, locale: const Locale('ja'));
    await ask(tester);

    expect(find.text(ja.localOcrMobileDownloadTitle), findsNothing);
    expect(find.text(ja.localOcrDownloadNetwork), findsOneWidget);
    await answer(tester, ja.commonOk);
    expect(answers, [null]);
  });

  testWidgets('on iOS too, with no network at all it asks nothing and says '
      'there is no connection', (tester) async {
    mockWifiConnected(false, offline: true);
    await pumpAsker(tester);
    await ask(tester);

    expect(find.text('Download over mobile data?'), findsNothing);
    expect(
      find.text(
        lookupAppLocalizations(const Locale('en')).localOcrDownloadNetwork,
      ),
      findsOneWidget,
    );
    await answer(tester, 'OK');
    expect(answers, [null]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('on iOS, on cellular it still asks about mobile data', (
    tester,
  ) async {
    mockWifiConnected(false);
    await pumpAsker(tester);
    await ask(tester);

    expect(find.text('Download over mobile data?'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('through a VPN it says the VPN is why it asks', (tester) async {
    mockWifiConnected(false, vpn: true);
    await pumpAsker(tester);
    await ask(tester);

    expect(find.text('Download through your VPN?'), findsOneWidget);
    expect(
      find.text(
        "You're connected through a VPN, so Mekuru can't tell whether this "
        'download (55 MB) would use mobile data.',
      ),
      findsOneWidget,
    );
    expect(find.text('Mobile body 55 MB'), findsNothing);
  });
}
