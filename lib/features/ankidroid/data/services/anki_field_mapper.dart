import 'package:mekuru/core/utils/japanese_text.dart';
import 'package:mekuru/features/ankidroid/data/models/ankidroid_config.dart';
import 'package:mekuru/features/ankidroid/data/models/anki_note_data.dart';
import 'package:mekuru/features/ankidroid/data/services/anki_pitch_graph.dart';
import 'package:mekuru/features/dictionary/data/services/glossary_parser.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';

/// Available app data sources that can be mapped to Anki fields.
enum AppDataSource {
  expression('Expression', 'expression'),
  reading('Reading', 'reading'),
  furigana('Furigana (Anki format)', 'furigana'),
  glossary('Glossary / Meaning', 'glossary'),
  sentenceContext('Sentence Context', 'sentence_context'),
  sentenceTranslation('Sentence Translation', 'sentence_translation'),
  frequency('Frequency Rank', 'frequency'),
  dictionaryName('Dictionary Name', 'dictionary_name'),
  pitchAccent('Pitch Accent', 'pitch_accent'),
  wordAudio('Word Audio', 'word_audio'),
  empty('(Empty)', 'empty');

  final String displayName;
  final String key;
  const AppDataSource(this.displayName, this.key);

  String localizedLabel(AppLocalizations l10n) {
    return switch (this) {
      AppDataSource.expression => l10n.ankidroidDataSourceExpression,
      AppDataSource.reading => l10n.ankidroidDataSourceReading,
      AppDataSource.furigana => l10n.ankidroidDataSourceFurigana,
      AppDataSource.glossary => l10n.ankidroidDataSourceGlossary,
      AppDataSource.sentenceContext => l10n.ankidroidDataSourceSentenceContext,
      AppDataSource.sentenceTranslation =>
        l10n.ankidroidDataSourceSentenceTranslation,
      AppDataSource.frequency => l10n.ankidroidDataSourceFrequency,
      AppDataSource.dictionaryName => l10n.ankidroidDataSourceDictionaryName,
      AppDataSource.pitchAccent => l10n.ankidroidDataSourcePitchAccent,
      AppDataSource.wordAudio => l10n.ankidroidDataSourceWordAudio,
      AppDataSource.empty => l10n.ankidroidDataSourceEmpty,
    };
  }

  /// What a field mapped to this source is filled with for [note].
  String valueFor(AnkiNoteData note) {
    return switch (this) {
      AppDataSource.expression => note.expression,
      AppDataSource.reading => note.reading,
      AppDataSource.furigana => formatAnkiFurigana(
        note.expression,
        note.reading,
      ),
      AppDataSource.glossary => GlossaryParser.parse(
        note.glossaries,
      ).join('\n'),
      AppDataSource.sentenceContext => note.sentenceContext ?? '',
      AppDataSource.sentenceTranslation => note.sentenceTranslation ?? '',
      AppDataSource.frequency => note.frequencyRank?.toString() ?? '',
      AppDataSource.dictionaryName => note.dictionaryName,
      AppDataSource.pitchAccent => pitchGraphHtml(note.pitchAccents),
      AppDataSource.wordAudio => switch (note.wordAudioClipId) {
        final id? => AnkiFieldMapper.wordAudioPlaceholder(id),
        null => '',
      },
      AppDataSource.empty => '',
    };
  }

  /// What the field mapping sheet shows under this source for [note]: the
  /// text the field would get, or what it holds where that isn't text. Null
  /// for [empty], which needs no preview.
  String? previewFor(
    AnkiNoteData note,
    AppLocalizations l10n, {
    required bool mayHaveAudio,
  }) {
    if (this == empty) return null;
    if (this == wordAudio && mayHaveAudio) {
      return l10n.ankidroidWordAudioPreview;
    }
    final value = valueFor(note).trim();
    if (value.isEmpty) return l10n.ankidroidDataSourceEmpty;
    return switch (this) {
      // The field holds svg markup: name what the graph draws instead.
      pitchAccent => l10n.ankidroidPitchGraphPreview(
        readings: {for (final p in note.pitchAccents) p.reading}.join(', '),
      ),
      _ => value,
    };
  }

  static AppDataSource fromKey(String key) {
    return AppDataSource.values.firstWhere(
      (e) => e.key == key,
      orElse: () => AppDataSource.empty,
    );
  }
}

/// Resolves field mappings against actual word data to produce Anki field values.
class AnkiFieldMapper {
  /// Given a mapping and note data, produce an ordered list of field values
  /// matching the Anki model's field order.
  static List<String> resolveFields({
    required List<String> ankiFieldNames,
    required Map<String, String> fieldMapping,
    required AnkiNoteData noteData,
  }) => [
    for (final source in sourcesFor(ankiFieldNames, fieldMapping))
      source.valueFor(noteData),
  ];

