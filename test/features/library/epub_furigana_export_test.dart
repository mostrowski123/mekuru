import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/utils/japanese_text.dart';
import 'package:mekuru/features/backup/data/services/full_backup_zip.dart'
    show readZipDirectory;
import 'package:mekuru/features/library/data/services/epub_furigana_export.dart';
import 'package:mekuru/features/library/presentation/widgets/furigana_export_action.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/data/services/furigana_generator.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

import '../../shared/epub_fixtures.dart' show withSizesAfterFiles;
import '../../shared/fake_furigana_tokenizer.dart';

/// [writeFuriganaEpub]'s output as bytes. The app never reads it this way:
/// it would hold the whole book in memory.
Future<Uint8List?> buildFuriganaEpub(
  String epubPath, {
  required FuriganaMode mode,
  FuriganaGenerator? generator,
  bool Function(String baseText)? stripRubyWhere,
}) async {
  final dir = await Directory.systemTemp.createTemp('furigana_export_');
  try {
    final outPath = p.join(dir.path, 'out.epub');
    final written = await writeFuriganaEpub(
      epubPath,
      outPath,
      mode: mode,
      generator: generator,
      stripRubyWhere: stripRubyWhere,
    );
    return written ? await File(outPath).readAsBytes() : null;
  } finally {
    await dir.delete(recursive: true);
  }
}

const _containerXml =
    '<?xml version="1.0" encoding="UTF-8"?>'
    '<container version="1.0" '
    'xmlns="urn:oasis:names:tc:opendocument:xmlns:container">'
    '<rootfiles><rootfile full-path="OEBPS/content.opf" '
    'media-type="application/oebps-package+xml"/></rootfiles></container>';

const _contentOpf =
    '<?xml version="1.0" encoding="UTF-8"?>'
    '<package xmlns="http://www.idpf.org/2007/opf" version="3.0" '
    'unique-identifier="id"><metadata/>'
    '<manifest>'
    '<item id="c1" href="chapter1.xhtml" media-type="application/xhtml+xml"/>'
    '<item id="css" href="style.css" media-type="text/css"/>'
    '<item id="img" href="image.png" media-type="image/png"/>'
    '</manifest>'
    '<spine><itemref idref="c1"/></spine></package>';

final _imageBytes = Uint8List.fromList(List.generate(64, (i) => i * 3 % 251));

Uint8List buildTestEpub(
  String chapterXhtml, {
  bool withMimetype = true,
  String opf = _contentOpf,
}) {
  final archive = Archive();
  if (withMimetype) {
    archive.addFile(
      ArchiveFile.noCompress(
        'mimetype',
        20,
        utf8.encode('application/epub+zip'),
      ),
    );
  }
  archive.addFile(
    ArchiveFile.bytes('META-INF/container.xml', utf8.encode(_containerXml)),
  );
  archive.addFile(ArchiveFile.bytes('OEBPS/content.opf', utf8.encode(opf)));
  archive.addFile(
    ArchiveFile.bytes('OEBPS/chapter1.xhtml', utf8.encode(chapterXhtml)),
  );
  archive.addFile(ArchiveFile.bytes('OEBPS/style.css', utf8.encode('body{}')));
  archive.addFile(ArchiveFile.bytes('OEBPS/image.png', _imageBytes));
  return ZipEncoder().encodeBytes(archive);
}

