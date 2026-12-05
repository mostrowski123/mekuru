import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The workflows that set up Flutter. A new one joins this list.
const _workflows = [
  'build-ios-pr.yml',
  'build-pr.yml',
  'build-release.yml',
  'checks.yml',
  'integration-android.yml',
  'integration-ios.yml',
  'release-ios.yml',
];

void main() {
  final pin = RegExp(r'^\s*flutter-version:\s*(\S+)\s*$');
  final pins = {
    for (final f in Directory('.github/workflows').listSync())
      if (f is File && f.path.endsWith('.yml'))
        f.uri.pathSegments.last: [
          for (final line in f.readAsLinesSync())
            if (pin.firstMatch(line) case final m?) m.group(1)!,
        ],
  }..removeWhere((_, versions) => versions.isEmpty);

  test('every workflow that sets up Flutter pins it', () {
    expect(pins.keys.toList()..sort(), _workflows);
  });

  test('all seven pins name the same Flutter version', () {
    final versions = {for (final v in pins.values) ...v};
    expect(
      versions,
      hasLength(1),
      reason:
          'Move the Flutter pin in every workflow at once: '
          '${pins.entries.map((e) => '${e.key}: ${e.value.join(', ')}').join('; ')}',
    );
  });
}
