/// Files in a folder the user picked on iOS that are still only in iCloud.
/// iOS lists one as a hidden placeholder, `.Vol 01.cbz.icloud` for
/// `Vol 01.cbz`, and nothing can read it until the system downloads it. An
/// import that reads a picked folder lists it through [fileNameOnDevice] and
/// calls [downloadFromICloud] before it reads.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:path/path.dart' as p;

const _iosFiles = MethodChannel('mekuru/ios_files');
const _placeholderSuffix = '.icloud';

/// A file the import needs is still in iCloud, and the system could not
/// download it: no connection, say. The user's side, so it files no issue.
class NotDownloadedException implements UserSideFailure {
  const NotDownloadedException([this.reason]);

  /// The system's error, as its domain and code.
  final String? reason;

  @override
  String toString() =>
      'NotDownloadedException: still in iCloud${reason == null ? '' : ' ($reason)'}';
}

/// The name of the file that the folder entry [name] stands for: on iOS, the
/// file a placeholder stands for; otherwise [name] itself.
String fileNameOnDevice(String name) =>
    defaultTargetPlatform == TargetPlatform.iOS &&
        name.length > _placeholderSuffix.length + 1 &&
        name.startsWith('.') &&
        name.endsWith(_placeholderSuffix)
    ? name.substring(1, name.length - _placeholderSuffix.length)
    : name;

String _placeholderPath(String path) =>
    p.join(p.dirname(path), '.${p.basename(path)}$_placeholderSuffix');

/// Whether the file at [path] is on the device or, on iOS, waiting in iCloud.
Future<bool> fileExistsOrInICloud(String path) async =>
    await File(path).exists() ||
    (defaultTargetPlatform == TargetPlatform.iOS &&
        await File(_placeholderPath(path)).exists());

/// iOS: has the system download those of the files at [paths] that are still
/// in iCloud, and waits for them. Files that are not in iCloud, missing ones
/// included, are left as they are. Throws [NotDownloadedException] when one
/// could not be downloaded. Does nothing on other platforms.
Future<void> downloadFromICloud(Iterable<String> paths) async {
  if (defaultTargetPlatform != TargetPlatform.iOS) return;
  final all = paths.toList();
  if (all.isEmpty) return;
  try {
    await _iosFiles.invokeMethod<void>('download', all);
  } on PlatformException catch (e) {
    if (e.code != 'not_downloaded') rethrow;
    throw NotDownloadedException(e.message);
  }
  for (final path in all) {
    if (!await File(path).exists() &&
        await File(_placeholderPath(path)).exists()) {
      throw const NotDownloadedException();
    }
  }
}