String chapter(String body) =>
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<!DOCTYPE html>\n'
    '<html xmlns="http://www.w3.org/1999/xhtml"><head><title>漢字の本</title>'
    '<style>p { color: red; }</style></head>'
    '<body>$body</body></html>';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('epub_export_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<String> writeEpub(Uint8List bytes) async {
    final file = File('${tempDir.path}/book.epub');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  String chapterOf(Uint8List out) => utf8.decode(
    ZipDecoder()
        .decodeBytes(out)
        .findFile('OEBPS/chapter1.xhtml')!
        .readBytes()!,
  );

  group('exportFileName', () {
    test('sanitizes hostile characters and appends the suffix', () {
      expect(exportFileName('吾輩は猫である'), '吾輩は猫である (furigana).epub');
      expect(exportFileName('a/b:c?'), 'a_b_c_ (furigana).epub');
      expect(exportFileName(''), 'book (furigana).epub');
      expect(exportFileName('あ' * 200).length, lessThan(100));
      // The export is written under this name, and a name holds 255 bytes.
      for (final title in ['あ' * 200, '😀' * 200, 'a' * 200]) {
        expect(utf8.encode(exportFileName(title)).length, lessThan(256));
      }
      expect(sanitizedExportBaseName('a' * 200), 'a' * 80);
    });
  });

  group('furiganaTargets', () {
    test('skips ruby/script/style/head subtrees and kana-only nodes', () {
      final doc = XmlDocument.parse(
        chapter(
          '<p>今日</p>'
          '<p><ruby>既存<rt>きそん</rt></ruby></p>'
          '<p>かなだけ</p>'
          '<script>var x = "漢字";</script>',
        ),
        entityMapping: const XmlDefaultEntityMapping.html5(),
      );
      final targets = furiganaTargets(doc);
      expect(targets.map((t) => t.value).toList(), ['今日']);
    });
  });

  group('spliceRuby', () {
    test('wraps f-carrying segments in ruby and keeps plain text', () {
      final doc = XmlDocument.parse('<p>a今日b</p>');
      final node = doc.descendants.whereType<XmlText>().single;
      spliceRuby(node, [
        {'t': 'a'},
        {'t': '今日', 'f': 'きょう'},
        {'t': 'b'},
      ]);
      expect(doc.toXmlString(), '<p>a<ruby>今日<rt>きょう</rt></ruby>b</p>');
    });
  });

  group('stripRubyXhtml', () {
    test('unwraps publisher ruby to base text', () {
      final result = stripRubyXhtml(
        chapter('<p>これは<ruby>既存<rt>きそん</rt></ruby>です</p>'),
      );
      expect(result, isNotNull);
      expect(result, contains('これは既存です'));
      expect(result, isNot(contains('<rt>')));
    });

    test('returns null when there is no ruby', () {
      expect(stripRubyXhtml(chapter('<p>なにもない</p>')), isNull);
    });
  });

  group('annotateXhtml', () {
    test('rewrites kanji text and survives html entities', () async {
      final generator = FuriganaGenerator(
        FakeFuriganaTokenizer({
          '今日\u00a0&明日': [fakeToken('今日', 'キョウ', 0)],
        }),
      );
      final result = await annotateXhtml(
        chapter('<p>今日&nbsp;&amp;明日</p>'),
        generator,
      );
      expect(result, isNotNull);
      expect(result, contains('<ruby>今日<rt>きょう</rt></ruby>'));
      // The nbsp must round-trip as a real character, not a mangled
      // "&amp;nbsp;" literal, and the ampersand must stay escaped.
      expect(result, contains('\u00a0'));
      expect(result, isNot(contains('&amp;nbsp;')));
      expect(result, contains('&amp;'));
    });

    test('returns null on unparseable input', () async {
      final generator = FuriganaGenerator(FakeFuriganaTokenizer(const {}));
      expect(await annotateXhtml('<p>今日<broken', generator), isNull);
    });

    test(
      'stripRubyWhere unwraps matching authored ruby, keeps the rest',
      () async {
        final generator = FuriganaGenerator(FakeFuriganaTokenizer(const {}));
        final result = await annotateXhtml(
          chapter(
            '<p><ruby>今日<rt>きょう</rt></ruby>は'
            '<ruby>鬱<rt>うつ</rt></ruby>だ</p>',
          ),
          generator,
          stripRubyWhere: authoredRubyStripFor(FuriganaMode.aboveLevel, 3),
        );
        // Strip-only change (no annotations) must still rewrite the entry.
        expect(result, isNotNull);
        expect(result, contains('今日は'));
        expect(result, isNot(contains('<rt>きょう</rt>')));
        expect(result, contains('<ruby>鬱<rt>うつ</rt></ruby>'));
      },
    );
  });

  group('buildFuriganaEpub', () {
    test('mode all annotates chapters, preserves other entries', () async {
      final path = await writeEpub(buildTestEpub(chapter('<p>今日</p>')));
      final generator = FuriganaGenerator(
        FakeFuriganaTokenizer({
          '今日': [fakeToken('今日', 'キョウ', 0)],
        }),
      );

      final out = await buildFuriganaEpub(
        path,
        mode: FuriganaMode.all,
        generator: generator,
      );

      expect(out, isNotNull);
      final decoded = ZipDecoder().decodeBytes(out!);
      expect(decoded.files.first.name, 'mimetype');
      expect(decoded.files.first.compression, CompressionType.none);
      final chapterOut = utf8.decode(
        decoded.findFile('OEBPS/chapter1.xhtml')!.readBytes()!,
      );
      expect(chapterOut, contains('<ruby>今日<rt>きょう</rt></ruby>'));
      expect(decoded.findFile('OEBPS/image.png')!.readBytes(), _imageBytes);
      expect(
        utf8.decode(decoded.findFile('OEBPS/style.css')!.readBytes()!),
        'body{}',
      );
    });

    test('mode book returns the original bytes untouched', () async {
      final bytes = buildTestEpub(chapter('<p>今日</p>'));
      final path = await writeEpub(bytes);

      final out = await buildFuriganaEpub(path, mode: FuriganaMode.book);

      expect(out, bytes);
    });

    test('mode hide strips all ruby', () async {
      final path = await writeEpub(
        buildTestEpub(chapter('<p><ruby>既存<rt>きそん</rt></ruby>と今日</p>')),
      );

      final out = await buildFuriganaEpub(path, mode: FuriganaMode.hide);

      final chapterOut = chapterOf(out!);
      expect(chapterOut, isNot(contains('<rt>')));
      expect(chapterOut, contains('既存と今日'));
    });

    test('aboveLevel strips known authored ruby, annotates hard bare '
        'kanji, keeps hard authored ruby', () async {
      final path = await writeEpub(
        buildTestEpub(
          chapter(
            '<p><ruby>今日<rt>きょう</rt></ruby>の'
            '<ruby>鬱<rt>うつ</rt></ruby>と憂鬱</p>',
          ),
        ),
      );
      const level = 3;
      final generator = FuriganaGenerator(
        FakeFuriganaTokenizer({
          '今日': [fakeToken('今日', 'キョウ', 0)],
          'と憂鬱': [fakeToken('と', 'ト', 0), fakeToken('憂鬱', 'ユウウツ', 1)],
        }),
        skipToken: (t) => !wordNeedsFuriganaAboveLevel(t.surface, level),
      );

      final out = await buildFuriganaEpub(
        path,
        mode: FuriganaMode.aboveLevel,
        generator: generator,
        stripRubyWhere: authoredRubyStripFor(FuriganaMode.aboveLevel, level),
      );

      final chapterOut = chapterOf(out!);
      // N5 authored ruby unwrapped and not re-annotated.
      expect(chapterOut, isNot(contains('<rt>きょう</rt>')));
      expect(chapterOut, contains('今日の'));
      // N1 authored ruby untouched (its reading wins over MeCab's).
      expect(chapterOut, contains('<ruby>鬱<rt>うつ</rt></ruby>'));
      // N1 bare text still gets generated ruby.
      expect(chapterOut, contains('<ruby>憂鬱<rt>ゆううつ</rt></ruby>'));
    });

    test('wanikani mode bakes in the known-kanji filter', () async {
      final path = await writeEpub(
        buildTestEpub(
          chapter(
            '<p><ruby>今日<rt>きょう</rt></ruby>の'
            '<ruby>鬱<rt>うつ</rt></ruby>と憂鬱</p>',
          ),
        ),
      );
      final known = '今日'.runes.toSet();
      final generator = FuriganaGenerator(
        FakeFuriganaTokenizer({
          '今日': [fakeToken('今日', 'キョウ', 0)],
          'と憂鬱': [fakeToken('と', 'ト', 0), fakeToken('憂鬱', 'ユウウツ', 1)],
        }),
        skipToken: furiganaGeneratorFor(
          FuriganaMode.wanikani,
          3,
          knownKanji: known,
        ).skipToken,
      );

      final out = await buildFuriganaEpub(
        path,
        mode: FuriganaMode.wanikani,
        generator: generator,
        stripRubyWhere: authoredRubyStripFor(
          FuriganaMode.wanikani,
          3,
          knownKanji: known,
        ),
      );

      final chapterOut = chapterOf(out!);
      // Authored ruby over known kanji unwrapped and not re-annotated.
      expect(chapterOut, isNot(contains('<rt>きょう</rt>')));
      expect(chapterOut, contains('今日の'));
      // Authored ruby over an unknown kanji untouched.
      expect(chapterOut, contains('<ruby>鬱<rt>うつ</rt></ruby>'));
      // Bare text with unknown kanji still gets generated ruby.
      expect(chapterOut, contains('<ruby>憂鬱<rt>ゆううつ</rt></ruby>'));
    });

    test('container.xml and OPF survive export byte-identical', () async {
      final path = await writeEpub(buildTestEpub(chapter('<p>今日</p>')));

      final out = await buildFuriganaEpub(path, mode: FuriganaMode.hide);

      // The exporter reads both files to find the manifest; consumed decoder
      // entries get corrupted (double-deflated) if passed through to the
      // encoder — which made exported books unimportable.
      final decoded = ZipDecoder().decodeBytes(out!);
      expect(
        utf8.decode(decoded.findFile('META-INF/container.xml')!.readBytes()!),
        _containerXml,
      );
      expect(
        utf8.decode(decoded.findFile('OEBPS/content.opf')!.readBytes()!),
        _contentOpf,
      );
    });

    test('refuses a book whose file was cut off', () async {
      // It used to write a book with no chapters and report success.
      final whole = buildTestEpub(chapter('<p>今日</p>'));
      final path = await writeEpub(whole.sublist(0, whole.length - 30));

      await expectLater(
        buildFuriganaEpub(path, mode: FuriganaMode.hide),
        throwsFormatException,
      );
    });

    test('a book whose files have their sizes after them comes out '
        'whole', () async {
      final path = await writeEpub(
        withSizesAfterFiles(
          buildTestEpub(chapter('<p><ruby>猫<rt>ねこ</rt></ruby></p>')),
        ),
      );
      final out = p.join(tempDir.path, 'out.epub');

      expect(
        await writeFuriganaEpub(path, out, mode: FuriganaMode.hide),
        isTrue,
      );

      // What the list at its end says of each file, which the reader goes by.
      final contents = ZipDecoder().decodeBytes(File(out).readAsBytesSync());
      final listed = readZipDirectory(out);
      expect(listed, hasLength(6));
      for (final file in listed) {
        expect(
          file.uncompressedSize,
          contents.findFile(file.filename)!.content.length,
          reason: file.filename,
        );
      }
    });

    test('returns null when the tokenizer cannot come up', () async {
      final path = await writeEpub(buildTestEpub(chapter('<p>今日</p>')));
      final generator = FuriganaGenerator(
        FakeFuriganaTokenizer(const {}, ready: false),
      );

      expect(
        await buildFuriganaEpub(
          path,
          mode: FuriganaMode.all,
          generator: generator,
        ),
        isNull,
      );
    });

    test('still rewrites a chapter when another manifest href does not '
        'percent-decode', () async {
      final opf = _contentOpf.replaceFirst(
        '<manifest>',
        '<manifest><item id="bad" href="bad%zzz.xhtml" '
            'media-type="application/xhtml+xml"/>',
      );
      final path = await writeEpub(
        buildTestEpub(chapter('<p><ruby>既存<rt>きそん</rt></ruby></p>'), opf: opf),
      );

      final out = await buildFuriganaEpub(path, mode: FuriganaMode.hide);

      // The good sibling must still be recognized and rewritten.
      expect(chapterOf(out!), isNot(contains('<rt>')));
    });

    test('rewrites a chapter whose link does not percent-decode', () async {
      // Bytes that are not UTF-8: the zip entry is named as the href is
      // written.
      final archive =
          ZipDecoder().decodeBytes(
            buildTestEpub(
              chapter('<p>本文</p>'),
              opf: _contentOpf.replaceFirst('chapter1.xhtml', 'ch%FF.xhtml'),
            ),
          )..addFile(
            ArchiveFile.bytes(
              'OEBPS/ch%FF.xhtml',
              utf8.encode(chapter('<p><ruby>既存<rt>きそん</rt></ruby></p>')),
            ),
          );
      final path = await writeEpub(ZipEncoder().encodeBytes(archive));

      final out = await buildFuriganaEpub(path, mode: FuriganaMode.hide);

      final rewritten = ZipDecoder()
          .decodeBytes(out!)
          .findFile('OEBPS/ch%FF.xhtml')!
          .readBytes()!;
      expect(utf8.decode(rewritten), isNot(contains('<rt>')));
    });

    test('rewrites a chapter whose file is named with the escape written '
        'out', () async {
      // The link decodes (`ch 1.xhtml`), but the zip entry is named as the
      // href is written.
      final archive =
          ZipDecoder().decodeBytes(
            buildTestEpub(
              chapter('<p>本文</p>'),
              opf: _contentOpf.replaceFirst('chapter1.xhtml', 'ch%201.xhtml'),
            ),
          )..addFile(
            ArchiveFile.bytes(
              'OEBPS/ch%201.xhtml',
              utf8.encode(chapter('<p><ruby>既存<rt>きそん</rt></ruby></p>')),
            ),
          );
      final path = await writeEpub(ZipEncoder().encodeBytes(archive));

      final out = await buildFuriganaEpub(path, mode: FuriganaMode.hide);

      final rewritten = ZipDecoder()
          .decodeBytes(out!)
          .findFile('OEBPS/ch%201.xhtml')!
          .readBytes()!;
      expect(utf8.decode(rewritten), isNot(contains('<rt>')));
    });

    test(
      'malformed chapter is copied unmodified and export continues',
      () async {
        final path = await writeEpub(buildTestEpub('<p>今日<broken'));
        final generator = FuriganaGenerator(
          FakeFuriganaTokenizer({
            '今日': [fakeToken('今日', 'キョウ', 0)],
          }),
        );

        final out = await buildFuriganaEpub(
          path,
          mode: FuriganaMode.all,
          generator: generator,
        );

        expect(out, isNotNull);
        expect(chapterOf(out!), '<p>今日<broken');
      },
    );
  });
}
