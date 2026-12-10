import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

/// A job that runs [_script] runs one share of the unit test files. The
/// shares add up to the whole suite only when the matrix lists every index
/// from 0 and the step passes the list's length as the total. A list without
/// 0 also skips the analysis, which runs on shard 0.
const _script = 'scripts/unit_test_shard.sh';
const _command = '$_script \${{ matrix.shard }} \${{ strategy.job-total }}';

void main() {
  // "workflow job" -> the job's matrix.shard list and its sharded command.
  final sharded = <String, (Object?, String)>{};
  for (final f in Directory('.github/workflows').listSync()) {
    if (f is! File || !f.path.endsWith('.yml')) continue;
    final jobs = (loadYaml(f.readAsStringSync()) as YamlMap)['jobs'] as YamlMap;
    for (final MapEntry(key: name, value: job) in jobs.entries) {
      for (final step in (job as YamlMap)['steps'] as YamlList) {
        if ((step as YamlMap)['run'] case final String run
            when run.contains(_script)) {
          sharded['${f.uri.pathSegments.last} $name'] = (
            job['strategy']?['matrix']?['shard'],
            run,
          );
        }
      }
    }
  }

  test('finds the sharded unit test jobs', () {
    expect(
      sharded.keys,
      containsAll(['checks.yml checks', 'build-pr.yml tests']),
    );
  });

  test('every shard list counts up from 0', () {
    for (final MapEntry(key: job, value: (shards, _)) in sharded.entries) {
      expect(
        shards,
        [for (var i = 0; i < (shards as YamlList).length; i++) i],
        reason:
            '$job: matrix.shard must list every index from 0, or part of '
            'the unit tests never runs.',
      );
    }
  });

  test('every sharded command takes its index and total from the list', () {
    for (final MapEntry(key: job, value: (_, run)) in sharded.entries) {
      expect(run, contains(_command), reason: '$job does not run $_command.');
    }
  });
}
