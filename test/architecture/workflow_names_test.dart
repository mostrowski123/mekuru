import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

/// A `workflow_run` trigger finds workflows by name, so renaming one breaks
/// the trigger without an error: TestFlight builds stop coming, or a job
/// GitHub had no Mac for is never started again.
void main() {
  final workflows = {
    for (final file in Directory('.github/workflows').listSync())
      if (file is File && file.path.endsWith('.yml'))
        file.uri.pathSegments.last:
            loadYaml(file.readAsStringSync()) as YamlMap,
  };

  Iterable<Object?> watchedBy(YamlMap workflow) =>
      (workflow['on'] as YamlMap)['workflow_run']?['workflows'] as YamlList? ??
      const [];

  test('every workflow_run trigger names workflows that exist', () {
    final watched = workflows.values.expand(watchedBy).toSet();
    expect(watched, isNotEmpty);
    expect(
      watched.difference({for (final w in workflows.values) w['name']}),
      isEmpty,
    );
  });

  test(
    'retry-mac-jobs.yml watches every workflow that needs a Mac on main',
    () {
      expect(
        watchedBy(workflows['retry-mac-jobs.yml']!),
        unorderedEquals([
          for (final w in workflows.values)
            if ((w['on'] as YamlMap).keys.any((t) => t != 'pull_request') &&
                (w['jobs'] as YamlMap).values.any(
                  (job) => !'${job['runs-on']}'.startsWith('ubuntu-'),
                ))
              w['name'],
        ]),
      );
    },
  );
}
