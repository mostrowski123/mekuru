import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/library/data/services/epub_parser.dart';
import 'package:path/path.dart' as p;

import 'shared/epub_fixtures.dart';

void main() {
  final tempDirs = <String>{};

  void trackTempDir(String path) {
    tempDirs.add(path);
  }

  void trackTempFile(String path) {
    trackTempDir(File(path).parent.path);
  }

  tearDown(() async {
    for (final path in tempDirs) {
      try {
        final dir = Directory(path);
        if (await dir.exists()) {
          await dir.delete(recursive: true);
        }
      } catch (_) {
        // Windows may lock temp files — they'll be cleaned up by OS
      }
    }
    tempDirs.clear();
  });

  group('resolveEpubHref', () {
    test('takes a link that does not percent-decode as its literal text', () {
      // Bytes that are not UTF-8, and a '%' that starts no escape: a browser
      // takes such a link as it is, and the zip entry is named so.
      for (final ref in ['page_%FF.xhtml', 'a%E3%81.xhtml', '100%.xhtml']) {
        expect(resolveEpubHref('OEBPS', ref), 'OEBPS/$ref', reason: ref);
      }
    });

    test('drops a fragment or query after a bad escape', () {
      expect(
        resolveEpubHref('OEBPS', 'page_%FF.xhtml#p1'),
        'OEBPS/page_%FF.xhtml',
      );
      expect(
        resolveEpubHref('OEBPS', 'page_%FF.xhtml?v=1'),
        'OEBPS/page_%FF.xhtml',
      );
    });

    test('decodes a link that does percent-decode', () {
      expect(
        resolveEpubHref('OEBPS', '%E8%A1%A8%E7%B4%99.xhtml'),
        'OEBPS/表紙.xhtml',
      );
      expect(
        resolveEpubHref('OEBPS/text', '../a%20b.xhtml#x'),
        'OEBPS/a b.xhtml',
      );
    });
  });

  group('EpubParser — parseMetadataOnly', () {
    test('extracts title from dc:title', () async {
      final epubPath = await createTestEpub(title: '吾輩は猫である');
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.title, '吾輩は猫である');
    });

    test('extracts author from dc:creator', () async {
      final epubPath = await createTestEpub(title: '坊っちゃん', author: '夏目漱石');
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.author, '夏目漱石');
    });

    test('returns null author when not present', () async {
      final epubPath = await createTestEpub();
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.author, isNull);
    });

    test('finds cover image path via meta name="cover"', () async {
      final epubPath = await createTestEpub(includeCover: true);
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.coverImageRelativePath, isNotNull);
      expect(metadata.coverImageRelativePath, contains('cover.jpg'));
    });

    test('returns null coverImageRelativePath when no cover', () async {
      final epubPath = await createTestEpub(includeCover: false);
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.coverImageRelativePath, isNull);
    });

    test('falls back to filename when container.xml is missing', () async {
      final epubPath = await createTestEpub(includeContainerXml: false);
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.title, 'test');
    });

    test(
      'falls back to Japanese filename when metadata has no title',
      () async {
        final epubPath = await createTestEpub(
          includeContainerXml: false,
          fileName: '吾輩は猫である.epub',
        );
        trackTempFile(epubPath);

        final metadata = await EpubParser.parseMetadataOnly(epubPath);
        expect(metadata.title, '吾輩は猫である');
      },
    );

    test('falls back to filename when OPF has no dc:title', () async {
      const opfContent = '''<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
  </metadata>
  <manifest>
    <item id="chapter1" href="chapter1.xhtml" media-type="application/xhtml+xml"/>
  </manifest>
</package>''';
      final epubPath = await createTestEpub(
        customOpfContent: opfContent,
        includeCover: false,
        fileName: 'untitled-book.epub',
      );
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.title, 'untitled-book');
    });

    test('falls back to filename when dc:title is empty', () async {
      const opfContent = '''<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
    <dc:title>  </dc:title>
  </metadata>
  <manifest>
    <item id="chapter1" href="chapter1.xhtml" media-type="application/xhtml+xml"/>
  </manifest>
</package>''';
      final epubPath = await createTestEpub(
        customOpfContent: opfContent,
        includeCover: false,
        fileName: 'empty-title.epub',
      );
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.title, 'empty-title');
    });

    test(
      'full extraction also falls back to filename for missing title',
      () async {
        final epubPath = await createTestEpub(
          title: '',
          fileName: 'extracted-fallback.epub',
        );
        trackTempFile(epubPath);

        final extractDir = await Directory.systemTemp.createTemp(
          'epub_extract_fallback_',
        );
        trackTempDir(extractDir.path);

        final metadata = await EpubParser.parseEpub(epubPath, extractDir.path);
        expect(metadata.title, 'extracted-fallback');
      },
    );

    test('throws FileSystemException for non-existent file', () async {
      expect(
        () => EpubParser.parseMetadataOnly('/nonexistent/book.epub'),
        throwsA(isA<FileSystemException>()),
      );
    });

    test('throws FormatException for a corrupt archive', () async {
      final tempDir = await Directory.systemTemp.createTemp('epub_corrupt_');
      trackTempDir(tempDir.path);
      final corruptPath = '${tempDir.path}/corrupt.epub';
      await File(corruptPath).writeAsBytes(corruptZipBytes);

      final extractDir = await Directory.systemTemp.createTemp(
        'epub_corrupt_extract_',
      );
      trackTempDir(extractDir.path);

      await expectLater(
        EpubParser.parseEpub(corruptPath, extractDir.path),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('EpubParser — parseEpub (full extraction)', () {
    test('extracts all files and returns metadata', () async {
      final epubPath = await createTestEpub(title: '走れメロス', author: '太宰治');
      trackTempFile(epubPath);

      final extractDir = await Directory.systemTemp.createTemp('epub_extract_');
      trackTempDir(extractDir.path);

      final metadata = await EpubParser.parseEpub(epubPath, extractDir.path);

      expect(metadata.title, '走れメロス');
      expect(metadata.author, '太宰治');

      // Verify files were extracted
      final containerFile = File('${extractDir.path}/META-INF/container.xml');
      expect(await containerFile.exists(), isTrue);

      final opfFile = File('${extractDir.path}/OEBPS/content.opf');
      expect(await opfFile.exists(), isTrue);

      final chapterFile = File('${extractDir.path}/OEBPS/chapter1.xhtml');
      expect(await chapterFile.exists(), isTrue);
    });

    test('leaves out a file that would land outside the folder, and reads the '
        'rest', () async {
      final epubPath = await createTestEpub(title: '走れメロス');
      trackTempFile(epubPath);
      final root = await Directory.systemTemp.createTemp('epub_outside_');
      trackTempDir(root.path);
      final extractDir = p.join(root.path, 'books', 'book_1', 'content');

      final epub = File(epubPath);
      final archive = ZipDecoder().decodeBytes(await epub.readAsBytes());
      for (final name in [
        '../../../mekuru.db',
        'OEBPS/../../beside.txt',
        p.join(root.path, 'absolute.txt').replaceAll(r'\', '/'),
      ]) {
        archive.addFile(ArchiveFile.string(name, 'x'));
      }
      await epub.writeAsBytes(ZipEncoder().encode(archive));

      final metadata = await EpubParser.parseEpub(epubPath, extractDir);

      expect(metadata.title, '走れメロス');
      final files = [
        for (final entity in await root.list(recursive: true).toList())
          if (entity is File) entity.path,
      ];
      expect(files, contains(p.join(extractDir, 'OEBPS', 'chapter1.xhtml')));
      expect(files.where((path) => !p.isWithin(extractDir, path)), isEmpty);
    });

    test('extracts cover image file', () async {
      final epubPath = await createTestEpub(includeCover: true);
      trackTempFile(epubPath);

      final extractDir = await Directory.systemTemp.createTemp(
        'epub_extract_cover_',
      );
      trackTempDir(extractDir.path);

      final metadata = await EpubParser.parseEpub(epubPath, extractDir.path);

      expect(metadata.coverImageRelativePath, isNotNull);
      final coverFile = File(
        '${extractDir.path}/${metadata.coverImageRelativePath}',
      );
      expect(await coverFile.exists(), isTrue);

      // The extracted bytes must be the intact fixture JPEG — a cleared or
      // truncated archive entry would write empty/partial content.
      expect(await coverFile.readAsBytes(), testCoverJpegBytes);
    });

    test('finds a cover whose href is percent-encoded', () async {
      final epubPath = await createTestEpub(
        customOpfContent:
            '<?xml version="1.0" encoding="UTF-8"?>'
            '<package xmlns="http://www.idpf.org/2007/opf" version="3.0">'
            '<metadata/><manifest><item id="c" href="images/%63over.jpg" '
            'media-type="image/jpeg" properties="cover-image"/></manifest>'
            '</package>',
      );
      trackTempFile(epubPath);
      final extractDir = await Directory.systemTemp.createTemp('epub_cover_');
      trackTempDir(extractDir.path);

      final metadata = await EpubParser.parseEpub(epubPath, extractDir.path);

      expect(metadata.coverImageRelativePath, 'OEBPS/images/cover.jpg');
    });
  });

  group('EpubParser — EPUB 3 cover-image property', () {
    test('finds cover via properties="cover-image" (EPUB 3)', () async {
      final opfContent = '''<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
    <dc:title>EPUB3 Book</dc:title>
  </metadata>
  <manifest>
    <item id="cover" href="images/cover.png" media-type="image/png" properties="cover-image"/>
    <item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/>
  </manifest>
</package>''';

      final epubPath = await createTestEpub(
        customOpfContent: opfContent,
        includeCover: false,
      );
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.coverImageRelativePath, contains('cover.png'));
    });
  });

  group('EpubParser — fallback cover detection', () {
    test(
      'finds cover via item id containing "cover" with image media type',
      () async {
        final opfContent = '''<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="2.0">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
    <dc:title>Fallback Cover Book</dc:title>
  </metadata>
  <manifest>
    <item id="cover-image" href="cover.jpg" media-type="image/jpeg"/>
    <item id="chapter1" href="chapter1.xhtml" media-type="application/xhtml+xml"/>
  </manifest>
</package>''';

        final epubPath = await createTestEpub(
          customOpfContent: opfContent,
          includeCover: false,
        );
        trackTempFile(epubPath);

        final metadata = await EpubParser.parseMetadataOnly(epubPath);
        expect(metadata.coverImageRelativePath, contains('cover.jpg'));
      },
    );
  });

  group('EpubParser — language detection', () {
    test('extracts dc:language', () async {
      final epubPath = await createTestEpub(language: 'ja');
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.language, 'ja');
    });

    test('normalizes language with region code to primary subtag', () async {
      final epubPath = await createTestEpub(language: 'en-US');
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.language, 'en');
    });

    test('normalizes uppercase language to lowercase', () async {
      final epubPath = await createTestEpub(language: 'JA');
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.language, 'ja');
    });

    test('returns null language when not present', () async {
      final epubPath = await createTestEpub();
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.language, isNull);
    });

    test('extracts language via full extraction too', () async {
      final epubPath = await createTestEpub(language: 'fr');
      trackTempFile(epubPath);

      final extractDir = await Directory.systemTemp.createTemp(
        'epub_extract_lang_',
      );
      trackTempDir(extractDir.path);

      final metadata = await EpubParser.parseEpub(epubPath, extractDir.path);
      expect(metadata.language, 'fr');
    });
  });

  group('EpubParser — page-progression-direction', () {
    test('extracts page-progression-direction from spine', () async {
      final epubPath = await createTestEpub(pageProgressionDirection: 'rtl');
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.pageProgressionDirection, 'rtl');
    });

    test('extracts ltr page-progression-direction', () async {
      final epubPath = await createTestEpub(pageProgressionDirection: 'ltr');
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.pageProgressionDirection, 'ltr');
    });

    test('returns null pageProgressionDirection when not present', () async {
      final epubPath = await createTestEpub();
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.pageProgressionDirection, isNull);
    });

    test('extracts ppd via full extraction too', () async {
      final epubPath = await createTestEpub(pageProgressionDirection: 'rtl');
      trackTempFile(epubPath);

      final extractDir = await Directory.systemTemp.createTemp(
        'epub_extract_ppd_',
      );
      trackTempDir(extractDir.path);

      final metadata = await EpubParser.parseEpub(epubPath, extractDir.path);
      expect(metadata.pageProgressionDirection, 'rtl');
    });

    test('extracts both language and ppd together', () async {
      final epubPath = await createTestEpub(
        language: 'ja',
        pageProgressionDirection: 'rtl',
      );
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.language, 'ja');
      expect(metadata.pageProgressionDirection, 'rtl');
    });
  });

  group('EpubParser — primary-writing-mode', () {
    test('extracts vertical-rl writing mode', () async {
      final epubPath = await createTestEpub(
        language: 'ja',
        pageProgressionDirection: 'rtl',
        primaryWritingMode: 'vertical-rl',
      );
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.primaryWritingMode, 'vertical-rl');
    });

    test('extracts horizontal-tb writing mode', () async {
      final epubPath = await createTestEpub(
        language: 'ja',
        pageProgressionDirection: 'rtl',
        primaryWritingMode: 'horizontal-tb',
      );
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.primaryWritingMode, 'horizontal-tb');
    });

    test('returns null primaryWritingMode when not present', () async {
      final epubPath = await createTestEpub(language: 'ja');
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.primaryWritingMode, isNull);
    });

    test('normalizes writing mode to lowercase', () async {
      final epubPath = await createTestEpub(primaryWritingMode: 'Vertical-RL');
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.primaryWritingMode, 'vertical-rl');
    });

    test('extracts writing mode via full extraction too', () async {
      final epubPath = await createTestEpub(primaryWritingMode: 'vertical-rl');
      trackTempFile(epubPath);

      final extractDir = await Directory.systemTemp.createTemp(
        'epub_extract_wm_',
      );
      trackTempDir(extractDir.path);

      final metadata = await EpubParser.parseEpub(epubPath, extractDir.path);
      expect(metadata.primaryWritingMode, 'vertical-rl');
    });
  });

  group('EpubParser — vertical writing-mode CSS sniff', () {
    test('detects writing-mode: vertical-rl in a stylesheet', () async {
      final epubPath = await createTestEpub(
        language: 'ja',
        stylesheetContent: 'html { writing-mode: vertical-rl; }',
      );
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.hasVerticalCss, isTrue);
    });

    test('detects vendor-prefixed -epub-writing-mode declaration', () async {
      final epubPath = await createTestEpub(
        language: 'ja',
        stylesheetContent:
            'body { -epub-writing-mode:vertical-rl; -webkit-writing-mode:vertical-rl; }',
      );
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.hasVerticalCss, isTrue);
    });

    test('detects legacy tb-rl writing-mode value', () async {
      final epubPath = await createTestEpub(
        language: 'ja',
        stylesheetContent: 'html { writing-mode: tb-rl; }',
      );
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.hasVerticalCss, isTrue);
    });

    test('detects inline writing-mode style on body', () async {
      final epubPath = await createTestEpub(
        language: 'ja',
        chapterBodyStyle: 'writing-mode: vertical-rl',
      );
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.hasVerticalCss, isTrue);
    });

    test('reports false for horizontal-only stylesheet', () async {
      final epubPath = await createTestEpub(
        language: 'ja',
        stylesheetContent: 'html { writing-mode: horizontal-tb; }',
      );
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.hasVerticalCss, isFalse);
    });

    test('reports false when no stylesheet exists (Calibre-style)', () async {
      final epubPath = await createTestEpub(language: 'ja');
      trackTempFile(epubPath);

      final metadata = await EpubParser.parseMetadataOnly(epubPath);
      expect(metadata.hasVerticalCss, isFalse);
    });

    test('sniffs CSS via full extraction too', () async {
      final epubPath = await createTestEpub(
        language: 'ja',
        stylesheetContent: '.main { -epub-writing-mode: vertical-rl }',
      );
      trackTempFile(epubPath);

      final extractDir = await Directory.systemTemp.createTemp(
        'epub_extract_css_',
      );
      trackTempDir(extractDir.path);

      final metadata = await EpubParser.parseEpub(epubPath, extractDir.path);
      expect(metadata.hasVerticalCss, isTrue);
    });

    test('full extraction reports false without vertical CSS', () async {
      final epubPath = await createTestEpub(language: 'ja');
      trackTempFile(epubPath);

      final extractDir = await Directory.systemTemp.createTemp(
        'epub_extract_nocss_',
      );
      trackTempDir(extractDir.path);

      final metadata = await EpubParser.parseEpub(epubPath, extractDir.path);
      expect(metadata.hasVerticalCss, isFalse);
    });
  });
}
