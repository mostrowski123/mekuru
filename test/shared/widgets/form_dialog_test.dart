import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/shared/widgets/form_dialog.dart';

import '../../test_app.dart';
import '../dialog_room.dart';
import '../use_phone.dart';

const _upright = (size: Size(360, 640), keyboard: 300.0);
const _sideways = (size: Size(640, 360), keyboard: 200.0);

void main() {
  /// Opens a dialog with four fields, of which the last shows three lines.
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      buildLocalizedTestApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => FormDialog(
                title: const Text('Server'),
                form: Column(
                  children: [
                    for (var i = 0; i < 4; i++) ...[
                      const SizedBox(height: 12),
                      TextField(
                        scrollPadding: FormDialog.scrollPadding,
                        maxLines: i == 3 ? 3 : 1,
                      ),
                    ],
                  ],
                ),
                buttons: [
                  for (final label in ['Test', 'Cancel', 'Save'])
                    TextButton(onPressed: () {}, child: Text(label)),
                ],
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  /// How far [field] is scrolled inside.
  double scrolled(WidgetTester tester, Finder field) => tester
      .state<ScrollableState>(
        find.descendant(of: field, matching: find.byType(Scrollable)),
      )
      .position
      .pixels;

  final lines = 'ねこ\n' * 30;
  for (final (what, cursor, distance) in [
    ('up from its last line', lines.length, 3000.0),
    // Where the cursor is then, the dialog shows the field above.
    ('down from its first', 0, -100.0),
  ]) {
    testWidgets(
      'a field of several lines that was scrolled $what by hand stays '
      'there when the keyboard is put away, until the phone is '
      'turned',
      (tester) async {
        usePhone(tester, size: _upright.size);
        await open(tester);
        final field = find.byType(TextField).last;
        await tester.showKeyboard(field);
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: lines,
            selection: TextSelection.collapsed(offset: cursor),
          ),
        );
        tester.view.viewInsets = FakeViewPadding(bottom: _upright.keyboard);
        await tester.pumpAndSettle();
        final before = scrolled(tester, field);

        await tester.drag(field, Offset(0, distance));
        await tester.pumpAndSettle();
        final there = scrolled(tester, field);
        // More than the three lines that it shows.
        expect((there - before).abs(), greaterThan(72));
        await putKeyboardAway(tester);
        expect(scrolled(tester, field), there);

        tester.view.physicalSize = _sideways.size;
        await tester.pumpAndSettle();
        expectCursorInView(tester, field);
      },
    );
  }

  testWidgets('a dialog that still moves from a scroll by hand follows the '
      'field when the phone is turned', (tester) async {
    usePhone(tester, size: _upright.size);
    await open(tester);
    final field = find.byType(TextField).at(1);
    await tester.showKeyboard(field);
    tester.view.viewInsets = FakeViewPadding(bottom: _upright.keyboard);
    await tester.pumpAndSettle();
    await tester.fling(
      find.byType(AlertDialog),
      const Offset(0, -100),
      3000,
      warnIfMissed: false,
    );
    await tester.pump(const Duration(milliseconds: 16));
    expect(dialogPosition(tester).activity!.isScrolling, isTrue);

    tester.view.physicalSize = _sideways.size;
    await tester.pump();
    tester.view.viewInsets = FakeViewPadding(bottom: _sideways.keyboard);
    await tester.pumpAndSettle();
    expectInView(tester, field);
  });

  for (final (what, by) in const [
    ('scrolled a little by hand', Offset(0, -30)),
    ('dragged sideways in the field', Offset(100, 0)),
  ]) {
    testWidgets('the field being typed in stays in view when the keyboard gets '
        'a little lower, also after somebody $what', (tester) async {
      usePhone(tester, size: _upright.size);
      await open(tester);
      final field = find.byType(TextField).at(2);
      const address = 'https://books.example.com/a/long/address/that/goes/on';
      await tester.enterText(field, address);
      tester.view.viewInsets = FakeViewPadding(bottom: _upright.keyboard);
      await tester.pumpAndSettle();
      await tester.drag(field, by);
      await tester.pumpAndSettle();
      await tester.enterText(field, '$address/1');
      await tester.pumpAndSettle();
      expectCursorInView(tester, field);

      // As when its suggestions go. The buttons get a place of their own then.
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();

      expectCursorInView(tester, field);
    });
  }

  testWidgets('the field being typed in is in view after the phone was turned, '
      'though there was no room at all before the keyboard got lower', (
    tester,
  ) async {
    usePhone(tester, size: _upright.size);
    await open(tester);
    final field = find.byType(TextField).at(2);
    await tester.enterText(field, 'ねこ');
    tester.view.viewInsets = const FakeViewPadding(bottom: 340);
    await tester.pumpAndSettle();

    tester.view.physicalSize = _sideways.size;
    await tester.pump();
    tester.view.viewInsets = FakeViewPadding(bottom: _sideways.keyboard);
    await tester.pumpAndSettle();

    expectInView(tester, field);
  });

  for (final text in [1.0, 1.5]) {
    for (final (from, to) in [(_upright, _sideways), (_sideways, _upright)]) {
      for (final keyboardComesLater in [false, true]) {
        testWidgets(
          'text $text: the field being typed in is in view after the phone was '
          'turned to ${to.size}, '
          '${keyboardComesLater ? 'and then the keyboard' : 'with its keyboard'}',
          (tester) async {
            usePhone(tester, size: from.size, text: text);
            await open(tester);

            void keyboard(double height) =>
                tester.view.viewInsets = FakeViewPadding(bottom: height);
            for (final i in [0, 1, 2, 3]) {
              final field = find.byType(TextField).at(i);
              tester.view.physicalSize = from.size;
              await tester.enterText(field, i == 3 ? 'ねこ ' * 50 : 'ねこ');
              keyboard(from.keyboard);
              await tester.pumpAndSettle();
              expectCursorInView(tester, field);

              tester.view.physicalSize = to.size;
              if (keyboardComesLater) await tester.pump();
              keyboard(to.keyboard);
              await tester.pumpAndSettle();

              expectCursorInView(tester, field);
              if (i < 3) expectInView(tester, field);
            }
          },
        );
      }
    }
  }
}
