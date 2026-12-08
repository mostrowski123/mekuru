// A book whose own furigana is written in full-size kana, an older printing
// style, shows it with small kana while "Small kana in furigana" is on, as
// real MeCab reads the word, and as the book wrote it once it is off.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/data/services/mecab_service.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/custom_epub_controller.dart';
import 'package:mekuru/features/reader/presentation/widgets/custom_epub_viewer.dart';

import 'shared/scroll_view_fixture.dart' show openReader;
import 'shared/test_infrastructure.dart' show writeFixtureEpub;
import 'test_helpers.dart';

const _title = '小書き';

/// One chapter opening on 合宿 with its furigana kanji by kanji in full-size
/// kana (がつ, しゆく), then 規約 with きやく, whose や is really full size,
/// and 結婚 as けつ and こん, whose こん has nothing that could be small.
const _body =
    '<p><ruby>合<rt>がつ</rt></ruby><ruby>宿<rt>しゆく</rt></ruby>に行く。'
    '<ruby>規約<rt>きやく</rt></ruby>を読む。'
    '<ruby>結<rt>けつ</rt></ruby><ruby>婚<rt>こん</rt></ruby>する。</p>';

/// The furigana in the chapter on screen, in order.
Future<String> _furigana(CustomEpubController controller) async =>
    await controller.debugEvaluateJavascript(
          'Array.prototype.map.call('
          "rendition.getContents()[0].document.querySelectorAll('rt'), "
          "function (rt) { return rt.textContent; }).join(' ')",
        )
        as String;

/// Waits up to 20 s for the furigana on screen to read [want].
Future<void> _expectFurigana(
  WidgetTester tester,
  CustomEpubController controller,
  String want, {
  required String reason,
}) async {
  var got = '';
  for (var tick = 0; tick < 80 && got != want; tick++) {
    await tester.pump(const Duration(milliseconds: 250));
    got = await _furigana(controller);
  }
  expect(got, want, reason: reason);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('small_kana_');
    await cleanupAppBooksDir();
  });
  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
    await cleanupAppBooksDir();
  });

  testWidgets('the book furigana shows small kana while the setting is on', (
    tester,
  ) async {
    await MecabService.instance.init();
    final controller = await openReader(
      tester,
      await writeFixtureEpub(tempDir, title: _title, body: _body),
      _title,
      settings: const ReaderSettings(smallKanaFurigana: true),
    );

    await _expectFurigana(
      tester,
      controller,
      'がっ しゅく きやく けっ こん',
      reason: '合宿 and 結婚 as MeCab reads them; the や of 規約 is really full size',
    );

    ProviderScope.containerOf(
      tester.element(find.byType(CustomEpubViewer)),
    ).read(readerSettingsProvider.notifier).setSmallKanaFurigana(false);

    await _expectFurigana(
      tester,
      controller,
      'がつ しゆく きやく けつ こん',
      reason: 'turned off, the furigana is as the book wrote it',
    );
  });
}
