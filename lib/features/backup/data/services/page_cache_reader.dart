import 'dart:convert';
import 'dart:io';

/// A manga's page data as stored, or null when it is cut short or not text
/// at all (versions before June 2026 could leave it so). One such manga must
/// cost neither a backup nor a restore; a file that cannot be read still
/// throws.
Map<String, dynamic>? readPageCache(File file) {
  try {
    final decoded = jsonDecode(utf8.decode(file.readAsBytesSync()));
    return decoded is Map<String, dynamic> ? decoded : null;
  } on FormatException {
    return null;
  }
}
