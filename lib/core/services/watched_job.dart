import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui' show IsolateNameServer;

import 'package:workmanager/workmanager.dart';

import '../platform/network_status.dart';

/// WorkManager task name of the job that watches a [WatchedJob].
const jobWatchTaskName = 'mekuru.job_watch';

/// Android: a long WorkManager job that goes on when Mekuru is swiped away.
///
/// The swipe kills the process, and the run in it. Then one of two things
/// happens (seen on Android 14 and 16, with WorkManager 2.10.2):
///
///  * Android starts the process and the job again at once. WorkManager
///    registers the same work anew at that moment, and takes the end of the
///    run it stopped for the end of the new one: it tells Android that the
///    job is over. The work goes on without one, and after ten seconds
///    Android freezes the process. So a run in another process than registered
///    it registers the work again ([run]): as new work, with a job of its own.
///  * Android keeps the job, ready to run, and doesn't look at it again. So
///    while a run goes on, a second job, the watch, is always due in
///    [_watchAfter]. The run puts it off for as long as it goes on. When it
///    does come, it registers the work again ([resume]).
///
/// WorkManager hands Android at most twenty jobs at a time, watches included.
/// With more than ten runs under way, some have no watch there. One that comes
/// is enough: once the process runs, WorkManager brings back all the others.
///
/// While the process lives, WorkManager starts a run itself, before Android
/// does. In the background, or with the phone asleep, Mekuru has a network only
/// while Android runs a job of it. So a run without one waits, and leaves the
/// job that Android has alone. When Android starts that, WorkManager takes the
/// run that waits for it. The one download that is made in Kotlin follows the
/// same rule (`awaitNetwork` in `WatchedWorker.kt`).
class WatchedJob {
  const WatchedJob({
    required this.name,
    required this.task,
    required this.input,
    required this.tag,
    required this.backoffPolicy,
    this.network = NetworkType.connected,
  }) : _registeredBy = null,
       _hadPause = false;

  WatchedJob._read(this.input, Map<String, dynamic> rest)
    : name = rest['name'] as String,
      task = rest['task'] as String,
      tag = rest['tag'] as String,
      backoffPolicy = BackoffPolicy.values.byName(rest['backoff'] as String),
      network = NetworkType.values.byName(rest['network'] as String),
      _registeredBy = rest['pid'] as int,
      _hadPause = rest['paused'] == true;

  /// The job that [input] is of, or that it watches: what a run was given.
  /// Null for a job that isn't watched, or that an older Mekuru registered.
  static WatchedJob? of(Map<String, dynamic> input) => switch (input[_key]) {
    final String rest => WatchedJob._read(
      {...input}..remove(_key),
      jsonDecode(rest) as Map<String, dynamic>,
    ),
    _ => null,
  };

  /// Its WorkManager unique work name.
  final String name;

  /// Its WorkManager task name.
  final String task;
  final Map<String, dynamic> input;

  /// Of the watch as well: who cancels the job by its tag cancels both.
  final String tag;
  final BackoffPolicy backoffPolicy;

  /// What it waits for: any, or Wi-Fi ([NetworkType.unmetered]).
  final NetworkType network;

  /// The process that registered it, in one that was read.
  final int? _registeredBy;

  /// Whether it was registered to run after a while, in one that was read.
  final bool _hadPause;

  static const _watchAfter = Duration(seconds: 45);
  static const _putOffEvery = Duration(seconds: 15);
  static const _lookForNetworkEvery = Duration(seconds: 2);

  /// How often a run looks for a network before it is registered again: for
  /// eight minutes, not counting those in which the phone sleeps or Android has
  /// Mekuru frozen.
  ///
  /// Not longer: with many jobs Android may have been handed none for the run,
  /// and WorkManager hands it none while that goes on. And one that sits in
  /// Android's job without a network keeps the phone awake.
  ///
  /// Not sooner: Android can hold a ready job back for half an hour, counted
  /// from its registration, when the app was not used today. That eight minutes
  /// don't start this count again and again relies on Android, which freezes
  /// Mekuru within ten minutes of its being left.
  static const _looksForNetwork = 240;

  /// The pause of a run that has just lost its network. Once, Android started
  /// the job of the next run a tenth of a second after Doze had taken the
  /// network away, and it sat there without one for all of [_looksForNetwork].
  /// Doze seems to take that away a little before it counts for jobs. Ten
  /// seconds should be far more than that, and are not long when it was only
  /// the Wi-Fi that was gone for a moment.
  static const _untilDozeCounts = Duration(seconds: 10);

  /// Where a job's input has the rest of this.
  static const _key = 'watchedJob';

  String get _watchName => 'watch_$name';

  Map<String, dynamic> _inputFor({required bool hasPause}) => {
    ...input,
    _key: jsonEncode({
      'name': name,
      'task': task,
      'tag': tag,
      'backoff': backoffPolicy.name,
      'network': network.name,
      'pid': pid,
      'paused': hasPause,
    }),
  };

