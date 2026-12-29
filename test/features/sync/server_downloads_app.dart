/// The app around the downloads from a Komga server, for the tests of those.
library;

import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/sync/data/models/remote_models.dart';
import 'package:mekuru/features/sync/data/repositories/server_connection_repository.dart';
import 'package:mekuru/features/sync/data/services/komga_client.dart';
import 'package:mekuru/features/sync/presentation/providers/sync_providers.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:mekuru/main.dart' show databaseProvider, scaffoldMessengerKey;
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:workmanager_platform_interface/workmanager_platform_interface.dart';

import '../../shared/fake_path_provider.dart';
import '../../shared/fake_workmanager.dart';
import '../../shared/loopback_http.dart';
import '../../shared/saf_image_fixtures.dart';
import '../../shared/test_database.dart';
import '../../test_app.dart';

const _ja = Locale('ja');
final l10n = lookupAppLocalizations(_ja);

/// What [downloadBook] downloads.
const bookTitle = 'よつばと！ 1';
const bookIds = {'bookId': 'b1', 'seriesId': 's1'};

late Directory support;
late AppDatabase db;
late ServerConnectionRepository connections;
late FakeWorkmanager workmanager;
late ServerConnection komga;
late ProviderContainer _container;

/// Answers the requests to the server: with a CBZ of one page, until a test
/// changes it.
late LoopbackHandler answer;

/// How many requests the server had.
late int asked;

Directory downloads() => Directory(p.join(support.path, 'server_downloads'));
ServerDownloadNotifier notifier() =>
    _container.read(serverDownloadProvider.notifier);
Set<String> waiting() => _container.read(serverDownloadProvider).keys.toSet();

/// Runs [body] in real time, with the app's snack bars on screen.
Future<void> inApp(WidgetTester tester, Future<void> Function() body) async {
  // Real sockets for the loopback server; the test binding mocks them.
  HttpOverrides.global = null;
  support = Directory.systemTemp.createTempSync('server_downloads_');
  useFakePathProvider(support.path);
  FlutterSecureStorage.setMockInitialValues({});
  WorkmanagerPlatform.instance = workmanager = FakeWorkmanager();
  db = createTestDatabase();
  connections = ServerConnectionRepository(db);
  _container = ProviderContainer(
    overrides: [databaseProvider.overrideWithValue(db)],
  );
  answer = serve(cbzOf('001.png'));
  asked = 0;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: _container,
      child: buildLocalizedTestApp(
        home: const Scaffold(),
        locale: _ja,
        scaffoldMessengerKey: scaffoldMessengerKey,
      ),
    ),
  );
  HttpServer? server;
  try {
    await tester.runAsync(() async {
      server = await bindLoopback((request) {
        asked++;
        return answer(request);
      });
      final id = await connections.create(
        serverType: 'komga',
        name: '家のサーバー',
        baseUrl: 'http://127.0.0.1:${server!.port}',
      );
      komga = (await connections.getById(id))!;
      await body();
    });
  } finally {
    // The snack bar's own timer.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
    _container.dispose();
    // The library's streams close a moment later, by the test's clock, and the
    // database waits for that.
    await tester.pump(const Duration(milliseconds: 1));
    await tester.runAsync(() async {
      await server?.close(force: true);
      await db.close();
    });
    try {
      support.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows: a last check still has a file of it open.
    }
  }
}

/// A CBZ of one page, which is called [page].
List<int> cbzOf(String page) => ZipEncoder().encode(
  Archive()..addFile(ArchiveFile.bytes(page, kTransparentPng)),
);

/// Has the app download a book from [komga].
Future<void> downloadBook() async {
  final client = KomgaClient(baseUrl: komga.baseUrl, getSecret: () => 'key');
  try {
    await notifier().download(
      connection: komga,
      client: client,
      book: const RemoteBook(
        ids: bookIds,
        title: bookTitle,
        seriesTitle: 'よつばと！',
        format: RemoteBookFormat.imageArchive,
        pageCount: 1,
      ),
    );
  } finally {
    client.dispose();
  }
}

Future<void> until(bool Function() condition) async {
  for (var i = 0; i < 300; i++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  fail('Timed out');
}

/// The snack bar's text; null while there is none.
Future<String?> message(WidgetTester tester) async {
  await tester.pump();
  final bars = tester.widgetList<SnackBar>(find.byType(SnackBar)).toList();
  return bars.isEmpty ? null : (bars.last.content as Text).data;
}

/// Runs [body] as on an iPhone, where the app downloads by itself.
Future<void> onIos(Future<void> Function() body) async {
  debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  const channel = MethodChannel('mekuru/background_work');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (_) async => null);
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  }
}

/// The titles of the books that are linked to [komga].
Future<List<String>> linkedTitles() async => [
  for (final book in await connections.booksLinkedTo(komga.id)) book.title,
];
