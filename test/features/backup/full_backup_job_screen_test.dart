import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/platform/full_backup_job_api.dart';
import 'package:mekuru/features/backup/presentation/providers/full_backup_job_provider.dart';
import 'package:mekuru/features/backup/presentation/screens/full_backup_job_screen.dart';
import 'package:mekuru/l10n/generated/app_localizations_en.dart';
import 'package:mekuru/l10n/generated/app_localizations_ja.dart';
import 'package:mekuru/shared/utils/format_bytes.dart';

import '../../test_app.dart';
import 'fake_full_backup_job_api.dart';

/// The job page is the only thing reachable while a job exists: it covers
/// the app, shows progress, offers a guarded cancel, and shows the outcome
/// until acknowledged.
void main() {
  final l10n = AppLocalizationsEn();
  late FakeFullBackupJobApi api;
  late int exitCalls;

  setUp(() {
    api = FakeFullBackupJobApi();
    exitCalls = 0;
  });

  /// Lets the notifier see the job disappear so no poll timer is pending.
  Future<void> settle(WidgetTester tester, ProviderContainer container) async {
    api.current = FullBackupJobStatus.none;
    await container.read(fullBackupJobProvider.notifier).refresh();
    await tester.pump();
  }

  Future<ProviderContainer> pumpGate(
    WidgetTester tester, {
    required FullBackupJobStatus status,
    Locale? locale,
  }) async {
    api.current = status;
    final container = ProviderContainer(
      overrides: [
        fullBackupJobApiProvider.overrideWithValue(api),
        appExitProvider.overrideWithValue(() async => exitCalls++),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildLocalizedTestApp(
          locale: locale,
          home: const FullBackupJobGate(
            child: Scaffold(body: Center(child: Text('the app'))),
          ),
        ),
      ),
    );
    await container.read(fullBackupJobProvider.notifier).refresh();
    await tester.pump();
    return container;
  }

  testWidgets('a job found at cold start keeps the app unbuilt until Done', (
    tester,
  ) async {
    api.current = const FullBackupJobStatus(
      lifecycle: FullBackupJobLifecycle.done,
      bytes: 10,
    );
    api.result = api.current;
    final container = ProviderContainer(
      overrides: [
        fullBackupJobApiProvider.overrideWithValue(api),
        initialFullBackupJobPendingProvider.overrideWithValue(true),
        appExitProvider.overrideWithValue(() async => exitCalls++),
      ],
    );
    addTearDown(container.dispose);
    var appBuilds = 0;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: buildLocalizedTestApp(
          home: FullBackupJobGate(
            child: Builder(
              builder: (_) {
                appBuilds++;
                return const Scaffold(body: Text('the app'));
              },
            ),
          ),
        ),
      ),
    );
    expect(find.byType(FullBackupJobScreen), findsOneWidget);
    expect(appBuilds, 0);

    await container.read(fullBackupJobProvider.notifier).refresh();
    await tester.pump();
    await tester.tap(find.text(l10n.backupFullJobDone));
    await tester.pump();
    await tester.pump();
    expect(find.text('the app').hitTestable(), findsOneWidget);
    expect(appBuilds, 1);
  });

  testWidgets('idle: the app shows and the page does not', (tester) async {
    await pumpGate(tester, status: FullBackupJobStatus.none);
    expect(find.text('the app').hitTestable(), findsOneWidget);
    expect(find.byType(FullBackupJobScreen), findsNothing);
  });

  testWidgets('running: covers the app with phase, progress and a hint', (
    tester,
  ) async {
    final container = await pumpGate(
      tester,
      status: const FullBackupJobStatus(
        lifecycle: FullBackupJobLifecycle.running,
        phase: 'writing',
        done: 50 * 1024 * 1024,
        total: 100 * 1024 * 1024,
      ),
    );

    expect(find.text('the app').hitTestable(), findsNothing);
    expect(find.text(l10n.backupFullJobExportTitle), findsOneWidget);
    expect(find.text(l10n.backupFullJobPhaseWriting), findsOneWidget);
    expect(find.text(l10n.backupFullJobBackgroundHint), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, closeTo(0.5, 0.001));
    expect(
      find.text(
        l10n.backupFullProgressBytes(
          done: formatBytes(50 * 1024 * 1024),
          total: formatBytes(100 * 1024 * 1024),
        ),
      ),
      findsOneWidget,
    );
    await settle(tester, container);
  });

  testWidgets('cancel asks first, then forwards to the service', (
    tester,
  ) async {
    final container = await pumpGate(
      tester,
      status: const FullBackupJobStatus(
        lifecycle: FullBackupJobLifecycle.running,
        kind: FullBackupJobKind.restore,
        phase: 'extracting',
        done: 1,
        total: 4,
      ),
    );
    expect(find.text(l10n.backupFullJobRestoreTitle), findsOneWidget);

    await tester.tap(find.text(l10n.commonCancel));
    await tester.pump();
    expect(find.text(l10n.backupFullJobCancelConfirmRestore), findsOneWidget);
    expect(api.calls, isNot(contains('cancel')));

    await tester.tap(find.text(l10n.backupFullJobKeepGoing));
    await tester.pump();
    expect(find.text(l10n.backupFullJobCancelConfirmRestore), findsNothing);

    await tester.tap(find.text(l10n.commonCancel));
    await tester.pump();
    api.current = const FullBackupJobStatus(
      lifecycle: FullBackupJobLifecycle.cancelled,
      kind: FullBackupJobKind.restore,
    );
    await tester.tap(find.text(l10n.backupFullJobStop));
    await tester.pump();
    await tester.pump();
    expect(api.calls, contains('cancel'));
    expect(find.text(l10n.backupFullCancelled), findsOneWidget);
    await settle(tester, container);
  });

  testWidgets('a paused job says it will go on, in Japanese, not what '
      'stopped it', (tester) async {
    final container = await pumpGate(
      tester,
      locale: const Locale('ja'),
      status: const FullBackupJobStatus(
        lifecycle: FullBackupJobLifecycle.paused,
        error: 'IOException',
      ),
    );
    expect(
      find.text('完全バックアップが途中で止まりました。Mekuruをもう一度開くと再試行します。'),
      findsOneWidget,
    );
    expect(find.textContaining('IOException'), findsNothing);
    await settle(tester, container);
  });

  group('a failure says what did not happen, in Japanese, never the code', () {
    final ja = AppLocalizationsJa();
    const export = FullBackupJobKind.export;
    const restore = FullBackupJobKind.restore;
    const folder = '選んだフォルダにMekuruが書き込めなくなりました。もう一度バックアップを始めて、フォルダを選んでください。';
    const storage = 'この端末でファイルを読み書きできませんでした。空き容量が足りていることを確かめてから、もう一度お試しください。';
    const stuck = '何度も止まって先に進まなかったため、Mekuruが終了しました。もう一度お試しください。';
    // The Android service's codes (FullBackupJobRunner, SafJobIo, JobStore)
    // and the iOS job's (DartFullBackupJob).
    final cases = <(FullBackupJobKind, String, String)>[
      (export, 'target_unavailable', folder),
      (export, 'create_failed', folder),
      (export, 'open_failed', folder),
      // A SecurityException while writing: the folder's access was taken.
      (export, 'unsafe_archive', folder),
      (
        export,
        'partial_missing',
        '作成中のバックアップファイルが移動または削除されました。もう一度バックアップを始めて、終わるまでファイルをそのままにしてください。',
      ),
      (export, 'write_failed', storage),
      (export, 'io_error', storage),
      (restore, 'io_error', storage),
      (
        restore,
        'source_missing',
        'バックアップファイルを開けなくなりました。選んだ場所にまだあるか確かめてから、もう一度復元を始めてください。',
      ),
      (restore, 'corrupt_archive', ja.backupFullIncomplete),
      (restore, 'unsafe_archive', ja.backupFullInvalid),
      (export, 'crash_loop', stuck),
      (restore, 'crash_loop', stuck),
      (export, 'bad_job', '完全バックアップが途中で止まりました。'),
      (restore, 'bad_job', '完全復元が途中で止まりました。'),
      (export, 'a_code_from_a_newer_version', '完全バックアップが途中で止まりました。'),
    ];
    for (final (kind, code, words) in cases) {
      testWidgets('${kind.name} $code', (tester) async {
        await pumpGate(
          tester,
          locale: const Locale('ja'),
          status: FullBackupJobStatus(
            lifecycle: FullBackupJobLifecycle.failed,
            kind: kind,
            error: code,
          ),
        );
        expect(find.text(words), findsOneWidget);
        expect(find.textContaining(code), findsNothing);
      });
    }

    test('the launch after a restore that could not be applied says why, '
        'and that nothing was lost', () {
      expect(
        fullRestoreBootFailure(ja, 'incomplete_staging'),
        '復元のためにコピーしたファイルの一部が見つかりませんでした。もう一度バックアップから復元してください。'
        '以前のデータはそのまま残っています。',
      );
      // StagedFullRestore records the runtime type of anything else.
      expect(
        fullRestoreBootFailure(ja, 'PathNotFoundException'),
        '完全復元が途中で止まりました。以前のデータはそのまま残っています。',
      );
    });
  });

  group('the title says where the job is, in Japanese', () {
    final ja = AppLocalizationsJa();

    Future<void> pumpJa(WidgetTester tester, FullBackupJobStatus status) =>
        pumpGate(tester, status: status, locale: const Locale('ja'));

    testWidgets('a written backup is finished, not backing up', (tester) async {
      await pumpJa(
        tester,
        const FullBackupJobStatus(
          lifecycle: FullBackupJobLifecycle.done,
          bytes: 2048,
        ),
      );
      expect(find.text(ja.backupFullJobExportDoneTitle), findsOneWidget);
      expect(find.text(ja.backupFullJobExportTitle), findsNothing);
    });

    testWidgets('an unpacked restore is ready, not restoring', (tester) async {
      await pumpJa(
        tester,
        const FullBackupJobStatus(
          lifecycle: FullBackupJobLifecycle.done,
          kind: FullBackupJobKind.restore,
        ),
      );
      expect(find.text(ja.backupFullJobRestoreDoneTitle), findsOneWidget);
      expect(find.text(ja.backupFullJobRestoreTitle), findsNothing);
    });

    for (final lifecycle in [
      FullBackupJobLifecycle.failed,
      FullBackupJobLifecycle.cancelled,
    ]) {
      for (final kind in FullBackupJobKind.values) {
        testWidgets('a ${kind.name} that ended ${lifecycle.name} is no longer '
            'under way', (tester) async {
          await pumpJa(
            tester,
            FullBackupJobStatus(lifecycle: lifecycle, kind: kind),
          );
          expect(find.text(ja.backupFullSectionTitle), findsOneWidget);
          expect(find.text(ja.backupFullJobExportTitle), findsNothing);
          expect(find.text(ja.backupFullJobRestoreTitle), findsNothing);
        });
      }
    }
  });

  testWidgets('a finished export shows the size and Done reveals the app', (
    tester,
  ) async {
    await pumpGate(
      tester,
      status: const FullBackupJobStatus(
        lifecycle: FullBackupJobLifecycle.done,
        bytes: 2048,
        skippedFiles: 2,
        renamed: false,
      ),
    );
    expect(
      find.text(l10n.backupFullExported(size: formatBytes(2048))),
      findsOneWidget,
    );
    expect(
      find.text(l10n.backupFullExportedWithSkipped(count: 2)),
      findsOneWidget,
    );
    expect(find.text(l10n.backupFullJobRenameFailed), findsOneWidget);

    api.current = FullBackupJobStatus.none;
    await tester.tap(find.text(l10n.backupFullJobDone));
    await tester.pump();
    await tester.pump();
    expect(api.calls, contains('consumeResult'));
    expect(find.text('the app').hitTestable(), findsOneWidget);
  });

  testWidgets('a finished restore offers to close Mekuru', (tester) async {
    await pumpGate(
      tester,
      status: const FullBackupJobStatus(
        lifecycle: FullBackupJobLifecycle.done,
        kind: FullBackupJobKind.restore,
      ),
    );
    expect(find.text(l10n.backupFullRestartTitle), findsOneWidget);
    expect(find.text(l10n.backupFullRestartBody), findsOneWidget);
    expect(exitCalls, 0);

    await tester.tap(find.text(l10n.backupFullRestartButton));
    await tester.pump();
    expect(exitCalls, 1);
  });

  testWidgets('on iOS a finished restore offers to reload, not to close', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await pumpGate(
        tester,
        status: const FullBackupJobStatus(
          lifecycle: FullBackupJobLifecycle.done,
          kind: FullBackupJobKind.restore,
        ),
      );
      expect(find.text(l10n.backupFullReloadTitle), findsOneWidget);
      expect(find.text(l10n.backupFullReloadBody), findsOneWidget);
      expect(find.text(l10n.backupFullRestartButton), findsNothing);

      await tester.tap(find.text(l10n.backupFullReloadButton));
      await tester.pump();
      expect(exitCalls, 1);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('on iOS the hint says to keep Mekuru open, not notifications', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      final container = await pumpGate(
        tester,
        status: FullBackupJobStatus.none,
      );
      container
          .read(fullBackupJobProvider.notifier)
          .markPreparing(FullBackupJobKind.export);
      await tester.pump();
      expect(find.text(l10n.backupFullJobBackgroundHintIos), findsOneWidget);
      expect(find.text(l10n.backupFullJobBackgroundHint), findsNothing);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('a failure says what went wrong and Close dismisses it', (
    tester,
  ) async {
    await pumpGate(
      tester,
      status: const FullBackupJobStatus(
        lifecycle: FullBackupJobLifecycle.failed,
        kind: FullBackupJobKind.restore,
        error: 'corrupt_archive',
      ),
    );
    expect(find.text(l10n.backupFullIncomplete), findsOneWidget);
    api.current = FullBackupJobStatus.none;
    await tester.tap(find.text(l10n.backupFullJobClose));
    await tester.pump();
    await tester.pump();
    expect(find.byType(FullBackupJobScreen), findsNothing);
  });

  group('an iOS export that is still inside the app', () {
    late Directory temp;
    late File zip;

    setUp(() {
      temp = Directory.systemTemp.createTempSync('unsaved_export_');
      zip = File('${temp.path}/mekuru-full-backup.zip')..writeAsStringSync('z');
    });
    tearDown(() => temp.deleteSync(recursive: true));

    FullBackupJobStatus done() => FullBackupJobStatus(
      lifecycle: FullBackupJobLifecycle.done,
      bytes: 2048,
      location: zip.path,
    );

    testWidgets('is not called saved, and is deleted only when confirmed', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final container = await pumpGate(tester, status: done());

      expect(find.text(l10n.backupFullNotSavedTitle), findsOneWidget);
      expect(
        find.text(l10n.backupFullNotSaved(size: formatBytes(2048))),
        findsOneWidget,
      );
      expect(find.textContaining('saved ('), findsNothing);
      expect(find.text(l10n.backupFullJobDone), findsNothing);

      await tester.tap(find.text(l10n.backupFullDiscardButton));
      await tester.pump();
      expect(find.text(l10n.backupFullDiscardConfirm), findsOneWidget);
      expect(zip.existsSync(), isTrue);

      await tester.tap(find.text(l10n.commonCancel));
      await tester.pump();
      expect(find.text(l10n.backupFullSaveButton), findsOneWidget);
      expect(zip.existsSync(), isTrue);

      await tester.tap(find.text(l10n.backupFullDiscardButton));
      await tester.pump();
      await tester.runAsync(() async {
        await tester.tap(find.text(l10n.commonDelete));
        // Not only until the file is gone: the rest of it would come after the
        // test, whose providers are gone then.
        while (container.read(fullBackupJobProvider).blocksApp) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
      });
      expect(zip.existsSync(), isFalse);
      await tester.pumpAndSettle();
      expect(find.text('the app').hitTestable(), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('is called saved once it has left the app', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final status = done();
      zip.deleteSync();
      await pumpGate(tester, status: status);
      expect(find.text(l10n.backupFullJobExportDoneTitle), findsOneWidget);
      expect(
        find.text(l10n.backupFullExported(size: formatBytes(2048))),
        findsOneWidget,
      );
      expect(find.text(l10n.backupFullJobDone), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });
  });
}
