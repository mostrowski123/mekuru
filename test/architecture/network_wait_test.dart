import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A job waits for a network by one rule, which is written in two languages:
/// `WatchedJob` in Dart, and `awaitNetwork` in Kotlin for the download of the
/// OCR model. The reasons for its numbers are in Dart.
void main() {
  /// The number that [pattern] finds in the file at [path].
  int numberIn(String path, String pattern) {
    final found = RegExp(pattern).allMatches(File(path).readAsStringSync());
    expect(found, hasLength(1), reason: '$pattern in $path');
    return int.parse(found.single[1]!);
  }

  test('a job waits for a network as long in Kotlin as in Dart', () {
    const dart = 'lib/core/services/watched_job.dart';
    const kotlin =
        'packages/local_manga_ocr/android/src/main/kotlin/moe/matthew/mekuru/'
        'ocr/WatchedWorker.kt';

    expect(
      numberIn(kotlin, r'LOOKS_FOR_NETWORK=(\d+)'),
      numberIn(dart, r'_looksForNetwork = (\d+);'),
      reason: 'Change awaitNetwork and WatchedJob.run together.',
    );
    expect(
      numberIn(kotlin, r'LOOK_FOR_NETWORK_EVERY_MS=(\d+)L'),
      numberIn(dart, r'_lookForNetworkEvery = Duration\(seconds: (\d+)\)') *
          1000,
      reason: 'Change awaitNetwork and WatchedJob.run together.',
    );
    expect(
      numberIn(kotlin, r'UNTIL_DOZE_COUNTS_S=(\d+)L'),
      numberIn(dart, r'_untilDozeCounts = Duration\(seconds: (\d+)\)'),
      reason: 'Change awaitNetwork and WatchedJob.run together.',
    );
  });
}
