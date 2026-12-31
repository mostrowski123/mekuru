import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A raw API that has a helper in this repo, and the files under [dir] that
/// use it today. A file that gains a use fails with the helper to call
/// instead. A file that loses one fails until its number here is lowered, so
/// the numbers only go down.
class _Row {
  const _Row(
    this.what,
    this.uses,
    this.use, {
    this.counts = const {},
    this.allowed = const {},
    this.within = '',
    this.dir = 'lib',
    this.ext = '.dart',
  });

  final String what;

  /// Only files in [dir] whose path contains this are scanned.
  final String within;

  /// The folder the row scans: `lib` or `test`, or '' for every one.
  final String dir;

  /// The kind of file the row scans: Dart, Kotlin (`.kt`), or the English
  /// messages (`.arb`).
  final String ext;

  /// The line of each use in a file's source, comment lines blanked.
  final List<int> Function(String source) uses;

  /// What to call instead, and where it lives.
  final String use;

  /// Known violations: uses per file today.
  final Map<String, int> counts;

  /// Uses read and judged legitimate: uses per file today, and why.
  final Map<String, (int, String)> allowed;
}

const _appKotlin = 'android/app/src/main';
const _ocrKotlin = 'packages/local_manga_ocr/android/src/main';

final _rows = [
  // Counted as found at e3e39d7d, not judged use by use.
  _Row(
    'Platform.isIOS or Platform.isAndroid',
    _matching(r'\bPlatform\.is(IOS|Android)\b'),
    'defaultTargetPlatform, which tests switch with '
        'debugDefaultTargetPlatformOverride (package:flutter/foundation.dart)',
    counts: {
      'lib/core/platform/ios_storage.dart': 1,
      'lib/core/services/sentry_setup.dart': 2,
      'lib/features/backup/data/services/prepare_staged_restore.dart': 1,
      'lib/features/library/presentation/screens/library_screen.dart': 3,
      'lib/features/sync/data/services/server_client.dart': 2,
      'lib/features/sync/presentation/providers/sync_providers.dart': 2,
      'lib/shared/widgets/adaptive_body.dart': 1,
    },
  ),
  _Row(
    'A platform check that picks an l10n key or its …Ios sibling',
    _matching(
      r'\b(TargetPlatform\.(iOS|android)|Platform\.is(IOS|Android))\b'
      r'[^;{}]{0,160}?\.\w+Ios\b',
    ),
    'a switch on wording, with both keys '
        '(lib/core/platform/capabilities.dart)',
  ),
  _Row(
    'ZipDecoder, or readBytes() on a zip entry',
    _matching(r'\bZipDecoder\(\)|\.readBytes\(\)'),
    'decodeZip(InputFileStream(path)) (lib/core/utils/zip_decode.dart), which '
        'refuses a file that was cut off, and read each entry once, with '
        '.content then clear(), as CbzParser._extractZip does '
        '(lib/features/manga/data/services/cbz_parser.dart)',
    allowed: {
      'lib/core/utils/zip_decode.dart': (1, 'decodeZip itself'),
      'lib/features/library/data/services/epub_parser.dart': (
        1,
        'parseEpub refuses an empty archive itself',
      ),
    },
  ),
  _Row(
    'Uri.decodeFull, decodeComponent or decodeQueryComponent',
    _matching(r'\bUri\.decode(Full|Component|QueryComponent)\('),
    'resolveEpubHref for an EPUB href '
        '(lib/features/library/data/services/epub_parser.dart), decodeHref '
        'for any other link (lib/core/utils/xhtml.dart): a link that does '
        'not decode keeps its literal text instead of throwing',
    allowed: {'lib/core/utils/xhtml.dart': (1, 'decodeHref itself')},
  ),
  // Counted as found at e3e39d7d, not judged use by use.
  _Row(
    'writeAsString or writeAsBytes',
    _matching(r'\.writeAs(String|Bytes)(Sync)?\('),
    'writeStringAtomic or writeBytesAtomic (lib/core/utils/atomic_file.dart)',
    counts: {
      'lib/features/backup/data/services/dart_full_backup_job.dart': 1,
      'lib/features/backup/data/services/full_backup_service.dart': 2,
      'lib/features/backup/data/services/prepare_staged_restore.dart': 1,
      'lib/features/free_books/presentation/providers/free_books_providers.dart':
          1,
      'lib/features/library/data/services/epub_parser.dart': 1,
      'lib/features/manga/data/services/cbz_parser.dart': 2,
      'lib/features/reader/data/services/mecab_service.dart': 1,
      'lib/features/settings/data/services/enhanced_furigana_dict_download_service.dart':
          1,
      'lib/features/settings/data/services/kanjivg_download_service.dart': 2,
      'lib/features/sync/data/services/server_download_work.dart': 2,
      'lib/features/vocabulary/data/repositories/vocabulary_repository.dart': 1,
      // Moved from model_download.dart: a model's INSTALLED marker.
      'lib/shared/downloads/download.dart': 1,
    },
    allowed: {
      'lib/core/utils/atomic_file.dart': (1, 'the atomic write itself'),
    },
  ),
  _Row(
    'pdfrx or PDFium',
    _matching(r"import 'package:(pdfrx|pdfium_dart)/"),
    'PdfPageDrawer for a page on screen, PdfPages for an import or for page '
        'files (lib/features/manga/data/services/). PDFium is not '
        'thread-safe: call neither from an isolate of your own or a '
        'WorkManager task, which run beside the reader',
    allowed: {
      for (final file in ['pdf_contents', 'pdf_page_drawer', 'pdf_pages'])
        'lib/features/manga/data/services/$file.dart': (1, 'an owner'),
      'lib/features/manga/data/services/pdf_page_pictures.dart': (
        2,
        "an owner, on pdfrx's worker",
      ),
      'lib/features/library/presentation/providers/library_providers.dart': (
        1,
        'only the exceptions, to word a failed import',
      ),
    },
  ),
  _Row(
    'scaffoldMessengerKey',
    _matching(r'\bscaffoldMessengerKey\b'),
    "ScaffoldMessenger.of(context), which in a sheet is the sheet's own, as "
        'LookupSheet sets up '
        '(lib/features/reader/presentation/widgets/lookup_sheet.dart), or '
        'announce() for work that outlives its screen (lib/main.dart)',
    allowed: {
      'lib/app.dart': (5, 'hands the key to MaterialApp'),
      'lib/main.dart': (4, 'declares the key, appL10n() and announce()'),
    },
  ),
  _Row(
    'An English string literal in Text, tooltip, labelText or hintText',
    _matching(
      r'''(Text\(|tooltip:|labelText:|hintText:)\s*['"][A-Z][a-z]+[ a-zA-Z]''',
    ),
    'an l10n key: add it to lib/l10n/app_en.arb and read it with '
        'context.l10n (lib/l10n/l10n.dart)',
    allowed: {
      'lib/features/dictionary/presentation/screens/dictionary_manager_screen.dart':
          (2, 'the lookup benchmark, shown only in debug builds'),
      'lib/features/manga/presentation/screens/pro_upgrade_screen.dart': (
        3,
        "the testers' sandbox refund button and its message, and the name "
            'Comic Text Detector',
      ),
      'lib/features/settings/presentation/screens/attributions_screen.dart': (
        1,
        "epub.js's licence, which stays verbatim",
      ),
      'lib/features/settings/presentation/widgets/ocr_attributions.dart': (
        1,
        'the name Comic Text Detector',
      ),
    },
  ),
  _Row(
    "A String error or message in a provider's state",
    _matching(r'\bfinal String\?\s+\w*([eE]rror|[mM]essage)\b'),
    'what happened (the exception, or an enum or record such as '
        'TileOutcome in lib/shared/downloads/download.dart), worded by the '
        "widget with its own context's l10n, as DownloadOutcomeText does "
        '(lib/shared/widgets/download_status.dart)',
    within: '/providers/',
  ),
  // The uses left in files other work held when this row came in.
  _Row(
    "An exception's own text handed to the user: details: '\$e', "
        "details: e.toString(), Text('\$error'), or e.toString() in a Text "
        'or returned as the message',
    _matching(
      r"\bdetails:\s*('\$\{?\w|\w+(\.error)?\.toString\(\))|"
      r"\bText\(\s*'\$\{?(e|err|error)\b|"
      r'(\bText\(\s*|=>\s*|\breturn\s+)(e|err|error)\.toString\(\)',
    ),
    'words for what did not happen and what to do, as dictionaryDownloadError '
        'does (lib/shared/widgets/download_status.dart), or LoadFailedText for '
        'a list that cannot load (lib/shared/widgets/load_failed_text.dart); '
        'the error itself goes to logFailure '
        '(lib/core/services/usage_telemetry.dart)',
    allowed: {
      'lib/core/services/usage_telemetry.dart': (
        1,
        "_failureText: an error's text for telemetry, scrubbed and never shown",
      ),
    },
  ),
  _Row(
    'A message placeholder named details or error, which takes whatever '
        "text the caller has, an exception's included",
    _freeTextPlaceholders,
    'a message that says what did not happen and what to do, or a {reason} '
        'placeholder that takes a sentence already worded, as '
        'backupFullJobPaused takes fullBackupFailureText '
        '(lib/features/backup/presentation/screens/full_backup_job_screen.dart)',
    ext: '.arb',
    within: 'lib/l10n/app_en.arb',
  ),
  _Row(
    'NetworkConsent.mobileData, a download allowed mobile data unasked',
    _matching(r'\bNetworkConsent\.mobileData\b'),
    'askNetwork(), the one mobile-data question, for the consent '
        '(lib/shared/widgets/mobile_data_dialog.dart)',
    allowed: {
      'lib/shared/widgets/mobile_data_dialog.dart': (1, 'askNetwork itself'),
    },
  ),
  _Row(
    'A raw HttpClient, IOClient, or package:http client or request',
    _matching(
      r'\bHttpClient(\(|\.new\b)|\bIOClient\(|\bhttp\.(Client|Request|'
      r'MultipartRequest|StreamedRequest|get|post|put|patch|delete|head|'
      r'read|readBytes)\(',
    ),
    'runDownload for a download (lib/shared/downloads/download.dart), or '
        "sendWithTimeout on an API class's own client "
        '(lib/core/services/http_transport.dart)',
    counts: {
      // Free books: to move onto runDownload, which owns their rules then.
      'lib/features/free_books/data/services/aozora_download.dart': 1,
      'lib/features/free_books/presentation/providers/free_books_providers.dart':
          2,
    },
    allowed: {
      'lib/core/services/download_to_file.dart': (
        1,
        "downloadToFile, the transfer of a part runDownload doesn't resume",
      ),
      'lib/core/services/server_http_client.dart': (
        3,
        'the transport of a server the user added (Komga, Kavita, the OCR '
            'server), with the self-signed certificate they allowed',
      ),
      'lib/features/ankidroid/data/services/anki_connect_service.dart': (
        1,
        "AnkiConnect, an API on the user's computer",
      ),
      'lib/features/manga/data/services/manga_ocr_client.dart': (
        2,
        'the OCR server API',
      ),
      'lib/features/manga/data/services/model_download_job.dart': (
        1,
        "a background model download's client, run by runWorkerDownload",
      ),
      'lib/features/manga/data/services/ocr_billing_client.dart': (
        2,
        'the billing API',
      ),
      'lib/features/settings/data/services/ocr_server_health_client.dart': (
        2,
        "the OCR server's health check",
      ),
      'lib/features/sync/data/services/http_server_client.dart': (
        2,
        'the Komga and Kavita APIs',
      ),
      'lib/features/wanikani/data/services/wanikani_api_client.dart': (
        2,
        'the WaniKani API',
      ),
      'lib/shared/downloads/download.dart': (
        1,
        'runDownload itself: a client per transfer, which a stop or a Wi-Fi '
            'drop closes',
      ),
    },
  ),
  _Row(
    'FilePicker, or a file dialog on the mekuru/android_saf or '
        'mekuru/ios_files channel',
    _matching(
      r"\bFilePicker\.|'(pickDirectory|pickDocument|saveDocument|pickFolder|"
      r"pickZip|exportFile)'",
    ),
    'pickFiles, pickAndroidFolder, pickAndroidZip, pickIosFolder, pickIosZip '
        'or saveFile (lib/core/platform/file_pick.dart), which handle every '
        'failure a file dialog is known to have',
    allowed: {
      'lib/core/platform/file_pick.dart': (8, 'the file dialogs themselves'),
    },
  ),
  _Row(
    'registerOneOffTask',
    _matching(r'\bregisterOneOffTask\b'),
    'WatchedJob, whose work goes on when Mekuru is swiped away '
        '(lib/core/services/watched_job.dart)',
    allowed: {
      'lib/core/services/watched_job.dart': (2, 'the job and its watch'),
    },
  ),
  _Row(
    'A WorkManager job registered in Kotlin',
    _matching(r'\bOneTimeWorkRequest'),
    'WatchedWorker.request, for a worker that is a WatchedWorker: its work '
        'goes on when Mekuru is swiped away (WatchedWorker.kt)',
    dir: '',
    ext: '.kt',
    allowed: {
      '$_ocrKotlin/kotlin/moe/matthew/mekuru/ocr/WatchedWorker.kt': (
        2,
        'the request itself, and the watch',
      ),
    },
  ),
  _Row(
    'cancelByUniqueName',
    _matching(r'\bcancelByUniqueName\b'),
    'cancelByTag, which cancels the watch of a WatchedJob as well: one that is '
        'left registers the work again (lib/core/services/watched_job.dart)',
    allowed: {
      'lib/core/services/watched_job.dart': (
        1,
        'a run that is over, which ends only its watch',
      ),
    },
  ),
  _Row(
    'Image.file or FileImage',
    _matching(r'\bImage\.file\(|\bFileImage\('),
    'fileImage(), which also shows AVIF on iOS and Android 7-11 '
        '(lib/core/platform/image_convert.dart)',
    allowed: {
      'lib/core/platform/image_convert.dart': (1, 'fileImage() itself'),
    },
  ),
  // Counted as found at e3e39d7d, not judged use by use.
  _Row(
    'ref.read, ref.watch, ref.listen, ref.refresh or ref.invalidate after an '
        'await with no mounted check between',
    _refAfterAwait,
    'a value read before the first await, or a mounted check after it '
        '(if (!mounted) return;)',
    counts: {
      'lib/features/backup/presentation/providers/backup_providers.dart': 27,
      'lib/features/backup/presentation/providers/full_backup_job_provider.dart':
          1,
      'lib/features/dictionary/presentation/providers/dictionary_catalog_providers.dart':
          2,
      'lib/features/free_books/presentation/providers/free_books_providers.dart':
          1,
      'lib/features/library/presentation/providers/library_providers.dart': 1,
      'lib/features/library/presentation/widgets/epub_manga_convert_action.dart':
          1,
      'lib/features/library/presentation/widgets/furigana_export_action.dart':
          2,
      'lib/features/library/presentation/widgets/manga_cbz_export_action.dart':
          1,
      'lib/features/manga/presentation/providers/local_ocr_providers.dart': 2,
      'lib/features/manga/presentation/screens/manga_reader_screen.dart': 4,
      'lib/features/manga/presentation/widgets/local_ocr_page_overlay.dart': 1,
      'lib/features/manga/presentation/widgets/ocr_action_sheet.dart': 5,
      'lib/features/reader/presentation/screens/reader_screen.dart': 1,
      'lib/features/settings/presentation/providers/app_settings_providers.dart':
          1,
      'lib/features/settings/presentation/providers/enhanced_furigana_dict_providers.dart':
          2,
      'lib/features/sync/presentation/screens/server_settings_screen.dart': 1,
      'lib/features/wanikani/presentation/providers/wanikani_providers.dart': 3,
      'lib/features/wanikani/presentation/screens/wanikani_settings_screen.dart':
          2,
    },
  ),
  _Row(
    'A test that builds its own AppDatabase',
    _matching(r'\bAppDatabase\('),
    'createTestDatabase(), an in-memory database '
        '(test/shared/test_database.dart)',
    dir: 'test',
    allowed: {
      'test/shared/test_database.dart': (1, 'createTestDatabase() itself'),
      'test/database_migration_test.dart': (
        37,
        'migrates a database file and reopens it',
      ),
      'test/database_busy_timeout_test.dart': (
        1,
        "the default constructor's on-disk connection",
      ),
      'test/features/backup/full_backup_plan_test.dart': (
        1,
        'writes the snapshot file the plan reads',
      ),
      'test/features/backup/prepare_staged_restore_test.dart': (
        1,
        'writes the staged database file the restore reads',
      ),
      'test/features/dictionary/dictionary_import_full_disk_test.dart': (
        1,
        'a database file capped in size, on a background isolate, to fill it',
      ),
    },
  ),
  _Row(
    "ML Kit's handwriting plugin",
    _matching(r'package:google_mlkit_digital_ink_recognition/'),
    'handwritingRecognizerProvider '
        '(lib/features/dictionary/presentation/providers/'
        'handwriting_providers.dart)',
    allowed: {
      'lib/features/dictionary/data/services/handwriting/ml_kit_handwriting.dart':
          (1, 'MlKitHandwriting, the one wrapper'),
    },
  ),
  _Row(
    "Flutter's own bottom sheet, whose content ends under Android's "
        'navigation bar unless each sheet remembers the inset',
    _matching(
      r'\bshow(Modal)?BottomSheet\b|\bModalBottomSheetRoute\b|'
      r'\bbottomSheet:|\bshowCupertino(Sheet|ModalPopup)\b',
    ),
    'showAppSheet, which ends the content of every sheet above the bar '
        '(lib/shared/widgets/app_sheet.dart)',
    allowed: {'lib/shared/widgets/app_sheet.dart': (1, 'showAppSheet itself')},
  ),
  _Row(
    "A vertical scroll view whose padding leaves out the system bar's inset, "
        "so a pushed screen ends under Android's navigation bar",
    _scrollPaddingWithoutInset,
    'a padding whose bottom adds scrollEndInset(context) '
        '(lib/shared/widgets/scroll_end_inset.dart). A ListView or GridView '
        'with no padding adds the inset itself. The content of a sheet needs '
        'none: list it under allowed',
    allowed: {
      'lib/features/ankidroid/presentation/screens/anki_card_creation_screen.dart':
          (1, 'ends above the Add to Anki button, which is in a SafeArea'),
      'lib/features/free_books/presentation/widgets/aozora_tab.dart': (
        1,
        'a sheet, which showAppSheet ends above the bar',
      ),
      'lib/features/free_books/presentation/widgets/tadoku_tab.dart': (
        1,
        'a sheet, which showAppSheet ends above the bar',
      ),
      'lib/features/reader/presentation/widgets/lookup_sheet.dart': (
        1,
        'a sheet: showAppSheet, or at the top its own SafeArea, insets it',
      ),
      'lib/features/reader/presentation/widgets/sentence_translation_view.dart':
          (1, 'shown inside the lookup sheet, as above'),
    },
  ),
  _Row(
    'canLaunchUrl, which answers no for a web link on an Android device '
        'whose browser the system hides from apps, though the link opens',
    _matching(r'\bcanLaunchUrl\b'),
    'openWebLink, which opens the link and returns false when nothing could '
        '(lib/core/platform/web_link.dart)',
    allowed: {
      'lib/features/ankidroid/data/services/anki_mobile_service.dart': (
        1,
        "asks iOS whether AnkiMobile's own URL scheme is installed",
      ),
    },
  ),
];

