import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/platform/device_memory.dart';
import 'package:mekuru/core/platform/network_status.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/reader/data/services/gemma_translation.dart';
import 'package:mekuru/features/reader/presentation/providers/gemma_download_provider.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/settings/presentation/screens/lookup_settings_screen.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:mekuru/features/manga/data/services/model_download_job.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/fake_download_notifiers.dart';
import '../../test_app.dart';

final _android = TargetPlatformVariant.only(TargetPlatform.android);

void main() {
  var installed = false;
  var installedChecks = 0;
  var downloads = 0;
  var closes = 0;
  var cancels = 0;
  late Completer<void> downloadDone;
  late void Function(double fraction) report;
  late void Function(double fraction, JobWait wait) progress;

  /// The logged setting changes, as `setting=value format source`.
  final changes = <String>[];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    installed = false;
    installedChecks = 0;
    downloads = 0;
    closes = 0;
    cancels = 0;
    debugGemmaModelOps = (
      installed: () async {
        installedChecks++;
        return installed;
      },
      download: (onProgress, _) {
        downloads++;
        progress = onProgress;
        report = (fraction) => onProgress(fraction, JobWait.none);
        // Made here, in the test's zone, so completing it reaches pump().
        downloadDone = Completer<void>();
        return downloadDone.future;
      },
      delete: () async {},
      hasFiles: () async => false,
      cancel: () {
        cancels++;
        return true;
      },
      pending: () async => false,
    );
    GemmaTranslation.debugClose = () async => closes++;
    changes.clear();
    usageLogSinkOverride = (message, attributes, {required isWarning}) {
      if (message != 'reader.settings_changed') return;
      String of(String key) => '${attributes[key]!.value}';
      changes.add(
        '${of('setting')}=${of('value')} ${of('format')} ${of('source')}',
      );
    };
  });

  tearDown(() {
    debugGemmaModelOps = null;
    debugDeviceLowOnMemory = null;
    GemmaTranslation.debugClose = null;
    usageLogSinkOverride = null;
  });

  Future<ProviderContainer> pumpPage(
    WidgetTester tester, {
    TranslationModelChoice choice = TranslationModelChoice.standard,
    Locale locale = const Locale('en'),
  }) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(translationModelProvider.notifier).setChoice(choice);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildLocalizedTestApp(
          home: const LookupSettingsScreen(),
          locale: locale,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  Finder rowSubtitle(String text) => find.descendant(
    of: find.widgetWithText(ListTile, 'Translation model'),
    matching: find.text(text),
  );

  const notDownloaded = 'Not downloaded yet. Tap to download (2.6 GB).';

  Future<void> pick(
    WidgetTester tester,
    String option, {
    String row = 'Translation model',
  }) async {
    await tester.tap(find.text(row));
    await tester.pumpAndSettle();
    // The row shows the current option too, behind the sheet.
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  testWidgets('shows Standard and offers both models with their sizes', (
    tester,
  ) async {
    await pumpPage(tester);
    expect(rowSubtitle('Standard'), findsOneWidget);

    await tester.tap(find.text('Translation model'));
    await tester.pumpAndSettle();
    expect(find.text('Standard (55 MB)'), findsOneWidget);
    expect(find.text('High quality (2.6 GB)'), findsOneWidget);
    expect(find.text(notDownloaded), findsOneWidget);
  }, variant: _android);

  testWidgets('the Standard size is for the app language', (tester) async {
    final es = lookupAppLocalizations(const Locale('es'));
    await pumpPage(tester, locale: const Locale('es'));

    await tester.tap(find.text(es.settingsTranslationModelTitle));
    await tester.pumpAndSettle();

    // Spanish pivots through English: two models.
    expect(
      find.text(es.translationModelStandardOption(size: '91 MB')),
      findsOneWidget,
    );
  }, variant: _android);

  testWidgets('"Use Standard" on a low-memory phone keeps Standard', (
    tester,
  ) async {
    debugDeviceLowOnMemory = true;
    final container = await pumpPage(tester);

    await pick(tester, 'High quality (2.6 GB)');
    expect(find.text('Use Standard'), findsOneWidget);
    await tester.tap(find.text('Use Standard'));
    await tester.pumpAndSettle();

    expect(
      container.read(translationModelProvider),
      TranslationModelChoice.standard,
    );
    expect(downloads, 0);
    expect(rowSubtitle('Standard'), findsOneWidget);
  }, variant: _android);

  testWidgets('High quality downloads first and is chosen once it is done', (
    tester,
  ) async {
    debugDeviceLowOnMemory = false;
    mockWifiConnected(false);
    final container = await pumpPage(tester);

    await pick(tester, 'High quality (2.6 GB)');
    await tester.tap(find.widgetWithText(FilledButton, 'Download'));
    await tester.pumpAndSettle();

    expect(downloads, 1);
    expect(
      container.read(translationModelProvider),
      TranslationModelChoice.standard,
    );
    expect(rowSubtitle('High quality: downloading 0%'), findsOneWidget);
    report(0.45);
    await tester.pump();
    expect(rowSubtitle('High quality: downloading 45%'), findsOneWidget);

    installed = true;
    downloadDone.complete();
    await tester.pumpAndSettle();

    expect(
      container.read(translationModelProvider),
      TranslationModelChoice.high,
    );
    expect(rowSubtitle('High quality'), findsOneWidget);
  }, variant: _android);

  testWidgets('in Japanese, a download waiting for Wi-Fi says so, not a '
      'percentage that stands still', (tester) async {
    final ja = lookupAppLocalizations(const Locale('ja'));
    final container = await pumpPage(tester, locale: const Locale('ja'));
    Finder subtitle(String text) => find.descendant(
      of: find.widgetWithText(ListTile, ja.settingsTranslationModelTitle),
      matching: find.text(text),
    );
    unawaited(
      container
          .read(gemmaDownloadProvider.notifier)
          .start(NetworkConsent.wifiOnly),
    );
    await tester.pump();
    progress(0.37, JobWait.none);
    await tester.pump();
    expect(
      subtitle(ja.translationHighQualityDownloading(percent: '37')),
      findsOneWidget,
    );

    // Wi-Fi went: the job waits, and its percentage stops.
    progress(0.37, JobWait.wifi);
    await tester.pump();
    expect(subtitle(ja.localOcrWaitingWifi), findsOneWidget);
    expect(find.textContaining('37'), findsNothing);

    // The sheet says the same.
    await tester.tap(find.text(ja.settingsTranslationModelTitle));
    await tester.pumpAndSettle();
    expect(find.text(ja.localOcrWaitingWifi), findsNWidgets(2));

    downloadDone.complete();
    await tester.pumpAndSettle();
  }, variant: _android);

  testWidgets('in Japanese, a download retrying or waiting for a connection '
      'says so, not a percentage that stands still', (tester) async {
    final ja = lookupAppLocalizations(const Locale('ja'));
    final container = await pumpPage(tester, locale: const Locale('ja'));
    Finder subtitle(String text) => find.descendant(
      of: find.widgetWithText(ListTile, ja.settingsTranslationModelTitle),
      matching: find.text(text),
    );
    unawaited(
      container
          .read(gemmaDownloadProvider.notifier)
          .start(NetworkConsent.mobileData),
    );
    await tester.pump();

    // Its last attempt failed, and WorkManager waits before the next.
    progress(0.37, JobWait.retry);
    await tester.pump();
    expect(subtitle(ja.downloadRetrying), findsOneWidget);
    expect(find.textContaining('37'), findsNothing);

    // Allowed mobile data, but there is no network at all.
    progress(0.37, JobWait.connection);
    await tester.pump();
    expect(subtitle(ja.downloadWaitingConnection), findsOneWidget);

    // The sheet says the same.
    await tester.tap(find.text(ja.settingsTranslationModelTitle));
    await tester.pumpAndSettle();
    expect(find.text(ja.downloadWaitingConnection), findsNWidgets(2));

    downloadDone.complete();
    await tester.pumpAndSettle();
  }, variant: _android);

  testWidgets('while it downloads, High quality shows progress and is off', (
    tester,
  ) async {
    final container = await pumpPage(tester);
    unawaited(
      container
          .read(gemmaDownloadProvider.notifier)
          .start(NetworkConsent.wifiOnly),
    );
    await tester.pump();
    report(0.42);

    await pick(tester, 'High quality (2.6 GB)');

    // The sheet is still up and nothing changed.
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('High quality: downloading 42%'),
      ),
      findsOneWidget,
    );
    expect(find.text('Standard (55 MB)'), findsOneWidget);
    expect(downloads, 1);
    expect(
      container.read(translationModelProvider),
      TranslationModelChoice.standard,
    );
  }, variant: _android);

  testWidgets('an installed model is chosen without downloading', (
    tester,
  ) async {
    installed = true;
    debugDeviceLowOnMemory = true;
    mockWifiConnected(false);
    final container = await pumpPage(tester);

    await tester.tap(find.text('Translation model'));
    await tester.pumpAndSettle();
    expect(find.text(notDownloaded), findsNothing);
    await tester.tap(find.text('High quality (2.6 GB)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Download over mobile data?'), findsNothing);
    expect(downloads, 0);
    expect(
      container.read(translationModelProvider),
      TranslationModelChoice.high,
    );
    expect(rowSubtitle('High quality'), findsOneWidget);
  }, variant: _android);

  testWidgets('"Use Standard" switches an existing High choice to Standard', (
    tester,
  ) async {
    installed = true;
    debugDeviceLowOnMemory = true;
    final container = await pumpPage(
      tester,
      choice: TranslationModelChoice.high,
    );

    await pick(tester, 'High quality (2.6 GB)');
    await tester.tap(find.text('Use Standard'));
    await tester.pumpAndSettle();

    expect(
      container.read(translationModelProvider),
      TranslationModelChoice.standard,
    );
    expect(closes, 1);
    expect(downloads, 0);
  }, variant: _android);

  testWidgets('picking Standard again closes Gemma', (tester) async {
    installed = true;
    final container = await pumpPage(
      tester,
      choice: TranslationModelChoice.high,
    );
    expect(rowSubtitle('High quality'), findsOneWidget);

    await pick(tester, 'Standard (55 MB)');

    expect(
      container.read(translationModelProvider),
      TranslationModelChoice.standard,
    );
    expect(closes, 1);
  }, variant: _android);

  testWidgets('tapping the checked Standard leaves a download running', (
    tester,
  ) async {
    debugDeviceLowOnMemory = false;
    mockWifiConnected(false);
    final container = await pumpPage(tester);
    await pick(tester, 'High quality (2.6 GB)');
    await tester.tap(find.widgetWithText(FilledButton, 'Download'));
    await tester.pumpAndSettle();
    expect(downloads, 1);

    await pick(tester, 'Standard (55 MB)');

    expect(cancels, 0);
    expect(closes, 0);
    expect(container.read(gemmaDownloadProvider), isA<GemmaDownloading>());
  }, variant: _android);

  testWidgets('"Use Standard" stops a running download', (tester) async {
    debugDeviceLowOnMemory = true;
    final container = await pumpPage(tester);
    await pick(tester, 'High quality (2.6 GB)');
    // A download that started while the dialog was up.
    unawaited(
      container
          .read(gemmaDownloadProvider.notifier)
          .start(NetworkConsent.wifiOnly),
    );
    await tester.pump();

    await tester.tap(find.text('Use Standard'));
    await tester.pumpAndSettle();

    expect(cancels, 1);
  }, variant: _android);

  testWidgets("opening the picker keeps a failed download's error", (
    tester,
  ) async {
    final container = await pumpPage(tester);
    unawaited(
      container
          .read(gemmaDownloadProvider.notifier)
          .start(NetworkConsent.wifiOnly),
    );
    await tester.pump();
    downloadDone.completeError(Exception('offline'));
    await tester.pump();
    expect(container.read(gemmaDownloadProvider), isA<GemmaDownloadFailed>());

    await tester.tap(find.text('Translation model'));
    await tester.pumpAndSettle();

    expect(container.read(gemmaDownloadProvider), isA<GemmaDownloadFailed>());
  }, variant: _android);

  testWidgets('a double tap opens one picker', (tester) async {
    await pumpPage(tester);
    // The disk check before the sheet is still running at the second tap.
    final check = Completer<bool>();
    debugGemmaModelOps = (
      installed: () => check.future,
      download: (_, _) async {},
      delete: () async {},
      hasFiles: () async => false,
      cancel: () => false,
      pending: () async => false,
    );

    await tester.tap(find.text('Translation model'));
    await tester.pump();
    await tester.tap(find.text('Translation model'));
    check.complete(false);
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
  }, variant: _android);

  testWidgets('a picked model is logged, a declined one is not', (
    tester,
  ) async {
    installed = true;
    debugDeviceLowOnMemory = true;
    await pumpPage(tester);

    await pick(tester, 'High quality (2.6 GB)');
    await tester.tap(find.text('Use Standard'));
    await tester.pumpAndSettle();
    expect(changes, isEmpty);

    await pick(tester, 'High quality (2.6 GB)');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await pick(tester, 'Standard (55 MB)');
    expect(changes, [
      'translation_model=high all settings',
      'translation_model=standard all settings',
    ]);
  }, variant: _android);

  testWidgets('a picked sentence translation mode is logged, a declined one '
      'is not', (tester) async {
    debugDeviceLowOnMemory = true;
    await pumpPage(tester);
    Future<void> pickMode(String option) =>
        pick(tester, option, row: 'Sentence translation');

    await pickMode('Off');
    await pickMode('Hide until tapped');
    await tester.tap(find.text('Turn off'));
    await tester.pumpAndSettle();
    await pickMode('Hide until tapped');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(changes, [
      'sentence_translation=off all settings',
      'sentence_translation=hidden all settings',
    ]);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('the row is absent on iOS and Gemma is never checked', (
    tester,
  ) async {
    // On High the row would check the model if it were built.
    await pumpPage(tester, choice: TranslationModelChoice.high);
    expect(find.text('Sentence translation'), findsOneWidget);
    expect(find.text('Translation model'), findsNothing);
    expect(installedChecks, 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
