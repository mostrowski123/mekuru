// ignore_for_file: discarded_futures, unawaited_futures
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/platform/capabilities.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/reader/data/services/sentence_translation.dart';
import 'package:mekuru/features/ankidroid/data/models/anki_note_data.dart';
import 'package:mekuru/features/ankidroid/data/services/anki_field_mapper.dart';
import 'package:mekuru/features/ankidroid/data/services/anki_mobile_service.dart';
import 'package:mekuru/features/ankidroid/presentation/providers/ankidroid_providers.dart';
import 'package:mekuru/features/ankidroid/presentation/screens/anki_card_creation_screen.dart';
import 'package:mekuru/features/ankidroid/presentation/screens/ankidroid_settings_screen.dart';
import 'package:mekuru/features/dictionary/data/models/dictionary_meta.dart';
import 'package:mekuru/features/dictionary/data/services/kanji_reading_parser.dart';
import 'package:mekuru/features/dictionary/data/services/dictionary_query_service.dart';
import 'package:mekuru/features/dictionary/data/services/part_of_speech_resolver.dart';
import 'package:mekuru/features/dictionary/presentation/providers/dictionary_providers.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/kanji_readings_block.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/source_section_label.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/tappable_expression_text.dart';
import 'package:mekuru/features/dictionary/presentation/widgets/user_definition_dialog.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/features/vocabulary/presentation/providers/vocabulary_providers.dart';
import 'package:mekuru/features/word_audio/presentation/providers/word_audio_providers.dart';
import 'package:mekuru/features/word_audio/presentation/widgets/word_audio_button.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/theme/app_theme.dart';
import 'package:mekuru/shared/widgets/download_status.dart';
import 'package:mekuru/shared/widgets/furigana_text.dart';
import 'package:mekuru/shared/widgets/pitch_accent_diagram.dart';
import 'package:mekuru/shared/widgets/structured_glossary_view.dart';
import 'package:mekuru/shared/utils/app_routes.dart';

/// A card that displays all dictionary definitions for a single
/// (expression, reading) group.
///
/// Multiple dictionaries' definitions are shown inside one card, each
/// grouped under a subtle source label, rather than one card per entry.
class GroupedDictionaryEntryCard extends StatelessWidget {
  const GroupedDictionaryEntryCard({
    super.key,
    required this.entries,
    required this.pitchAccents,
    this.fontSize = 16.0,
    this.sentenceContext,
    this.saveSource = 'other',
    this.onWordTap,
    this.onWordSaved,
  });

  /// All dictionary entries sharing the same (expression, reading).
  /// Must be non-empty. Ordered by dictionary sort order.
  final List<DictionaryEntryWithSource> entries;

  /// Pre-fetched and pre-filtered pitch accent results for this group.
  final List<PitchAccentResult> pitchAccents;

  /// Base font size for the card content.
  final double fontSize;

  /// Sentence context from the reader (used when saving to vocabulary).
  final String? sentenceContext;

  /// Surface this card was opened from, recorded on the word event when a
  /// word is saved (`'epub'`, `'manga'`, or `'other'`).
  final String saveSource;

  /// Callback when a Japanese word or kanji character is tapped.
  final void Function(String word)? onWordTap;

  /// Callback when the word is saved to vocabulary from this card.
  final VoidCallback? onWordSaved;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GroupedDictionaryEntryHeader(
          entries: entries,
          pitchAccents: pitchAccents,
          fontSize: fontSize,
          sentenceContext: sentenceContext,
          saveSource: saveSource,
          onWordTap: onWordTap,
          onWordSaved: onWordSaved,
        ),
        GroupedDictionaryEntryBody(
          entries: entries,
          pitchAccents: pitchAccents,
          fontSize: fontSize,
          onWordTap: onWordTap,
        ),
      ],
    );
  }
}

class GroupedDictionaryEntryHeader extends ConsumerStatefulWidget {
  const GroupedDictionaryEntryHeader({
    super.key,
    required this.entries,
    required this.pitchAccents,
    this.fontSize = 16.0,
    this.sentenceContext,
    this.saveSource = 'other',
    this.onWordTap,
    this.onWordSaved,
    this.padding = const EdgeInsets.fromLTRB(16, 14, 16, 10),
  });