/// The messages whose placeholder is named details or error but only ever
/// takes the OCR server's own explanation.
const _placeholdersAllowed = {
  // The OCR server's own explanation of why it refused (HTTP 422).
  'ocrErrorRejected',
  // The OCR server's own explanation beside the HTTP status.
  'ocrErrorStatus',
};

final _freeTextPlaceholder = RegExp(r'\{\s*(details|error)\s*[,}]');

/// The line of every message in app_en.arb, outside [_placeholdersAllowed],
/// that uses or declares a placeholder named details or error.
List<int> _freeTextPlaceholders(String source) {
  final arb = jsonDecode(source) as Map<String, dynamic>;
  return [
    for (final MapEntry(:key, :value) in arb.entries)
      if (!key.startsWith('@') &&
          !_placeholdersAllowed.contains(key) &&
          (_freeTextPlaceholder.hasMatch(value as String) ||
              ((arb['@$key'] as Map?)?['placeholders'] as Map? ?? {}).keys.any(
                (name) => name == 'details' || name == 'error',
              )))
        _lineOf(source, source.indexOf('"$key":')),
  ];
}

/// The scan for the pattern rows: the line of every match.
List<int> Function(String) _matching(String pattern) {
  final regex = RegExp(pattern);
  return (source) => [
    for (final m in regex.allMatches(source)) _lineOf(source, m.start),
  ];
}

