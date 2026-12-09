import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/platform/icloud_files.dart';
import 'package:path/path.dart' as p;

import '../../shared/fake_icloud.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('icloud_files_'));
  tearDown(() => dir.deleteSync(recursive: true));

  String write(String name) {
    final path = p.join(dir.path, name);
    File(path).writeAsStringSync(name);
    return path;
  }

  group('fileNameOnDevice', () {
    test('on iOS, names the file a placeholder stands for', () {
      fakeICloudOnIos();

      expect(fileNameOnDevice('.Vol 01.cbz.icloud'), 'Vol 01.cbz');
      expect(fileNameOnDevice('.a.icloud'), 'a');
      expect(fileNameOnDevice('Vol 01.cbz'), 'Vol 01.cbz');
      expect(fileNameOnDevice('.DS_Store'), '.DS_Store');
      expect(fileNameOnDevice('..icloud'), '..icloud');
    });

    test('elsewhere, keeps every name', () {
      expect(
        defaultTargetPlatform,
        isNot(TargetPlatform.iOS),
        reason: 'tests run as Android unless they say otherwise',
      );
      expect(fileNameOnDevice('.Vol 01.cbz.icloud'), '.Vol 01.cbz.icloud');
    });
  });

  test('a file still in iCloud exists, on iOS only', () async {
    final path = write('001.png');
    moveToICloud(path);

    expect(await fileExistsOrInICloud(path), isFalse);
    fakeICloudOnIos();
    expect(await fileExistsOrInICloud(path), isTrue);
    expect(await fileExistsOrInICloud(p.join(dir.path, 'none.png')), isFalse);
  });

  group('downloadFromICloud', () {
    test('puts the files still in iCloud on the device', () async {
      final asked = fakeICloudOnIos();
      final inCloud = write('Vol 01.cbz');
      moveToICloud(inCloud);
      final onDevice = write('Vol 01.mokuro');
      final missing = p.join(dir.path, 'missing.png');

      await downloadFromICloud([inCloud, onDevice, missing]);

      expect(File(inCloud).readAsStringSync(), 'Vol 01.cbz');
      expect(asked, [inCloud, onDevice, missing]);
    });

    test('a download the system refused is NotDownloadedException', () async {
      fakeICloudOnIos(failWith: 'NSURLErrorDomain -1009');
      final path = write('Vol 01.cbz');
      moveToICloud(path);

      await expectLater(
        downloadFromICloud([path]),
        throwsA(
          isA<NotDownloadedException>().having(
            (e) => e.reason,
            'reason',
            'NSURLErrorDomain -1009',
          ),
        ),
      );
    });

    test('a file left as a placeholder is NotDownloadedException', () async {
      fakeICloudOnIos(downloads: false);
      final path = write('Vol 01.cbz');
      moveToICloud(path);

      await expectLater(
        downloadFromICloud([path]),
        throwsA(isA<NotDownloadedException>()),
      );
    });

    test('does nothing off iOS', () async {
      final path = write('Vol 01.cbz');
      moveToICloud(path);

      await downloadFromICloud([path]);

      expect(File(path).existsSync(), isFalse);
    });
  });
}
