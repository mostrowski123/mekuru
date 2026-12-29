import 'dart:async';
import 'dart:convert';
import 'dart:io' show pid;

import 'package:mekuru/core/services/watched_job.dart';
import 'package:mekuru/features/manga/data/services/ocr_background_worker.dart'
    show runWorkerTask;
// ignore: depend_on_referenced_packages
import 'package:workmanager_platform_interface/workmanager_platform_interface.dart';

typedef RegisteredWork = ({
  String name,
  String task,
  Map<String, dynamic> input,
  String? tag,
  ExistingWorkPolicy? policy,
  NetworkType? network,
  Duration? delay,
});

/// Runs [work] as Android does.
Future<bool> runWork(RegisteredWork work) =>
    runWorkerTask(work.task, work.input);

/// Has the watch come that a run of [work] left ([WatchedJob]).
Future<bool> runWatchOf(RegisteredWork work) =>
    runWorkerTask(jobWatchTaskName, work.input);

/// The [input] of a job ([WatchedJob]) that another process registered, as a
/// run finds it after Mekuru was swiped away.
Map<String, dynamic> inputFromAnotherProcess(Map<String, dynamic> input) => {
  ...input,
  'watchedJob': jsonEncode({
    ...jsonDecode(input['watchedJob'] as String) as Map,
    'pid': pid + 1,
  }),
};

/// Takes the jobs, which a test then runs itself, with [runWork].
class FakeWorkmanager extends WorkmanagerPlatform {
  final registered = <RegisteredWork>[];

  /// The watches of jobs ([WatchedJob]), which are not among [registered].
  final watches = <RegisteredWork>[];

  /// The names and tags of what was cancelled.
  final cancelled = <String>[];

  /// What [isScheduledByUniqueName] says yes to.
  final scheduled = <String>{};

  /// Runs before a job or its watch is taken; throws to refuse it.
  Future<void> Function()? onRegister;

  @override
  Future<void> registerOneOffTask(
    String uniqueName,
    String taskName, {
    Map<String, dynamic>? inputData,
    Duration? initialDelay,
    Constraints? constraints,
    ExistingWorkPolicy? existingWorkPolicy,
    BackoffPolicy? backoffPolicy,
    Duration? backoffPolicyDelay,
    String? tag,
    OutOfQuotaPolicy? outOfQuotaPolicy,
  }) async {
    final work = (
      name: uniqueName,
      task: taskName,
      input: inputData!,
      tag: tag,
      policy: existingWorkPolicy,
      network: constraints?.networkType,
      delay: initialDelay,
    );
    if (onRegister case final before?) await before();
    (taskName == jobWatchTaskName ? watches : registered).add(work);
  }

  @override
  Future<void> cancelByUniqueName(String uniqueName) async =>
      cancelled.add(uniqueName);

  @override
  Future<void> cancelByTag(String tag) async => cancelled.add(tag);

  @override
  Future<bool> isScheduledByUniqueName(String uniqueName) async {
    return scheduled.contains(uniqueName);
  }
}
