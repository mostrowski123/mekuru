import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The phones, with the size of their text, on which a dialog with fields has
/// to have room for the field that is typed in, above a keyboard this tall.
const dialogPhones = [
  (size: Size(320, 640), text: 1.0),
  (size: Size(320, 640), text: 1.5),
  (size: Size(411, 890), text: 1.0),
  (size: Size(411, 890), text: 1.5),
];
const _keyboard = 300.0;

/// Lets the dialog settle, and the keyboard come or go with the field that is
/// typed in.
Future<void> settleWithKeyboard(WidgetTester tester) async {
  await tester.pumpAndSettle();
  tester.view.viewInsets = FakeViewPadding(
    bottom: tester.testTextInput.isVisible ? _keyboard : 0,
  );
  await tester.pumpAndSettle();
}

/// Types [text] into [field] with the keyboard. Expects its label and cursor to
/// be in view before, and all of it after: what was wrong with it stands below
/// until then, and can take several lines.
Future<void> typeInView(WidgetTester tester, Finder field, String text) async {
  await tester.showKeyboard(field);
  await settleWithKeyboard(tester);
  expect(tester.view.viewInsets.bottom, _keyboard);
  expect(tester.getRect(field).top, greaterThanOrEqualTo(_shown(tester).top));
  expectCursorInView(tester, field);

  await tester.enterText(field, text);
  await settleWithKeyboard(tester);
  expectInView(tester, field);
}

/// How far the dialog is scrolled.
ScrollPosition dialogPosition(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

/// Scrolls the dialog to its end by hand.
Future<void> scrollToEnd(WidgetTester tester) async {
  await tester.dragFrom(
    _shown(tester).topLeft + const Offset(8, 40),
    const Offset(0, -3000),
  );
  await tester.pumpAndSettle();
  final position = dialogPosition(tester);
  expect(position.pixels, position.maxScrollExtent);
}

/// Has the keyboard go bit by bit, as a phone does when it is put away, and the
/// field that was typed in keep the focus.
Future<void> putKeyboardAway(WidgetTester tester) async {
  while (tester.view.viewInsets.bottom > 0) {
    tester.view.viewInsets = FakeViewPadding(
      bottom: tester.view.viewInsets.bottom - 50,
    );
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.pumpAndSettle();
}

/// Expects [what] to be seen whole, or as much as there is room for from its
/// start: in what the dialog shows of its content, and not behind the keyboard.
void expectInView(WidgetTester tester, Finder what) {
  final shown = _shown(tester);
  final rect = tester.getRect(what);
  expect(
    rect.height > shown.height
        ? (rect.top - shown.top).abs() < 1
        : shown.top <= rect.top && rect.bottom <= shown.bottom,
    isTrue,
    reason: '$what $rect in $shown',
  );
}

/// Expects the cursor of [field], which can be taller than all there is, to be
/// in view.
void expectCursorInView(WidgetTester tester, Finder field) {
  final text = tester
      .state<EditableTextState>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      )
      .renderEditable;
  final cursor = MatrixUtils.transformRect(
    text.getTransformTo(null),
    text.getLocalRectForCaret(text.selection!.extent),
  );
  final shown = _shown(tester);
  expect(
    shown.top <= cursor.top && cursor.bottom <= shown.bottom,
    isTrue,
    reason: '$cursor in $shown',
  );
}

Rect _shown(WidgetTester tester) {
  final shown = tester.getRect(
    find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(SingleChildScrollView),
    ),
  );
  expect(
    shown.bottom,
    lessThanOrEqualTo(
      tester.view.physicalSize.height - tester.view.viewInsets.bottom,
    ),
  );
  return shown;
}

/// Expects [text] not to be cut off after the lines that it may have.
void expectWhole(WidgetTester tester, String text) => expect(
  tester.renderObject<RenderParagraph>(find.text(text)).didExceedMaxLines,
  isFalse,
  reason: text,
);

/// Expects the error under [field] to be in view with the field, and whole.
void expectErrorInView(WidgetTester tester, Finder field) {
  final error = tester.widget<TextField>(field).decoration!.errorText;
  expect(error, isNotNull);
  expectWhole(tester, error!);
  expectInView(tester, field);
}

/// Presses the button [label], also where it has to be scrolled to. That closes
/// the keyboard: the answer gets its room.
Future<void> pressButton(WidgetTester tester, String label) async {
  final button = find.text(label);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await settleWithKeyboard(tester);
  expect(tester.testTextInput.isVisible, isFalse);
}
