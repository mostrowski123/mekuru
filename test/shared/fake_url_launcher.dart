import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

/// What a device does with a link it is asked to open.
enum FakeLaunch {
  opens,

  /// Nothing opens it, the way iOS says so.
  returnsFalse,

  /// Nothing opens it, the way Android says so.
  throws,
}

/// Stands in for the device's link opening. Asked whether a link can open,
/// it always answers no, as Android does for a browser it hides from apps;
/// [onOpen] is what happens when the link is opened all the same.
class FakeUrlLauncher extends UrlLauncherPlatform {
  FakeUrlLauncher(this.onOpen);

  final FakeLaunch onOpen;

  /// Each link the device opened, and where it was asked to open.
  final opened = <(String, PreferredLaunchMode)>[];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async => false;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    switch (onOpen) {
      case FakeLaunch.opens:
        opened.add((url, options.mode));
        return true;
      case FakeLaunch.returnsFalse:
        return false;
      case FakeLaunch.throws:
        throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
    }
  }
}

/// Installs a [FakeUrlLauncher] and returns it. Call it in the test body:
/// the device's own launcher is back when the test ends.
FakeUrlLauncher useFakeUrlLauncher([FakeLaunch onOpen = FakeLaunch.opens]) {
  final device = UrlLauncherPlatform.instance;
  final fake = FakeUrlLauncher(onOpen);
  UrlLauncherPlatform.instance = fake;
  addTearDown(() => UrlLauncherPlatform.instance = device);
  return fake;
}
