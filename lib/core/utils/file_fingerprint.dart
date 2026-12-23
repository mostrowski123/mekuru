import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// Bytes read at each end of the file.
const _endBytes = 64 * 1024;

/// Tells the file at [path] from any other without reading it whole, which
/// takes seconds for a large comic: its length with both its ends, hashed. A
/// zip and a PDF end with the directory of everything in them, so two books
/// that share all three are the same book.
Future<String> fileFingerprint(String path) async {
  final file = await File(path).open();
  try {
    final length = await file.length();
    final head = await file.read(_endBytes);
    if (length > _endBytes) await file.setPosition(length - _endBytes);
    final tail = await file.read(_endBytes);
    return sha256.convert([
      ...utf8.encode('$length:'),
      ...head,
      ...tail,
    ]).toString();
  } finally {
    await file.close();
  }
}