final _refUse = RegExp(r'\bref\.(read|watch|listen|refresh|invalidate)\(');
final _asyncBody = RegExp(r'\basync\*?\s*\{');
final _await = RegExp(r'\bawait\b');

/// Lines where `ref` is used after an await in the same async body, with no
/// line naming `mounted` since that await.
// shortcut: braces inside strings are counted too, and a nested closure's own
// ref (a Consumer builder's) counts as the body's. An AST visitor would fix
// both.
List<int> _refAfterAwait(String source) {
  final found = <int>{};
  for (final m in _asyncBody.allMatches(source)) {
    var depth = 1;
    var end = m.end;
    for (; end < source.length && depth > 0; end++) {
      final c = source.codeUnitAt(end);
      if (c == 0x7B) depth++;
      if (c == 0x7D) depth--;
    }
    final first = _lineOf(source, m.end);
    var awaited = false;
    var guarded = false;
    final lines = source.substring(m.end, end).split('\n');
    for (var i = 0; i < lines.length; i++) {
      if (lines[i].contains('mounted')) guarded = true;
      if (awaited && !guarded && _refUse.hasMatch(lines[i])) {
        found.add(first + i);
      }
      if (_await.hasMatch(lines[i])) {
        awaited = true;
        guarded = false;
      }
    }
  }
  return found.toList()..sort();
}

