import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/app.dart';
import 'package:mekuru/core/platform/device_memory.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/backup/data/services/backup_service.dart';
import 'package:mekuru/features/dictionary/presentation/screens/dictionary_search_screen.dart';
import 'package:mekuru/features/library/presentation/screens/library_screen.dart';
import 'package:mekuru/features/manga/presentation/widgets/local_ocr_widgets.dart';
import 'package:mekuru/features/manga/presentation/widgets/manga_ocr_ios_download_tile.dart';
import 'package:mekuru/features/reader/data/services/gemma_translation.dart';
import 'package:mekuru/features/reader/presentation/providers/gemma_download_provider.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/settings/data/services/app_settings_storage.dart';
import 'package:mekuru/features/settings/data/services/enhanced_furigana_dict_download_service.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/settings/presentation/screens/downloads_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/both_readers_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/lookup_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/settings_screen.dart';
import 'package:mekuru/features/settings/presentation/widgets/low_ram_mode_prompts.dart';
import 'package:mekuru/features/stats/presentation/providers/stats_providers.dart';
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/fake_download_notifiers.dart';
import '../../shared/fake_path_provider.dart';
import '../../shared/reader_settings_test_helpers.dart';
import '../../test_app.dart';

const _modeKey = 'app.low_ram_mode';
const _neverKey = 'app.low_ram_hint_never';
const _lastShownKey = 'app.low_ram_hint_last_shown';
const _hintTitle = 'Turn on Low RAM mode?';
const _dontShowAgain = 'Don\'t show this again';

final _modeOn = lowRamModeProvider.overrideWithBuild((ref, notifier) => true);

