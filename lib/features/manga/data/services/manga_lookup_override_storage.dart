import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists manual lookup corrections for manga word taps.
///
/// Overrides are scoped per book so OCR quirks in one manga do not leak into
/// unrelated titles. Each override is keyed by the resolver's original
/// surface/dictionary pair and stores the manually-entered lookup term.
class MangaLookupOverrideStorage {
  static const prefsKey = 'app.manga_lookup_overrides';

  Future<String?> loadOverride({
    required int bookId,
    required String surfaceForm,
    required String dictionaryForm,
  }) async {
    final overrides = await _loadOverrides();
    final bookOverrides = _bookOverrides(overrides, bookId);
    final value = bookOverrides[_entryKey(surfaceForm, dictionaryForm)];
    if (value is! String) return null;

    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> saveOverride({
    required int bookId,
    required String surfaceForm,
    required String dictionaryForm,
    required String lookupTerm,
  }) async {
    final trimmedTerm = lookupTerm.trim();
    if (trimmedTerm.isEmpty) {
      await removeOverride(
        bookId: bookId,
        surfaceForm: surfaceForm,
        dictionaryForm: dictionaryForm,
      );
      return;
    }

    final overrides = await _loadOverrides();
    final bookKey = '$bookId';
    final bookOverrides = Map<String, dynamic>.from(
      _bookOverrides(overrides, bookId),
    );
    bookOverrides[_entryKey(surfaceForm, dictionaryForm)] = trimmedTerm;
    overrides[bookKey] = bookOverrides;
    await _writeOverrides(overrides);
  }

  Future<void> removeOverride({
    required int bookId,
    required String surfaceForm,
    required String dictionaryForm,
  }) async {
    final overrides = await _loadOverrides();
    final bookKey = '$bookId';
    final bookOverrides = Map<String, dynamic>.from(
      _bookOverrides(overrides, bookId),
    );
    bookOverrides.remove(_entryKey(surfaceForm, dictionaryForm));
    if (bookOverrides.isEmpty) {
      overrides.remove(bookKey);
    } else {
      overrides[bookKey] = bookOverrides;
    }
    await _writeOverrides(overrides);
  }

  /// Adds a backup's [corrections] of a book to its own; where both have
  /// one, the book's stays unless [replace].
  Future<void> merge(
    int bookId,
    Map<String, String> corrections, {
    required bool replace,
  }) async {
    if (corrections.isEmpty) return;
    final overrides = await _loadOverrides();
    final own = _bookOverrides(overrides, bookId);
    overrides['$bookId'] = replace
        ? {...own, ...corrections}
        : {...corrections, ...own};
    await _writeOverrides(overrides);
  }

  /// The corrections in [raw], a [prefsKey] value, by book id.
  static Map<int, Map<String, String>> byBook(Object? raw) => {
    for (final MapEntry(:key, :value) in _decode(raw).entries)
      if ((int.tryParse(key), value) case (final id?, final Map book))
        id: {
          for (final MapEntry(:key, :value) in book.entries)
            if (key is String && value is String) key: value,
        },
  };

  Future<Map<String, dynamic>> _loadOverrides() async =>
      _decode((await SharedPreferences.getInstance()).getString(prefsKey));

  static Map<String, dynamic> _decode(Object? raw) {
    if (raw is! String || raw.isEmpty) return {};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      // Ignore malformed persisted data and treat it as empty.
    }

    return {};
  }

  Future<void> _writeOverrides(Map<String, dynamic> overrides) async {
    final prefs = await SharedPreferences.getInstance();
    if (overrides.isEmpty) {
      await prefs.remove(prefsKey);
      return;
    }
    await prefs.setString(prefsKey, jsonEncode(overrides));
  }

  Map<String, dynamic> _bookOverrides(
    Map<String, dynamic> overrides,
    int bookId,
  ) {
    final value = overrides['$bookId'];
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map(
        (key, entryValue) => MapEntry(key.toString(), entryValue),
      );
    }
    return {};
  }

  String _entryKey(String surfaceForm, String dictionaryForm) {
    return jsonEncode([surfaceForm, dictionaryForm]);
  }
}