  /// The source each of [ankiFieldNames] is mapped to, in the same order.
  static List<AppDataSource> sourcesFor(
    List<String> ankiFieldNames,
    Map<String, String> fieldMapping,
  ) => [
    for (final fieldName in ankiFieldNames)
      AppDataSource.fromKey(fieldMapping[fieldName] ?? AppDataSource.empty.key),
  ];

  /// Mapped fields that no longer exist in the note type's current field
  /// list. Anki is the source of truth: entries here mean the user renamed
  /// or deleted the field in Anki and needs to fix the mapping in the app.
  /// Fields mapped to `empty` carry no data and are not reported.
  static List<String> staleMappedFields({
    required List<String> ankiFieldNames,
    required Map<String, String> fieldMapping,
  }) {
    return [
      for (final entry in fieldMapping.entries)
        if (entry.value != AppDataSource.empty.key &&
            !ankiFieldNames.contains(entry.key))
          entry.key,
    ];
  }

  /// What a field mapped to [AppDataSource.wordAudio] holds until the card is
  /// really sent, so a cancelled card adds no media.
  static String wordAudioPlaceholder(String clipId) =>
      '[sound:mekuru_$clipId.mp3]';
}

/// Resolves the first Anki field value for the configured note type.
///
/// Duplicate detection in AnkiDroid is keyed off the note type's first field,
/// so this mirrors the value that will actually be sent when creating a note.
String? resolveAnkiFirstFieldValue({
  required AnkidroidConfig config,
  required AnkiNoteData noteData,
}) {
  if (!config.isConfigured || config.fieldMapping.isEmpty) return null;

  // Prefer the field order cached from Anki (see AnkidroidConfig
  // .ankiFieldNames); an unmapped first field resolves blank → null.
  final firstFieldName = config.ankiFieldNames.isNotEmpty
      ? config.ankiFieldNames.first
      : config.fieldMapping.keys.first;
  final firstFieldValue = AppDataSource.fromKey(
    config.fieldMapping[firstFieldName] ?? 'empty',
  ).valueFor(noteData).trim();
  return firstFieldValue.isEmpty ? null : firstFieldValue;
}

/// Format expression + reading into Anki Japanese addon furigana notation.
///
/// Example: expression="血液" reading="ケツエキ" → "血[けつ]液[えき]"
/// Example: expression="食べる" reading="タベル" → "食[た]べる"
///
/// The algorithm walks through the expression and reading in parallel:
/// - Non-kanji characters in the expression are emitted as-is and the
///   corresponding characters in the reading are consumed (skipped).
/// - Consecutive kanji characters form a "kanji run". The furigana for
///   the run is determined by finding where the next non-kanji expression
///   characters match in the remaining reading. The reading segment
///   between the current position and that match is the furigana.
String formatAnkiFurigana(String expression, String reading) {
  if (reading.isEmpty || expression == reading) return expression;

  // Check if expression contains any kanji at all
  final hasKanji = expression.runes.any(isKanji);
  if (!hasKanji) return expression;

  final hiraganaReading = katakanaToHiragana(reading);

  final buf = StringBuffer();
  int ri = 0; // reading index

  int i = 0;
  while (i < expression.length) {
    final char = expression[i];
    final code = char.codeUnitAt(0);

    if (!isKanji(code)) {
      // Non-kanji: emit as-is and advance reading past matching char
      buf.write(char);
      if (ri < hiraganaReading.length) {
        ri++;
      }
      i++;
    } else {
      // Kanji run: find the end of consecutive kanji
      final kanjiStart = i;
      while (i < expression.length && isKanji(expression[i].codeUnitAt(0))) {
        i++;
      }
      final kanjiRun = expression.substring(kanjiStart, i);

      if (i < expression.length) {
        final nextExprChar = expression[i];
        final nextExprHira = katakanaToHiragana(nextExprChar);

        int matchPos = -1;
        for (int j = ri; j < hiraganaReading.length; j++) {
          if (hiraganaReading[j] == nextExprHira) {
            matchPos = j;
            break;
          }
        }

        if (matchPos > ri) {
          final furi = hiraganaReading.substring(ri, matchPos);
          buf.write(' $kanjiRun[$furi]');
          ri = matchPos;
        } else {
          buf.write(' $kanjiRun');
        }
      } else {
        if (ri < hiraganaReading.length) {
          final furi = hiraganaReading.substring(ri);
          buf.write(' $kanjiRun[$furi]');
          ri = hiraganaReading.length;
        } else {
          buf.write(' $kanjiRun');
        }
      }
    }
  }

  return buf.toString().trim();
}
