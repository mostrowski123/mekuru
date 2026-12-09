import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:path/path.dart' as p;

import '../../shared/fake_icloud.dart';

/// iOS copies a folder-imported manga's pages into the app (a picked folder
/// is readable for one session only); the manifest comes from a user file, so
/// its image names are untrusted.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late Directory source;
  late Directory cacheDir;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('copy_pages_');
    source = Directory(p.join(root.path, 'picked', 'vol1'))
      ..createSync(recursive: true);
    cacheDir = Directory(p.join(root.path, 'books', 'manga_1'))
      ..createSync(recursive: true);
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  Future<String> copy(List<String> imageFileNames) =>
      BookRepository.copyPagesInto(
        cacheDir,
        MokuroBookManifest(
          title: 't',
          htmlPath: '',
          imageDirPath: source.path,
          ocrDirPath: '',
          imageFileNames: imageFileNames,
        ),
      );

  test('copies pages into <cacheDir>/pages, skipping escaping names and '
      'pages the folder lacks', () async {
    File(p.join(source.path, '001.jpg')).writeAsStringSync('a');
    Directory(p.join(source.path, 'extra')).createSync();
    File(p.join(source.path, 'extra', '002.jpg')).writeAsStringSync('b');
    File(p.join(root.path, 'picked', 'secret.txt')).writeAsStringSync('s');

    final pagesPath = await copy([
      '001.jpg',
      'missing.jpg',
      'extra/002.jpg',
      '../secret.txt',
    ]);

    expect(pagesPath, p.join(cacheDir.path, 'pages'));
    expect(File(p.join(pagesPath, '001.jpg')).readAsStringSync(), 'a');
    expect(File(p.join(pagesPath, 'extra', '002.jpg')).readAsStringSync(), 'b');
    expect(File(p.join(cacheDir.path, 'secret.txt')).existsSync(), isFalse);
    expect(File(p.join(pagesPath, 'missing.jpg')).existsSync(), isFalse);
  });

  test('downloads pages still in iCloud before copying them', () async {
    final asked = fakeICloudOnIos();
    final page = p.join(source.path, '001.jpg');
    File(page).writeAsStringSync('a');
    moveToICloud(page);

    final pagesPath = await copy(['001.jpg', '../secret.txt']);

    expect(File(p.join(pagesPath, '001.jpg')).readAsStringSync(), 'a');
    expect(asked, [page]);
  });
}
