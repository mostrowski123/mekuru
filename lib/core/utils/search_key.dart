import 'package:mekuru/core/utils/japanese_text.dart';

/// Folds text for matching: full-width to ASCII, katakana to hiragana,
/// lower case, no spaces.
String searchKey(String text) =>
    katakanaToHiragana(foldSearchInput(text).toLowerCase().replaceAll(' ', ''));

/// What a search matches against: each of [fields] folded with [searchKey],
/// kept apart by line breaks, which a query from a single-line search field
/// never holds, so it never matches across two fields (the end of a title and
/// the start of its author's name).
String searchFields(Iterable<String> fields) =>
    fields.map(searchKey).join('\n');
