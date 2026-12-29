import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/manga/data/services/ocr_background_worker.dart';
import 'package:mekuru/features/sync/data/services/server_download_work.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:workmanager_platform_interface/workmanager_platform_interface.dart';

import '../../shared/fake_download_notifiers.dart' show mockWifiConnected;
import '../../shared/fake_workmanager.dart';
import '../../shared/gate.dart';
import '../../shared/loopback_http.dart';
import 'server_downloads_app.dart';

/// The jobs of books from a server together with their watches, run as Android
/// runs them.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the job of a book brings it, and ends its watch', (
    tester,
  ) async {
    await inApp(tester, () async {
      await downloadBook();

      final job = workmanager.registered.single;
      // An update finds the jobs of the version before by this name.
      expect(job.name, 'server_download_b1');
      expect(
        (job.tag, job.network),
        (serverDownloadWorkTag, NetworkType.connected),
      );
      expect(await runWork(job), isTrue);

      expect(workmanager.cancelled, [workmanager.watches.single.name]);
      expect(workmanager.registered, hasLength(1));
      await until(() => waiting().isEmpty);
      expect(await linkedTitles(), [bookTitle]);
    });
  });

  testWidgets('a book goes on in a job of its own after a swipe', (
    tester,
  ) async {
    await inApp(tester, () async {
      await downloadBook();
      final job = workmanager.registered.single;

      // Android starts Mekuru and the job again.
      expect(
        await runWorkerTask(job.task, inputFromAnotherProcess(job.input)),
        isFalse,
      );
      expect(asked, 0);

      final again = workmanager.registered.last;
      expect(
        (again.name, again.policy),
        (job.name, ExistingWorkPolicy.replace),
      );
      expect(await runWork(again), isTrue);
      await until(() => waiting().isEmpty);
      expect(await linkedTitles(), [bookTitle]);
    });
  });

  testWidgets('a book whose phone loses its network is fetched by the next '
      'run, as soon as there is one again', (tester) async {
    await inApp(tester, () async {
      mockWifiConnected(true);
      await downloadBook();
      final book = answer;
      answer = (request) async {
        mockWifiConnected(false, offline: true);
        await dropConnection(request.response);
      };

      expect(await runWork(workmanager.registered.single), isFalse);

      final paused = workmanager.registered.last;
      expect(paused.policy, ExistingWorkPolicy.replace);
      expect(paused.delay, const Duration(seconds: 10));
      answer = book;
      expect(await runWork(paused), isFalse);
      final next = workmanager.registered.last;
      expect(next.delay, isNull);
      final before = asked;
      final over = runWork(next);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(asked, before);

      mockWifiConnected(true);
      expect(await over, isTrue);
      await until(() => waiting().isEmpty);
      expect(await linkedTitles(), [bookTitle]);
    });
  });

  // A run can put its watch off once more when it has just been cancelled.
  testWidgets('a watch that comes after a restore ended the download brings it '
      'not back and asks no server', (tester) async {
    await inApp(tester, () async {
      await downloadBook();
      final job = workmanager.registered.single;
      await deleteServerDownloadJobDirs(downloads().path);

      expect(await runWatchOf(job), isTrue);
      expect(await runWork(workmanager.registered.last), isTrue);

      expect(asked, 0);
      expect(downloads().listSync(), isEmpty);
      expect(workmanager.registered, hasLength(2));
    });
  });

  testWidgets('a watch that comes while a book is being fetched leaves its '
      'connection open, as the server may only have the whole', (tester) async {
    await inApp(tester, () async {
      final book = Gate();
      final whole = answer;
      answer = (request) async {
        await book();
        await whole(request);
      };
      await downloadBook();
      final fetching = runWork(workmanager.registered.single);
      await book.reached;

      expect(await runWork(workmanager.watches.last), isTrue);

      expect(workmanager.registered, hasLength(1));
      book.open();
      expect(await fetching, isTrue);
      expect(asked, 1);
      await until(() => waiting().isEmpty);
      expect(await linkedTitles(), [bookTitle]);
    });
  });

  test('a job that 1.86.2 registered goes on after the update, as it '
      'did', () async {
    HttpOverrides.global = null;
    WorkmanagerPlatform.instance = workmanager = FakeWorkmanager();
    final dir = Directory.systemTemp.createTempSync('server_download_');
    final server = await bindLoopback(serve([1, 2, 3]));
    addTearDown(() async {
      await server.close(force: true);
      dir.deleteSync(recursive: true);
    });

    expect(
      await runWorkerTask('mekuru.server_download', {
        'dir': dir.path,
        'fileName': 'book.cbz',
        'url': 'http://127.0.0.1:${server.port}/file',
        'headers': '{"X-API-Key":"k"}',
        'baseUrl': 'http://127.0.0.1:${server.port}',
        'allowSelfSigned': false,
      }),
      isTrue,
    );

    expect(File(p.join(dir.path, 'book.cbz')).readAsBytesSync(), [1, 2, 3]);
    expect(workmanager.watches, isEmpty);
    expect(workmanager.registered, isEmpty);
  });
}
