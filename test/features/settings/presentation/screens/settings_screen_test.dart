import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';
import 'package:mekuru/features/settings/presentation/screens/epub_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/feedback_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/navigation_bar_settings_screen.dart';
import 'package:mekuru/features/settings/presentation/screens/settings_screen.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_anchor.dart';
import 'package:mekuru/shared/utils/app_routes.dart';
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

  group('the search', () {
    final field = find.byType(TextField);

    /// Shows [home] at a phone's size.
    Future<void> pumpPhone(
      WidgetTester tester, {
      Widget home = const SettingsScreen(),
      Locale? locale,
    }) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            proUnlockedProvider.overrideWith(
              () => FakeProUnlockedNotifier(false),
            ),
          ],
          child: buildLocalizedTestApp(home: home, locale: locale),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> search(WidgetTester tester, String text) async {
      await tester.enterText(field, text);
      // The field waits for a pause in the typing.
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
    }

    /// Opens a result, and leaves time for the page to come in, not for the
    /// tint to go.
    Future<void> open(WidgetTester tester, String title) async {
      await tester.tap(find.widgetWithText(ListTile, title));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    void expectShown(WidgetTester tester, SettingId id) {
      final row = find.byWidgetPredicate(
        (widget) => widget is SettingAnchor && widget.id == id,
      );
      final bounds = tester.getRect(row);
      expect(bounds.top, greaterThanOrEqualTo(0));
      expect(bounds.bottom, lessThanOrEqualTo(640));
      final tint = find.descendant(of: row, matching: find.byType(ColoredBox));
      expect(tester.widget<ColoredBox>(tint.first).color.a, 1);
    }

    testWidgets('lists the matching settings with where they are', (
      tester,
    ) async {
      await pumpPhone(tester);
      expect(find.text('Search settings'), findsOneWidget);

      await search(tester, 'font');
      final row = find.widgetWithText(ListTile, 'Font Size');
      expect(
        find.descendant(of: row, matching: find.text('Reader Settings › EPUB')),
        findsOneWidget,
      );
      expect(find.text('Manage Dictionaries'), findsNothing);
    });

    testWidgets('a result opens its page at the row, and Back returns to the '
        'results', (tester) async {
      await pumpPhone(tester);
      await search(tester, 'disable links');
      await open(tester, 'Disable Links');
      expect(find.byType(EpubSettingsScreen), findsOneWidget);
      expectShown(tester, SettingId.disableLinks);
      expect(tester.testTextInput.isVisible, isFalse);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'Disable Links'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'disable links'), findsOneWidget);
      expect(tester.testTextInput.isVisible, isFalse);
    }, variant: TargetPlatformVariant.mobile());

    testWidgets('a result on Settings itself ends the search at the row', (
      tester,
    ) async {
      await pumpPhone(tester);
      await search(tester, 'startup');
      await open(tester, 'Startup Screen');
      expect(
        tester
            .widget<TextField>(find.byType(TextField, skipOffstage: false))
            .controller!
            .text,
        isEmpty,
      );
      expectShown(tester, SettingId.startupScreen);

      // The tint belongs to that search, not to the next.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, 3000));
      await tester.pumpAndSettle();
      await search(tester, 'zzz');
      await search(tester, '');
      expect(
        find.descendant(
          of: find.byType(SettingAnchor, skipOffstage: false),
          matching: find.byType(ColoredBox, skipOffstage: false),
        ),
        findsNothing,
      );
    });

    testWidgets('a result that is a page opens it', (tester) async {
      await pumpPhone(tester);
      await search(tester, 'navigation');
      await open(tester, 'Navigation bar');
      expect(find.byType(NavigationBarSettingsScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      await search(tester, 'feedback');
      await open(tester, 'Send Feedback');
      expect(find.byType(FeedbackScreen), findsOneWidget);
    });

    testWidgets('says when nothing matches, and the clear button brings the '
        'sections back', (tester) async {
      await pumpPhone(tester);
      await search(tester, 'xyzzy');
      expect(find.text('No settings match "xyzzy"'), findsOneWidget);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Reader Settings'), findsOneWidget);
    });

    testWidgets('works in the language of the app', (tester) async {
      await pumpPhone(tester, locale: const Locale('ja'));
      await search(tester, 'フリガナ');
      expect(find.widgetWithText(ListTile, 'ふりがな'), findsOneWidget);
      // And by another language's name for the setting.
      await search(tester, 'font size');
      expect(find.widgetWithText(ListTile, '文字サイズ'), findsOneWidget);
    });

    testWidgets('sends the setting that was opened, never what was typed', (
      tester,
    ) async {
      final sent = <String>[];
      usageLogSinkOverride = (message, attributes, {required isWarning}) => sent
          .add('$message ${attributes.map((k, v) => MapEntry(k, v.value))}');
      addTearDown(() => usageLogSinkOverride = null);
      await pumpPhone(tester);
      await search(tester, 'startu');
      await open(tester, 'Startup Screen');
      expect(sent, [
        allOf(
          startsWith('settings.search_result_opened'),
          contains('setting: startupScreen'),
          isNot(contains('startu}')),
        ),
      ]);
      await tester.pumpAndSettle();
    });

    /// Settings pushed over another screen, as from the You tab.
    Future<void> pumpPushed(WidgetTester tester) async {
      await pumpPhone(
        tester,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push(namedRoute('settings', (_) => const SettingsScreen())),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    Future<void> systemBack(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    testWidgets('Back on Android ends the search first', (tester) async {
      await pumpPushed(tester);
      await search(tester, 'font');
      await systemBack(tester);
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.text('Manage Dictionaries'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'font'), findsNothing);

      await systemBack(tester);
      expect(find.byType(SettingsScreen), findsNothing);
    });

    // Android asks the keyboard first, but not when Settings is a tab: the
    // app takes over Back only once something is typed, so it is asked first.
    testWidgets('Back with the keyboard up only closes the keyboard', (
      tester,
    ) async {
      await pumpPhone(tester);
      await search(tester, 'font');
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);

      await systemBack(tester);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(find.widgetWithText(TextField, 'font'), findsOneWidget);

      tester.view.viewInsets = FakeViewPadding.zero;
      await systemBack(tester);
      expect(find.widgetWithText(TextField, 'font'), findsNothing);
      expect(find.text('Manage Dictionaries'), findsOneWidget);
    });

    testWidgets('Back from results further down shows Settings from the top', (
      tester,
    ) async {
      await pumpPhone(tester);
      await search(tester, 'a');
      await tester.fling(find.byType(ListView), const Offset(0, -900), 2000);
      await tester.pumpAndSettle();
      await systemBack(tester);
      expect(tester.getRect(field).top, greaterThan(kToolbarHeight));
      expect(find.text('Reader Settings').hitTestable(), findsOneWidget);
    });

    testWidgets('on iOS a search leaves the swipe back alone', (tester) async {
      await pumpPushed(tester);
      await search(tester, 'font');
      final route = ModalRoute.of(tester.element(find.byType(SettingsScreen)))!;
      expect(route.popGestureEnabled, isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('a search left in a hidden tab does not take Back', (
      tester,
    ) async {
      final tab = ValueNotifier(0);
      addTearDown(tab.dispose);
      await pumpPhone(
        tester,
        home: ValueListenableBuilder(
          valueListenable: tab,
          builder: (_, index, _) => IndexedStack(
            index: index,
            children: const [SettingsScreen(), Text('Library')],
          ),
        ),
      );
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call.method);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await search(tester, 'font');
      tab.value = 1;
      await tester.pumpAndSettle();
      calls.clear();

      await systemBack(tester);
      expect(calls, contains('SystemNavigator.pop'));
      tab.value = 0;
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'font'), findsOneWidget);
    });
  });
}
