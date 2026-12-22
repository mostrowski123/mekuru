import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _table = 'test/architecture/README.md';

/// The rule table in [_table] names, in backticks in its second column, the
/// files that fail when a rule is broken. A name without a slash is a
/// workflow in .github/workflows/.
void main() {
  // The rows: the first table in the file, past its header and rule.
  final rows = [
    for (final line
        in File(_table)
            .readAsLinesSync()
            .skipWhile((l) => !l.startsWith('|'))
            .takeWhile((l) => l.startsWith('|'))
            .skip(2))
      line.split('|').map((cell) => cell.trim()).toList(),
  ];

  test('finds the rule table', () {
    expect(
      rows,
      isNotEmpty,
      reason:
          '$_table has no table. If it moved, change the path in '
          'test/architecture/rule_table_test.dart and in CLAUDE.md too.',
    );
  });

  test('CLAUDE.md points at the rule table', () {
    expect(File('CLAUDE.md').readAsStringSync(), contains('`$_table`'));
  });

  test('every file the enforcement column names exists', () {
    final code = RegExp('`([^`]+)`');
    final missing = [
      for (final row in rows)
        for (final m in code.allMatches(row[2]))
          if (FileSystemEntity.typeSync(
                m[1]!.contains('/') ? m[1]! : '.github/workflows/${m[1]}',
              ) ==
              FileSystemEntityType.notFound)
            '`${m[1]}` in the row "${row[1]}" is not in the repo. Fix the '
                'path, or the row if the check is gone. A name without a slash '
                'is read as a workflow in .github/workflows/.',
    ];
    expect(missing, isEmpty, reason: missing.join('\n'));
  });

  // CLAUDE.md is loaded in every session and a rule file with each file it
  // covers, so what the code, its comments or a test already says stays out.
  final ruleFiles = {
    for (final file in Directory('.claude/rules').listSync().whereType<File>())
      file.path: file.readAsStringSync(),
  };
  final docs = {
    'CLAUDE.md': File('CLAUDE.md').readAsStringSync(),
    ...ruleFiles,
  };

  test('CLAUDE.md and the rule files stay short', () {
    final tooLong = [
      for (final MapEntry(key: path, value: text) in docs.entries)
        if (text.length > (path == 'CLAUDE.md' ? 12000 : 2500))
          '$path: ${text.length} characters',
    ];
    expect(
      tooLong,
      isEmpty,
      reason:
          '${tooLong.join('\n')}\nMove what one area needs to a comment beside '
          'the code or a check, and cut what is already said there, instead '
          'of raising the limit.',
    );
  });

  test('every rule file loads only for paths that exist', () {
    final frontmatter = RegExp(r'^---\npaths:\n((?:  - "[^"]+"\n)+)---');
    final problems = <String>[];
    for (final MapEntry(key: file, value: text) in ruleFiles.entries) {
      final paths = frontmatter.firstMatch(text)?[1];
      if (paths == null) {
        problems.add('$file has no paths: list, so every session loads it.');
        continue;
      }
      for (final m in RegExp('"(.+)"').allMatches(paths)) {
        // The part before the first wildcard, or the whole path without one.
        final fixed = m[1]!.replaceFirst(RegExp(r'[^/]*[*{].*'), '');
        if (FileSystemEntity.typeSync(fixed) == FileSystemEntityType.notFound) {
          problems.add('$file: nothing is at ${m[1]}.');
        }
      }
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('no rule depends on one computer', () {
    final machine = RegExp(
      r'/Users/|/home/|[A-Z]:\\|~/|\.bat\b|PowerShell',
      caseSensitive: false,
    );
    final found = [
      for (final MapEntry(key: path, value: text) in docs.entries)
        for (final m in machine.allMatches(text)) '$path: ${m[0]}',
    ];
    expect(
      found,
      isEmpty,
      reason: '${found.join('\n')}\nWrite it for anyone who builds this repo.',
    );
  });
}
