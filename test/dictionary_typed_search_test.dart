import 'dart:convert';

import 'package:drift/drift.dart' show Value, Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/dictionary/data/repositories/dictionary_repository.dart';
import 'package:mekuru/features/dictionary/data/services/dictionary_query_service.dart';
import 'package:mekuru/features/dictionary/data/services/typed_search.dart';
import 'package:mekuru/features/reader/data/services/mecab_service.dart';

import 'shared/select_log.dart';
import 'shared/test_database.dart';

/// What the search screen finds for typed text, on small dictionaries with
/// real JMdict rows and JPDB ranks.
void main() {
  late SelectLog selects;
  late AppDatabase db;
  late DictionaryRepository repo;
  late DictionaryQueryService service;
  late int entriesId;
  late int frequencyId;

  setUp(() async {
    selects = SelectLog();
    db = createTestDatabase(intercept: selects);
    repo = DictionaryRepository(db);
    service = DictionaryQueryService(db);
    entriesId = await repo.insertDictionary('Entries');
    frequencyId = await repo.insertDictionary('Frequency');
  });

  tearDown(() => db.close());

  Future<void> addRanks(
    int listId,
    List<(String expression, String reading, int rank)> ranks,
  ) async {
    await repo.batchInsertFrequencies([
      for (final (expression, reading, rank) in ranks)
        FrequenciesCompanion.insert(
          expression: expression,
          reading: Value(reading),
          frequencyRank: rank,
          dictionaryId: listId,
        ),
    ]);
    service.invalidateMetasCache();
  }

  /// One dictionary row: headword, reading, JPDB rank (null for a word the
  /// list does not have), definitions, and how JMdict tags it.
  Future<void> add(
    List<
      (
        String expression,
        String reading,
        int? rank,
        List<String> glosses,
        String tags,
      )
    >
    words,
  ) async {
    await repo.batchInsertEntries([
      for (final (expression, reading, _, glosses, tags) in words)
        DictionaryEntriesCompanion.insert(
          expression: expression,
          reading: Value(reading),
          definitionTags: Value(tags),
          rules: Value(_jmdictRules(tags)),
          glossaries: jsonEncode(glosses),
          dictionaryId: entriesId,
        ),
    ]);
    await addRanks(frequencyId, [
      for (final (expression, reading, rank, _, _) in words)
        if (rank != null)
          (expression, reading == expression ? '' : reading, rank),
    ]);
  }

  /// A second frequency list, below the first, that calls [words] the
  /// easiest there are.
  Future<void> addGrades(
    List<(String expression, String reading)> words,
  ) async => addRanks(await repo.insertDictionary('Grades'), [
    for (final (expression, reading) in words) (expression, reading, 1),
  ]);

  /// The headwords found for [query], each once, in order.
  Future<List<String>> search(String query) async => {
    for (final r in await service.fuzzySearchWithSource(query))
      r.entry.expression,
  }.toList();

  group('words written with Latin letters or digits', () {
    setUp(
      () => add([
        ('Ｔシャツ', 'ティーシャツ', 9000, ['T-shirt'], '1 n'),
        ('ＣＭ', 'シーエム', 7000, ['commercial'], '1 n'),
        ('１人', 'ひとり', 300, ['one person'], '1 n'),
        ('１００', 'ひゃく', 2000, ['hundred'], '1 num'),
        ('ｉＰｈｏｎｅ', 'アイフォーン', 8000, ['iPhone'], '1 n'),
        // JMdict keeps the hyphen narrow, Jitendex has both.
        ('Ｊ-ＰＯＰ', 'ジェーポップ', 30000, ['Japanese pop music'], '1 n'),
        ('Ｂ－ＩＳＤＮ', 'ビーアイエスディーエヌ', null, ['broadband'], '1 n'),
      ]),
    );

    test('are found in either width', () async {
      for (final (query, expected) in [
        ('Tシャツ', 'Ｔシャツ'),
        ('Ｔシャツ', 'Ｔシャツ'),
        ('tシャツ', 'Ｔシャツ'),
        ('CM', 'ＣＭ'),
        ('cm', 'ＣＭ'),
        ('1人', '１人'),
        ('100', '１００'),
        ('１００', '１００'),
        ('J-POP', 'Ｊ-ＰＯＰ'),
        ('j-pop', 'Ｊ-ＰＯＰ'),
        ('B-ISDN', 'Ｂ－ＩＳＤＮ'),
      ]) {
        expect((await search(query)).firstOrNull, expected, reason: query);
      }
    });

    test('are found while half typed', () async {
      expect(await search('Tシ'), ['Ｔシャツ']);
      expect(await search('10'), ['１００']);
    });
  });

  group('conjugated words', () {
    setUp(
      () => add([
        ('食べる', 'たべる', 184, ['to eat'], '1 v1 vt'),
        ('待つ', 'まつ', 102, ['to wait'], '1 v5t vt'),
        ('行く', 'いく', 44, ['to go'], '1 v5k-s vi'),
        ('来る', 'くる', 25, ['to come'], '1 vk vi'),
        ('する', 'する', 11, ['to do'], '1 vs-i'),
        ('高い', 'たかい', 265, ['high', 'expensive'], '1 adj-i'),
        ('静か', 'しずか', 650, ['quiet'], '1 adj-na'),
        ('勉強', 'べんきょう', 900, ['study'], '1 n vs vt'),
        ('北', 'きた', 1700, ['north'], '1 n'),
        ('下', 'した', 270, ['below'], '1 n'),
        ('切手', 'きって', 12000, ['stamp'], '1 n'),
        ('切る', 'きる', 412, ['to cut'], '1 v5r vt'),
        ('着る', 'きる', 900, ['to wear'], '1 v1 vt'),
        ('話', 'はなし', 80, ['talk'], '1 n'),
        ('話す', 'はなす', 163, ['to speak'], '1 v5s vt'),
        ('猫', 'ねこ', 1509, ['cat'], '1 n'),
        ('私', 'わたし', 20, ['I'], '1 pn'),
        // Read like 来る, but conjugates as a godan verb.
        ('繰る', 'くる', 15253, ['to reel'], '1 v5r vt'),
      ]),
    );

    test('are found by every common ending', () async {
      for (final (base, forms) in [
        ('食べる', 'たべたい たべたら たべれば たべよう たべられる たべさせる たべろ たべなさい'),
        ('食べる', '食べすぎた 食べながら 食べずに 食べなければ 食べてください 食べちゃった 食べてしまう'),
        ('食べる', 'tabetai tabeyou tabereba'),
        ('待つ', '待ちたい 待ったら 待てば 待とう 待てる 待たせる 待ってください'),
        ('行く', '行こう ikitai ikou'),
        ('来る', '来られる 来なかった こない'),
        ('する', 'しよう されたい'),
        ('高い', '高く 高ければ 高そう 高すぎる'),
        ('静か', '静かな 静かに'),
        ('勉強', '勉強した 勉強したい べんきょうしています 勉強できなかった'),
      ]) {
        for (final form in forms.split(' ')) {
          expect((await search(form)).firstOrNull, base, reason: form);
        }
      }
    });

    test('come after the word as it was typed', () async {
      expect((await search('した')).take(2), ['下', 'する']);
      expect((await search('きた')).take(2), ['北', '来る']);
      final kitte = await search('きって');
      expect(kitte.first, '切手');
      expect(kitte, contains('切る'));
    });

    test('only match words that conjugate that way', () async {
      // きた is no form of godan 繰る[くる] and きって none of ichidan 着る.
      expect(await search('きた'), isNot(contains('繰る')));
      expect(await search('きって'), isNot(contains('着る')));
      expect(await search('猫した'), isNot(contains('する')));
      // JMdict tags 私 as a pronoun, which takes no する either.
      expect(await search('わたしした'), isNot(contains('私')));
      // する is a verb already, not a noun that takes another する.
      expect(await search('するした'), isNot(contains('する')));
    });

    test('a bare stem only counts when it is no word itself', () async {
      final hanashi = await search('はなし');
      expect(hanashi.first, '話');
      expect(hanashi, isNot(contains('話す')));
    });

    test('a dictionary that lists no word classes matches any', () async {
      await db.delete(db.dictionaryEntries).go();
      await add([
        ('食べる', 'たべる', null, ['to eat'], ''),
        ('勉強', 'べんきょう', null, ['study'], ''),
      ]);
      expect((await search('たべたい')).firstOrNull, '食べる');
      expect((await search('勉強した')).firstOrNull, '勉強');
    });
  });

  group('the other kana script', () {
    setUp(
      () => add([
        ('病気', 'びょうき', 1800, ['illness'], '1 n'),
        ('ビョーキ', 'ビョーキ', 30000, ['sick (slang)'], '1 n'),
        ('ママ', 'ママ', 3000, ['mommy'], '1 n'),
        ('まま', 'まま', 90, ['as is'], '1 n'),
      ]),
    );

    test('comes after the spelling that was typed', () async {
      expect(await search('びょうき'), ['病気', 'ビョーキ']);
      expect((await search('ママ')).first, 'ママ');
      expect((await search('まま')).first, 'まま');
    });

    test('romaji names no script, so the common word leads', () async {
      expect((await search('byouki')).first, '病気');
      expect((await search('mama')).first, 'まま');
    });
  });

  test("a rare word does not take a common word's frequency", () async {
    await add([
      ('来る', 'くる', 25, ['to come'], '1 vk vi'),
      ('枢', 'くる', null, ['pivot hinge'], '1 n'),
    ]);
    // JPDB also ranks the word in kana.
    await addRanks(frequencyId, [('くる', '', 30)]);

    final results = await service.fuzzySearchWithSource('くる');
    expect(
      {for (final r in results) r.entry.expression: r.frequencyRank},
      {'来る': 25, '枢': null},
    );
  });

  test('nor that of a word the search looked up and left out', () async {
    await add([
      ('然う', 'そう', 31, ['so'], '1 adv'),
      ('左右', 'そう', null, ['left and right'], '1 n vs'),
    ]);
    await addRanks(frequencyId, [('そう', '', 31)]);

    // Only 左右 takes する, but そう is 然う.
    final results = await service.fuzzySearchWithSource('そうする');
    expect(
      {for (final r in results) r.entry.expression: r.frequencyRank},
      {'左右': null},
    );
  });

  group('English', () {
    setUp(
      () => add([
        ('駅', 'えき', 2115, ['railway station', 'train station'], '1 n'),
        ('貼り付ける', 'はりつける', 10264, ['to stick', 'to station (troops)'], '1 v1'),
        ('ステーション', 'ステーション', 35737, ['station'], '1 n'),
        ('犬', 'いぬ', 1462, ['dog (Canis familiaris)'], '1 n'),
        ('ドッグ', 'ドッグ', 49931, ['dog'], '1 n'),
        ('食べる', 'たべる', 184, ['to eat'], '1 v1 vt'),
        ('食べる', 'たべる', 184, ['to live on (e.g. a salary)'], '2 v1 vt'),
        ('飲食', 'いんしょく', 20000, ['eating and drinking'], '1 n vs'),
        ('太陽', 'たいよう', 1892, ['sun'], '1 n'),
        ('高い', 'たかい', 265, ['high', 'tall'], '1 adj-i'),
        ('高い', 'たかい', 265, ['expensive', 'high-priced'], '2 adj-i'),
        ('高直', 'こうじき', 140290, ['expensive'], '1 adj-na'),
        ('走る', 'はしる', 306, ['to run'], '1 v5r vi'),
        ('幸せ', 'しあわせ', 1100, ['happiness', 'good fortune'], '1 adj-na n'),
        ('忘れる', 'わすれる', 610, ['to forget'], '1 v1 vt'),
      ]),
    );

    test('leads with the common word', () async {
      for (final (query, expected) in [
        ('station', '駅'),
        ('dogs', '犬'),
        ('eating', '食べる'),
        ('ate', '食べる'),
        ('ran', '走る'),
        ('forgot', '忘れる'),
        ('the sun', '太陽'),
        ('expensive', '高い'),
      ]) {
        expect((await search(query)).firstOrNull, expected, reason: query);
      }
    });

    test('finds a word that is still being typed', () async {
      for (final query in ['happi', 'happin', 'happine', 'happines']) {
        expect((await search(query)).firstOrNull, '幸せ', reason: query);
      }
    });

    test('a common word is not lost behind many rare ones', () async {
      await add([
        for (var i = 0; i < 2100; i++)
          ('汝$i', 'なんじ', 100000 + i, ['you'], '1 pn'),
        (
          '貴方',
          'あなた',
          121,
          ['you (referring to someone of equal or lower status)'],
          '1 pn uk',
        ),
      ]);
      selects.statements.clear();
      expect((await search('you')).first, '貴方');
      // Half typed it is no whole definition, so only the list of common
      // words has it.
      expect((await search('yo')).first, '貴方');

      // That list is read once, and from indexes alone: fetching the rows took
      // seconds on a device.
      final [list] = selects.reading(['frequency_rank <=']);
      final plan = [
        for (final step
            in await db.customSelect('EXPLAIN QUERY PLAN $list').get())
          step.read<String>('detail'),
      ].join('\n');
      for (final index in [
        'idx_freq_very_common',
        'idx_expr_dictid',
        'idx_read_dictid',
      ]) {
        expect(plan, contains('USING COVERING INDEX $index'));
      }
    });

    test('a definition may start with a note or an article', () async {
      await add([
        for (var i = 0; i < 2100; i++)
          ('券$i', 'けん', 100000 + i, ['pass'], '1 n'),
        ('峠', 'とうげ', 14557, ['(mountain) pass'], '1 n'),
        ('通行証', 'つうこうしょう', 14600, ['a pass'], '1 n'),
      ]);
      expect((await search('pass')).take(2), ['峠', '通行証']);
    });

    test('does not read the list of common words for a few matches', () async {
      selects.statements.clear();
      expect((await search('station')).first, '駅');
      expect(selects.reading(['frequency_rank <=']), isEmpty);
    });

    test('lists longer definitions below many whole ones', () async {
      await add([
        for (var i = 0; i < 40; i++)
          ('学徒$i', 'がくと', 100000 + i, ['student'], '1 n'),
        for (var i = 0; i < 2100; i++)
          ('生徒$i', 'せいと', 200000 + i, ['list of students in class $i'], '1 n'),
        ('大学生', 'だいがくせい', 6910, ['university student'], '1 n'),
      ]);
      expect(await search('student'), contains('大学生'));
    });

    test('a list that only grades words does not hide a common one', () async {
      await add([
        for (var i = 0; i < 2100; i++)
          ('所$i', 'ところ', 100000 + i, ['station number $i'], '1 n'),
      ]);
      await addGrades([for (var i = 0; i < 2100; i++) ('所$i', 'ところ')]);
      expect((await search('station')).first, '駅');
    });

    test('shows every sense of a word it finds', () async {
      final eat = await service.fuzzySearchWithSource('eat');
      expect(
        [
          for (final r in eat)
            if (r.entry.expression == '食べる') r.entry.definitionTags,
        ],
        ['1 v1 vt', '2 v1 vt'],
      );
    });
  });

  group('input that is both English and romaji', () {
    setUp(
      () => add([
        ('行く', 'いく', 44, ['to go', 'to move'], '1 v5k-s vi'),
        ('碁', 'ご', 21000, ['go (board game)'], '1 n'),
        ('語', 'ご', 5123, ['word', 'language'], '1 n'),
        ('五', 'ご', 900, ['five'], '1 num'),
        ('取る', 'とる', 264, ['to take'], '1 v5r vt'),
        ('竹', 'たけ', 6500, ['bamboo'], '1 n'),
        ('酒', 'さけ', 1500, ['alcohol', 'sake'], '1 n'),
        ('為', 'ため', 89, ['good', 'benefit'], '1 n'),
        ('為', 'ため', 89, ['sake', 'purpose'], '2 n'),
        ('の', 'の', 1, ["indicates possessive"], '1 prt'),
        ('いいえ', 'いいえ', 1466, ['no'], '1 int'),
      ]),
    );

    test('puts a very common translation among the readings', () async {
      expect((await search('go')).take(3), ['行く', '五', '語']);
      expect((await search('take')).take(2), ['取る', '竹']);
      // の is the more common word of the two.
      expect((await search('no')).take(2), ['の', 'いいえ']);
    });

    test('a side meaning does not displace the reading', () async {
      expect((await search('sake')).first, '酒');
    });
  });

  group('half-typed words', () {
    setUp(
      () => add([
        for (var i = 0; i < 150; i++)
          ('時$i', 'じ$i', 200000 + i, ['rare'], '1 n'),
        ('時', 'とき', 135, ['time'], '1 n'),
        ('時間', 'じかん', 152, ['time', 'hours'], '1 n'),
        ('時代', 'じだい', 600, ['period'], '1 n'),
      ]),
    );

    test('lead with the most common words', () async {
      expect((await search('時')).take(3), ['時', '時間', '時代']);
      expect((await search('じか')).first, '時間');
      expect((await search('jika')).first, '時間');
    });

    test('a list that only grades words does not hide a common one', () async {
      await addGrades([for (var i = 0; i < 150; i++) ('時$i', 'じ$i')]);
      expect((await search('時')).take(3), ['時', '時間', '時代']);
    });

    test('come before the kanji that were typed', () async {
      await add([
        ('新しい', 'あたらしい', 400, ['new'], '1 adj-i'),
        ('新', 'しん', 300, ['new'], '1 n'),
        ('時間稼ぎ', 'じかんかせぎ', 20000, ['playing for time'], '1 n'),
        ('間', 'あいだ', 300, ['interval'], '1 n'),
      ]);
      expect(await search('新し'), ['新しい', '新']);
      expect(await search('時間'), ['時間', '時間稼ぎ', '時', '間']);
    });

    test('still list the shortest words without a frequency list', () async {
      await repo.toggleDictionary(frequencyId, isEnabled: false);
      service.invalidateMetasCache();
      final results = await search('時');
      expect(results.first, '時');
      expect(results, containsAll(['時間', '時代']));
    });
  });

  group('English headwords', () {
    setUp(
      () => add([
        ('犬', 'いぬ', 900, ['dog'], '1 n'),
        ('Ｔシャツ', 'ティーシャツ', 9000, ['T-shirt'], '1 n'),
        ('ＢＢＱ', '', null, ['barbecue'], '1 n'),
        ('dog', '', null, ['犬', 'a hot dog'], ''),
        // More of them than there is room for half-typed words.
        for (var i = 0; i < 80; i++) ('do$i', '', null, ['x'], ''),
        ('ドア', '', 1500, ['door'], '1 n'),
        ('ドアチェーンロック', '', null, ['chain'], '1 n'),
      ]),
    );

    Future<List<String>> searchJapanese(String query) async => {
      for (final r in await service.fuzzySearchWithSource(
        query,
        hideEnglishHeadwords: true,
      ))
        r.entry.expression,
    }.toList();

    test('show as typed unless they are hidden', () async {
      expect((await search('dog')).first, 'dog');
      final hidden = await searchJapanese('dog');
      expect(hidden.first, '犬');
      expect(hidden, isNot(contains('dog')));
    });

    test('leave their room to Japanese words', () async {
      expect(await searchJapanese('do'), containsAll(['ドア', 'ドアチェーンロック']));
      expect(await search('do'), isNot(contains('ドアチェーンロック')));
    });

    test('are not picked out of a sentence', () async {
      service = DictionaryQueryService(
        db,
        tokenize: (_) => const [
          TokenInfo(
            surface: 'dog',
            dictionaryForm: 'dog',
            reading: '',
            pos: '名詞',
            startInText: 0,
          ),
        ],
      );
      expect(await search('dogが'), contains('dog'));
      expect(await searchJapanese('dogが'), isNot(contains('dog')));
    });

    test('are the same ones in SQL as in Dart', () async {
      for (final word in const [
        ('dog', ''),
        ('dog', 'dog'),
        ('CD', 'シーディー'),
        ('ＢＢＱ', ''),
        ('Tシャツ', ''),
        ('N響', ''),
        ('犬', 'いぬ'),
        ('100', ''),
        ('café', 'kæfeɪ'),
      ]) {
        final row = await db
            .customSelect(
              'SELECT $isEnglishHeadwordSql AS hidden '
              'FROM (SELECT ? AS expression, ? AS reading)',
              variables: [
                Variable.withString(word.$1),
                Variable.withString(word.$2),
              ],
            )
            .getSingle();
        expect(
          row.read<bool>('hidden'),
          isEnglishHeadword(word),
          reason: '$word',
        );
      }
    });

    test('are not Japanese words in Latin letters', () async {
      expect(await searchJapanese('tシャツ'), ['Ｔシャツ']);
      expect(await searchJapanese('t'), contains('Ｔシャツ'));
      expect(await searchJapanese('bbq'), ['ＢＢＱ']);
    });
  });

  group('punctuation', () {
    setUp(
      () => add([
        ('犬', 'いぬ', 900, ['dog'], '1 n'),
        ('日本語', 'にほんご', 700, ['Japanese (language)'], '1 n'),
        ('君の名は。', 'きみのなは', null, ['Your Name (film)'], '1 n'),
        ('カード', '', 1500, ['card'], '1 n'),
      ]),
    );

    test('around the input does not matter', () async {
      for (final query in [
        '「犬」',
        '犬。',
        ' 犬！？',
        '（いぬ）',
        'dog?',
        '"dog"',
        'inu.',
      ]) {
        expect(await search(query), ['犬'], reason: query);
      }
      expect(await search('日本\n語'), ['日本語']);
      expect(await search('日 本 語。'), ['日本語']);
    });

    test('that belongs to a word still counts', () async {
      expect(await search('君の名は。'), ['君の名は。']);
      expect(await search('ka-do'), ['カード']);
    });

    test('alone finds nothing', () async {
      for (final query in ['。', '...', '「」', ' ']) {
        expect(await search(query), isEmpty, reason: query);
      }
    });
  });

  test('any mix of capitals in a Japanese word is found', () async {
    await add([
      ('ｉＰＳ細胞', 'アイピーエスさいぼう', 30000, ['iPS cell'], '1 n'),
      ('ＤｏＳ攻撃', 'ドスこうげき', null, ['DoS attack'], '1 n'),
    ]);
    for (final query in ['ips細胞', 'iPS細胞', 'IPS細胞', 'ips細']) {
      expect(await search(query), ['ｉＰＳ細胞'], reason: query);
    }
    expect(await search('dos攻撃'), ['ＤｏＳ攻撃']);
  });

  test('a long text with a few Latin letters is no trouble', () async {
    final text = '${'съешь ещё этих булок ' * 8}犬 ABCDE ${'これは長い文です' * 20}';
    expect(await search(text), isEmpty);
  }, timeout: const Timeout(Duration(seconds: 5)));

  test('an English word is found at every letter', () async {
    await add([
      ('朝', 'あさ', 500, ['morning'], '1 n'),
      ('おっす', '', null, ["mornin'"], '1 int'),
      ('暗闇', 'くらやみ', 4000, ['darkness'], '1 n'),
      ('ダークネット', '', null, ['darknet'], '1 n'),
      ('教育', 'きょういく', 600, ['education'], '1 n'),
      ('通信', 'つうしん', 900, ['communication'], '1 n'),
    ]);
    for (final (word, headword) in [
      ('morning', '朝'),
      ('darkness', '暗闇'),
      ('education', '教育'),
      ('communication', '通信'),
      ('good morning', null),
    ]) {
      for (var end = 3; end <= word.length; end++) {
        final typed = word.substring(0, end);
        expect(
          await search(typed),
          headword == null ? isNot(contains('朝')) : contains(headword),
          reason: typed,
        );
      }
    }
  });

  group('a sentence', () {
    late List<TokenInfo> tokens;

    setUp(() async {
      tokens = const [
        TokenInfo(
          surface: '犬',
          dictionaryForm: '犬',
          reading: 'イヌ',
          pos: '名詞',
          startInText: 0,
        ),
        TokenInfo(
          surface: 'が',
          dictionaryForm: 'が',
          reading: 'ガ',
          pos: '助詞',
          startInText: 1,
        ),
        TokenInfo(
          surface: '走っ',
          dictionaryForm: '走る',
          reading: 'ハシッ',
          pos: '動詞',
          startInText: 2,
        ),
        TokenInfo(
          surface: 'た',
          dictionaryForm: 'た',
          reading: 'タ',
          pos: '助動詞',
          startInText: 4,
        ),
      ];
      await add([
        ('走る', 'はしる', 800, ['to run'], '1 v5r vi'),
        ('犬', 'いぬ', 900, ['dog'], '1 n'),
        ('走', 'そう', null, ['run'], '1 n'),
      ]);
    });

    test('is listed word by word, in its order', () async {
      final asked = <String>[];
      service = DictionaryQueryService(
        db,
        tokenize: (sentence) {
          asked.add(sentence);
          return tokens;
        },
      );
      expect(await search('「犬が走った。」'), ['犬', '走る', '走']);
      expect(asked, ['犬が走った']);
      // A word that is found as it is does not need splitting.
      await search('走った');
      await search('dog');
      expect(asked, hasLength(1));
    });

    test('shows its kanji when MeCab is not available', () async {
      expect(await search('犬が走った'), containsAll(['犬', '走']));
    });
  });
}

/// The `rules` JMdict gives an entry with these definition tags.
String _jmdictRules(String tags) => [
  for (final tag in tags.split(' '))
    if (tag.startsWith('v5'))
      'v5'
    else if (tag == 'v1' || tag == 'vk' || tag == 'adj-i')
      tag
    else if (tag == 'vs-i')
      'vs',
].join(' ');