void main() {
  final logged = <String, Map<String, SentryAttribute>>{};
  var closes = 0;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    logged.clear();
    closes = 0;
    usageLogSinkOverride = (message, attributes, {required isWarning}) =>
        logged[message] = attributes;
    GemmaTranslation.debugClose = () async => closes++;
  });

  tearDown(() {
    usageLogSinkOverride = null;
    resetUsageTagsForTest();
    debugDeviceLowOnMemory = null;
    GemmaTranslation.debugClose = null;
    resetLowRamHintForTest();
  });

  test('the keys round-trip and stay out of backups', () async {
    final storage = SharedPreferencesAppSettingsStorage();
    expect(await storage.loadLowRamMode(), isNull);
    expect(await storage.loadLowRamHintNever(), isNull);
    expect(await storage.loadLowRamHintLastShown(), isNull);

    final shown = DateTime(2026, 10, 8, 9, 30);
    await storage.saveLowRamMode(true);
    await storage.saveLowRamHintNever(true);
    await storage.saveLowRamHintLastShown(shown);
    expect(await storage.loadLowRamMode(), isTrue);
    expect(await storage.loadLowRamHintNever(), isTrue);
    expect(await storage.loadLowRamHintLastShown(), shown);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(_modeKey), isTrue);
    expect(prefs.getBool(_neverKey), isTrue);
    expect(prefs.getInt(_lastShownKey), shown.millisecondsSinceEpoch);

    // They describe this device, not the library.
    for (final key in [_modeKey, _neverKey, _lastShownKey]) {
      expect(BackupService.appKeys, isNot(contains(key)));
    }
  });

  test('the first state is the value main preloaded', () async {
    SharedPreferences.setMockInitialValues({_modeKey: true});
    await PreloadedAppSettings.load();
    addTearDown(() => PreloadedAppSettings.initialLowRamMode = false);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(lowRamModeProvider), isTrue);
  });

  group('the hint', () {
    final firstShown = DateTime(2026, 10, 8, 9);
    var now = firstShown;
    setUp(() => now = firstShown);

    /// A later launch of the app, [after] the first offer.
    void relaunch(Duration after) {
      resetLowRamHintForTest();
      now = firstShown.add(after);
    }

    Future<void> notNow(WidgetTester tester) async {
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
    }

    Future<void> offer(WidgetTester tester, {bool modeOn = false}) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [if (modeOn) _modeOn],
          child: buildLocalizedTestApp(
            home: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => offerLowRamMode(context, ref, now: now),
                child: const Text('offer'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('offer'));
      await tester.pumpAndSettle();
    }

    testWidgets('is offered the first time, and Turn on ends it for good', (
      tester,
    ) async {
      debugDeviceLowOnMemory = true;
      await offer(tester);
      expect(find.text(_hintTitle), findsOneWidget);
      expect(find.text(_dontShowAgain), findsOneWidget);

      await tester.tap(find.text('Turn on'));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.text('offer')),
      );
      expect(container.read(lowRamModeProvider), isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(_modeKey), isTrue);
      expect(prefs.getBool(_neverKey), isTrue);
      expect(closes, 1);
      final toggled = logged['low_ram_mode.toggled']!;
      expect(toggled['enabled']!.value, true);
      expect(toggled['source']!.value, 'hint');
      expect(toggled['low_ram_mode']!.value, 'true');

      // Not even once the mode is off again.
      await container.read(lowRamModeProvider.notifier).setLowRamMode(false);
      relaunch(const Duration(days: 30));
      await offer(tester);
      expect(find.text(_hintTitle), findsNothing);
    });

    testWidgets('is not offered again within 7 days of Not now', (
      tester,
    ) async {
      debugDeviceLowOnMemory = true;
      await offer(tester);
      await notNow(tester);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(_modeKey), isNull);
      expect(prefs.getBool(_neverKey), isNull);
      expect(prefs.getInt(_lastShownKey), firstShown.millisecondsSinceEpoch);

      relaunch(const Duration(days: 7) - const Duration(minutes: 1));
      await offer(tester);
      expect(find.text(_hintTitle), findsNothing);
    });

    testWidgets('is offered again 7 days after it was dismissed', (
      tester,
    ) async {
      debugDeviceLowOnMemory = true;
      await offer(tester);
      // A tap outside the dialog, like Not now.
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text(_hintTitle), findsNothing);

      relaunch(const Duration(days: 7));
      await offer(tester);
      expect(find.text(_hintTitle), findsOneWidget);
    });

    testWidgets('is never offered again after Don\'t show this again', (
      tester,
    ) async {
      debugDeviceLowOnMemory = true;
      await offer(tester);
      await tester.tap(find.text(_dontShowAgain));
      await tester.pump();
      await notNow(tester);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(_neverKey), isTrue);
      expect(prefs.getBool(_modeKey), isNull);

      relaunch(const Duration(days: 30));
      await offer(tester);
      expect(find.text(_hintTitle), findsNothing);
    });

    testWidgets('is offered once per process', (tester) async {
      debugDeviceLowOnMemory = true;
      await offer(tester);
      await notNow(tester);

      // A week on, with the library built again in the same process.
      now = firstShown.add(const Duration(days: 8));
      await offer(tester);
      expect(find.text(_hintTitle), findsNothing);

      relaunch(const Duration(days: 8));
      await offer(tester);
      expect(find.text(_hintTitle), findsOneWidget);
    });

    testWidgets('is never offered when the mode is on', (tester) async {
      debugDeviceLowOnMemory = true;
      await offer(tester, modeOn: true);
      expect(find.text(_hintTitle), findsNothing);
    });

    testWidgets('is never offered with more memory', (tester) async {
      debugDeviceLowOnMemory = false;
      await offer(tester);
      expect(find.text(_hintTitle), findsNothing);
    });

    testWidgets('is never offered on iOS', (tester) async {
      debugDeviceLowOnMemory = true;
      await offer(tester);
      expect(find.text(_hintTitle), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(_lastShownKey), isNull);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });

  group('Settings', () {
    Future<void> pumpSettings(
      WidgetTester tester, {
      Widget home = const SettingsScreen(),
    }) async {
      await tester.pumpWidget(
        ProviderScope(child: buildLocalizedTestApp(home: home)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('the switch turns the mode on, and ends the offer', (
      tester,
    ) async {
      await pumpSettings(tester);
      await scrollSettingsTo(tester, find.text('Low RAM mode'));
      await tester.tap(find.text('Low RAM mode'));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(_modeKey), isTrue);
      expect(prefs.getBool(_neverKey), isTrue);
      expect(logged['low_ram_mode.toggled']!['source']!.value, 'settings');
      expect(
        tester
            .widget<SwitchListTile>(
              find.widgetWithText(SwitchListTile, 'Low RAM mode'),
            )
            .value,
        isTrue,
      );

      // Turning it off again doesn't bring the offer back.
      await tester.tap(find.text('Low RAM mode'));
      await tester.pumpAndSettle();
      expect(prefs.getBool(_modeKey), isFalse);
      expect(prefs.getBool(_neverKey), isTrue);
    });

    testWidgets('the switch is hidden on iOS', (tester) async {
      useTallView(tester);
      await pumpSettings(tester);
      expect(find.text('Navigation bar'), findsOneWidget);
      expect(find.text('Low RAM mode'), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('the mode turns the translation rows off, and they say so', (
      tester,
    ) async {
      debugGemmaModelOps = (
        installed: () async => false,
        download: (onProgress, _) async {},
        delete: () async {},
        hasFiles: () async => false,
        cancel: () => true,
        pending: () async => false,
      );
      addTearDown(() => debugGemmaModelOps = null);
      await pumpSettings(tester, home: const LookupSettingsScreen());
      expect(find.text('Show translation'), findsOneWidget);
      expect(find.text('Off in Low RAM mode'), findsNothing);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(LookupSettingsScreen)),
      );
      await container.read(lowRamModeProvider.notifier).setLowRamMode(true);
      await tester.pumpAndSettle();
      expect(find.text('Off in Low RAM mode'), findsNWidgets(2));

      for (final row in ['Sentence translation', 'Translation model']) {
        await tester.tap(find.text(row));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing, reason: row);
      }
      // The choice itself is kept for when the mode goes off again.
      await container.read(lowRamModeProvider.notifier).setLowRamMode(false);
      await tester.pumpAndSettle();
      expect(find.text('Show translation'), findsOneWidget);
    });
  });

  testWidgets('the mode hides translation and OCR downloads', (tester) async {
    mockWifiConnected(true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...fakeDownloadNotifierOverrides([]), _modeOn],
        child: buildLocalizedTestApp(home: const DownloadsScreen()),
      ),
    );
    await tester.pump();

    final list = tester.widget<ListView>(find.byType(ListView));
    final children =
        (list.childrenDelegate as SliverChildListDelegate).children;
    expect(children.whereType<LocalOcrDownloadTile>(), isEmpty);
    expect(children.whereType<NdlTextModelDownloadTile>(), isEmpty);
    expect(
      children.map((child) => child.runtimeType.toString()),
      isNot(contains('_SentenceTranslationTile')),
    );
  });

  group('what the mode trims', () {
    test('MeCab stays on IPADIC', () async {
      final docs = Directory.systemTemp.createTempSync('low_ram_mecab_');
      addTearDown(() => docs.deleteSync(recursive: true));
      final pathProvider = PathProviderPlatform.instance;
      PathProviderPlatform.instance = FakePathProviderPlatform(docs.path);
      addTearDown(() => PathProviderPlatform.instance = pathProvider);
      // UniDic-lite installed (the marker its install writes last) and on.
      final unidic = await EnhancedFuriganaDictDownloadService.getStorageDir();
      File(p.join(unidic, '.install_complete')).createSync(recursive: true);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(
        EnhancedFuriganaDictDownloadService.enabledPreferenceKey,
        true,
      );
      expect(await EnhancedFuriganaDictDownloadService.shouldUse(), isTrue);

      await prefs.setBool(_modeKey, true);
      expect(await EnhancedFuriganaDictDownloadService.shouldUse(), isFalse);
    });

    testWidgets('the Enhanced Furigana Dictionary can\'t be downloaded', (
      tester,
    ) async {
      mockWifiConnected(true);
      final started = <String>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [...fakeDownloadNotifierOverrides(started), _modeOn],
          child: buildLocalizedTestApp(home: const DownloadsScreen()),
        ),
      );
      await tester.pump();
      final tile = find.widgetWithText(
        ListTile,
        'Enhanced Furigana Dictionary',
      );
      await tester.scrollUntilVisible(tile, 200);

      expect(
        find.descendant(of: tile, matching: find.text('Off in Low RAM mode')),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(of: tile, matching: find.text('Download')),
      );
      await tester.pumpAndSettle();
      expect(started, isEmpty);
    });

    testWidgets('the reader Animations switch is off and disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [_modeOn],
          child: buildLocalizedTestApp(home: const BothReadersSettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final row = tester.widget<SettingsSwitchRow>(
        find.widgetWithText(SettingsSwitchRow, 'Animations'),
      );
      expect(row.value, isFalse);
      expect(row.onChanged, isNull);
      expect(row.subtitle, 'Off in Low RAM mode');
      // The setting itself stays, for when the mode is turned off.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(BothReadersSettingsScreen)),
      );
      expect(container.read(readerSettingsProvider).readerAnimations, isTrue);
    });

    group('in the app', () {
      Future<ProviderContainer> pumpApp(WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sessionsProvider.overrideWith((ref) => Stream.value(const [])),
              wordEventsProvider.overrideWith((ref) => Stream.value(const [])),
              _modeOn,
            ],
            child: const MekuruApp(),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        return ProviderScope.containerOf(
          tester.element(find.byType(MekuruApp)),
        );
      }

      Finder tab(String label) => find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      );

      testWidgets('only the current tab stays built, and You opens Settings', (
        tester,
      ) async {
        await pumpApp(tester);
        expect(find.byType(LibraryScreen), findsOneWidget);

        await tester.tap(tab('Dictionary'));
        await tester.pump();
        // Past the search field's delayed focus.
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(DictionarySearchScreen), findsOneWidget);
        expect(find.byType(LibraryScreen, skipOffstage: false), findsNothing);

        await tester.tap(tab('You'));
        await tester.pump();
        expect(
          find.byType(DictionarySearchScreen, skipOffstage: false),
          findsNothing,
        );
        await tester.tap(find.text('Settings'));
        await tester.pump();
        // On screen at once: the page has no transition to run.
        final settings = tester.element(find.byType(SettingsScreen));
        expect(ModalRoute.of(settings)!.animation!.isCompleted, isTrue);
      });

      testWidgets('no ripples, and reduce motion is on', (tester) async {
        final container = await pumpApp(tester);
        var context = tester.element(find.byType(LibraryScreen));
        expect(Theme.of(context).splashFactory, NoSplash.splashFactory);
        expect(MediaQuery.disableAnimationsOf(context), isTrue);

        await container.read(lowRamModeProvider.notifier).setLowRamMode(false);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        context = tester.element(find.byType(LibraryScreen));
        expect(Theme.of(context).splashFactory, isNot(NoSplash.splashFactory));
        expect(MediaQuery.disableAnimationsOf(context), isFalse);
      });

      testWidgets('the image cache is 20 MB, and 50 MB once it is off', (
        tester,
      ) async {
        final cache = PaintingBinding.instance.imageCache;
        final (bytes, count) = (cache.maximumSizeBytes, cache.maximumSize);
        addTearDown(
          () => cache
            ..maximumSizeBytes = bytes
            ..maximumSize = count,
        );

        final container = await pumpApp(tester);
        expect(cache.maximumSizeBytes, 20 * 1024 * 1024);
        expect(cache.maximumSize, 50);

        await container.read(lowRamModeProvider.notifier).setLowRamMode(false);
        expect(cache.maximumSizeBytes, 50 * 1024 * 1024);
        expect(cache.maximumSize, 50);
      });
    });
  });
}
