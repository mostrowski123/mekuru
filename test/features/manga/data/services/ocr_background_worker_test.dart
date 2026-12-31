import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:local_manga_ocr/local_manga_ocr.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/data/services/ocr_background_worker.dart';
import 'package:mekuru/features/manga/data/services/ocr_failure.dart';
import 'package:mekuru/features/settings/data/services/ocr_server_config.dart'
    show ocrCustomServerSecretStore;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:workmanager_platform_interface/workmanager_platform_interface.dart';

import '../../../../shared/fake_path_provider.dart';
import '../../../../shared/fake_workmanager.dart';
import '../../../../shared/loopback_http.dart';
import '../../../../shared/pdf_builder.dart';
import '../../../../shared/self_signed_cert.dart';

void main() {
  late FakeWorkmanager workmanager;
  setUp(() => WorkmanagerPlatform.instance = workmanager = FakeWorkmanager());

  group('OcrProgress', () {
    test('toJson and fromJson round-trip', () {
      const progress = OcrProgress(
        completed: 42,
        total: 200,
        status: OcrStatus.running,
        avgSecondsPerPage: 1.5,
      );

      final jsonStr = progress.toJson();
      final restored = OcrProgress.fromJson(jsonStr);

      expect(restored.completed, 42);
      expect(restored.total, 200);
      expect(restored.status, OcrStatus.running);
      expect(restored.avgSecondsPerPage, 1.5);
    });

    test('toJson omits avgSecondsPerPage when null', () {
      const progress = OcrProgress(
        completed: 0,
        total: 10,
        status: OcrStatus.running,
      );

      final data = json.decode(progress.toJson()) as Map<String, dynamic>;
      expect(data.containsKey('avgSecondsPerPage'), isFalse);
    });

    test('fromJson handles missing avgSecondsPerPage', () {
      final jsonStr = json.encode({
        'completed': 5,
        'total': 10,
        'status': 'completed',
      });

      final progress = OcrProgress.fromJson(jsonStr);

      expect(progress.completed, 5);
      expect(progress.total, 10);
      expect(progress.status, OcrStatus.completed);
      expect(progress.avgSecondsPerPage, isNull);
    });

    test('load returns null when no progress stored', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final progress = OcrProgress.load(prefs, 999);
      expect(progress, isNull);
    });

    test('save and load round-trip through SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      const progress = OcrProgress(
        completed: 10,
        total: 50,
        status: OcrStatus.running,
        avgSecondsPerPage: 2.0,
      );

      await OcrProgress.save(prefs, 42, progress);

      final loaded = OcrProgress.load(prefs, 42);
      expect(loaded, isNotNull);
      expect(loaded!.completed, 10);
      expect(loaded.total, 50);
      expect(loaded.status, OcrStatus.running);
      expect(loaded.avgSecondsPerPage, 2.0);
    });

    test('load returns null for invalid JSON', () async {
      SharedPreferences.setMockInitialValues({
        '${ocrProgressKeyPrefix}42': 'not valid json',
      });
      final prefs = await SharedPreferences.getInstance();

      final progress = OcrProgress.load(prefs, 42);
      expect(progress, isNull);
    });

    test('clear removes progress from SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({
        '${ocrProgressKeyPrefix}42': const OcrProgress(
          completed: 5,
          total: 10,
          status: OcrStatus.running,
        ).toJson(),
      });
      final prefs = await SharedPreferences.getInstance();

      // Verify it exists
      expect(OcrProgress.load(prefs, 42), isNotNull);

      // Clear it
      await OcrProgress.clear(prefs, 42);

      // Verify it's gone
      expect(OcrProgress.load(prefs, 42), isNull);
    });

    test('different bookIds have independent progress', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await OcrProgress.save(
        prefs,
        1,
        const OcrProgress(completed: 10, total: 100, status: OcrStatus.running),
      );
      await OcrProgress.save(
        prefs,
        2,
        const OcrProgress(
          completed: 50,
          total: 50,
          status: OcrStatus.completed,
        ),
      );

      final p1 = OcrProgress.load(prefs, 1);
      final p2 = OcrProgress.load(prefs, 2);

      expect(p1!.completed, 10);
      expect(p1.status, OcrStatus.running);
      expect(p2!.completed, 50);
      expect(p2.status, OcrStatus.completed);
    });
  });

  group('OcrStatus', () {
    test('status constants have expected values', () {
      expect(OcrStatus.running, 'running');
      expect(OcrStatus.completed, 'completed');
      expect(OcrStatus.cancelled, 'cancelled');
      expect(OcrStatus.failed, 'failed');
      expect(OcrStatus.idle, 'idle');
    });
  });

  group('Constants', () {
    test('ocrTaskName is defined', () {
      expect(ocrTaskName, isNotEmpty);
    });

    test('ocrTaskTagPrefix is defined', () {
      expect(ocrTaskTagPrefix, isNotEmpty);
    });

    test('ocrProgressKeyPrefix is defined', () {
      expect(ocrProgressKeyPrefix, isNotEmpty);
    });

    test('ocrServerUrlKey is defined', () {
      expect(ocrServerUrlKey, isNotEmpty);
    });

    test('ocrServerAllowSelfSignedKey matches the settings key', () {
      expect(ocrServerAllowSelfSignedKey, 'app.ocr_server_allow_self_signed');
    });

    test(
      'defaultOcrServerUrl is empty until a custom server is configured',
      () {
        expect(defaultOcrServerUrl, isEmpty);
      },
    );
  });

  group('stop requests', () {
    test('cancelOcrTask records a paused stop request', () async {
      SharedPreferences.setMockInitialValues({
        '${ocrProgressKeyPrefix}42': const OcrProgress(
          completed: 3,
          total: 10,
          status: OcrStatus.running,
        ).toJson(),
      });
      final prefs = await SharedPreferences.getInstance();

      await cancelOcrTask(42);

      final progress = OcrProgress.load(prefs, 42);
      expect(progress, isNotNull);
      expect(progress!.completed, 3);
      expect(progress.total, 10);
      expect(progress.status, OcrStatus.cancelled);
      expect(await loadOcrStopRequest(42), OcrStopRequest.paused);
      expect(workmanager.cancelled, ['${ocrTaskTagPrefix}42']);
    });

    test('on iOS pausing and clearing never reach WorkManager', () async {
      // workmanager_apple throws "cancelByTag is not supported on iOS".
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      SharedPreferences.setMockInitialValues({});

      await cancelOcrTask(42);
      expect(await loadOcrStopRequest(42), OcrStopRequest.paused);
      await clearOcrTaskState(42);
      expect(await loadOcrStopRequest(42), OcrStopRequest.deleted);

      expect(workmanager.cancelled, isEmpty);
    });

    test(
      'clearOcrTaskState records a delete stop request and hides progress',
      () async {
        SharedPreferences.setMockInitialValues({
          '${ocrProgressKeyPrefix}42': const OcrProgress(
            completed: 3,
            total: 10,
            status: OcrStatus.running,
          ).toJson(),
        });
        final prefs = await SharedPreferences.getInstance();

        await clearOcrTaskState(42);

        final progress = OcrProgress.load(prefs, 42);
        expect(progress, isNotNull);
        expect(progress!.completed, 0);
        expect(progress.total, 0);
        expect(progress.status, OcrStatus.idle);
        expect(await loadOcrStopRequest(42), OcrStopRequest.deleted);
        expect(workmanager.cancelled, ['${ocrTaskTagPrefix}42']);
      },
    );
  });

  group('a scan as a job', () {
    late Directory dir;
    // How many pages the server was sent, and what it answers.
    var sent = 0;
    var status = HttpStatus.ok;

    /// A manga of three pages, of which the first [read] have been read.
    Future<void> schedule({int read = 0}) async {
      final cacheFile = File(p.join(dir.path, 'pages_cache.json'));
      await cacheFile.writeAsString(
        json.encode({
          'title': 'テスト漫画',
          'imageDirPath': dir.path,
          'pages': [
            for (var i = 0; i < 3; i++)
              {
                'pageIndex': i,
                'imageFileName': '$i.jpg',
                'imgWidth': 100,
                'imgHeight': 100,
                'blocks': const [],
                if (i < read) 'ocr': {'completed': true, 'source': 'remote'},
              },
          ],
        }),
      );
      for (var i = 0; i < 3; i++) {
        File(p.join(dir.path, '$i.jpg')).writeAsBytesSync([0xFF, 0xD8, i]);
      }
      await scheduleOcrTask(
        bookId: 42,
        cacheFilePath: cacheFile.path,
        imageDir: dir.path,
      );
    }

    Future<OcrProgress> progress() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      return OcrProgress.load(prefs, 42)!;
    }

    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      HttpOverrides.global = null;
      dir = Directory.systemTemp.createTempSync('ocr_job_');
      sent = 0;
      status = HttpStatus.ok;
      final server = await bindLoopback((request) async {
        sent++;
        await request.drain<void>();
        request.response.statusCode = status;
        request.response.write(
          '{"img_width": 100, "img_height": 100, "blocks": []}',
        );
        await request.response.close();
      });
      SharedPreferences.setMockInitialValues({
        ocrServerUrlKey: 'http://127.0.0.1:${server.port}',
      });
      FlutterSecureStorage.setMockInitialValues({});
      await ocrCustomServerSecretStore.save('key');
      addTearDown(() async {
        await server.close(force: true);
        dir.deleteSync(recursive: true);
      });
    });

    test('carries the tag that a pause or a delete cancels, and so does the '
        'watch of its run', () async {
      await schedule();
      await runWork(workmanager.registered.single);

      expect(workmanager.registered.single.tag, '${ocrTaskTagPrefix}42');
      expect(workmanager.watches.single.tag, '${ocrTaskTagPrefix}42');
    });

    test('on iOS it draws each page of a PDF that it reads, and leaves no '
        'picture behind', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      useFakePathProvider(dir.path);
      final images = Directory(p.join(dir.path, 'images'))..createSync();
      final book = MokuroBook(
        title: 'PDF',
        imageDirPath: images.path,
        fromPdf: true,
        pages: [
          for (var i = 0; i < 2; i++)
            MokuroPage(
              pageIndex: i,
              imageFileName: '$i.jpg',
              imgWidth: 100,
              imgHeight: 142,
              blocks: const [],
              drawn: true,
            ),
        ],
      );
      File(
        book.pdfPath,
      ).writeAsBytesSync(buildPdf(const [DrawnPage(), DrawnPage()]));
      final cache = File(p.join(dir.path, mangaPagesCacheFileName))
        ..writeAsStringSync(jsonEncode(book.toJson()));

      await scheduleOcrTask(
        bookId: 42,
        cacheFilePath: cache.path,
        imageDir: images.path,
      );
      for (
        var i = 0;
        i < 100 && (await progress()).status == OcrStatus.running;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }

      expect((await progress()).status, OcrStatus.completed);
      expect(sent, 2);
      expect(images.listSync(), isEmpty);
    });

    test('reads only the pages that a run before it had not', () async {
      await schedule(read: 1);

      expect(await runWork(workmanager.registered.single), isTrue);

      expect(sent, 2);
      expect((await progress()).status, OcrStatus.completed);
      // As when Android runs it once more.
      expect(await runWork(workmanager.registered.single), isTrue);
      expect(sent, 2);
    });

    test('sends nothing in another process than registered it, and leaves '
        'that to a new run', () async {
      await schedule();
      final job = workmanager.registered.single;
      final input = inputFromAnotherProcess(job.input);

      expect(await runWorkerTask(job.task, input), isFalse);

      expect(sent, 0);
      expect((await progress()).status, OcrStatus.running);
      expect(await runWork(workmanager.registered.last), isTrue);
      expect(sent, 3);
    });

    test('is read in another process by the run itself when that cannot be '
        'registered again', () async {
      await schedule();
      final job = workmanager.registered.single;
      final input = inputFromAnotherProcess(job.input);
      workmanager.onRegister = () async => throw StateError('refused');

      expect(await runWorkerTask(job.task, input), isTrue);

      expect(sent, 3);
      expect((await progress()).status, OcrStatus.completed);
    });

    test('is over when it failed, and keeps saying why', () async {
      await schedule();
      status = HttpStatus.unauthorized;

      // Repeating it would find that the scan has ended.
      expect(await runWork(workmanager.registered.single), isTrue);

      final failed = await progress();
      expect(failed.status, OcrStatus.failed);
      expect(failed.errorMessage, OcrFailure.authFailed.code());
    });

    group('with a lease', () {
      final released = <Object?>[];
      // What is said of the lease when the scan begins.
      late Map<String, Object?> Function() ensure;
      setUp(() {
        released.clear();
        ensure = () => throw PlatformException(code: 'job_stopped');
        LocalMangaOcr.availableForTest = true;
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(LocalMangaOcr.channel, (call) async {
          switch (call.method) {
            case 'claimRemote':
              return {'id': 'lease'};
            case 'ensureRemoteLease':
              return ensure();
            case 'mergeCache':
              return (call.arguments as Map)['after'];
            case 'releaseRemote':
              released.add((call.arguments as Map)['id']);
              throw PlatformException(code: 'no such lease');
          }
          return null;
        });
        addTearDown(() {
          LocalMangaOcr.availableForTest = null;
          messenger.setMockMethodCallHandler(LocalMangaOcr.channel, null);
        });
      });

      test('that a pause took from it stays paused, also when a job comes '
          'late', () async {
        await schedule();
        final job = workmanager.registered.single;
        await cancelOcrTask(42);

        expect(await runWork(job), isTrue);

        expect((await progress()).status, OcrStatus.cancelled);
      });

      test('that says nothing of its pages gives it back', () async {
        ensure = () => {};
        await schedule();

        expect(await runWork(workmanager.registered.single), isTrue);

        expect(released, ['lease']);
        expect((await progress()).status, OcrStatus.failed);
      });

      test('is done also when that cannot be given back', () async {
        ensure = () => {
          'pages': [0, 1, 2],
          'outcomes': <String, String>{},
        };
        await schedule();

        expect(await runWork(workmanager.registered.single), isTrue);

        expect(sent, 3);
        expect(released, ['lease']);
        expect((await progress()).status, OcrStatus.completed);
      });

      test('that is refused gives it back, or no later scan would get one, and '
          'says why it failed', () async {
        await schedule();

        expect(await runWork(workmanager.registered.single), isTrue);

        expect(released, ['lease']);
        final failed = await progress();
        expect(failed.status, OcrStatus.failed);
        expect(failed.errorMessage, contains('job_stopped'));
      });

      // Mekuru can be closed before WorkManager has noted the end of a scan.
      test('that is refused gives it back when it had ended before, and stays '
          'as it ended', () async {
        await schedule();
        const ended = OcrProgress(
          completed: 3,
          total: 3,
          status: OcrStatus.completed,
        );
        await OcrProgress.save(
          await SharedPreferences.getInstance(),
          42,
          ended,
        );

        expect(await runWork(workmanager.registered.single), isTrue);

        expect(released, ['lease']);
        expect((await progress()).toJson(), ended.toJson());
      });
    });

    for (final (what, stop, left) in [
      ('paused', cancelOcrTask, OcrStatus.cancelled),
      ('deleted', clearOcrTaskState, OcrStatus.idle),
      // As a full restore does.
      ('paused with all others', (_) => pauseRunningOcr(), OcrStatus.cancelled),
    ]) {
      test('that was $what is not begun again by a watch that comes '
          'late', () async {
        await schedule();
        final job = workmanager.registered.single;
        await stop(42);

        expect(await runWatchOf(job), isTrue);
        expect(await runWork(workmanager.registered.last), isTrue);

        expect(sent, 0);
        expect((await progress()).status, left);
      });
    }
  });

  group('iOS runs scans inside the app', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.iOS);
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('the execution mode is always foreground', () async {
      final mode = await determineOcrTaskExecutionMode(
        cacheFilePath: p.join(Directory.systemTemp.path, 'missing.json'),
      );

      expect(mode, OcrTaskExecutionMode.foreground);
    });

    test('a page that spans a suspension does not inflate the ETA', () {
      int page(int ms, {bool suspends = true}) => activePageMillis(
        pageMs: ms,
        activeMsBefore: 13000,
        pagesBefore: 10,
        suspends: suspends,
      );

      expect(page(1400), 1400);
      // 22 s in the background: counted as the 10 s floor, not at face value.
      expect(page(22000), 10000);
      // Android never suspends a running scan; its numbers stay as measured.
      expect(page(22000, suspends: false), 22000);
      // A slow server: the cap follows the average (3 x 30 s).
      expect(
        activePageMillis(
          pageMs: 600000,
          activeMsBefore: 300000,
          pagesBefore: 10,
          suspends: true,
        ),
        90000,
      );
    });

    test('a restore pauses the scans this process is running', () async {
      SharedPreferences.setMockInitialValues({
        '${ocrProgressKeyPrefix}7': const OcrProgress(
          completed: 3,
          total: 10,
          status: OcrStatus.running,
        ).toJson(),
        '${ocrProgressKeyPrefix}8': const OcrProgress(
          completed: 10,
          total: 10,
          status: OcrStatus.completed,
        ).toJson(),
      });
      final prefs = await SharedPreferences.getInstance();

      await pauseRunningOcr();

      expect(OcrProgress.load(prefs, 7)!.status, OcrStatus.cancelled);
      expect(await loadOcrStopRequest(7), OcrStopRequest.paused);
      expect(OcrProgress.load(prefs, 8)!.status, OcrStatus.completed);
      expect(await loadOcrStopRequest(8), isNull);
    });

    test('a scan left running by a dead app is marked cancelled', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await OcrProgress.save(
        prefs,
        7,
        const OcrProgress(completed: 3, total: 10, status: OcrStatus.running),
      );
      await OcrProgress.save(
        prefs,
        8,
        const OcrProgress(
          completed: 10,
          total: 10,
          status: OcrStatus.completed,
        ),
      );

      await resetInterruptedIosOcr();

      final interrupted = OcrProgress.load(prefs, 7)!;
      expect(interrupted.status, OcrStatus.cancelled);
      expect((interrupted.completed, interrupted.total), (3, 10));
      expect(OcrProgress.load(prefs, 8)!.status, OcrStatus.completed);
    });
  });

  test('other platforms leave a running scan alone at startup', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await OcrProgress.save(
      prefs,
      7,
      const OcrProgress(completed: 3, total: 10, status: OcrStatus.running),
    );

    await resetInterruptedIosOcr();

    expect(OcrProgress.load(prefs, 7)!.status, OcrStatus.running);
  });

  group('determineOcrTaskExecutionMode', () {
    test('uses WorkManager when cache file is missing', () async {
      final mode = await determineOcrTaskExecutionMode(
        cacheFilePath: p.join(
          Directory.systemTemp.path,
          'missing_${DateTime.now().microsecondsSinceEpoch}.json',
        ),
      );

      expect(mode, OcrTaskExecutionMode.workmanager);
    });

    test('uses WorkManager for local filesystem manga caches', () async {
      final dir = await Directory.systemTemp.createTemp('ocr_mode_local_');
      addTearDown(() => dir.delete(recursive: true));
      final cacheFile = File(p.join(dir.path, 'pages_cache.json'));
      await cacheFile.writeAsString(
        json.encode({
          'title': 'Local manga',
          'imageDirPath': p.join(dir.path, 'images'),
          'pages': const [],
        }),
      );

      final mode = await determineOcrTaskExecutionMode(
        cacheFilePath: cacheFile.path,
      );

      expect(mode, OcrTaskExecutionMode.workmanager);
    });

    test('uses foreground execution for SAF-backed manga caches', () async {
      final dir = await Directory.systemTemp.createTemp('ocr_mode_saf_');
      addTearDown(() => dir.delete(recursive: true));
      final cacheFile = File(p.join(dir.path, 'pages_cache.json'));
      await cacheFile.writeAsString(
        json.encode({
          'title': 'SAF manga',
          'imageDirPath': '/storage/emulated/0/Manga',
          'safTreeUri': 'content://tree/primary%3AManga',
          'safImageDirRelativePath': 'Series/Volume 1',
          'pages': const [],
        }),
      );

      final mode = await determineOcrTaskExecutionMode(
        cacheFilePath: cacheFile.path,
      );

      expect(mode, OcrTaskExecutionMode.foreground);
    });
  });

  group('buildScheduledOcrProgress', () {
    test('counts only pages that still need OCR blocks', () async {
      final dir = await Directory.systemTemp.createTemp('ocr_schedule_blocks_');
      addTearDown(() => dir.delete(recursive: true));
      final cacheFile = File(p.join(dir.path, 'pages_cache.json'));
      await cacheFile.writeAsString(
        json.encode({
          'title': 'Retry manga',
          'imageDirPath': dir.path,
          'pages': [
            {
              'pageIndex': 0,
              'imageFileName': '0001.jpg',
              'imgWidth': 100,
              'imgHeight': 100,
              'blocks': const [],
            },
            {
              'pageIndex': 1,
              'imageFileName': '0002.jpg',
              'imgWidth': 100,
              'imgHeight': 100,
              'blocks': [
                {
                  'box': [0.0, 0.0, 10.0, 10.0],
                  'vertical': true,
                  'fontSize': 12.0,
                  'linesCoords': const [],
                  'lines': ['text'],
                  'words': const [],
                },
              ],
            },
          ],
        }),
      );

      final progress = await buildScheduledOcrProgress(
        cacheFilePath: cacheFile.path,
      );

      expect(progress.status, OcrStatus.running);
      expect(progress.completed, 1);
      expect(progress.total, 2);
    });

    test(
      'uses pages needing word segmentation when OCR blocks already exist',
      () async {
        final dir = await Directory.systemTemp.createTemp(
          'ocr_schedule_words_',
        );
        addTearDown(() => dir.delete(recursive: true));
        final cacheFile = File(p.join(dir.path, 'pages_cache.json'));
        await cacheFile.writeAsString(
          json.encode({
            'title': 'Word overlay pass',
            'imageDirPath': dir.path,
            'pages': [
              {
                'pageIndex': 0,
                'imageFileName': '0001.jpg',
                'imgWidth': 100,
                'imgHeight': 100,
                'blocks': [
                  {
                    'box': [0.0, 0.0, 10.0, 10.0],
                    'vertical': true,
                    'fontSize': 12.0,
                    'linesCoords': const [],
                    'lines': ['text'],
                    'words': const [],
                  },
                ],
              },
              {
                'pageIndex': 1,
                'imageFileName': '0002.jpg',
                'imgWidth': 100,
                'imgHeight': 100,
                'blocks': [
                  {
                    'box': [0.0, 0.0, 10.0, 10.0],
                    'vertical': true,
                    'fontSize': 12.0,
                    'linesCoords': const [],
                    'lines': ['ready'],
                    'words': [
                      {
                        'surface': 'ready',
                        'box': [0.0, 0.0, 5.0, 5.0],
                        'blockIdx': 0,
                        'lineIdx': 0,
                        'charStart': 0,
                        'charEnd': 5,
                      },
                    ],
                  },
                ],
              },
            ],
          }),
        );

        final progress = await buildScheduledOcrProgress(
          cacheFilePath: cacheFile.path,
        );

        expect(progress.status, OcrStatus.running);
        expect(progress.completed, 1);
        expect(progress.total, 2);
      },
    );

    test(
      'falls back to reserved pages when the cache cannot be parsed',
      () async {
        final dir = await Directory.systemTemp.createTemp('ocr_schedule_bad_');
        addTearDown(() => dir.delete(recursive: true));
        final cacheFile = File(p.join(dir.path, 'pages_cache.json'));
        await cacheFile.writeAsString('{not valid json');

        final progress = await buildScheduledOcrProgress(
          cacheFilePath: cacheFile.path,
          reservedPages: 7,
        );

        expect(progress.status, OcrStatus.running);
        expect(progress.completed, 0);
        expect(progress.total, 7);
      },
    );

    test(
      'treats blank pages as complete when the OCR pass is marked complete',
      () async {
        final dir = await Directory.systemTemp.createTemp(
          'ocr_schedule_blank_complete_',
        );
        addTearDown(() => dir.delete(recursive: true));
        final cacheFile = File(p.join(dir.path, 'pages_cache.json'));
        await cacheFile.writeAsString(
          json.encode({
            'title': 'Finished OCR',
            'imageDirPath': dir.path,
            'ocrSource': 'custom_ocr',
            'ocrCompleted': true,
            'pages': [
              {
                'pageIndex': 0,
                'imageFileName': '0001.jpg',
                'imgWidth': 100,
                'imgHeight': 100,
                'blocks': const [],
              },
              {
                'pageIndex': 1,
                'imageFileName': '0002.jpg',
                'imgWidth': 100,
                'imgHeight': 100,
                'blocks': [
                  {
                    'box': [0.0, 0.0, 10.0, 10.0],
                    'vertical': true,
                    'fontSize': 12.0,
                    'linesCoords': const [],
                    'lines': ['text'],
                    'words': [
                      {
                        'surface': 'text',
                        'box': [0.0, 0.0, 5.0, 5.0],
                        'blockIdx': 0,
                        'lineIdx': 0,
                        'charStart': 0,
                        'charEnd': 4,
                      },
                    ],
                  },
                ],
              },
            ],
          }),
        );

        final progress = await buildScheduledOcrProgress(
          cacheFilePath: cacheFile.path,
        );

        expect(progress.status, OcrStatus.running);
        expect(progress.completed, 2);
        expect(progress.total, 2);
      },
    );
  });

  group('ocrServerHttpClientFromPrefs against a self-signed server', () {
    late HttpServer server;
    late String baseUrl;

    setUp(() async {
      final context = SecurityContext()
        ..useCertificateChainBytes(utf8.encode(selfSignedCertPem))
        ..usePrivateKeyBytes(utf8.encode(selfSignedKeyPem));
      server = await HttpServer.bindSecure(
        InternetAddress.loopbackIPv4,
        0,
        context,
      );
      server.listen((request) async {
        request.response.write('{"status":"ok"}');
        await request.response.close();
      });
      baseUrl = 'https://127.0.0.1:${server.port}';
    });

    tearDown(() async {
      await server.close(force: true);
    });

    Future<http.Client> clientFor(Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);
      final prefs = await SharedPreferences.getInstance();
      final client = ocrServerHttpClientFromPrefs(prefs, baseUrl);
      addTearDown(client.close);
      return client;
    }

    test('rejects the certificate when the switch was never set', () async {
      final client = await clientFor({ocrServerUrlKey: baseUrl});
      await expectLater(
        client.get(Uri.parse('$baseUrl/health')),
        throwsA(isA<Exception>()),
      );
    });

    test('rejects the certificate when the switch is off', () async {
      final client = await clientFor({
        ocrServerUrlKey: baseUrl,
        ocrServerAllowSelfSignedKey: false,
      });
      await expectLater(
        client.get(Uri.parse('$baseUrl/health')),
        throwsA(isA<Exception>()),
      );
    });

    test('accepts the certificate when the switch is on', () async {
      final client = await clientFor({
        ocrServerUrlKey: baseUrl,
        ocrServerAllowSelfSignedKey: true,
      });
      final response = await client.get(Uri.parse('$baseUrl/health'));
      expect(response.statusCode, 200);
    });
  });
}
