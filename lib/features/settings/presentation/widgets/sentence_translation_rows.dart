import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/reader/data/reader_setting_telemetry.dart';
import 'package:mekuru/features/reader/data/services/gemma_translation.dart';
import 'package:mekuru/features/reader/data/services/sentence_translation.dart';
import 'package:mekuru/features/reader/presentation/providers/gemma_download_provider.dart';
import 'package:mekuru/features/reader/presentation/widgets/translation_memory_warning.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:mekuru/l10n/l10n.dart';
import 'package:mekuru/shared/utils/haptics.dart';
import 'package:mekuru/shared/widgets/download_status.dart'
    show highQualityDownloadText;
import 'package:mekuru/shared/widgets/settings/settings_rows.dart';

/// The format is 'all': both readers show the lookup sheet.
void _changed(String setting, Object value) => logReaderSettingChanged(
  setting,
  value,
  format: 'all',
  source: ReaderSettingSource.settings,
);

String sentenceTranslationModeLabel(
  AppLocalizations l10n,
  SentenceTranslationMode mode,
) => switch (mode) {
  SentenceTranslationMode.shown => l10n.settingsSentenceTranslationShown,
  SentenceTranslationMode.hidden => l10n.settingsSentenceTranslationHidden,
  SentenceTranslationMode.off => l10n.settingsSentenceTranslationOff,
};

/// What the lookup sheet's Sentence tab does with its translation. Low RAM
/// mode turns translation off without changing the setting.
class SentenceTranslationRow extends ConsumerWidget {
  const SentenceTranslationRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lowRamMode = ref.watch(lowRamModeProvider);
    final mode = ref.watch(sentenceTranslationModeProvider);
    return ListTile(
      enabled: !lowRamMode,
      leading: const Icon(Icons.g_translate_outlined),
      title: Text(l10n.settingsSentenceTranslationTitle),
      subtitle: Text(
        lowRamMode
            ? l10n.lowRamModeOffHere
            : sentenceTranslationModeLabel(l10n, mode),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        AppHaptics.light();
        unawaited(_showPicker(context, ref, mode));
      },
    );
  }

  static Future<void> _showPicker(
    BuildContext context,
    WidgetRef ref,
    SentenceTranslationMode current,
  ) {
    final l10n = context.l10n;
    return showSettingsOptionPickerSheet(
      context: context,
      title: l10n.settingsSentenceTranslationTitle,
      values: SentenceTranslationMode.values,
      selected: current,
      labelOf: (mode) => sentenceTranslationModeLabel(l10n, mode),
      onSelected: (mode) async {
        // Turning it back on is when a struggling phone hears about it.
        if (current == SentenceTranslationMode.off &&
            mode != SentenceTranslationMode.off &&
            !await confirmTranslationMemory(context)) {
          return;
        }
        if (!context.mounted) return;
        ref.read(sentenceTranslationModeProvider.notifier).setMode(mode);
        _changed('sentence_translation', mode.name);
      },
    );
  }
}

/// Standard or High quality translation. Only for devices that
/// [GemmaTranslation.supported] covers, so iOS never builds the Gemma
/// provider.
class TranslationModelRow extends ConsumerStatefulWidget {
  const TranslationModelRow({super.key});

  @override
  ConsumerState<TranslationModelRow> createState() =>
      _TranslationModelRowState();
}

class _TranslationModelRowState extends ConsumerState<TranslationModelRow> {
  /// Set from the tap until the sheet closes: the disk check before the
  /// sheet leaves time for a second tap.
  var _pickerOpen = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lowRamMode = ref.watch(lowRamModeProvider);
    return ListTile(
      enabled: !lowRamMode,
      leading: const Icon(Icons.auto_awesome_outlined),
      title: Text(l10n.settingsTranslationModelTitle),
      subtitle: Text(lowRamMode ? l10n.lowRamModeOffHere : _status(l10n)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        AppHaptics.light();
        unawaited(_showPicker());
      },
    );
  }

  /// The download's progress while there is one, else the chosen model.
  String _status(AppLocalizations l10n) {
    // Whole percents only: the download reports every chunk.
    final download = ref.watch(
      gemmaDownloadProvider.select(
        (s) => s is GemmaDownloading
            ? (percent: (s.fraction * 100).floor(), wait: s.wait)
            : null,
      ),
    );
    // While the job waits its percentage stands still: say why.
    if (download case (:final percent, :final wait)) {
      return highQualityDownloadText(l10n, percent: percent, wait: wait);
    }
    return switch (ref.watch(translationModelProvider)) {
      TranslationModelChoice.standard => l10n.translationModelStandard,
      TranslationModelChoice.high => l10n.translationModelHigh,
    };
  }

  Future<void> _showPicker() async {
    if (_pickerOpen) return;
    _pickerOpen = true;
    try {
      await _showSheet();
    } finally {
      _pickerOpen = false;
    }
  }

  Future<void> _showSheet() async {
    final gemma = ref.read(gemmaDownloadProvider.notifier);
    // The sheet shows the model's state as it opens: the provider's first
    // check may still be running. Only from Not installed, so a failed
    // download keeps its error.
    if (ref.read(gemmaDownloadProvider) is GemmaNotInstalled) {
      await gemma.refresh();
    }
    if (!mounted) return;
    final l10n = context.l10n;
    final download = ref.read(gemmaDownloadProvider);
    final selected = ref.read(translationModelProvider);
    await showSettingsOptionPickerSheet(
      context: context,
      title: l10n.settingsTranslationModelTitle,
      values: TranslationModelChoice.values,
      selected: selected,
      labelOf: (choice) => switch (choice) {
        TranslationModelChoice.standard => l10n.translationModelStandardOption(
          size: translationDownloadSize(
            translationTargetFor(Localizations.localeOf(context)),
          ),
        ),
        TranslationModelChoice.high => l10n.translationModelHighOption(
          size: GemmaTranslation.downloadSize(),
        ),
      },
      subtitleOf: (choice) => choice == TranslationModelChoice.standard
          ? null
          : switch (download) {
              GemmaInstalled() => null,
              GemmaDownloading(:final fraction, :final wait) =>
                highQualityDownloadText(
                  l10n,
                  percent: (fraction * 100).floor(),
                  wait: wait,
                ),
              _ => l10n.translationModelHighDownloadFirst(
                size: GemmaTranslation.downloadSize(),
              ),
            },
      enabledOf: (choice) =>
          choice == TranslationModelChoice.standard ||
          download is! GemmaDownloading,
      onSelected: (choice) => unawaited(_choose(choice)),
    );
  }

  Future<void> _choose(TranslationModelChoice choice) async {
    final gemma = ref.read(gemmaDownloadProvider.notifier);
    final model = ref.read(translationModelProvider.notifier);
    if (choice == TranslationModelChoice.standard) {
      // Already Standard: a download toward High goes on. The Downloads row
      // is where it is cancelled.
      if (ref.read(translationModelProvider) == choice) return;
      model.setChoice(choice);
      _changed('translation_model', choice.name);
      unawaited(GemmaTranslation.instance.close());
      // The partial file stays, so picking High again resumes it.
      gemma.cancel();
      return;
    }
    await gemma.refresh();
    if (!mounted) return;
    final installed = ref.read(gemmaDownloadProvider) is GemmaInstalled;
    if (!await confirmHighQualityMemory(context) || !mounted) return;
    if (installed) {
      model.setChoice(choice);
      _changed('translation_model', choice.name);
      return;
    }
    // Chosen once it is downloaded; the download logs its own event.
    await askThenStartHighQuality(context, gemma);
  }
}