  final List<DictionaryEntryWithSource> entries;
  final List<PitchAccentResult> pitchAccents;
  final double fontSize;
  final String? sentenceContext;

  /// Surface this card was opened from, recorded on the word event when a
  /// word is saved (`'epub'`, `'manga'`, or `'other'`).
  final String saveSource;
  final void Function(String word)? onWordTap;
  final VoidCallback? onWordSaved;
  final EdgeInsetsGeometry padding;

  @override
  ConsumerState<GroupedDictionaryEntryHeader> createState() =>
      _GroupedDictionaryEntryHeaderState();
}

class _GroupedDictionaryEntryHeaderState
    extends ConsumerState<GroupedDictionaryEntryHeader> {
  bool _isSaved = false;
  bool _isInAnki = false;
  bool _isCheckingAnki = false;

  /// [_sendToAnki] is gathering the note, which waits for the sentence's
  /// translation; a second tap would open a second card screen.
  bool _preparingAnkiNote = false;
  int _ankiLookupRequestId = 0;
  String? _lastAnkiLookupCacheKey;
  KanjiEntryDisplayData? _kanjiDisplayData;

  DictionaryEntryWithSource get _primaryResult => widget.entries.first;
  DictionaryEntry get _primaryEntry => _primaryResult.entry;

  /// The first entry from an imported dictionary, for the part of speech and
  /// kanji details: the user's own definitions, which can come first, have
  /// neither.
  DictionaryEntryWithSource get _taggedResult => widget.entries.firstWhere(
    (r) => r.entry.dictionaryId != userDictionaryId,
    orElse: () => _primaryResult,
  );

  KanjiEntryDisplayData? _parseKanjiDisplayData() {
    final result = _taggedResult;
    return parseKanjiEntryDisplayData(
      entry: result.entry,
      dictionaryName: result.dictionaryName,
    );
  }

  int? get _frequencyRank => _primaryResult.frequencyRank;

  @override
  void initState() {
    super.initState();
    _kanjiDisplayData = _parseKanjiDisplayData();
    _checkIfSaved();
    _checkIfInAnki();
    ref.listenManual(ankidroidConfigProvider, (previous, next) {
      _checkIfInAnki(force: true);
    });
  }

  @override
  void didUpdateWidget(covariant GroupedDictionaryEntryHeader oldWidget) {
    super.didUpdateWidget(oldWidget);

    final entryChanged =
        oldWidget.entries.first.entry.expression != _primaryEntry.expression ||
        oldWidget.entries.first.entry.reading != _primaryEntry.reading;

    if (_didEntriesChange(oldWidget.entries, widget.entries)) {
      _kanjiDisplayData = _parseKanjiDisplayData();
    }
    if (entryChanged) {
      _checkIfSaved();
    }

    _checkIfInAnki();
  }

  bool _didEntriesChange(
    List<DictionaryEntryWithSource> oldEntries,
    List<DictionaryEntryWithSource> newEntries,
  ) {
    if (identical(oldEntries, newEntries)) return false;
    if (oldEntries.length != newEntries.length) return true;

    for (var i = 0; i < oldEntries.length; i++) {
      final oldEntry = oldEntries[i];
      final newEntry = newEntries[i];
      if (oldEntry.dictionaryName != newEntry.dictionaryName ||
          oldEntry.frequencyRank != newEntry.frequencyRank ||
          oldEntry.entry.id != newEntry.entry.id ||
          oldEntry.entry.expression != newEntry.entry.expression ||
          oldEntry.entry.reading != newEntry.entry.reading ||
          oldEntry.entry.entryKind != newEntry.entry.entryKind ||
          oldEntry.entry.kanjiOnyomi != newEntry.entry.kanjiOnyomi ||
          oldEntry.entry.kanjiKunyomi != newEntry.entry.kanjiKunyomi ||
          oldEntry.entry.glossaries != newEntry.entry.glossaries) {
        return true;
      }
    }

    return false;
  }

  Future<void> _checkIfSaved() async {
    final repo = ref.read(vocabularyRepositoryProvider);
    final saved = await repo.isWordSaved(
      _primaryEntry.expression,
      _primaryEntry.reading,
    );
    if (mounted) {
      setState(() => _isSaved = saved);
    }
  }

  /// What Save and Anki carry: a Jitendex redirect ("⟶ 労働相") has no
  /// definitions of its own, so it takes those of the word it points to.
  Future<String> _exportGlossaries() =>
      ref.read(dictionaryRepositoryProvider).exportGlossaries(_primaryEntry);

  Future<void> _toggleSave() async {
    if (_isSaved) return;
    final repo = ref.read(vocabularyRepositoryProvider);
    await repo.addWord(
      entry: _primaryEntry.copyWith(glossaries: await _exportGlossaries()),
      sentenceContext: widget.sentenceContext ?? '',
      source: widget.saveSource,
    );
    widget.onWordSaved?.call();
    if (mounted) {
      setState(() => _isSaved = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.dictionarySavedWord(
              expression: _primaryEntry.expression,
            ),
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showVocabAlreadySavedToast() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.dictionaryWordAlreadyExistsInVocab),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _copyExpression() {
    Clipboard.setData(ClipboardData(text: _primaryEntry.expression));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.l10n.dictionaryCopiedWord(
            expression: _primaryEntry.expression,
          ),
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showAnkiAlreadySavedToast() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.dictionaryWordAlreadyExistsInAnki),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  AnkiNoteData _buildAnkiNoteData({
    String? glossaries,
    String? sentenceTranslation,
    String? wordAudioClipId,
  }) {
    return AnkiNoteData(
      expression: _primaryEntry.expression,
      reading: _primaryEntry.reading,
      glossaries: glossaries ?? _primaryEntry.glossaries,
      dictionaryName: _primaryResult.dictionaryName,
      frequencyRank: _frequencyRank,
      sentenceContext: widget.sentenceContext,
      sentenceTranslation: sentenceTranslation,
      wordAudioClipId: wordAudioClipId,
      pitchAccents: widget.pitchAccents,
    );
  }

  /// The sentence's translation, fetched only when an Anki field is mapped
  /// to it. A device that can't translate right now (or is in Low RAM mode)
  /// leaves the field empty; the card screen lets the user fill it in.
  Future<String?> _ankiSentenceTranslation(
    Map<String, String> fieldMapping,
    String target,
  ) async {
    final sentence = widget.sentenceContext;
    if (sentence == null ||
        sentence.isEmpty ||
        !fieldMapping.containsValue(AppDataSource.sentenceTranslation.key) ||
        ref.read(lowRamModeProvider)) {
      return null;
    }
    return translateIfInstalled(
      sentence,
      target,
      highQuality:
          ref.read(translationModelProvider) == TranslationModelChoice.high,
    );
  }

  /// The word's audio clip, if the word list is here. A note with no mapped
  /// field gets it too, so the mapping sheet can preview it and a field mapped
  /// from the card screen fills in. Mapping the field asks for audio, so only
  /// then is a missing word list offered rather than skipped. Whatever goes
  /// wrong, the card still opens.
  Future<String?> _ankiWordAudio(
    Map<String, String> fieldMapping,
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
  ) async {
    final mapped = fieldMapping.containsValue(AppDataSource.wordAudio.key);
    final audio = ref.read(wordAudioProvider);
    try {
      if (mapped && !await ensureWordAudioList(context, audio)) return null;
      return await audio.clipFor(
        _primaryEntry.expression,
        _primaryEntry.reading,
        glossaries: _primaryEntry.glossaries,
      );
    } catch (e) {
      logFailure('word_audio.anki_lookup_failed', e);
      if (mapped && messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(downloadErrorWithoutButton(l10n, e)),
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return null;
    }
  }

  ({String cacheKey, int modelId, int deckId, String firstFieldValue})?
  _buildAnkiDuplicateLookup() {
    final config = ref.read(ankidroidConfigProvider);
    final modelId = config.modelId;
    final deckId = config.deckId;
    if (modelId == null || deckId == null) return null;

    final firstFieldValue = resolveAnkiFirstFieldValue(
      config: config,
      noteData: _buildAnkiNoteData(),
    );
    if (firstFieldValue == null) return null;

    return (
      cacheKey: '$modelId\u0000$deckId\u0000$firstFieldValue',
      modelId: modelId,
      deckId: deckId,
      firstFieldValue: firstFieldValue,
    );
  }

  Future<void> _checkIfInAnki({bool force = false}) async {
    // A card screen can return after its lookup sheet has closed.
    if (!mounted) return;
    final lookup = _buildAnkiDuplicateLookup();
    final cacheKey = lookup?.cacheKey;
    if (!force && cacheKey == _lastAnkiLookupCacheKey) return;
    _lastAnkiLookupCacheKey = cacheKey;

    final requestId = ++_ankiLookupRequestId;
    setState(() {
      _isInAnki = false;
      _isCheckingAnki = lookup != null;
    });
    if (lookup == null) return;

    final exists = await ref
        .read(ankidroidServiceProvider)
        .hasDuplicateInDeck(
          modelId: lookup.modelId,
          deckId: lookup.deckId,
          firstFieldValue: lookup.firstFieldValue,
        );
    if (!mounted || requestId != _ankiLookupRequestId) return;

    setState(() {
      _isInAnki = exists;
      _isCheckingAnki = false;
    });
  }

  Future<void> _sendToAnki() async {
    final config = ref.read(ankidroidConfigProvider);
    final l10n = context.l10n;
    final expression = _primaryEntry.expression;
    final target = translationTargetFor(Localizations.localeOf(context));
    // Taken now: this header's messenger is the lookup sheet's when it has one.
    final messenger = ScaffoldMessenger.of(context);
    // The sheet, and this header with it, can close while the card screen is
    // open, so the result is read through the container, not [ref].
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _preparingAnkiNote = true);
    final (glossaries, sentenceTranslation, wordAudioClipId) =
        await (
          _exportGlossaries(),
          _ankiSentenceTranslation(config.fieldMapping, target),
          _ankiWordAudio(config.fieldMapping, messenger, l10n),
        ).wait.whenComplete(() {
          if (mounted) setState(() => _preparingAnkiNote = false);
        });
    final noteData = _buildAnkiNoteData(
      glossaries: glossaries,
      sentenceTranslation: sentenceTranslation,
      wordAudioClipId: wordAudioClipId,
    );
    if (!mounted) return;
    if (!config.isConfigured) {
      Navigator.of(context).push(
        namedRoute(
          'anki_settings',
          (_) => AnkidroidSettingsScreen(previewNote: noteData),
        ),
      );
      return;
    }

    Navigator.of(context)
        .push<AnkiCardResult>(
          namedRoute(
            'anki_card',
            (_) => AnkiCardCreationScreen(
              noteData: noteData,
              saveSource: widget.saveSource,
              entryGlossaries: _primaryEntry.glossaries,
            ),
          ),
        )
        .then((result) {
          if (result != null) {
            _checkIfInAnki(force: true);
            if (!messenger.mounted) return;
            messenger.showSnackBar(
              SnackBar(
                // AnkiMobile only reports that it opened, not whether it
                // took the card; the service that sent it is still current.
                content: Text(
                  result == AnkiCardResult.sentWithoutAudio
                      ? l10n.wordAudioAnkiFailed
                      : container.read(ankidroidServiceProvider)
                            is AnkiMobileService
                      ? l10n.dictionarySentToAnkiMobile(expression: expression)
                      : l10n.dictionaryAddedToAnki(expression: expression),
                ),
                duration: Duration(
                  seconds: result == AnkiCardResult.sentWithoutAudio ? 4 : 2,
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fs = widget.fontSize;

    final expressionStyle = TextStyle(
      fontSize: fs * 1.25,
      fontWeight: FontWeight.bold,
      color: theme.colorScheme.onSurface,
    );

    final furiganaStyle = TextStyle(
      fontSize: fs * 0.7,
      fontWeight: FontWeight.w400,
      color: theme.colorScheme.onSurface,
      height: 1.0,
    );

    // A little closer together than the default 48, still 48 tall, and a Wrap
    // so they fit a screen too narrow for one row of them.
    final actions = IconButtonTheme(
      data: const IconButtonThemeData(
        style: ButtonStyle(visualDensity: VisualDensity(horizontal: -1)),
      ),
      child: Wrap(
        alignment: WrapAlignment.end,
        children: _buildActionButtons(),
      ),
    );
    final partOfSpeech = PartOfSpeechResolver.resolve(_taggedResult.entry);

    return Padding(
      padding: widget.padding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 260;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isCompact) ...[
                _buildHeaderContent(
                  theme,
                  expressionStyle,
                  furiganaStyle,
                  _kanjiDisplayData,
                ),
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerRight, child: actions),
              ] else if (_kanjiDisplayData == null)
                _WordAndActions(
                  word: _buildHeaderContent(
                    theme,
                    expressionStyle,
                    furiganaStyle,
                    null,
                  ),
                  actions: actions,
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildHeaderContent(
                        theme,
                        expressionStyle,
                        furiganaStyle,
                        _kanjiDisplayData,
                      ),
                    ),
                    actions,
                  ],
                ),

              if (partOfSpeech.isNotEmpty) ...[
                const SizedBox(height: 8),
                _buildPartOfSpeechChips(theme, partOfSpeech),
              ],
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildActionButtons() {
    final ankidroidConfig = ref.watch(ankidroidConfigProvider);
    final ankiBusy =
        _preparingAnkiNote || (_isCheckingAnki && ankidroidConfig.isConfigured);
    return [
      WordAudioButton(
        expression: _primaryEntry.expression,
        reading: _primaryEntry.reading,
        glossaries: _primaryEntry.glossaries,
      ),
      IconButton(
        onPressed: _copyExpression,
        icon: const Icon(Icons.copy_outlined),
        tooltip: context.l10n.dictionaryCopyTooltip,
        iconSize: 20,
      ),
      if (ref.watch(ankidroidAvailableProvider))
        IconButton(
          onPressed: ankiBusy
              ? null
              : _isInAnki
              ? _showAnkiAlreadySavedToast
              : _sendToAnki,
          onLongPress: _isInAnki && !ankiBusy ? _sendToAnki : null,
          icon: ankiBusy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(_isInAnki ? Icons.check : Icons.electric_bolt_outlined),
          tooltip: _isInAnki
              ? context.l10n.dictionaryAlreadyInAnkiTooltip
              : _isCheckingAnki && ankidroidConfig.isConfigured
              ? context.l10n.dictionaryCheckingAnkiTooltip
              : context.l10n.dictionarySendToAnkiTooltip(app: ankiAppName),
          iconSize: 20,
        ),
      IconButton.filledTonal(
        onPressed: _isSaved ? _showVocabAlreadySavedToast : _toggleSave,
        icon: Icon(_isSaved ? Icons.check : Icons.bookmark_add_outlined),
        tooltip: _isSaved
            ? context.l10n.dictionaryAlreadyInVocabTooltip
            : context.l10n.dictionarySaveToVocabularyTooltip,
      ),
    ];
  }

  Widget _buildHeaderContent(
    ThemeData theme,
    TextStyle expressionStyle,
    TextStyle furiganaStyle,
    KanjiEntryDisplayData? kanjiDisplayData,
  ) {
    if (kanjiDisplayData == null) {
      // A Wrap, so at large font sizes the badge moves under the word
      // instead of sharing a line too narrow for both.
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: 8,
        runSpacing: 4,
        children: [
          _buildExpression(expressionStyle, furiganaStyle),
          // No rank means no frequency data (no frequency dictionary covers
          // the word), not a rare word.
          if (_frequencyRank case final rank?)
            _FrequencyTag(rank: rank, fontSize: widget.fontSize),
        ],
      );
    }

    final readingLabelStyle = TextStyle(
      fontSize: widget.fontSize * 0.72,
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.onSurfaceVariant,
    );
    final readingStyle = TextStyle(
      fontSize: widget.fontSize * 0.9,
      color: theme.colorScheme.onSurface,
      height: 1.2,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildKanjiExpression(theme, expressionStyle),
        if (kanjiDisplayData.hasReadings) ...[
          const SizedBox(height: 4),
          KanjiReadingsBlock(
            data: kanjiDisplayData,
            labelStyle: readingLabelStyle,
            readingStyle: readingStyle,
          ),
        ],
      ],
    );
  }

  Widget _buildPartOfSpeechChips(
    ThemeData theme,
    List<ResolvedPartOfSpeech> items,
  ) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: items
          .map((item) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer.withAlpha(140),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withAlpha(160),
                ),
              ),
              child: Text(
                _localizePartOfSpeech(item),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          })
          .toList(growable: false),
    );
  }

  String _localizePartOfSpeech(ResolvedPartOfSpeech item) {
    switch (item.localizationKey) {
      case 'noun':
        return context.l10n.dictionaryPartOfSpeechNoun;
      case 'pronoun':
        return context.l10n.dictionaryPartOfSpeechPronoun;
      case 'prefix':
        return context.l10n.dictionaryPartOfSpeechPrefix;
      case 'suffix':
        return context.l10n.dictionaryPartOfSpeechSuffix;
      case 'counter':
        return context.l10n.dictionaryPartOfSpeechCounter;
      case 'numeric':
        return context.l10n.dictionaryPartOfSpeechNumeric;
      case 'expression':
        return context.l10n.dictionaryPartOfSpeechExpression;
      case 'interjection':
        return context.l10n.dictionaryPartOfSpeechInterjection;
      case 'conjunction':
        return context.l10n.dictionaryPartOfSpeechConjunction;
      case 'particle':
        return context.l10n.dictionaryPartOfSpeechParticle;
      case 'copula':
        return context.l10n.dictionaryPartOfSpeechCopula;
      case 'auxiliary':
        return context.l10n.dictionaryPartOfSpeechAuxiliary;
      case 'auxiliaryVerb':
        return context.l10n.dictionaryPartOfSpeechAuxiliaryVerb;
      case 'auxiliaryAdjective':
        return context.l10n.dictionaryPartOfSpeechAuxiliaryAdjective;
      case 'iAdjective':
        return context.l10n.dictionaryPartOfSpeechIAdjective;
      case 'naAdjective':
        return context.l10n.dictionaryPartOfSpeechNaAdjective;
      case 'noAdjective':
        return context.l10n.dictionaryPartOfSpeechNoAdjective;
      case 'preNounAdjectival':
        return context.l10n.dictionaryPartOfSpeechPreNounAdjectival;
      case 'adverb':
        return context.l10n.dictionaryPartOfSpeechAdverb;
      case 'toAdverb':
        return context.l10n.dictionaryPartOfSpeechToAdverb;
      case 'adverbialNoun':
        return context.l10n.dictionaryPartOfSpeechAdverbialNoun;
      case 'suruVerb':
        return context.l10n.dictionaryPartOfSpeechSuruVerb;
      case 'kuruVerb':
        return context.l10n.dictionaryPartOfSpeechKuruVerb;
      case 'ichidanVerb':
        return context.l10n.dictionaryPartOfSpeechIchidanVerb;
      case 'godanVerb':
        return context.l10n.dictionaryPartOfSpeechGodanVerb;
      case 'zuruVerb':
        return context.l10n.dictionaryPartOfSpeechZuruVerb;
      case 'intransitiveVerb':
        return context.l10n.dictionaryPartOfSpeechIntransitiveVerb;
      case 'transitiveVerb':
        return context.l10n.dictionaryPartOfSpeechTransitiveVerb;
      case null:
        return item.label;
    }

    return item.label;
  }

  Widget _buildKanjiExpression(ThemeData theme, TextStyle expressionStyle) {
    if (widget.onWordTap == null) {
      return Text(_primaryEntry.expression, style: expressionStyle);
    }

    final tappableStyle = expressionStyle.copyWith(
      color: theme.colorScheme.primary,
      decoration: TextDecoration.underline,
      decorationStyle: TextDecorationStyle.dotted,
      decorationColor: theme.colorScheme.primary.withAlpha(100),
    );

    return GestureDetector(
      onTap: () => widget.onWordTap!(_primaryEntry.expression),
      child: Text(_primaryEntry.expression, style: tappableStyle),
    );
  }

  /// Build the expression widget — tappable or plain.
  Widget _buildExpression(TextStyle expressionStyle, TextStyle furiganaStyle) {
    if (widget.onWordTap != null) {
      return TappableExpressionText(
        expression: _primaryEntry.expression,
        reading: _primaryEntry.reading,
        expressionStyle: expressionStyle,
        furiganaStyle: furiganaStyle,
        onKanjiTap: widget.onWordTap!,
      );
    }
    return FuriganaText(
      expression: _primaryEntry.expression,
      reading: _primaryEntry.reading,
      expressionStyle: expressionStyle,
      furiganaStyle: furiganaStyle,
    );
  }
}

