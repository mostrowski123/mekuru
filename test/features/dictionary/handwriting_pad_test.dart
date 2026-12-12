import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/dictionary/data/services/handwriting/handwriting_recognizer.dart';
import 'package:mekuru/features/dictionary/presentation/providers/handwriting_providers.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/handwriting_pad.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/kanji_strip.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/fake_download_notifiers.dart' show mockWifiConnected;
import '../../shared/navigation_bar_view.dart';
import '../../test_app.dart';

/// Answers with the stroke count's kanji (一, 二, 三), and how many strokes
/// it was asked about.
class _FakeHandwriting implements HandwritingRecognizer {
  _FakeHandwriting({this.installed = true});

  bool installed;
  final asked = <int>[];
  final downloads = <bool>[];

  @override
  Future<List<String>> recognize(
    List<InkStroke> strokes, {
    required double width,
    required double height,
  }) async {
    asked.add(strokes.length);
    return [
      ['一', '二', '三'][strokes.length - 1],
      '十',
    ];
  }

  @override
  Future<bool> isInstalled() async => installed;

  @override
  Future<void> download({required bool wifiOnly}) async {
    downloads.add(wifiOnly);
    installed = true;
  }

  @override
  Future<void> delete() async => installed = false;
}

Future<void> _pump(
  WidgetTester tester,
  _FakeHandwriting fake,
  ValueChanged<String> onPicked,
) async {
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(
    ProviderScope(
      overrides: [handwritingRecognizerProvider.overrideWithValue(fake)],
      child: buildLocalizedTestApp(
        home: Scaffold(
          body: HandwritingPad(onPicked: onPicked, onDone: () {}),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _stroke(WidgetTester tester, Offset from, Offset to) async {
  final pad = tester.getTopLeft(find.byKey(HandwritingPad.drawingAreaKey));
  final gesture = await tester.startGesture(pad + from);
  await gesture.moveTo(pad + (from + to) / 2);
  await gesture.moveTo(pad + to);
  await gesture.up();
  await tester.pump();
}

void main() {
  testWidgets('the pad scrolls clear of a 3-button navigation bar', (
    tester,
  ) async {
    // Too short for the pad to fit, as a phone on its side is.
    drawUnderNavigationBar(tester, size: const Size(800, 400));
    await _pump(tester, _FakeHandwriting(), (_) {});

    // The pad itself takes every touch for drawing.
    await tester.drag(find.byType(KanjiInputHeader), const Offset(0, -1000));
    await tester.pumpAndSettle();

    expectAboveNavigationBar(tester, find.byKey(HandwritingPad.drawingAreaKey));
  });

  testWidgets('each stroke is read again, and a tapped kanji is handed over '
      'and clears the pad', (tester) async {
    final fake = _FakeHandwriting();
    final picked = <String>[];
    await _pump(tester, fake, picked.add);

    await _stroke(tester, const Offset(40, 100), const Offset(200, 100));
    expect(find.text('一'), findsOneWidget);
    await _stroke(tester, const Offset(40, 160), const Offset(200, 160));
    expect(find.text('二'), findsOneWidget);
    expect(fake.asked, [1, 2]);

    await tester.tap(find.byTooltip('Undo stroke'));
    await tester.pump();
    expect(find.text('一'), findsOneWidget);

    await tester.tap(find.text('一'));
    await tester.pump();
    expect(picked, ['一']);
    expect(find.text('一'), findsNothing);
    expect(
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.undo))
          .onPressed,
      isNull,
    );
  });

  testWidgets('offers the download until the model is on the device', (
    tester,
  ) async {
    mockWifiConnected(true);
    final fake = _FakeHandwriting(installed: false);
    await _pump(tester, fake, (_) {});

    expect(find.textContaining('about 20 MB'), findsOneWidget);
    expect(find.byKey(HandwritingPad.drawingAreaKey), findsNothing);

    await tester.tap(find.text('Download'));
    await tester.pumpAndSettle();

    expect(fake.downloads, [true]);
    expect(find.textContaining('about 20 MB'), findsNothing);
    expect(find.byKey(HandwritingPad.drawingAreaKey), findsOneWidget);
  });
}
