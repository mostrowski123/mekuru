import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Sizes the test's view and draws it under a navigation bar [navigationBar]
/// logical pixels tall. The app draws edge to edge, so a pushed screen reaches
/// under Android's 3-button bar, whose height arrives as bottom padding.
void drawUnderNavigationBar(
  WidgetTester tester, {
  Size size = const Size(1280, 800),
  double navigationBar = 48,
}) {
  final insets = FakeViewPadding(bottom: navigationBar);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1.0
    ..padding = insets
    ..viewPadding = insets;
  addTearDown(tester.view.reset);
}

/// Expects [widget] to end above that navigation bar, where the user can read
/// and tap it.
void expectAboveNavigationBar(WidgetTester tester, Finder widget) {
  final view = tester.view;
  final barTop =
      (view.physicalSize.height - view.padding.bottom) / view.devicePixelRatio;
  expect(tester.getRect(widget).bottom, lessThanOrEqualTo(barTop));
}