/// A word on the left and its buttons on the right, on one line when both fit.
/// Otherwise the buttons take the next line, still on the right: the word keeps
/// the reader's font size and the buttons line up with other entries' buttons.
///
/// A [Wrap] can't do this: it is only as wide as its widest line, and it aligns
/// every line the same way.
///
/// shortcut: left-to-right only; mirror it if a right-to-left locale is added.
class _WordAndActions extends MultiChildRenderObjectWidget {
  _WordAndActions({required Widget word, required Widget actions})
    : super(children: [word, actions]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWordAndActions();
}

class _WordAndActionsParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderWordAndActions extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _WordAndActionsParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _WordAndActionsParentData> {
  static const double _lineGap = 8;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _WordAndActionsParentData) {
      child.parentData = _WordAndActionsParentData();
    }
  }

  @override
  void performLayout() {
    final word = firstChild!;
    final actions = lastChild!;
    final width = constraints.maxWidth;
    final loose = BoxConstraints(maxWidth: width);
    word.layout(loose, parentUsesSize: true);
    actions.layout(loose, parentUsesSize: true);

    final oneLine = word.size.width + actions.size.width <= width;
    final height = oneLine
        ? math.max(word.size.height, actions.size.height)
        : word.size.height + _lineGap + actions.size.height;
    (word.parentData! as _WordAndActionsParentData).offset = Offset(
      0,
      oneLine ? height - word.size.height : 0,
    );
    (actions.parentData! as _WordAndActionsParentData).offset = Offset(
      width - actions.size.width,
      height - actions.size.height,
    );
    size = constraints.constrain(Size(width, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

class GroupedDictionaryEntryBody extends StatelessWidget {
  const GroupedDictionaryEntryBody({
    super.key,
    required this.entries,
    required this.pitchAccents,
    this.fontSize = 16.0,
    this.onWordTap,
    this.padding = const EdgeInsets.fromLTRB(16, 2, 16, 16),
    this.sliver = false,
    this.onUserDefinitionChanged,
  });

  final List<DictionaryEntryWithSource> entries;
  final List<PitchAccentResult> pitchAccents;
  final double fontSize;
  final void Function(String word)? onWordTap;
  final EdgeInsetsGeometry padding;

  /// When set, the user's own definitions get edit and delete buttons, and
  /// this is called after either changes one.
  final VoidCallback? onUserDefinitionChanged;

  /// Built as a sliver whose rows are made only near the viewport, so a
  /// long result list does not lay out every definition at once.
  final bool sliver;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final definitionStyle = TextStyle(
      fontSize: fontSize,
      color: theme.colorScheme.onSurface,
    );
    final definitionSections = _buildDefinitionSections(entries);
    final hasPitchAccents = pitchAccents.isNotEmpty;

    final rows = [
      if (hasPitchAccents) ...[
        const SizedBox(height: 6),
        _buildPitchAccents(theme, fontSize),
      ],
      if (definitionSections.isNotEmpty) ...[
        const SizedBox(height: 8),
        ..._buildGroupedDefinitions(
          context,
          fontSize,
          definitionStyle,
          definitionSections,
        ),
      ],
    ];
    if (sliver) {
      // A list always builds its first row, even far off screen: here that
      // is a spacer, so an unseen result costs next to nothing.
      return SliverPadding(
        padding: padding,
        sliver: SliverList.list(
          addSemanticIndexes: false,
          children: [
            for (final row in rows)
              Align(alignment: AlignmentDirectional.topStart, child: row),
          ],
        ),
      );
    }
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rows,
      ),
    );
  }

  /// Build definitions for each dictionary in the group, with a subdued source
  /// footer shown after each section. Entries from the same dictionary are
  /// grouped under a single footer label and numbered when there are multiple.
  List<Widget> _buildGroupedDefinitions(
    BuildContext context,
    double fs,
    TextStyle definitionStyle,
    List<List<DictionaryEntryWithSource>> definitionSections,
  ) {
    final l10n = context.l10n;
    final onUserDefinitionChanged = this.onUserDefinitionChanged;
    final widgets = <Widget>[];
    for (final (dictIndex, rows) in definitionSections.indexed) {
      final numbered = rows.length > 1;
      final isUserDictionary =
          rows.first.entry.dictionaryId == userDictionaryId;
      for (final (i, DictionaryEntryWithSource(:entry)) in rows.indexed) {
        final glossary = StructuredGlossaryView(
          glossaries: entry.glossaries,
          dictionaryId: entry.dictionaryId,
          style: definitionStyle,
          number: numbered ? i + 1 : null,
          onWordTap: onWordTap,
        );
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: !isUserDictionary || onUserDefinitionChanged == null
                ? glossary
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: glossary),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: l10n.userDefinitionEdit,
                        visualDensity: VisualDensity.compact,
                        onPressed: () async {
                          if (await showUserDefinitionDialog(
                            context,
                            entry: entry,
                          )) {
                            onUserDefinitionChanged();
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: l10n.commonDelete,
                        visualDensity: VisualDensity.compact,
                        onPressed: () async {
                          if (await confirmDeleteUserDefinition(
                            context,
                            entry,
                          )) {
                            onUserDefinitionChanged();
                          }
                        },
                      ),
                    ],
                  ),
          ),
        );
      }

      widgets.add(
        SourceSectionLabel(
          label: isUserDictionary
              ? l10n.userDictionaryName
              : rows.first.dictionaryName,
          topPadding: 2,
          bottomPadding: dictIndex < definitionSections.length - 1 ? 10 : 0,
          fontSize: fs * 0.64,
        ),
      );
    }

    return widgets;
  }

  /// Build pitch accent diagrams grouped by source dictionary.
  Widget _buildPitchAccents(ThemeData theme, double fontSize) {
    // By id: shown names drop the version, so two dictionaries can share one.
    final bySource = <int, List<PitchAccentResult>>{};
    for (final p in pitchAccents) {
      bySource.putIfAbsent(p.dictionaryId, () => []).add(p);
    }

    final sources = bySource.values.toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, pitches) in sources.indexed)
          _buildPitchAccentSourceGroup(
            pitches.first.dictionaryName,
            pitches,
            theme,
            fontSize,
            showDivider: i > 0,
          ),
      ],
    );
  }

  Widget _buildPitchAccentSourceGroup(
    String sourceName,
    List<PitchAccentResult> accents,
    ThemeData theme,
    double fontSize, {
    required bool showDivider,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: showDivider ? 8 : 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: accents.map((p) {
              return PitchAccentDiagram(
                reading: p.reading,
                downstepPosition: p.downstepPosition,
                fontSize: fontSize * 0.9,
                color: theme.colorScheme.onSurface,
              );
            }).toList(),
          ),
          SourceSectionLabel(
            label: sourceName,
            topPadding: 4,
            bottomPadding: 0,
            fontSize: fontSize * 0.6,
          ),
        ],
      ),
    );
  }
}

