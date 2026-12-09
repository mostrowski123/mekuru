// A Japanese book made in horizontal text (no vertical styling of its own)
// opens horizontal. Turning vertical text on lays it out vertically: the
// reader sends 'vertical-rl', and the bridge's section hook
// (forceSectionWritingMode() in reader_bridge.js) puts it on each chapter's
// root and body before epub.js lays the chapter out, so the book pages on
// the vertical axis. Before,
// the switch only stopped forcing horizontal text, and such a book stayed
// horizontal (Sentry feedback MEKURU-36).

import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/custom_epub_viewer.dart';

import 'shared/scroll_view_fixture.dart' show openReader, writeScrollViewEpub;
import 'shared/test_infrastructure.dart' show readerOpenWait;
import 'test_helpers.dart';

const _title = '横書きの本';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('reader_horizontal_book_');
    await cleanupAppBooksDir();
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
    await cleanupAppBooksDir();
  });

  testWidgets('vertical text on lays a horizontally made book out vertically', (
    tester,
  ) async {
    final controller = await openReader(
      tester,
      await writeScrollViewEpub(tempDir, title: _title, vertical: false),
      _title,
      settings: const ReaderSettings(),
    );

    Future<Map<String, dynamic>> layout() => evalJson(
      controller,
      '(function () {'
      '  var doc = rendition.manager.views._views[0].contents.document;'
      '  return JSON.stringify({'
      '    html: getComputedStyle(doc.documentElement).writingMode,'
      '    body: getComputedStyle(doc.body).writingMode,'
      '    axis: rendition.manager.settings.axis,'
      '    cfi: rendition.currentLocation().start.cfi,'
      '    scrollTop: document.querySelector(".epub-container").scrollTop'
      '  });'
      '})()',
    );

    final horizontal = await layout();
    expect(horizontal['html'], 'horizontal-tb', reason: '$horizontal');
    expect(horizontal['axis'], 'horizontal', reason: '$horizontal');

    final viewer = find.byType(CustomEpubViewer);
    final before = find.byKey(tester.widget<CustomEpubViewer>(viewer).key!);
    ProviderScope.containerOf(
      tester.element(viewer),
    ).read(readerSettingsProvider.notifier).setVerticalText(true);
    await pumpUntilGone(tester, before);
    await pumpUntilGone(
      tester,
      find.byKey(const Key('reader-loading-overlay')),
      timeout: readerOpenWait,
    );
    await tester.pump(const Duration(seconds: 1));

    final vertical = await layout();
    expect(vertical['html'], 'vertical-rl', reason: '$vertical');
    expect(vertical['body'], 'vertical-rl', reason: '$vertical');
    expect(vertical['axis'], 'vertical', reason: '$vertical');

    // A page turn moves down the chapter to the next page.
    controller.next();
    await tester.pump(const Duration(seconds: 2));
    final turned = await layout();
    expect(turned['cfi'], isNot(vertical['cfi']), reason: '$turned');
    expect(
      (turned['scrollTop'] as num).toDouble(),
      greaterThan((vertical['scrollTop'] as num).toDouble()),
      reason: '$turned',
    );
  });
}