final _scrollView = RegExp(
  r'\b(ListView|GridView|ReorderableListView)(\.\w+)?\(|'
  r'\bSingleChildScrollView\(',
);
final _horizontalScroll = RegExp(r'scrollDirection:\s*Axis\.horizontal\b');
final _centredOrSafe = RegExp(r'\b(Center|SafeArea)\(\s*child:\s*$');

/// The arguments of the call whose opening bracket is just before [start],
/// each with the offset it starts at.
// shortcut: brackets inside strings are counted too.
List<(int, String)> _arguments(String source, int start) {
  final arguments = <(int, String)>[];
  var from = start;
  var depth = 1;
  for (var i = start; i < source.length && depth > 0; i++) {
    final c = source[i];
    if ('([{'.contains(c)) depth++;
    if (')]}'.contains(c)) depth--;
    if (depth == 0 || depth == 1 && c == ',') {
      final text = source.substring(from, i);
      final indent = text.length - text.trimLeft().length;
      arguments.add((from + indent, text.trim()));
      from = i + 1;
    }
  }
  return arguments;
}

/// Lines where a ListView, GridView, ReorderableListView or
/// SingleChildScrollView that scrolls vertically is given a padding without
/// scrollEndInset: its last items end under the system bar. A
/// ReorderableListView with no padding is found too, since it never adds the
/// inset itself. Skipped: a scroll view that is the child of a SafeArea, and
/// one that is the child of a Center (a short message in the middle of the
/// screen). Not seen: a SingleChildScrollView with no padding (nearly all are
/// a dialog's content), a sliver list's last sliver, a control pinned under a
/// scroll view.
List<int> _scrollPaddingWithoutInset(String source) {
  final found = <int>[];
  for (final m in _scrollView.allMatches(source)) {
    final before = source.substring(m.start < 80 ? 0 : m.start - 80, m.start);
    if (_centredOrSafe.hasMatch(before)) continue;
    final arguments = _arguments(source, m.end);
    if (arguments.any((a) => a.$2.startsWith(_horizontalScroll))) continue;
    final padding = arguments
        .where((a) => a.$2.startsWith('padding:'))
        .firstOrNull;
    if (padding == null) {
      if (m[1] == 'ReorderableListView') found.add(_lineOf(source, m.start));
    } else if (!padding.$2.contains('scrollEndInset(')) {
      found.add(_lineOf(source, padding.$1));
    }
  }
  return found;
}