/// Results by dictionary, dictionaries in result order. By id: shown names
/// drop the version, so two dictionaries can share one.
List<List<DictionaryEntryWithSource>> _buildDefinitionSections(
  List<DictionaryEntryWithSource> entries,
) {
  final byDict = <int, List<DictionaryEntryWithSource>>{};
  for (final result in entries) {
    byDict.putIfAbsent(result.entry.dictionaryId, () => []).add(result);
  }
  return byDict.values.toList();
}

/// A small colored tag showing word frequency level.
class _FrequencyTag extends StatelessWidget {
  const _FrequencyTag({required this.rank, required this.fontSize});

  final int rank;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Shades with 4.5:1 contrast for the small label on light and dark
    // cards; the plain swatches are 2 to 3:1 on light ones.
    final scheme = Theme.of(context).colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final (label, color) = switch (rank) {
      <= 5000 => (l10n.dictionaryVeryCommon, scheme.success),
      <= 15000 => (
        l10n.dictionaryCommon,
        dark ? Colors.blue.shade300 : Colors.blue.shade800,
      ),
      <= 30000 => (
        l10n.dictionaryUncommon,
        dark ? Colors.orange.shade300 : Colors.deepOrange.shade900,
      ),
      _ => (
        l10n.dictionaryRare,
        dark ? Colors.grey.shade400 : Colors.grey.shade700,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        border: Border.all(color: color.withAlpha(150)),
        borderRadius: BorderRadius.circular(4),
        color: color.withAlpha(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: fontSize * 0.65,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
