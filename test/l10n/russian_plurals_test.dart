import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';

void main() {
  test('a count takes the Russian form that goes with it', () {
    final ru = lookupAppLocalizations(const Locale('ru'));
    String books(int count) => ru.backupFullCountBooks(count: count);
    expect(books(1), '1 книга');
    expect(books(2), '2 книги');
    expect(books(5), '5 книг');
    expect(books(11), '11 книг');
    expect(books(21), '21 книга');
    expect(ru.recentlyReadDaysAgo(count: 0), 'Сегодня');
    expect(ru.recentlyReadDaysAgo(count: 21), '21 день назад');
  });

  // Flutter reads `=1` as `one`, and in Russian `one` is also 21, 31, 101…:
  // a text for exactly 1 would show for those too.
  test('every Russian plural has its forms and names its number', () {
    final messages =
        jsonDecode(File('lib/l10n/app_ru.arb').readAsStringSync()) as Map;
    final plural = RegExp(r'^\{(\w+), plural,');
    final wrong = <String>[];
    for (final MapEntry(:key, :value) in messages.entries) {
      final count = plural.firstMatch('$value')?[1];
      if (count == null) continue;
      for (final form in ['one', 'few', 'many', 'other']) {
        final text = RegExp(
          '\\b$form ?\\{((?:[^{}]|\\{\\w+\\})*)\\}',
        ).firstMatch('$value')?[1];
        if (text == null || !text.contains('{$count}')) {
          wrong.add('$key: $form');
        }
      }
      if (RegExp(r'=[1-9]').hasMatch('$value')) wrong.add('$key: =1');
    }
    expect(wrong, isEmpty);
  });
}
