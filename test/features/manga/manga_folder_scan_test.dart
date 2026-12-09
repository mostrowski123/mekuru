import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/manga/data/services/manga_folder_scan.dart';
import 'package:path/path.dart' as p;

import '../../shared/fake_icloud.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'listLocalFolder lists a file still in iCloud by its name, on iOS',
    () async {
      fakeICloudOnIos();
      final dir = Directory.systemTemp.createTempSync('folder_scan_');
      addTearDown(() => dir.deleteSync(recursive: true));
      File(p.join(dir.path, '.Vol 01.mokuro.icloud')).writeAsStringSync('');
      File(p.join(dir.path, 'Vol 02.mokuro')).writeAsStringSync('');
      Directory(p.join(dir.path, 'Vol 02')).createSync();

      final entries = await listLocalFolder(dir.path);

      expect(entries.files..sort(), ['Vol 01.mokuro', 'Vol 02.mokuro']);
      expect(entries.folders, ['Vol 02']);
    },
  );

  test('isMangaManifestName takes manifests, not macOS sidecar files', () {
    expect(isMangaManifestName('vol1.mokuro'), isTrue);
    expect(isMangaManifestName('Vol1.HTML'), isTrue);
    expect(isMangaManifestName('._vol1.mokuro'), isFalse);
    expect(isMangaManifestName('._vol1.html'), isFalse);
    expect(isMangaManifestName('vol1.png'), isFalse);
  });

  group('findMangaManifests', () {
    /// A fake folder tree: [tree] maps a folder to its entries; asking for a
    /// folder it lacks throws, like an unreadable one.
    ({Future<FolderEntries> Function(String) list, List<String> asked}) fake(
      Map<String, FolderEntries> tree,
    ) {
      final asked = <String>[];
      return (
        asked: asked,
        list: (dir) async {
          asked.add(dir);
          final entries = tree[dir];
          if (entries == null) throw Exception('unreadable');
          return entries;
        },
      );
    }

    FolderEntries entries({
      List<String> files = const [],
      List<String> folders = const [],
    }) => (files: files, folders: folders);

    test('finds manifests in the folder and under it, sorted', () async {
      final f = fake({
        '': entries(files: ['b.mokuro', 'notes.txt'], folders: ['Series']),
        'Series': entries(
          files: ['Vol 02.mokuro', 'Vol 01.cbz', 'Vol 01.mokuro'],
        ),
      });

      expect(await findMangaManifests(f.list), [
        'b.mokuro',
        'Series/Vol 01.mokuro',
        'Series/Vol 02.mokuro',
      ]);
    });

    test('never lists an images folder, _ocr or a dot folder', () async {
      final f = fake({
        '': entries(
          files: ['Vol 1.mokuro', 'Vol 2.mobile.html'],
          folders: ['vol 1', 'Vol 2', '_ocr', '.hidden', 'Other'],
        ),
        'Other': entries(),
      });

      await findMangaManifests(f.list);

      expect(f.asked, ['', 'Other']);
    });

    test('stops four folders below the picked one', () async {
      final f = fake({
        '': entries(folders: ['a']),
        'a': entries(folders: ['b']),
        'a/b': entries(folders: ['c']),
        'a/b/c': entries(folders: ['d']),
        'a/b/c/d': entries(files: ['deep.mokuro'], folders: ['e']),
        'a/b/c/d/e': entries(files: ['too deep.mokuro']),
      });

      expect(await findMangaManifests(f.list), ['a/b/c/d/deep.mokuro']);
      expect(f.asked, isNot(contains('a/b/c/d/e')));
    });

    test('skips a subfolder that cannot be listed', () async {
      final f = fake({
        '': entries(folders: ['Locked', 'Open']),
        'Open': entries(files: ['v.mokuro']),
      });

      expect(await findMangaManifests(f.list), ['Open/v.mokuro']);
    });

    test('an unreadable picked folder throws', () async {
      final f = fake({});

      await expectLater(findMangaManifests(f.list), throwsException);
    });
  });

  group('volumeArchiveName', () {
    test('matches either volume name, any case, all four extensions', () {
      for (final ext in ['cbz', 'zip', 'cbr', 'rar', 'CBZ']) {
        expect(volumeArchiveName(['Vol 01.$ext'], {'vol 01'}), 'Vol 01.$ext');
      }
      expect(volumeArchiveName(['Other.cbz'], {'stem', 'Other'}), 'Other.cbz');
    });

    test('ignores dotfiles and non-archives; none is null', () {
      expect(
        volumeArchiveName(['._Vol.cbz', 'Vol.png', 'Vol.mokuro'], {'Vol'}),
        isNull,
      );
    });

    test('takes the first in sorted order', () {
      expect(volumeArchiveName(['Vol.zip', 'Vol.cbz'], {'Vol'}), 'Vol.cbz');
    });
  });
}
