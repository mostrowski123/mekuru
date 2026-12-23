import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:mekuru/core/utils/cut_to_bytes.dart';
import 'package:mekuru/core/utils/zip_decode.dart';
import 'package:mekuru/features/manga/data/services/cbz_parser.dart';
import 'package:rar_reader/rar_reader.dart' show RarReader;

/// The `importOne` format of the file at [path], told by its content: apps
/// hand files over under wrong types and names, or none. Throws
/// [NotABook.otherType] for anything else.
Future<String> openedFileFormat(String path) async {
  final head = await File(
    path,
  ).openRead(0, 1024).expand((chunk) => chunk).toList();
  if (RarReader.isRar(head)) return 'cbz';
  final start = latin1.decode(head);
  if (start.startsWith('PK')) {
    return await Isolate.run(() => _isEpub(path)) ? 'epub' : 'cbz';
  }
  // Junk before the header is allowed in a PDF, and common.
  return start.contains('%PDF-') ? 'pdf' : throw NotABook.otherType;
}

Future<bool> _isEpub(String path) async {
  final input = InputFileStream(path);
  try {
    return decodeZip(input).findFile('META-INF/container.xml') != null;
  } on ArgumentError {
    // What archive throws for some damaged zips.
    throw const FormatException('Damaged zip');
  } finally {
    await input.close();
  }
}

final _bookExtension = RegExp(
  r'\.(epub|pdf|cbz|cbr|zip|rar)$',
  caseSensitive: false,
);
final _notInFileNames = RegExp(r'[/\\\x00-\x1F]');

/// The name to import a file of [format] under that another app calls [name]:
/// a comic or a PDF is titled by it.
String openedFileName(String name, String format) {
  // Only a book's extension: the dot in "Vol.1" starts none.
  final base = name
      .replaceFirst(_bookExtension, '')
      .replaceAll(_notInFileNames, ' ')
      .trim();
  // Room for the extension in the 255 bytes a file name may take.
  final cut = cutToBytes(base, 200).trim();
  return '${cut.isEmpty ? 'book' : cut}.$format';
}
