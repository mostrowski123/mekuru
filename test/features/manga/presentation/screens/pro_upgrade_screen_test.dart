// ignore_for_file: discarded_futures
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/manga/data/services/ocr_account_link_service.dart';
import 'package:mekuru/features/manga/data/services/ocr_billing_client.dart';
import 'package:local_manga_ocr/local_manga_ocr.dart';
import 'package:mekuru/features/manga/presentation/providers/local_ocr_providers.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/manga/presentation/screens/pro_upgrade_screen.dart';
import 'package:mekuru/features/settings/presentation/widgets/ocr_attributions.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../test_app.dart';

const _lockedSnapshot = ProUpgradeSnapshot(
  isUnlocked: false,
  priceLabel: '\$0.99',
  servicesAvailable: true,
);

/// Captures every usage-telemetry log as `<level>:<event>` (plus any
/// `stage`/`result`/`owned` attribute as `(<key>=<value>)`) for the current
/// test.
List<String> captureUsageLogs() {
  final logged = <String>[];
  usageLogSinkOverride = (message, attributes, {required isWarning}) {
    final details = [
      for (final key in const ['stage', 'result', 'owned'])
        if (attributes[key] != null) '$key=${attributes[key]!.value}',
    ].join(',');
    logged.add(
      '${isWarning ? 'warn' : 'info'}:$message'
      '${details.isEmpty ? '' : '($details)'}',
    );
  };
  addTearDown(() => usageLogSinkOverride = null);
  return logged;
}

