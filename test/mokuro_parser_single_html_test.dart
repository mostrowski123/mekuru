import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/manga/data/services/mokuro_parser.dart';
import 'package:path/path.dart' as p;

import 'shared/fake_icloud.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('parseSingleHtmlFile downloads OCR files still in iCloud', () async {
    final asked = fakeICloudOnIos();
    final root = await Directory.systemTemp.createTemp('mokuro_parser_test_');
    addTearDown(() => root.delete(recursive: true));
    await Directory(p.join(root.path, 'BookName')).create();
    final ocrDir = Directory(p.join(root.path, '_ocr', 'BookName'));
    await ocrDir.create(recursive: true);
    final htmlPath = p.join(root.path, 'BookName.html');
    await File(htmlPath).writeAsString('''
<html>
  <body>
    <div style="background-image:url(&quot;BookName/0001.jpg&quot;)"></div>
  </body>
</html>
''');
    final ocrJson = p.join(ocrDir.path, '0001.json');
    await File(ocrJson).writeAsString(
      jsonEncode({
        'img_width': 8,
        'img_height': 12,
        'blocks': [
          {
            'box': [0, 0, 4, 4],
            'vertical': true,
            'font_size': 10,
            'lines_coords': const [],
            'lines': ['こんにちは'],
          },
        ],
      }),
    );
    moveToICloud(ocrJson);

    final (_, pages) = await MokuroParser.parseSingleHtmlFile(htmlPath);

    expect(pages.single.blocks.single.lines, ['こんにちは']);
    expect(asked, [ocrJson]);
  });

  test(
    'parseSingleHtmlFile uses SAF-selected filename stem instead of temp file stem',
    () async {
      final root = await Directory.systemTemp.createTemp('mokuro_parser_test_');
      addTearDown(() async {
        if (await root.exists()) {
          await root.delete(recursive: true);
        }
      });

      final parentDir = Directory(p.join(root.path, 'library'));
      final imageDir = Directory(p.join(parentDir.path, 'BookName'));
      final ocrDir = Directory(p.join(parentDir.path, '_ocr', 'BookName'));
      await imageDir.create(recursive: true);
      await ocrDir.create(recursive: true);

      // HTML is intentionally copied to a temporary path with a mismatched name
      // to simulate Android folder-first SAF import behavior.
      final tempHtmlPath = p.join(
        root.path,
        'manga_import_17772378004275888.html',
      );
      await File(tempHtmlPath).writeAsString('''
<html>
  <head><title>Book Name | mokuro</title></head>
  <body>
    <div style="background-image:url(&quot;BookName/0001.jpg&quot;)"></div>
  </body>
</html>
''');

      final result = await MokuroParser.parseSingleHtmlFile(
        tempHtmlPath,
        originalDirPath: parentDir.path,
        safSelectedFileRelativePath: 'BookName.html',
      );

      expect(result.$1.imageDirPath, p.join(parentDir.path, 'BookName'));
      expect(result.$1.ocrDirPath, p.join(parentDir.path, '_ocr', 'BookName'));
      expect(result.$1.imageFileNames, ['0001.jpg']);
      expect(result.$2.length, 1);
      expect(result.$2.first.imageFileName, '0001.jpg');
    },
  );

  test('background-image URLs with malformed percent-escapes fall back to the '
      'raw name instead of failing extraction', () async {
    final root = await Directory.systemTemp.createTemp('mokuro_parser_test_');
    addTearDown(() async {
      if (await root.exists()) {
        await root.delete(recursive: true);
      }
    });

    final parentDir = Directory(p.join(root.path, 'library'));
    await Directory(p.join(parentDir.path, 'BookName')).create(recursive: true);
    await Directory(
      p.join(parentDir.path, '_ocr', 'BookName'),
    ).create(recursive: true);

    final htmlPath = p.join(root.path, 'BookName.html');
    await File(htmlPath).writeAsString('''
<html>
  <head><title>Book Name | mokuro</title></head>
  <body>
    <div style="background-image:url(&quot;BookName/0001.jpg&quot;)"></div>
    <div style="background-image:url(&quot;BookName/100%.jpg&quot;)"></div>
    <div style="background-image:url(&quot;BookName/%FF.jpg&quot;)"></div>
    <div style="background-image:url(&quot;BookName/0004.jpg&quot;)"></div>
  </body>
</html>
''');

    final result = await MokuroParser.parseSingleHtmlFile(
      htmlPath,
      originalDirPath: parentDir.path,
      safSelectedFileRelativePath: 'BookName.html',
    );

    // '100%.jpg' throws ArgumentError from Uri.decodeFull, '%FF.jpg'
    // throws FormatException; both must keep their raw names and must
    // not take the surrounding pages down with them.
    expect(result.$1.imageFileNames, [
      '0001.jpg',
      '100%.jpg',
      '%FF.jpg',
      '0004.jpg',
    ]);
  });

  test('parseSingleHtmlFile names the image folder it cannot find', () async {
    final root = await Directory.systemTemp.createTemp('mokuro_parser_test_');
    addTearDown(() => root.delete(recursive: true));
    final htmlPath = p.join(root.path, 'Vol 1.mobile.html');
    await File(htmlPath).writeAsString('<html></html>');

    await expectLater(
      MokuroParser.parseSingleHtmlFile(htmlPath),
      throwsA(
        isA<MangaImagesMissingException>()
            .having((e) => e.folderName, 'folderName', 'Vol 1')
            // The folder's name is a book title: it stays out of telemetry.
            .having((e) => '$e', 'text', isNot(contains('Vol 1')))
            .having(isUserSideFailure, 'user side', isTrue),
      ),
    );
  });
}
