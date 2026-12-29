import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/settings/presentation/widgets/ocr_server_url_dialog.dart';

import '../../../../shared/dialog_room.dart';
import '../../../../shared/failing_http_client.dart';
import '../../../../shared/use_phone.dart';
import '../../../../test_app.dart';

typedef _DialogResult = ({String url, String? bearerKey, bool allowSelfSigned});

/// Opens [OcrServerUrlDialog] from a button and records what it pops.
Future<List<_DialogResult?>> _openDialog(
  WidgetTester tester, {
  String initialUrl = '',
  String initialBearerKey = '',
  bool initialAllowSelfSigned = false,
  Locale? locale,
}) async {
  final results = <_DialogResult?>[];
  await tester.pumpWidget(
    buildLocalizedTestApp(
      locale: locale,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            results.add(
              await showDialog<_DialogResult>(
                context: context,
                builder: (_) => OcrServerUrlDialog(
                  initialUrl: initialUrl,
                  initialBearerKey: initialBearerKey,
                  initialAllowSelfSigned: initialAllowSelfSigned,
                ),
              ),
            );
          },
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return results;
}

SwitchListTile _switchTile(WidgetTester tester) =>
    tester.widget<SwitchListTile>(find.byType(SwitchListTile));

void main() {
  testWidgets('shows the self-signed switch only for https, off by default', (
    tester,
  ) async {
    await _openDialog(tester);
    final toggle = find.text('Accept self-signed certificate');
    final url = find.byType(TextField).first;
    expect(toggle, findsNothing);

    await tester.enterText(url, 'http://192.168.1.5:8000');
    await tester.pump();
    expect(toggle, findsNothing);

    await tester.enterText(url, 'https://192.168.1.5:8443');
    await tester.pump();
    expect(toggle, findsOneWidget);
    expect(_switchTile(tester).value, isFalse);
  });

  testWidgets('an http URL saves the switch as off', (tester) async {
    final results = await _openDialog(
      tester,
      initialUrl: 'https://nas.local:8443',
      initialBearerKey: 'secret',
      initialAllowSelfSigned: true,
    );

    await tester.enterText(
      find.byType(TextField).first,
      'http://nas.local:8000',
    );
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(results.single?.url, 'http://nas.local:8000');
    expect(results.single?.allowSelfSigned, isFalse);
  });

  testWidgets('returns allowSelfSigned=true after toggling and saving', (
    tester,
  ) async {
    final results = await _openDialog(
      tester,
      initialUrl: 'https://nas.local:8443',
      initialBearerKey: 'secret',
    );

    await tester.tap(find.text('Accept self-signed certificate'));
    await tester.pumpAndSettle();
    expect(_switchTile(tester).value, isTrue);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(results, hasLength(1));
    expect(results.single?.url, 'https://nas.local:8443');
    expect(results.single?.bearerKey, 'secret');
    expect(results.single?.allowSelfSigned, isTrue);
  });

  testWidgets('starts from the saved value and Clear turns it off', (
    tester,
  ) async {
    await _openDialog(
      tester,
      initialUrl: 'https://nas.local:8443',
      initialBearerKey: 'secret',
      initialAllowSelfSigned: true,
    );
    expect(_switchTile(tester).value, isTrue);

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    // Cleared URL: no switch; typing https again shows it off.
    expect(find.byType(SwitchListTile), findsNothing);
    await tester.enterText(
      find.byType(TextField).first,
      'https://nas.local:8443',
    );
    await tester.pump();
    expect(_switchTile(tester).value, isFalse);
  });

  testWidgets('Clear then Save removes the server', (tester) async {
    final results = await _openDialog(
      tester,
      initialUrl: 'https://nas.local:8443',
      initialBearerKey: 'secret',
      initialAllowSelfSigned: true,
    );

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(results.single?.url, '');
    expect(results.single?.bearerKey, '');
    expect(results.single?.allowSelfSigned, isFalse);
  });

  for (final (language, size, text, label) in const [
    ('en', Size(320, 640), 1.5, 'Custom shared key'),
    ('es', Size(360, 740), 1.0, 'Clave compartida personalizada'),
  ]) {
    testWidgets('the label of the key can be read whole on $size with text '
        '$text ($language)', (tester) async {
      usePhone(tester, size: size, text: text);
      await _openDialog(tester, locale: Locale(language));
      expectWhole(tester, label);
    });
  }

  testWidgets(
    'a screen reader has the label of the key with its field, and the '
    'buttons in that apart',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _openDialog(tester, initialBearerKey: 'himitsu');

      expect(
        tester.getSemantics(find.byType(EditableText).last),
        isSemantics(
          label: 'Custom shared key',
          isTextField: true,
          isObscured: true,
        ),
      );
      for (final button in ['Show', 'Clear']) {
        expect(
          tester.getSemantics(find.byTooltip(button)),
          isSemantics(
            tooltip: button,
            isButton: true,
            isTextField: false,
            hasTapAction: true,
          ),
        );
      }
      semantics.dispose();
    },
  );

  for (final (:size, :text) in dialogPhones) {
    testWidgets('on $size with text $text the field being typed in is in '
        'view', (tester) async {
      usePhone(tester, size: size, text: text);
      await _openDialog(tester);
      await settleWithKeyboard(tester);
      expectInView(tester, find.byType(TextField).first);

      for (final i in [0, 1, 0]) {
        await typeInView(
          tester,
          find.byType(TextField).at(i),
          'https://example.com:8443',
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('on $size with text $text the answer to each button is in '
        'view', (tester) async {
      usePhone(tester, size: size, text: text);
      await _openDialog(tester);
      final url = find.byType(TextField).first;
      final key = find.byType(TextField).last;

      await typeInView(tester, url, 'not an address');
      await pressButton(tester, 'Test connection');
      expectErrorInView(tester, url);

      await typeInView(tester, url, 'https://example.com:8443');
      await pressButton(tester, 'Save');
      expectErrorInView(tester, key);
      expectInView(tester, find.text('Custom shared key'));

      await typeInView(tester, key, 'himitsu');
      await typeInView(tester, url, 'https://not an address');
      await pressButton(tester, 'Save');
      expectErrorInView(tester, url);

      await typeInView(tester, url, 'https://example.com:8443');
      // The longest answer there is.
      await HttpOverrides.runZoned(
        () => pressButton(tester, 'Test connection'),
        createHttpClient: (_) => FailingHttpClient(untrustedCertificate),
      );
      expectInView(tester, find.textContaining("certificate isn't trusted"));
      expect(tester.takeException(), isNull);
    });
  }
}