Future<void> pumpLockedScreen(
  WidgetTester tester, {
  Future<ProUpgradeSnapshot> Function()? purchaseUpgrade,
  Future<ProUpgradeSnapshot> Function()? restoreUpgrade,
}) async {
  // The screen outgrew one default test viewport; a tall surface keeps every
  // card and button built so the fixed drag below cannot dispose them.
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: buildLocalizedTestApp(
        home: ProUpgradeScreen(
          source: 'test',
          loadSnapshot: () async => _lockedSnapshot,
          purchaseUpgrade: purchaseUpgrade,
          restoreUpgrade: restoreUpgrade,
          openSelfHostRepo: () async {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.drag(find.byType(ListView), const Offset(0, -600));
  await tester.pumpAndSettle();
}

Future<void> tapAndSettleSnackBar(WidgetTester tester, Finder button) async {
  await tester.tap(button);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

/// The Android model pack's state, as the Downloads tile sees it.
Override _modelState({required bool installed}) =>
    localOcrModelProvider.overrideWith(
      (ref) => Stream.value(
        OcrModelState({
          'supported': true,
          'installed': installed,
          'status': installed ? 'installed' : 'missing',
          'totalBytes': 296173655,
          'downloadedBytes': installed ? 296173655 : 0,
        }),
      ),
    );

void main() {
  group('a billing error is worded in the app language', () {
    final es = lookupAppLocalizations(const Locale('es'));

    test('store and purchase codes', () {
      expect(
        describeBillingError(
          es,
          const OcrBillingException(0, 'x', code: 'network_unavailable'),
        ),
        es.proErrorOffline,
      );
      expect(
        describeBillingError(
          es,
          const OcrBillingException(502, 'x', code: 'payment_declined'),
        ),
        es.proErrorPaymentDeclined,
      );
      expect(
        describeBillingError(
          es,
          const OcrBillingException(408, 'x', code: 'purchase_timeout'),
        ),
        es.proErrorPurchaseTimeout(store: 'Google Play'),
      );
    });

    test('App Check rate limiting and failed attestation', () {
      expect(
        describeBillingError(
          es,
          FirebaseException(
            plugin: 'firebase_app_check',
            code: 'too-many-requests',
            message: 'Too many attempts.',
          ),
        ),
        es.proErrorAppCheck,
      );
      expect(
        describeBillingError(
          es,
          FirebaseException(
            plugin: 'firebase_app_check',
            code: 'unknown',
            message:
                'Error returned from API. code: 403 body: App attestation failed.',
          ),
        ),
        es.proErrorAppCheck,
      );
    });

    test('no wording of its own', () {
      expect(
        describeBillingError(
          es,
          const OcrBillingException(400, 'x', code: 'server_code'),
        ),
        isNull,
      );
      expect(describeBillingError(es, StateError('boom')), isNull);
    });

    // The check needs a signed-in cloud user to fail on screen, so this
    // tests the line it shows.
    test('a Pro access check that failed, in Japanese, without the error', () {
      final ja = lookupAppLocalizations(const Locale('ja'));
      final line = proAccessCheckFailed(
        ja,
        const OcrBillingException(500, 'x', code: 'server_code'),
      );
      expect(line, 'Proの利用状況を確認できませんでした。しばらくしてから、もう一度お試しください。');
      expect(line, isNot(contains('server_code')));
      expect(
        proAccessCheckFailed(ja, StateError('/data/user/0/秘密')),
        isNot(contains('秘密')),
      );
      // A reason the billing errors know comes first.
      expect(
        proAccessCheckFailed(
          ja,
          const OcrBillingException(0, 'x', code: 'network_unavailable'),
        ),
        ja.proErrorOffline,
      );
    });
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'locked state warns about on-device OCR and offers the speed test',
    (tester) async {
      final opened = <Uri>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [_modelState(installed: true)],
          child: buildLocalizedTestApp(
            home: ProUpgradeScreen(
              source: 'test',
              loadSnapshot: () async => _lockedSnapshot,
              openSelfHostRepo: () async {},
              launchExternalUrl: (url) async => opened.add(url),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Test device speed'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('On-device OCR'), findsOneWidget);
      // The card names the models and links to their repositories.
      expect(
        find.textContaining("kha-white's manga-ocr model"),
        findsOneWidget,
      );
      // The list only builds the links within its cache extent; bring them
      // on screen before tapping.
      for (final name in ['manga-ocr', 'Comic Text Detector']) {
        await tester.ensureVisible(find.text(name));
        await tester.pumpAndSettle();
        await tester.tap(find.text(name));
      }
      expect(opened.map((u) => u.toString()), [
        OcrAttributions.mangaOcrRepoUrl,
        OcrAttributions.detectorRepoUrl,
      ]);
      expect(
        find.textContaining('Test your device before you buy'),
        findsOneWidget,
      );
      // Buy stays the only FilledButton; the test button is outlined.
      expect(
        find.widgetWithText(OutlinedButton, 'Test device speed'),
        findsOneWidget,
      );
    },
  );

  testWidgets('without the models the card offers them, not the speed test', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [_modelState(installed: false)],
        child: buildLocalizedTestApp(
          home: ProUpgradeScreen(
            source: 'test',
            loadSnapshot: () async => _lockedSnapshot,
            openSelfHostRepo: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('296.2 MB'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.widgetWithText(FilledButton, 'Download'), findsOneWidget);
    expect(find.text('Test device speed'), findsNothing);
  });

  testWidgets('locked state shows Pro upgrade CTA and feature list', (
    tester,
  ) async {
    await pumpLockedScreen(
      tester,
      purchaseUpgrade: () async => const ProUpgradeSnapshot(
        isUnlocked: true,
        priceLabel: '\$0.99',
        servicesAvailable: true,
      ),
      restoreUpgrade: () async => _lockedSnapshot,
    );

    expect(find.text('Pro'), findsOneWidget);
    expect(find.text('Unlock Pro \$0.99'), findsOneWidget);
    expect(find.text('Auto-Crop'), findsOneWidget);
    expect(find.text('Book Highlights'), findsOneWidget);
    expect(find.text('Custom OCR Server'), findsOneWidget);
    expect(
      find.textContaining(
        'page'
        ' credits',
      ),
      findsNothing,
    );
    expect(
      find.textContaining(
        'starter'
        ' credits',
      ),
      findsNothing,
    );
    expect(find.textContaining('subscription'), findsNothing);
  });

  testWidgets('the iOS on-device OCR card names no Android model', (
    tester,
  ) async {
    await pumpLockedScreen(tester);
    expect(find.text('On-device OCR'), findsOneWidget);
    expect(find.text('Comic Text Detector'), findsOneWidget);

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await pumpLockedScreen(tester);
      expect(find.text('On-device OCR'), findsOneWidget);
      expect(find.textContaining("Apple's text recognition"), findsOneWidget);
      expect(find.text('Comic Text Detector'), findsNothing);
      expect(find.text('Custom OCR Server'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('unlocked state shows the Pro-active banner and no buy button', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: buildLocalizedTestApp(
          home: ProUpgradeScreen(
            source: 'test',
            loadSnapshot: () async => const ProUpgradeSnapshot(
              isUnlocked: true,
              priceLabel: '\$0.99',
              servicesAvailable: true,
            ),
            openSelfHostRepo: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('You have Mekuru Pro'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.text('Locked'), findsNothing);
    expect(find.text('Unlocked'), findsOneWidget);
    // No sandbox transaction behind this Pro: no refund button.
    expect(find.text('Sandbox test: request refund'), findsNothing);
  });

  testWidgets('a sandbox purchase gets the testers\' refund button', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: buildLocalizedTestApp(
          home: ProUpgradeScreen(
            source: 'test',
            loadSnapshot: () async => const ProUpgradeSnapshot(
              isUnlocked: true,
              servicesAvailable: true,
            ),
            canRequestSandboxRefund: () async => true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sandbox test: request refund'), findsOneWidget);
  });

  testWidgets('auth throttling shows retry guidance', (tester) async {
    await pumpLockedScreen(
      tester,
      purchaseUpgrade: () async {
        throw FirebaseAuthException(
          code: 'too-many-requests',
          message: 'Too many attempts.',
        );
      },
    );

    await tapAndSettleSnackBar(tester, find.text('Unlock Pro \$0.99'));

    expect(
      find.text(
        'Too many recent sign-in attempts. Wait a few minutes, then try again.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('cancelling Google sign-in counts as cancellation, not failure', (
    tester,
  ) async {
    final logged = captureUsageLogs();
    await pumpLockedScreen(
      tester,
      purchaseUpgrade: () async {
        throw const AccountLinkCancelledException();
      },
    );

    await tapAndSettleSnackBar(tester, find.text('Unlock Pro \$0.99'));

    expect(find.text('Google sign-in was cancelled.'), findsOneWidget);
    expect(logged, contains('info:pro.purchase_cancelled(stage=signin)'));
    expect(logged, isNot(contains('warn:pro.purchase_failed')));
  });

  testWidgets('cancelling the billing sheet logs the billing stage', (
    tester,
  ) async {
    final logged = captureUsageLogs();
    await pumpLockedScreen(
      tester,
      purchaseUpgrade: () async {
        throw const OcrBillingException(
          409,
          'The purchase was cancelled.',
          code: 'purchase_cancelled',
        );
      },
    );

    await tapAndSettleSnackBar(tester, find.text('Unlock Pro \$0.99'));

    expect(logged, contains('info:pro.purchase_cancelled(stage=billing)'));
    expect(logged, isNot(contains('warn:pro.purchase_failed')));
  });

  testWidgets('cancelling Google sign-in during restore is not an error', (
    tester,
  ) async {
    final logged = captureUsageLogs();
    await pumpLockedScreen(
      tester,
      restoreUpgrade: () async {
        throw const AccountLinkCancelledException();
      },
    );

    await tapAndSettleSnackBar(tester, find.byIcon(Icons.refresh));

    expect(find.text('Google sign-in was cancelled.'), findsOneWidget);
    expect(logged, contains('info:pro.restore(result=cancelled)'));
    expect(logged, isNot(contains('info:pro.restore(result=error)')));
  });

  testWidgets(
    'a restore that finds no Pro says so',
    (tester) async {
      final logged = captureUsageLogs();
      await pumpLockedScreen(
        tester,
        restoreUpgrade: () async => _lockedSnapshot,
      );

      await tapAndSettleSnackBar(tester, find.byIcon(Icons.refresh));

      expect(
        find.text(
          defaultTargetPlatform == TargetPlatform.iOS
              ? 'No Pro purchase was found for the Apple Account signed in to '
                    'the App Store.'
              : 'No Pro purchase was found for the Google account signed in '
                    'to Google Play.',
        ),
        findsOneWidget,
      );
      expect(logged, contains('info:pro.restore(result=ok,owned=false)'));
    },
    variant: TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('every step of a purchase names the screen that led to it', (
    tester,
  ) async {
    final sources = <String, Object?>{};
    usageLogSinkOverride = (message, attributes, {required isWarning}) =>
        sources[message] = attributes['source']?.value;
    addTearDown(() => usageLogSinkOverride = null);

    Future<void> buy(Future<ProUpgradeSnapshot> Function() purchase) async {
      await pumpLockedScreen(tester, purchaseUpgrade: purchase);
      await tapAndSettleSnackBar(tester, find.text('Unlock Pro \$0.99'));
      await tester.pumpWidget(const SizedBox());
    }

    await buy(
      () => throw const OcrBillingException(
        409,
        'The purchase was cancelled.',
        code: 'purchase_cancelled',
      ),
    );
    await buy(() => throw StateError('boom'));
    await buy(
      () async =>
          const ProUpgradeSnapshot(isUnlocked: true, servicesAvailable: true),
    );
    await tester.pump(const Duration(seconds: 5));

    expect(sources, {
      'pro.upgrade_screen_shown': 'test',
      'pro.purchase_started': 'test',
      'pro.purchase_cancelled': 'test',
      'pro.purchase_failed': 'test',
      'pro.purchase_completed': 'test',
    });
  });

  // MEKURU-20: the library's book sheet closes itself, then opens the Pro
  // screen from its own Consumer, which is gone by the time Pro closes.
  testWidgets('openProUpgrade refreshes Pro after its caller unmounted', (
    tester,
  ) async {
    _CountingProUnlocked.builds = 0;
    final container = ProviderContainer(
      overrides: [proUnlockedProvider.overrideWith(_CountingProUnlocked.new)],
    );
    addTearDown(container.dispose);
    container.read(proUnlockedProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildLocalizedTestApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (sheetContext) => Builder(
                  builder: (context) => TextButton(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      openProUpgrade(context, source: 'test');
                    },
                    child: const Text('unlock'),
                  ),
                ),
              ),
              child: const Text('sheet'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('sheet'));
    await tester.pumpAndSettle();
    // The Pro screen's loading spinner never settles; pump past transitions.
    await tester.tap(find.text('unlock'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ProUpgradeScreen), findsOneWidget);

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    container.read(proUnlockedProvider);

    expect(_CountingProUnlocked.builds, 2);
  });
}

class _CountingProUnlocked extends ProUnlockedNotifier {
  static int builds = 0;

  @override
  FutureOr<bool> build() {
    builds++;
    return false;
  }
}
