import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'file_dialog_fakes.dart';

/// Runs the rest of the test as iOS, with the Files bridge's `download`
/// faked: it turns each placeholder at the paths asked back into the file
/// (see [moveToICloud]), or fails with `not_downloaded` and [failWith] as
/// the system's error. Unless [downloads], it answers without downloading.
/// Returns the paths asked, in order.
List<String> fakeICloudOnIos({String? failWith, bool downloads = true}) {
  final asked = <String>[];
  fakeChannel(const MethodChannel('mekuru/ios_files'), (call) {
    if (call.method != 'download') return null;
    final paths = (call.arguments as List<Object?>).cast<String>();
    asked.addAll(paths);
    if (failWith != null) {
      throw PlatformException(code: 'not_downloaded', message: failWith);
    }
    for (final path in downloads ? paths : const <String>[]) {
      final placeholder = File(_placeholderOf(path));
      if (placeholder.existsSync()) placeholder.renameSync(path);
    }
    return null;
  });
  debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
  return asked;
}

/// Leaves the file at [path] only in iCloud, as iOS lists it: a hidden
/// `.<name>.icloud` placeholder. This one keeps the file's bytes, so the fake
/// download can put them back.
void moveToICloud(String path) => File(path).renameSync(_placeholderOf(path));

String _placeholderOf(String path) =>
    p.join(p.dirname(path), '.${p.basename(path)}.icloud');