int _lineOf(String source, int offset) {
  var line = 1;
  for (var i = 0; i < offset; i++) {
    if (source.codeUnitAt(i) == 0x0A) line++;
  }
  return line;
}

void main() {
  // Comment lines are blanked, not dropped, so line numbers stay true.
  final sources = <String, String>{
    for (final (dir, ext) in [
      ('lib', '.dart'),
      ('test', '.dart'),
      (_appKotlin, '.kt'),
      (_ocrKotlin, '.kt'),
    ])
      for (final f in Directory(dir).listSync(recursive: true))
        if (f is File && f.path.endsWith(ext) && !f.path.endsWith('.g.dart'))
          if (f.path.replaceAll(r'\', '/') case final path
              when !path.startsWith('lib/l10n/generated/'))
            path: [
              for (final line in f.readAsLinesSync())
                line.trimLeft().startsWith('//') ? '' : line,
            ].join('\n'),
    'lib/l10n/app_en.arb': File('lib/l10n/app_en.arb').readAsStringSync(),
  };

  test('scans the hand-written files', () {
    expect(sources, isNotEmpty);
  });

  for (final row in _rows) {
    test(row.what, () {
      final found = <String, List<int>>{};
      sources.forEach((path, source) {
        if (!path.startsWith(row.dir) ||
            !path.endsWith(row.ext) ||
            !path.contains(row.within)) {
          return;
        }
        final lines = row.uses(source);
        if (lines.isNotEmpty) found[path] = lines;
      });
      final problems = <String>[];
      for (final path in {
        ...found.keys,
        ...row.counts.keys,
        ...row.allowed.keys,
      }) {
        final lines = found[path] ?? const [];
        final recorded = row.counts[path] ?? row.allowed[path]?.$1 ?? 0;
        if (lines.length > recorded) {
          problems.add(
            '${row.what} in $path. Use ${row.use}. Found ${lines.length} '
            '(lines ${lines.toSet().join(', ')}), recorded $recorded.',
          );
        } else if (lines.length < recorded) {
          problems.add(
            '${row.what} in $path: found ${lines.length}, recorded '
            '$recorded. Lower the recorded count in '
            'test/architecture/raw_api_test.dart to ${lines.length}.',
          );
        }
      }
      problems.sort();
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }
}
