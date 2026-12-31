import 'package:flutter/widgets.dart';

import 'usage_telemetry.dart';

/// Reports the screen the user is looking at to Firebase Analytics.
///
/// The native SDK sees one activity (or view controller) for the whole app,
/// so its own screen reporting is off and this is the only source of
/// `screen_view`. Pushed screens come from the navigator, under the name
/// `namedRoute` gave them. The bottom bar's tabs are an IndexedStack, not
/// routes, so the shell names its own with [showTab].
class ScreenViewObserver extends NavigatorObserver {
  String? _route;
  String? _tab;
  String? _reported;

  /// The tab the shell shows. It counts as the screen whenever no other
  /// screen covers the shell.
  void showTab(String name) {
    _tab = name;
    _report();
  }

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    // A dialog or sheet leaves the user on the screen underneath.
    if (topRoute is! PageRoute) return;
    _route = topRoute.settings.name;
    _report();
  }

  void _report() {
    final screen = _route == Navigator.defaultRouteName ? _tab : _route;
    if (screen == null || screen == _reported) return;
    _reported = screen;
    logScreen(screen);
  }
}
