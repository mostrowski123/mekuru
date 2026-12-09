// Line and letter spacing set while a book is open: the reader re-themes the
// chapter and lays it out again, the text takes the new spacing and the
// furigana keeps the book's own. On a real WebView, so WKWebView on iOS too
// (tool/bridge_test checks the same rules in desktop Chrome).

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/custom_epub_viewer.dart';

import 'shared/scroll_view_fixture.dart'
    show expectPageShown, openReader, writeScrollViewEpub;
import 'test_helpers.dart';

const _title = '行間テスト';

// The first paragraph's font size, line height and letter spacing in px,
// and the letter spacing of furigana added to the chapter now.
const _spacingJs =
    '(function () {'
    '  var doc = rendition.getContents()[0].document;'
    '  var p = getComputedStyle(doc.querySelector("p"));'
    '  doc.body.insertAdjacentHTML("afterbegin",'
    '    "<p><ruby>\\u6f22\\u5b57<rt>\\u304b\\u3093\\u3058</rt></ruby></p>");'
    '  var rt = getComputedStyle(doc.querySelector("rt"));'
    '  return JSON.stringify({size: parseFloat(p.fontSize),'
    '    line: parseFloat(p.lineHeight), letter: parseFloat(p.letterSpacing),'
    '    rt: rt.letterSpacing});'
    '})()';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('reader_spacing_');
    await cleanupAppBooksDir();
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
    await cleanupAppBooksDir();
  });

  testWidgets(
    'spacing set in an open book reaches its text, not its furigana',
    (tester) async {
      final controller = await openReader(
        tester,
        await writeScrollViewEpub(tempDir, title: _title, vertical: true),
        _title,
        settings: const ReaderSettings(),
      );

      ProviderScope.containerOf(
          tester.element(find.byType(CustomEpubViewer)),
        ).read(readerSettingsProvider.notifier)
        ..setLineHeight(2.0)
        ..setLetterSpacing(0.1);
      await tester.pump(const Duration(seconds: 3));

      final got = await evalJson(controller, _spacingJs);
      final size = (got['size'] as num).toDouble();
      expect(
        (got['line'] as num).toDouble(),
        closeTo(2.0 * size, 0.5),
        reason: '$got',
      );
      expect(
        (got['letter'] as num).toDouble(),
        closeTo(0.1 * size, 0.1),
        reason: '$got',
      );
      expect(got['rt'], 'normal', reason: '$got');
      await expectPageShown(controller, reason: 'after the re-layout');
    },
  );
}
