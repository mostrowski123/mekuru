import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/utils/file_fingerprint.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('fingerprint_'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<String> of(List<int> bytes, [String name = 'a']) => fileFingerprint(
    (File('${dir.path}/$name')..writeAsBytesSync(bytes)).path,
  );

  test(
    'the same content has the same fingerprint, whatever its name',
    () async {
      final large = List.generate(300 * 1024, (i) => i % 251);

      expect(await of(large, 'b'), await of(large));
      expect(await of([1, 2, 3], 'b'), await of([1, 2, 3]));
      expect(await of(const []), isNotEmpty);
    },
  );

  test('another length, start or end is another fingerprint', () async {
    final large = List.filled(300 * 1024, 7);
    final prints = {
      await of(large),
      await of([...large, 7]),
      await of([1, ...large.skip(1)]),
      await of([...large.take(large.length - 1), 1]),
    };

    expect(prints, hasLength(4));
  });
}
