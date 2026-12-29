import 'dart:isolate';
import 'dart:ui' show IsolateNameServer;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_manga_ocr/local_manga_ocr.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/core/services/watched_job.dart';
// ignore: depend_on_referenced_packages
import 'package:workmanager_platform_interface/workmanager_platform_interface.dart';

import '../../shared/fake_download_notifiers.dart' show mockWifiConnected;
import '../../shared/fake_workmanager.dart';
import '../../shared/gate.dart';

/// What makes a job go on when Mekuru is swiped away. That it does, only a
/// device shows: it is Android and WorkManager that lose it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeWorkmanager workmanager;

  setUp(() {
    WorkmanagerPlatform.instance = workmanager = FakeWorkmanager();
    mockWifiConnected(true);
  });

  const job = WatchedJob(
    name: 'job_1',
    task: 'work',
    input: {'root': '/r', 'connectionId': 1},
    tag: 'download',
    backoffPolicy: BackoffPolicy.linear,
  );

  /// The job as a run of it reads it, registered by this process or another.
  Future<WatchedJob> registered({
    bool elsewhere = false,
    Duration? after,
  }) async {
    await job.register(ExistingWorkPolicy.append, after: after);
    final input = workmanager.registered.single.input;
    workmanager.registered.clear();
    workmanager.watches.clear();
    return WatchedJob.of(elsewhere ? inputFromAnotherProcess(input) : input)!;
  }

  test('a job is registered without a watch, as it may be meant to '
      'wait', () async {
    await job.register(ExistingWorkPolicy.append);

    final registered = workmanager.registered.single;
    expect((registered.name, registered.task), ('job_1', 'work'));
    expect(registered.input, containsPair('root', '/r'));
    expect(registered.tag, 'download');
    expect(registered.policy, ExistingWorkPolicy.append);
    expect(registered.network, NetworkType.connected);
    expect(workmanager.watches, isEmpty);
  });

  test('its run sets a watch behind the one there is, under the tag of the '
      'job, and ends it with itself', () async {
    final watched = await registered();
    final working = Gate();
    final result = watched.run(() async {
      await working();
      return true;
    });
    await working.reached;

    final watch = workmanager.watches.single;
    expect((watch.task, watch.tag), (jobWatchTaskName, 'download'));
    expect(watch.name, isNot('job_1'));
    expect(watch.delay, const Duration(seconds: 45));
    // A watch that registered this run may still have something to do.
    expect(watch.policy, ExistingWorkPolicy.append);
    expect(workmanager.cancelled, isEmpty);
    expect(await job.isGoingOn, isTrue);

    working.open();
    expect(await result, isTrue);
    expect(workmanager.registered, isEmpty);
    expect(workmanager.cancelled, [watch.name]);
    expect(await job.isGoingOn, isFalse);
  });

  test('a run in another process than registered it registers the work again '
      'and does nothing itself', () async {
    final watched = await registered(elsewhere: true);
    var worked = false;

    // Not over: should the new run not come, WorkManager repeats this one.
    expect(await watched.run(() async => worked = true), isFalse);

    expect(worked, isFalse);
    final again = workmanager.registered.single;
    expect(again.policy, ExistingWorkPolicy.replace);
    expect((again.name, again.task), ('job_1', 'work'));
    expect(again.input, containsPair('connectionId', 1));
    expect(await WatchedJob.of(again.input)!.run(() async => true), isTrue);
  });

  test('a run that cannot be registered again does the work itself', () async {
    final watched = await registered(elsewhere: true);
    workmanager.onRegister = () async => throw StateError('refused');
    expect(await watched.run(() async => true), isTrue);
  });

  test('a job that an older Mekuru registered has no watch', () {
    expect(WatchedJob.of({'root': '/r', 'connectionId': 1}), null);
  });

  group('without a network', () {
    /// A run of [watched] that has begun to wait, and whether it did its work.
    Future<({Future<bool> over, bool Function() worked})> waiting(
      WatchedJob watched,
    ) async {
      mockWifiConnected(false, offline: true);
      var worked = false;
      final over = watched.run(() async => worked = true);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(worked, isFalse);
      return (over: over, worked: () => worked);
    }

    test(
      'a run waits for one before it begins, and takes nothing away from the '
      'job that Android has',
      () async {
        final run = await waiting(await registered());

        expect(workmanager.registered, isEmpty);
        expect(workmanager.cancelled, isEmpty);
        // It would wake the phone for nothing.
        expect(workmanager.watches, isEmpty);

        mockWifiConnected(true);
        expect(await run.over, isTrue);
        expect(run.worked(), isTrue);
        expect(workmanager.registered, isEmpty);
      },
    );

    test('a watch that comes while a run waits leaves it alone', () async {
      await job.register(ExistingWorkPolicy.append);
      final watched = workmanager.registered.single;
      final run = await waiting(WatchedJob.of(watched.input)!);
      // The network comes back, and the run is yet to see it.
      mockWifiConnected(true);

      expect(await runWatchOf(watched), isTrue);

      expect(workmanager.registered, [watched]);
      expect(await run.over, isTrue);
    });

    // WorkManager hands Android twenty jobs at a time, and none of a run that
    // goes on.
    test(
      'a run that has waited for minutes is registered again, as Android may '
      'have no job of it',
      () async {
        final watched = await registered();
        mockWifiConnected(false, offline: true);
        var waited = Duration.zero;

        final isOver = await watched.run(
          () async => fail('It works without a network'),
          wait: (time) async => waited += time,
        );

        expect(isOver, isFalse);
        expect(waited, const Duration(minutes: 8));
        final again = workmanager.registered.single;
        expect(again.name, 'job_1');
        expect(again.policy, ExistingWorkPolicy.replace);
        expect(again.delay, isNull);
      },
    );

    test('a run after a pause is registered again without one, for which '
        'Android would be late', () async {
      final paused = await registered(after: const Duration(minutes: 2));
      mockWifiConnected(false, offline: true);

      expect(
        await paused.run(() async => fail('It works without a network')),
        isFalse,
      );

      final again = workmanager.registered.single;
      expect(again.policy, ExistingWorkPolicy.replace);
      expect(again.delay, isNull);
      workmanager.registered.clear();
      // That one waits.
      final run = await waiting(WatchedJob.of(again.input)!);
      expect(workmanager.registered, isEmpty);
      mockWifiConnected(true);
      expect(await run.over, isTrue);
    });

    test('a run after a pause that has one goes on', () async {
      final paused = await registered(after: const Duration(minutes: 2));

      expect(await paused.run(() async => true), isTrue);

      expect(workmanager.registered, isEmpty);
    });

    test(
      'work that lost it is registered again, after a short pause',
      () async {
        final watched = await registered();

        final isOver = await watched.run(() async {
          mockWifiConnected(false, offline: true);
          return false;
        });

        expect(isOver, isFalse);
        final again = workmanager.registered.single;
        expect(again.policy, ExistingWorkPolicy.replace);
        expect(again.delay, const Duration(seconds: 10));
      },
    );

    test('that nobody can tell of, a run begins, and WorkManager repeats '
        'it', () async {
      final watched = await registered();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            LocalMangaOcr.channel,
            (_) async => throw PlatformException(code: 'broken'),
          );
      var runs = 0;

      final isOver = await watched.run(() async {
        runs++;
        return false;
      });

      expect(isOver, isFalse);
      expect(runs, 1);
      expect(workmanager.registered, isEmpty);
    });
  });

  group('a watch that comes', () {
    /// The job it is of. A run of that left it, and nothing else.
    late RegisteredWork watched;

    /// What it logs, and how many jobs were registered by then.
    final logged = <String>[];
    setUp(() async {
      await job.register(ExistingWorkPolicy.append);
      watched = workmanager.registered.single;
      workmanager.registered.clear();
      logged.clear();
      usageLogSinkOverride = (event, attributes, {required isWarning}) =>
          logged.add(
            '$event ${attributes.map((k, v) => MapEntry(k, v.value))}, '
            '${workmanager.registered.length} registered',
          );
    });
    tearDown(() => usageLogSinkOverride = null);

    test('registers the work again, without a watch, and then says '
        'so', () async {
      expect(await runWatchOf(watched), isTrue);

      final again = workmanager.registered.single;
      expect((again.name, again.task), ('job_1', 'work'));
      expect(again.policy, ExistingWorkPolicy.replace);
      expect(again.input, containsPair('connectionId', 1));
      expect(workmanager.watches, isEmpty);
      expect(logged, ['job.resumed_by_watch {task: work}, 1 registered']);
    });

    test('leaves a run alone that goes on', () async {
      final working = Gate();
      final result = WatchedJob.of(watched.input)!.run(() async {
        await working();
        return true;
      });
      await working.reached;

      expect(await runWatchOf(watched), isTrue);

      expect(workmanager.registered, isEmpty);
      expect(logged, isEmpty);
      working.open();
      await result;
    });

    test('is not kept from it by a run that Android ended, which is still '
        'listed', () async {
      final ended = ReceivePort()..close();
      IsolateNameServer.registerPortWithName(ended.sendPort, 'job_1');
      addTearDown(() => IsolateNameServer.removePortNameMapping('job_1'));

      expect(await runWatchOf(watched), isTrue);

      expect(workmanager.registered, hasLength(1));
    });

    test('leaves a run alone that begins while it waits for an answer of one '
        'that Android ended', () async {
      final ended = ReceivePort()..close();
      IsolateNameServer.registerPortWithName(ended.sendPort, 'job_1');
      final coming = runWatchOf(watched);
      await Future<void>.delayed(const Duration(seconds: 1));
      final working = Gate();
      final result = WatchedJob.of(watched.input)!.run(() async {
        await working();
        return true;
      });
      await working.reached;

      expect(await coming, isTrue);

      expect(workmanager.registered, isEmpty);
      expect(logged, isEmpty);
      working.open();
      await result;
    });

    test('does nothing without a network, which the job itself waits '
        'for', () async {
      mockWifiConnected(false, offline: true);

      expect(await runWatchOf(watched), isTrue);

      expect(workmanager.registered, isEmpty);
      expect(logged, isEmpty);
    });

    test('does nothing off Wi-Fi when the job waits for that', () async {
      const onWifi = WatchedJob(
        name: 'model',
        task: 'model',
        input: {},
        tag: 'model',
        backoffPolicy: BackoffPolicy.linear,
        network: NetworkType.unmetered,
      );
      await onWifi.register(ExistingWorkPolicy.keep);
      final registered = workmanager.registered.single;
      expect(registered.network, NetworkType.unmetered);
      workmanager.registered.clear();
      mockWifiConnected(false);

      expect(await runWatchOf(registered), isTrue);
      expect(workmanager.registered, isEmpty);

      mockWifiConnected(true);
      expect(await runWatchOf(registered), isTrue);
      expect(workmanager.registered.single.network, NetworkType.unmetered);
    });

    test('comes once more when the work could not be registered', () async {
      workmanager.onRegister = () async => throw StateError('refused');

      expect(await runWatchOf(watched), isFalse);
      expect(logged, isEmpty);
    });
  });
}
