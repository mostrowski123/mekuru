import 'package:mekuru/core/services/usage_telemetry.dart';

/// Where a reader setting was changed: the quick settings sheet over an open
/// book, or a page of Settings › Reader Settings.
enum ReaderSettingSource { sheet, settings }

/// Logs one completed change of a reader setting. [format] is the reader it
/// belongs to: 'epub', 'manga', or 'all' for both.
void logReaderSettingChanged(
  String setting,
  Object value, {
  required String format,
  required ReaderSettingSource source,
}) => logUsage(
  'reader.settings_changed',
  attrs: {
    'setting': setting,
    'value': value,
    'format': format,
    'source': source.name,
  },
);
