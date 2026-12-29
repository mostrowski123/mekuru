import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/sync/presentation/screens/server_settings_screen.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:mekuru/main.dart' show databaseProvider;
import 'package:mekuru/shared/widgets/form_dialog.dart';

import '../../shared/dialog_room.dart';
import '../../shared/failing_http_client.dart';
import '../../shared/test_database.dart';
import '../../shared/unmount.dart';
import '../../shared/use_phone.dart';
import '../../test_app.dart';

/// The dialog of a server while the keyboard is open, on a small and on a
/// usual phone: what is typed in and what the dialog answers can be seen.
void main() {
  /// Opens the dialog, for a server that is there already with [edits].
  Future<void> open(
    WidgetTester tester, {
    required bool edits,
    Locale locale = const Locale('en'),
  }) async {
    FlutterSecureStorage.setMockInitialValues({});
    final db = createTestDatabase();
    addTearDown(db.close);
    if (edits) {
      await db
          .into(db.serverConnections)
          .insert(
            ServerConnectionsCompanion.insert(
              serverType: 'komga',
              name: '家のサーバー',
              baseUrl: 'https://example.com:25600',
            ),
          );
    }
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: buildLocalizedTestApp(
          home: const ServerSettingsScreen(),
          locale: locale,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = lookupAppLocalizations(locale);
    await tester.tap(
      edits
          ? find.byTooltip(l10n.serverSettingsEdit)
          : find.text(l10n.serverSettingsAddServer),
    );
    await tester.pumpAndSettle();
  }

  for (final (size, text, edits) in [
    for (final (:size, :text) in dialogPhones)
      for (final edits in const [false, true]) (size, text, edits),
  ]) {
    final where = '$size, text $text, ${edits ? 'edit' : 'new server'}';

    testWidgets('$where: the field being typed in is in view', (tester) async {
      usePhone(tester, size: size, text: text);
      await open(tester, edits: edits);

      final name = find.byType(TextField).first;
      final url = find.byType(TextField).at(1);
      final password = find.byType(LabelledField);
      for (final field in [name, url, password, url, name]) {
        await typeInView(tester, field, 'https://example.com:25600');
      }
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets('$where: the answer to each button is in view', (tester) async {
      usePhone(tester, size: size, text: text);
      await open(tester, edits: edits);
      final url = find.widgetWithText(TextField, 'Server URL');
      final password = find.byType(TextField).last;

      for (final button in ['Test', 'Save']) {
        // With the certificate switch, as it is https, and so a long way down
        // to the buttons.
        await typeInView(tester, url, 'https://not an address');
        await typeInView(tester, password, 'matsu:himitsu');
        await pressButton(tester, button);
        expectErrorInView(tester, url);
      }

      // The longest answer there is.
      await typeInView(tester, url, 'https://example.com:25600');
      await typeInView(tester, password, 'matsu:himitsu');
      await HttpOverrides.runZoned(
        () => pressButton(tester, 'Test'),
        createHttpClient: (_) => FailingHttpClient(untrustedCertificate),
      );
      expectInView(tester, find.textContaining("certificate isn't trusted"));
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  }

  testWidgets('what the password is to be typed in as can be read whole on a '
      'small phone with large text', (tester) async {
    usePhone(tester, size: const Size(320, 640), text: 1.5);
    await open(tester, edits: false);

    expectWhole(tester, 'API key (or user:password)');
    await unmount(tester);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets(
      '$locale: how to keep the saved password can be read whole on a '
      'small phone with large text',
      (tester) async {
        usePhone(tester, size: const Size(320, 640), text: 1.5);
        await open(tester, edits: true, locale: locale);
        expectWhole(
          tester,
          lookupAppLocalizations(locale).serverDialogSecretKeepHint,
        );
        await unmount(tester);
      },
    );
  }

  testWidgets('a screen reader says with the field what the password is to be '
      'typed in as', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, edits: false);

    expect(
      tester.getSemantics(find.byType(EditableText).last),
      isSemantics(
        label: 'API key (or user:password)',
        isTextField: true,
        isObscured: true,
      ),
    );
    semantics.dispose();
    await unmount(tester);
  });

  testWidgets('the password is high enough for a finger', (tester) async {
    await open(tester, edits: false);
    expect(
      tester.getSize(find.byType(TextField).last).height,
      greaterThanOrEqualTo(kMinInteractiveDimension),
    );
    await unmount(tester);
  });

  testWidgets('a tap on what the password is to be typed in as goes into it', (
    tester,
  ) async {
    await open(tester, edits: false);
    final password = find.byType(TextField).last;
    for (final typed in ['himitsu', 'atarashii']) {
      await tester.tap(find.text('API key (or user:password)'));
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isTrue);
      tester.testTextInput.enterText(typed);
      expect(tester.widget<TextField>(password).controller!.text, typed);
      // By the phone's own button, which leaves the field its focus.
      tester.testTextInput.hide();
    }
    await unmount(tester);
  });

  for (final (size, text, keyboard) in const [
    (Size(360, 640), 1.0, 300.0),
    (Size(360, 640), 1.5, 300.0),
    (Size(411, 890), 1.5, 300.0),
    (Size(640, 360), 1.0, 200.0),
  ]) {
    testWidgets('$size, text $text: scrolled to the end by hand, the dialog '
        'stays there when the keyboard is put away', (tester) async {
      usePhone(tester, size: size, text: text);
      await open(tester, edits: true);
      await tester.showKeyboard(find.byType(TextField).first);
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pumpAndSettle();

      await scrollToEnd(tester);
      final end = dialogPosition(tester).pixels;
      expect(end, greaterThan(200));
      await putKeyboardAway(tester);

      // There can be less to scroll with the room of the keyboard.
      final now = dialogPosition(tester);
      expect(now.pixels, min(end, now.maxScrollExtent));
      await unmount(tester);
    });
  }

  testWidgets('what a screen reader has moved to stays in view when the '
      'keyboard is put away', (tester) async {
    usePhone(tester, size: const Size(360, 640));
    await open(tester, edits: true);
    await tester.showKeyboard(find.byType(TextField).first);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    final enabled = find.text('Enabled');
    tester.renderObject(enabled).showOnScreen();
    await tester.pumpAndSettle();
    expectInView(tester, enabled);
    await putKeyboardAway(tester);

    expectInView(tester, enabled);
    await unmount(tester);
  });

  testWidgets('with room for them, the buttons are always in view', (
    tester,
  ) async {
    usePhone(tester, size: const Size(411, 890));
    await open(tester, edits: true);

    for (final i in [0, 1, 2]) {
      await tester.showKeyboard(find.byType(TextField).at(i));
      await settleWithKeyboard(tester);
      for (final button in ['Remove', 'Test', 'Cancel', 'Save']) {
        expect(find.text(button).hitTestable(), findsOneWidget);
      }
    }
    await unmount(tester);
  });
}
