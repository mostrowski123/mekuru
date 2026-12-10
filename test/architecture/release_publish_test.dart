import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

/// build-release.yml started by hand from a branch other than main runs every
/// job and publishes nothing: that is how a change to it is tried. A
/// publishing step without this condition would release from that branch.
const _mainOnly = "github.ref == 'refs/heads/main'";

/// The action a publishing step uses, or the command it runs.
const _publishers = [
  'softprops/action-gh-release',
  'r0adkll/upload-google-play',
  'sentry_dart_plugin',
];

void main() {
  final workflow =
      loadYaml(File('.github/workflows/build-release.yml').readAsStringSync())
          as YamlMap;
  final publishing = [
    for (final job in (workflow['jobs'] as YamlMap).values)
      for (final step in (job as YamlMap)['steps'] as YamlList)
        if (_publishers.any(
          '${(step as YamlMap)['uses']} ${step['run']}'.contains,
        ))
          step,
  ];

  test('finds the publishing steps', () {
    expect(publishing, hasLength(_publishers.length));
  });

  test('every publishing step runs only on main', () {
    for (final step in publishing) {
      expect(
        '${step['if']}',
        contains(_mainOnly),
        reason:
            '"${step['name']}" in build-release.yml publishes without '
            '`if: $_mainOnly`, so a run started from another branch to try '
            'a change would publish too.',
      );
    }
  });
}