  /// Registers the job, to run [after] a while or at once. It has no watch
  /// before it runs: it can be meant to wait, and a watch would end that.
  Future<void> register(ExistingWorkPolicy policy, {Duration? after}) =>
      Workmanager().registerOneOffTask(
        name,
        task,
        inputData: _inputFor(hasPause: after != null),
        tag: tag,
        initialDelay: after,
        constraints: Constraints(networkType: network),
        backoffPolicy: backoffPolicy,
        backoffPolicyDelay: const Duration(seconds: 30),
        existingWorkPolicy: policy,
      );

  /// Has the watch come in [_watchAfter] from now.
  void _watch(ExistingWorkPolicy policy) => Workmanager()
      .registerOneOffTask(
        _watchName,
        jobWatchTaskName,
        inputData: _inputFor(hasPause: false),
        tag: tag,
        initialDelay: _watchAfter,
        existingWorkPolicy: policy,
      )
      .ignore();

  /// In the job: does [work], or leaves it to a new run that Android knows of.
  ///
  /// It begins once there is a network. Work that isn't over is repeated by
  /// WorkManager, whose pause grows for as long as this process lives. When the
  /// network is gone, the next run comes after [_untilDozeCounts] instead.
  /// [wait] is what goes by between two looks for it.
  Future<bool> run(
    Future<bool> Function() work, {
    Future<void> Function(Duration time) wait = Future<void>.delayed,
  }) async {
    // After a pause Android can be late by three quarters of it. A job without
    // one it starts as soon as it may.
    if (_registeredBy != pid || _hadPause && !await isConnected()) {
      try {
        // Ends this run. Should it not, the work is to be tried again.
        await register(ExistingWorkPolicy.replace);
        return false;
      } catch (_) {
        // Better a run without a job than none.
      }
    }
    final asked = ReceivePort()
      ..listen((answer) => (answer as SendPort).send(null));
    IsolateNameServer.removePortNameMapping(name);
    IsolateNameServer.registerPortWithName(asked.sendPort, name);
    Duration? after;
    try {
      if (await _untilConnected(wait)) {
        if (await _whileWatched(work)) return true;
        // The pause that WorkManager makes is not meant for a lost network.
        if (await isConnected()) return false;
        after = _untilDozeCounts;
      }
    } finally {
      asked.close();
      // A run that took the place of this one has the name now.
      if (IsolateNameServer.lookupPortByName(name) == asked.sendPort) {
        IsolateNameServer.removePortNameMapping(name);
      }
    }
    try {
      await register(ExistingWorkPolicy.replace, after: after);
    } catch (_) {
      // WorkManager repeats this run.
    }
    return false;
  }

  /// Waits until there is a network. False when there is none after
  /// [_looksForNetwork].
  static Future<bool> _untilConnected(
    Future<void> Function(Duration time) wait,
  ) async {
    for (var looks = 0; !await isConnected(); looks++) {
      if (looks == _looksForNetwork) return false;
      await wait(_lookForNetworkEvery);
    }
    return true;
  }

  Future<bool> _whileWatched(Future<bool> Function() work) async {
    // Behind the one there is: the watch may be what registered this run, and
    // still have something to do.
    _watch(ExistingWorkPolicy.append);
    final timer = Timer.periodic(
      _putOffEvery,
      (_) => _watch(ExistingWorkPolicy.replace),
    );
    try {
      return await work();
    } finally {
      timer.cancel();
      Workmanager().cancelByUniqueName(_watchName).ignore();
    }
  }

  /// In the watch: registers the work again, and then tells [onResumed]. False
  /// when it can't, so that WorkManager has the watch come once more.
  ///
  /// It is not needed while a run goes on, and the watch came all the same.
  /// WorkManager goes by the phone's clock, so when that is put forward, a
  /// watch can come as soon as another job is registered. Nor is it when the
  /// job's [network] isn't there: Android starts it itself when it is.
  Future<bool> resume({required Future<void> Function() onResumed}) async {
    try {
      if (await isGoingOn) return true;
      final hasNetwork = network == NetworkType.unmetered
          ? await isOnWifi()
          : await isConnected();
      if (!hasNetwork) return true;
      await register(ExistingWorkPolicy.replace);
    } catch (_) {
      return false;
    }
    await onResumed();
    return true;
  }

  /// Whether a run of the job goes on. Each is an isolate of its own, but they
  /// are all in Mekuru's one process. This takes five seconds when Android
  /// ended the last run: it is still listed, and says nothing.
  Future<bool> get isGoingOn async {
    final run = IsolateNameServer.lookupPortByName(name);
    if (run == null) return false;
    if (await _answers(run)) return true;
    // The next can have begun in these five seconds.
    final next = IsolateNameServer.lookupPortByName(name);
    return next != null && next != run && await _answers(next);
  }

  static Future<bool> _answers(SendPort run) {
    final answer = ReceivePort();
    run.send(answer.sendPort);
    return answer.first
        .then((_) => true)
        .timeout(const Duration(seconds: 5), onTimeout: () => false)
        .whenComplete(answer.close);
  }
}
