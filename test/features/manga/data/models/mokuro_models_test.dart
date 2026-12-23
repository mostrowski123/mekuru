import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';

void main() {
  test('fromPdf survives the cache round trip and copyWith', () {
    const book = MokuroBook(
      title: 'Graded reader',
      imageDirPath: '/images',
      ocrSource: 'pdf',
      pages: [],
      fromPdf: true,
    );

    final restored = MokuroBook.fromJson(book.toJson());
    // OCR and Delete OCR rewrite ocrSource; the PDF marker must stay.
    final afterOcr = restored.copyWith(ocrSource: 'on_device');

    expect(restored.fromPdf, isTrue);
    expect(afterOcr.fromPdf, isTrue);
    expect(afterOcr.copyWith(ocrSource: null).fromPdf, isTrue);
    expect(
      MokuroBook.fromJson(const {
        'imageDirPath': '/images',
        'pages': [],
      }).fromPdf,
      isFalse,
    );
  });

  test('the contents survive the cache round trip and copyWith', () {
    const book = MokuroBook(
      title: 'Manual',
      imageDirPath: '/images',
      pages: [],
      contents: [
        MangaContentsEntry(title: '第一章', pageIndex: 0),
        MangaContentsEntry(title: '一', pageIndex: 3, depth: 1),
      ],
    );

    final restored = MokuroBook.fromJson(
      jsonDecode(jsonEncode(book.toJson())) as Map<String, dynamic>,
    ).copyWith(ocrSource: 'on_device');

    expect(
      [for (final e in restored.contents) (e.title, e.pageIndex, e.depth)],
      [('第一章', 0, 0), ('一', 3, 1)],
    );
    // A cache from before contents, and a book that has none.
    const plain = MokuroBook(title: '', imageDirPath: '/images', pages: []);
    expect(plain.toJson().containsKey('contents'), isFalse);
    expect(MokuroBook.fromJson(plain.toJson()).contents, isEmpty);
  });

  group('MokuroBook ocrCompleted', () {
    test('toJson writes explicit ocrCompleted flag', () {
      const book = MokuroBook(
        title: 'Test',
        imageDirPath: '/images',
        ocrSource: 'custom_ocr',
        ocrCompleted: true,
        pages: [],
      );

      final json = book.toJson();

      expect(json['ocrCompleted'], isTrue);
    });

    test('fromJson infers true for legacy mokuro cache', () {
      final book = MokuroBook.fromJson({
        'title': 'Imported HTML',
        'imageDirPath': '/images',
        'ocrSource': 'mokuro',
        'pages': [],
      });

      expect(book.ocrCompleted, isTrue);
    });

    test('fromJson infers true for legacy custom OCR cache', () {
      final book = MokuroBook.fromJson({
        'title': 'Custom OCR',
        'imageDirPath': '/images',
        'ocrSource': 'custom_ocr',
        'pages': [],
      });

      expect(book.ocrCompleted, isTrue);
    });

    test('fromJson infers false for legacy cache without OCR source', () {
      final book = MokuroBook.fromJson({
        'title': 'Pending OCR',
        'imageDirPath': '/images',
        'pages': [],
      });

      expect(book.ocrCompleted, isFalse);
    });
  });

  group('MokuroPage segmentationDictionary', () {
    MokuroPage page({String? segmentationDictionary}) => MokuroPage(
      pageIndex: 0,
      imageFileName: 'p1.jpg',
      imgWidth: 800,
      imgHeight: 1200,
      blocks: const [],
      segmentationDictionary: segmentationDictionary,
    );

    test('toJson omits the key when unset', () {
      expect(page().toJson().containsKey('segmentationDictionary'), isFalse);
    });

    test('round-trips through JSON', () {
      final json = page(segmentationDictionary: 'UniDic').toJson();
      expect(MokuroPage.fromJson(json).segmentationDictionary, 'UniDic');
    });

    test('fromJson reads null for a legacy cache', () {
      final json = page().toJson();
      expect(MokuroPage.fromJson(json).segmentationDictionary, isNull);
    });

    test('copyWith sets and preserves the label', () {
      final labeled = page().copyWith(segmentationDictionary: 'UniDic');
      expect(labeled.segmentationDictionary, 'UniDic');
      expect(
        labeled.copyWith(blocks: const []).segmentationDictionary,
        'UniDic',
      );
    });
  });

  group('MokuroPage spread', () {
    MokuroPage page({MangaPageSpread? spread}) => MokuroPage(
      pageIndex: 0,
      imageFileName: 'p1.jpg',
      imgWidth: 800,
      imgHeight: 1200,
      blocks: const [],
      spread: spread,
    );

    test('round-trips each value through JSON', () {
      for (final spread in MangaPageSpread.values) {
        final json = page(spread: spread).toJson();
        expect(json['spread'], spread.name);
        expect(MokuroPage.fromJson(json).spread, spread);
      }
    });

    test('is absent from JSON when undeclared, and null when read back', () {
      final json = page().toJson();
      expect(json.containsKey('spread'), isFalse);
      expect(MokuroPage.fromJson(json).spread, isNull);
    });

    test('an unknown value reads as undeclared', () {
      final json = page().toJson()..['spread'] = 'both';
      expect(MokuroPage.fromJson(json).spread, isNull);
    });

    test('copyWith keeps it', () {
      final declared = page(spread: MangaPageSpread.left);
      expect(declared.copyWith(blocks: const []).spread, MangaPageSpread.left);
      expect(
        page().copyWith(spread: MangaPageSpread.center).spread,
        MangaPageSpread.center,
      );
    });
  });

  group('MokuroTextBlock.fromOcrJson', () {
    Map<String, dynamic> validBlockJson() => {
      'box': [10, 20, 110, 220],
      'vertical': true,
      'font_size': 24.5,
      'lines_coords': [
        [
          [10, 20],
          [110, 20],
          [110, 220],
          [10, 220],
        ],
      ],
      'lines': ['こんにちは'],
    };

    test('parses a fully populated block', () {
      final block = MokuroTextBlock.fromOcrJson(validBlockJson());

      expect(block.box, [10.0, 20.0, 110.0, 220.0]);
      expect(block.vertical, isTrue);
      expect(block.fontSize, 24.5);
      expect(block.linesCoords, hasLength(1));
      expect(block.linesCoords.first, hasLength(4));
      expect(block.lines, ['こんにちは']);
    });

    test('tolerates null lines_coords (MEKURU-12 regression)', () {
      final json = validBlockJson()..['lines_coords'] = null;

      final block = MokuroTextBlock.fromOcrJson(json);

      expect(block.linesCoords, isEmpty);
      expect(block.lines, ['こんにちは']);
    });

    test('tolerates missing lines_coords key', () {
      final json = validBlockJson()..remove('lines_coords');

      final block = MokuroTextBlock.fromOcrJson(json);

      expect(block.linesCoords, isEmpty);
    });

    test('applies defaults for missing box, vertical, font_size and lines', () {
      final block = MokuroTextBlock.fromOcrJson(<String, dynamic>{});

      expect(block.box, [0.0, 0.0, 0.0, 0.0]);
      expect(block.vertical, isTrue);
      expect(block.fontSize, 0.0);
      expect(block.linesCoords, isEmpty);
      expect(block.lines, isEmpty);
    });

    test('keeps lines_coords index-aligned when one quad is malformed', () {
      final json = validBlockJson()
        ..['lines'] = ['一行目', '二行目', '三行目']
        ..['lines_coords'] = [
          [
            [10, 20],
            [30, 20],
            [30, 200],
            [10, 200],
          ],
          null,
          [
            [50, 20],
            [70, 20],
            [70, 200],
            [50, 200],
          ],
        ];

      final block = MokuroTextBlock.fromOcrJson(json);

      expect(block.linesCoords, hasLength(3));
      expect(block.linesCoords[0], hasLength(4));
      expect(block.linesCoords[1], isEmpty);
      expect(block.linesCoords[2], hasLength(4));
      expect(block.linesCoords[2].first, [50.0, 20.0]);
    });

    test('replaces quads containing malformed points with empty quads', () {
      final json = validBlockJson()
        ..['lines_coords'] = [
          [
            [10, null],
            [30, 20],
            [30, 200],
            [10, 200],
          ],
        ];

      final block = MokuroTextBlock.fromOcrJson(json);

      expect(block.linesCoords, hasLength(1));
      expect(block.linesCoords.first, isEmpty);
    });

    test('replaces null line entries with empty strings to keep alignment', () {
      final json = validBlockJson()..['lines'] = ['一行目', null, '三行目'];

      final block = MokuroTextBlock.fromOcrJson(json);

      expect(block.lines, ['一行目', '', '三行目']);
    });

    test('coerces integer font_size and box values to doubles', () {
      final json = validBlockJson()
        ..['font_size'] = 24
        ..['box'] = [1, 2, 3, 4];

      final block = MokuroTextBlock.fromOcrJson(json);

      expect(block.fontSize, 24.0);
      expect(block.box, [1.0, 2.0, 3.0, 4.0]);
    });
  });
}
