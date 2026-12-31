import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/app.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/backup/presentation/providers/backup_providers.dart';
import 'package:mekuru/features/settings/data/models/home_tab_layout.dart';
import 'package:mekuru/features/settings/data/services/app_settings_storage.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/settings/presentation/widgets/home_tab_ui.dart';
import 'package:mekuru/features/stats/presentation/providers/stats_providers.dart';
import 'package:mekuru/main.dart' show databaseProvider, navigatorKey;
import 'package:mekuru/shared/utils/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../shared/test_database.dart';
import '../shared/unmount.dart';

/// What the running app tells Firebase Analytics about its screens, and
/// telemetry about its language.
void main() {
  late AppDatabase db;
  late List<String> screens;
  Object? taggedLanguage;

  setUp(() {
    db = createTestDatabase();
    screens = [];
    taggedLanguage = null;
    usageScreenSinkOverride = screens.add;
    usageLogSinkOverride = (message, attributes, {required isWarning}) =>
        taggedLanguage = attributes['app_language']?.value;
    usageAnalyticsSinkOverride = (name, parameters) {};
  });

  tearDown(() async {
    usageScreenSinkOverride = null;
    usageLogSinkOverride = null;
    usageAnalyticsSinkOverride = null;
    resetUsageTagsForTest();
    PreloadedAppSettings.setAppLanguageFromValue(null);
    await db.close();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  void appTest(
    String description,
    Future<void> Function(WidgetTester) body, {
    Map<String, Object> prefs = const {},
    Locale system = const Locale('en', 'US'),
  }) {
    testWidgets(description, (tester) async {
      tester.platformDispatcher.localesTestValue = [system];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      SharedPreferences.setMockInitialValues(prefs);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            autoBackupCheckerProvider.overrideWith((ref) async {}),
            sessionsProvider.overrideWith((ref) => Stream.value(const [])),
            wordEventsProvider.overrideWith((ref) => Stream.value(const [])),
          ],
          child: const MekuruApp(),
        ),
      );
      await settle(tester);
      await body(tester);
      await unmount(tester);
    });
  }

  /// The language the next usage log carries.
  Object? language() {
    logUsage('test.probe');
    return taggedLanguage;
  }

  group('screens', () {
    appTest('the default startup tab is the first screen', (tester) async {
      expect(screens, ['library']);
    });

    appTest('a chosen startup tab is reported without Library before it', (
      tester,
    ) async {
      expect(screens, ['dictionary_search']);
    }, prefs: {'app.startup_screen': 'dictionary'});

    appTest('tabs, pushed screens and the way back', (tester) async {
      await tester.tap(find.text('Vocabulary'));
      await settle(tester);
      // The selected tab again is not a new screen.
      await tester.tap(find.text('Vocabulary').last);
      await settle(tester);
      unawaited(
        navigatorKey.currentState!.push(
          namedRoute<void>('about', (_) => const Scaffold()),
        ),
      );
      await settle(tester);
      navigatorKey.currentState!.pop();
      await settle(tester);

      expect(screens, ['library', 'vocabulary', 'about', 'vocabulary']);
    });

    appTest('a dialog is not a screen', (tester) async {
      unawaited(
        showDialog<void>(
          context: navigatorKey.currentContext!,
          builder: (_) => const AlertDialog(title: Text('A dialog')),
        ),
      );
      await settle(tester);
      expect(find.text('A dialog'), findsOneWidget);
      navigatorKey.currentState!.pop();
      await settle(tester);

      expect(screens, ['library']);
    });

    test('a tab and the same page pushed share one name', () {
      for (final tab in HomeTab.values) {
        expect(tab.pageRoute().settings.name, tab.screenName);
        expect(tab.screenName, matches(RegExp(r'^[a-z][a-z0-9_]*$')));
      }
    });
  });

  group('app_language', () {
    appTest('is what the system language resolves to, and follows it', (
      tester,
    ) async {
      expect(language(), 'ja');

      tester.platformDispatcher.localesTestValue = const [Locale('es', 'MX')];
      await settle(tester);
      expect(language(), 'es');
    }, system: const Locale('ja', 'JP'));

    appTest(
      'is English on a system language Mekuru has no texts for',
      (tester) async => expect(language(), 'en'),
      system: const Locale('fr', 'FR'),
    );

    for (final system in const [
      Locale('zh'),
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    ]) {
      appTest(
        'is one language for ${system.toLanguageTag()}',
        (tester) async => expect(language(), 'zh'),
        system: system,
      );
    }

    appTest('is the setting over the system, and follows it', (tester) async {
      expect(language(), 'ru');

      ProviderScope.containerOf(
        tester.element(find.byType(MekuruApp)),
      ).read(appLanguageProvider.notifier).setAppLanguage(AppLanguage.japanese);
      await settle(tester);
      expect(language(), 'ja');

      // The system's language does not show while the setting names one.
      tester.platformDispatcher.localesTestValue = const [Locale('es')];
      await settle(tester);
      expect(language(), 'ja');
    }, prefs: {'app.language': 'ru'});
  });
}
