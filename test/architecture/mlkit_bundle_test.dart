import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runner carries ML Kit Digital Ink's resource bundle, which SwiftPM leaves
/// out of the app. It must stay the copy from the ML Kit build the plugin
/// links, as its README records.
void main() {
  const bundle = 'ios/Runner/MLKitDigitalInkRecognition_resource.bundle';
  final readme = File(
    'ios/Runner/MLKitDigitalInkRecognition_resource.README.md',
  ).readAsStringSync();

  test('the bundle is the copy its README names', () {
    for (final name in ['manifest.json', 'packmapping.pb']) {
      final sum = sha256.convert(File('$bundle/$name').readAsBytesSync());
      expect(
        readme,
        contains('| `$name` | `$sum` |'),
        reason: '$name changed: record where the new copy came from',
      );
    }
  });

  test('the README names the google-mlkit-swiftpm that Package.resolved '
      'pins', () {
    for (final path in [
      'ios/Runner.xcworkspace/xcshareddata/swiftpm/Package.resolved',
      'ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/'
          'Package.resolved',
    ]) {
      final pins =
          (jsonDecode(File(path).readAsStringSync()) as Map)['pins'] as List;
      final pin = pins.cast<Map<String, dynamic>>().singleWhere(
        (pin) => pin['identity'] == 'google-mlkit-swiftpm',
      );
      final version = (pin['state'] as Map)['version'];
      expect(
        readme,
        contains('google-mlkit-swiftpm $version'),
        reason:
            '$path pins google-mlkit-swiftpm $version: copy the bundle from '
            'the ML Kit build it packages and update the README',
      );
    }
  });
}
