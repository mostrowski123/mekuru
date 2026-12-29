import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/services/background_work.dart';

import '../shared/end_background_work.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('test/background_work');
  late List<MethodCall> calls;
  late BackgroundWork work;

  setUp(() {
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return call.method == 'begin' ? true : null;
        });
    work = BackgroundWork.forTesting(channel);
  });

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test(
    'one system task covers every job, with their combined progress',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      work.start('download:a', BackgroundJobKind.download, onStopped: () {});
      work.start('ocr:1', BackgroundJobKind.scan, onStopped: () {});
      work.progress('download:a', 0.5);
      work.progress('ocr:1', 0.25);
      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(calls.where((c) => c.method == 'begin'), hasLength(1));
      final update = calls.lastWhere((c) => c.method == 'update');
      expect(update.arguments['total'], 2000);
      expect(update.arguments['completed'], 750);
      expect(update.arguments['subtitle'], '37%');

      work.finish('download:a');
      expect(calls.where((c) => c.method == 'end'), isEmpty);
      work.finish('ocr:1');
      expect(calls.last.method, 'end');
      expect(calls.last.arguments, true);
    },
  );

  test('the last progress reaches iOS before the task ends', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    work.start('dictionary:a', BackgroundJobKind.dictionary, onStopped: () {});
    work.progress('dictionary:a', 0.95);
    await Future<void>.delayed(const Duration(milliseconds: 600));

    // Inside the throttle window: only finish() can send it.
    work.progress('dictionary:a', 1.0);
    work.finish('dictionary:a');

    expect(calls.map((c) => c.method).toList().sublist(calls.length - 2), [
      'update',
      'end',
    ]);
    final update = calls[calls.length - 2];
    expect(update.arguments['completed'], update.arguments['total']);
  });

  test('dictionary downloads have their own words in the text', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    work.text =
        ({
          required int downloads,
          required int scans,
          required int dictionaries,
          required int wordAudio,
          required int percent,
        }) => (title: '$downloads/$scans/$dictionaries', subtitle: '');
    work.start('dictionary:a', BackgroundJobKind.dictionary, onStopped: () {});
    work.start('download:b', BackgroundJobKind.download, onStopped: () {});
    await Future<void>.delayed(const Duration(milliseconds: 600));

    expect(
      calls.lastWhere((c) => c.method == 'update').arguments['title'],
      '1/0/1',
    );
  });

  group('several downloads', () {
    /// What the Live Activity says: how many books and how much of them, in
    /// thousandths. Twice a second at most.
    Future<(String, int)> shown(WidgetTester tester) async {
      await tester.pump(const Duration(milliseconds: 500));
      final now = calls.lastWhere((c) => c.method == 'update').arguments;
      expect(now['subtitle'], '${now['completed'] * 100 ~/ now['total']}%');
      return (
        now['title'] as String,
        now['completed'] * 1000 ~/ now['total'] as int,
      );
    }

    void start(int book) =>
        work.start('$book', BackgroundJobKind.download, onStopped: () {});

    int begun() => calls.where((c) => c.method == 'begin').length;

    void iosTest(String what, Future<void> Function(WidgetTester) body) =>
        testWidgets(what, (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
          work.text =
              ({
                required int downloads,
                required int scans,
                required int dictionaries,
                required int wordAudio,
                required int percent,
              }) => (
                title: scans == 0
                    ? '$downloads books'
                    : '$downloads books, $scans scans',
                subtitle: '$percent%',
              );
          try {
            await body(tester);
          } finally {
            debugDefaultTargetPlatformOverride = null;
          }
        });

    iosTest('one after another: each brings it on, and none that ends has it '
        'fall back', (tester) async {
      for (var book = 0; book < 50; book++) {
        start(book);
      }
      var before = -1;
      for (var book = 0; book < 50; book++) {
        work.progress('$book', 0.5);
        expect(await shown(tester), ('50 books', book * 20 + 10));
        // Every third one fails there, or is stopped.
        if (book % 3 != 0) work.progress('$book', 1);
        final (_, half) = await shown(tester);
        expect(half, greaterThan(before));
        work.finish('$book');
        if (book == 49) break;
        final (_, after) = await shown(tester);
        expect(after, (book + 1) * 20);
        expect(after, greaterThanOrEqualTo(half));
        before = after;
      }
      expect(calls.last.method, 'end');
      expect(begun(), 1);
    });

    iosTest('one that joins later is one more, and one that is tried again is '
        'not', (tester) async {
      start(1);
      start(2);
      work.finish('1');
      expect(await shown(tester), ('2 books', 500));

      start(3);
      start(4);
      expect(await shown(tester), ('4 books', 250));

      work.finish('2');
      expect(await shown(tester), ('4 books', 500));
      start(2);
      expect(await shown(tester), ('4 books', 250));
      expect(begun(), 1);
      for (final book in [2, 3, 4]) {
        work.finish('$book');
      }
    });

    iosTest('that end beside a long scan are named no more, and the progress '
        'stays', (tester) async {
      work.start('ocr', BackgroundJobKind.scan, onStopped: () {});
      work.progress('ocr', 0.1);
      start(1);
      start(2);
      work.finish('1');
      expect(await shown(tester), ('2 books, 1 scans', 366));

      work.progress('2', 1);
      expect(await shown(tester), ('2 books, 1 scans', 700));
      work.finish('2');
      expect(await shown(tester), ('0 books, 1 scans', 700));
      work.finish('ocr');
    });

    for (final (what, ends) in [
      ('the last one has ended', () async => work.finish('2')),
      ('iOS has ended the task', () => endBackgroundWork(channel)),
    ]) {
      iosTest('once $what, the next begins at nothing', (tester) async {
        start(1);
        start(2);
        work.finish('1');
        expect(await shown(tester), ('2 books', 500));
        await ends();

        start(3);
        expect(await shown(tester), ('1 books', 0));
        expect(begun(), 2);
        work.finish('3');
      });
    }
  });

  test('when iOS ends the task, every job is stopped', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final stopped = <String>[];
    work.start(
      'download:a',
      BackgroundJobKind.download,
      onStopped: () => stopped.add('a'),
    );
    work.start(
      'ocr:1',
      BackgroundJobKind.scan,
      onStopped: () => stopped.add('1'),
    );

    await endBackgroundWork(channel);

    expect(stopped, unorderedEquals(['a', '1']));
    expect(work.isRunning('download:a'), isFalse);
    // New work opens a new task.
    work.start('download:b', BackgroundJobKind.download, onStopped: () {});
    expect(calls.where((c) => c.method == 'begin'), hasLength(2));
  });

  group('when iOS refuses to keep Mekuru running', () {
    late List<Completer<bool>> answers;
    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      answers = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            if (call.method != 'begin') return null;
            answers.add(Completer());
            return answers.last.future;
          });
    });

    void start(String id) =>
        work.start(id, BackgroundJobKind.download, onStopped: () {});
    tearDown(() {
      for (final id in ['a', 'b', 'c']) {
        work.finish('download:$id');
      }
    });

    test('the next work has it asked again', () async {
      start('download:a');
      await pumpEventQueue();
      answers.single.complete(false);
      await pumpEventQueue();
      expect(work.isRunning('download:a'), isTrue);

      start('download:b');
      await pumpEventQueue();
      answers.last.complete(true);
      await pumpEventQueue();
      expect(answers, hasLength(2));
      // That covers all there is.
      start('download:c');
      await pumpEventQueue();
      expect(answers, hasLength(2));
    });

    test('what ended until then is no part of the next task', () async {
      start('download:a');
      start('download:b');
      answers.single.complete(false);
      await pumpEventQueue();
      work.finish('download:a');
      start('download:c');
      answers.last.complete(true);
      await Future<void>.delayed(const Duration(milliseconds: 600));

      final update = calls.lastWhere((c) => c.method == 'update').arguments;
      expect((update['completed'], update['total']), (0, 2000));
      work.finish('download:c');
    });

    test('an answer that comes late is not taken for the last one', () async {
      start('download:a');
      await pumpEventQueue();
      work.finish('download:a');
      start('download:b');
      await pumpEventQueue();
      answers.last.complete(true);
      answers.first.complete(false);
      await pumpEventQueue();

      start('download:c');
      await pumpEventQueue();
      expect(answers, hasLength(2));
    });
  });

  test('does nothing off iOS', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    work.start('download:a', BackgroundJobKind.download, onStopped: () {});
    work.progress('download:a', 0.5);
    work.finish('download:a');
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(calls, isEmpty);
  });
}
