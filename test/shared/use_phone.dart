import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gives the test's view the [size] of a phone in logical pixels, and its text
/// the scale [text].
void usePhone(WidgetTester tester, {required Size size, double text = 1}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
