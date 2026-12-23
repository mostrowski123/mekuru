/// The files other apps opened in Mekuru or shared with it: "Open with" and
/// Share on Android, a tap in Files, Share and "Open in" on iOS.
library;

import 'package:flutter/services.dart';

const _channel = MethodChannel('mekuru/opened_files');

/// A file another app opened in Mekuru, still where that app keeps it.
class OpenedFile {
  const OpenedFile({required this.uri, required this.name});

  final String uri;

  /// Its file name as the other app gives it, which can be empty or lack an
  /// extension.
  final String name;

  /// Copies it to [path]. The platform streams it: a book-sized byte array
  /// through a method channel crashed the app. Works once per file on iOS,
  /// where the right to read it ends with the copy.
  Future<void> copyTo(String path) =>
      _channel.invokeMethod<void>('copy', {'uri': uri, 'path': path});
}

/// Calls [onOpened] whenever files arrive while Mekuru runs. They wait for
/// [takeOpenedFiles], as do those it was started with.
void listenForOpenedFiles(void Function() onOpened) =>
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'opened') onOpened();
    });

/// The files that arrived since the last call.
Future<List<OpenedFile>> takeOpenedFiles() async {
  final files = await _channel.invokeListMethod<Map<Object?, Object?>>('take');
  return [
    for (final file in files ?? const <Map<Object?, Object?>>[])
      OpenedFile(uri: file['uri']! as String, name: file['name']! as String),
  ];
}
