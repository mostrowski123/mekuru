import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class ReaderSettingsStorage {
  Future<ReaderSettings?> load();

  Future<void> save(ReaderSettings settings);
}

class SharedPreferencesReaderSettingsStorage implements ReaderSettingsStorage {
  static const _fontSizeKey = 'reader.font_size';
  static const _fontFamilyKey = 'reader.font_family';
  static const _customFontKey = 'reader.custom_font';
  static const _horizontalPaddingKey = 'reader.horizontal_padding';
  static const _verticalPaddingKey = 'reader.vertical_padding';
  static const _lineHeightKey = 'reader.line_height';
  static const _letterSpacingKey = 'reader.letter_spacing';
  static const _swipeSensitivityKey = 'reader.swipe_sensitivity';
  static const _mangaPageTurnEdgeZoneWidthKey =
      'reader.manga_page_turn_edge_zone_width';
  static const _colorModeKey = 'reader.color_mode';
  static const _keepScreenOnKey = 'reader.keep_screen_on';
  static const _sepiaIntensityKey = 'reader.sepia_intensity';
  static const _disableLinksKey = 'reader.disable_links';
  static const _smallKanaFuriganaKey = 'reader.furigana_small_kana';
  static const _furiganaModeKey = 'reader.furigana_mode';
  static const _furiganaJlptLevelKey = 'reader.furigana_jlpt_level';
  static const _furiganaWanikaniMinStageKey =
      'reader.furigana_wanikani_min_stage';
  static const _splitVerticalTextKey = 'reader.split_vertical_text';
  static const _scrollViewKey = 'reader.scroll_view';
  static const _brightnessKey = 'reader.brightness';
  static const _mangaViewModeKey = 'reader.manga_view_mode';
  static const _mangaReadingDirectionKey = 'reader.manga_reading_direction';
  static const _mangaAutoCropKey = 'reader.manga_auto_crop';
  static const _mangaTransparentLookupKey = 'reader.manga_transparent_lookup';
  static const _mangaDetectSpreadsKey = 'reader.manga_detect_spreads';
  static const _mangaBackgroundKey = 'reader.manga_background';
  // Historical key: the toggle started as manga-only. Kept so users who
  // already turned it off stay off.
  static const _readerAnimationsKey = 'reader.manga_page_turn_animation';
  static const _epubTwoPageKey = 'reader.epub_two_page';
  static const _volumeKeyPageTurnKey = 'reader.volume_key_page_turn';

  /// Every SharedPreferences key this storage reads or writes. The backup
  /// service derives its reader key list from this, so a key added here is
  /// automatically included in backups.
  static const List<String> allKeys = [
    _fontSizeKey,
    _fontFamilyKey,
    _customFontKey,
    _horizontalPaddingKey,
    _verticalPaddingKey,
    _lineHeightKey,
    _letterSpacingKey,
    _swipeSensitivityKey,
    _mangaPageTurnEdgeZoneWidthKey,
    _colorModeKey,
    _keepScreenOnKey,
    _sepiaIntensityKey,
    _disableLinksKey,
    _smallKanaFuriganaKey,
    _furiganaModeKey,
    _furiganaJlptLevelKey,
    _furiganaWanikaniMinStageKey,
    _splitVerticalTextKey,
    _scrollViewKey,
    _brightnessKey,
    _mangaViewModeKey,
    _mangaReadingDirectionKey,
    _mangaAutoCropKey,
    _mangaTransparentLookupKey,
    _mangaDetectSpreadsKey,
    _mangaBackgroundKey,
    _readerAnimationsKey,
    _epubTwoPageKey,
    _volumeKeyPageTurnKey,
  ];

  @override
  Future<ReaderSettings?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSavedSettings = allKeys.any(prefs.containsKey);

    if (!hasSavedSettings) {
      return null;
    }

    return ReaderSettings(
      fontSize: prefs.getDouble(_fontSizeKey) ?? 18,
      fontFamily: readerFontFamilyFromString(prefs.getString(_fontFamilyKey)),
      customFontFile: prefs.getString(_customFontKey),
      // verticalText and readingDirection are per-book settings stored in the
      // Books table — not loaded from global preferences. Use class defaults.
      horizontalPadding: prefs.getInt(_horizontalPaddingKey) ?? 28,
      verticalPadding: prefs.getInt(_verticalPaddingKey) ?? 28,
      lineHeight: (prefs.getDouble(_lineHeightKey) ?? kBookLineHeight).clamp(
        kBookLineHeight,
        kMaxReaderLineHeight,
      ),
      letterSpacing: (prefs.getDouble(_letterSpacingKey) ?? 0).clamp(
        0.0,
        kMaxReaderLetterSpacing,
      ),
      swipeSensitivity: prefs.getDouble(_swipeSensitivityKey) ?? 0.05,
      mangaPageTurnEdgeZoneWidthFraction:
          clampMangaPageTurnEdgeZoneWidthFraction(
            prefs.getDouble(_mangaPageTurnEdgeZoneWidthKey) ??
                kDefaultMangaPageTurnEdgeZoneWidthFraction,
          ),
      colorMode: colorModeFromString(prefs.getString(_colorModeKey)),
      keepScreenOn: prefs.getBool(_keepScreenOnKey) ?? false,
      sepiaIntensity: prefs.getDouble(_sepiaIntensityKey) ?? 0.5,
      disableLinks: prefs.getBool(_disableLinksKey) ?? false,
      smallKanaFurigana: prefs.getBool(_smallKanaFuriganaKey) ?? false,
      furiganaMode: furiganaModeFromString(prefs.getString(_furiganaModeKey)),
      furiganaJlptLevel: (prefs.getInt(_furiganaJlptLevelKey) ?? 3).clamp(1, 5),
      furiganaWanikaniMinStage:
          (prefs.getInt(_furiganaWanikaniMinStageKey) ?? 9).clamp(1, 9),
      splitVerticalText: prefs.getBool(_splitVerticalTextKey) ?? false,
      scrollView: prefs.getBool(_scrollViewKey) ?? false,
      brightness: prefs.getDouble(_brightnessKey),
      mangaViewMode: mangaViewModeFromString(
        prefs.getString(_mangaViewModeKey),
      ),
      mangaReadingDirection: readerDirectionFromString(
        prefs.getString(_mangaReadingDirectionKey),
      ),
      mangaAutoCrop: prefs.getBool(_mangaAutoCropKey) ?? false,
      mangaTransparentLookup: prefs.getBool(_mangaTransparentLookupKey) ?? true,
      mangaDetectSpreads: prefs.getBool(_mangaDetectSpreadsKey) ?? true,
      mangaBackground: mangaBackgroundFromString(
        prefs.getString(_mangaBackgroundKey),
      ),
      readerAnimations: prefs.getBool(_readerAnimationsKey) ?? true,
      epubTwoPage: prefs.getBool(_epubTwoPageKey) ?? false,
      volumeKeyPageTurn: volumeKeyPageTurnFromString(
        prefs.getString(_volumeKeyPageTurnKey),
      ),
    );
  }

  @override
  Future<void> save(ReaderSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_fontSizeKey, settings.fontSize);
    await prefs.setString(_fontFamilyKey, settings.fontFamily.storageValue);
    final customFontFile = settings.customFontFile;
    if (customFontFile == null) {
      await prefs.remove(_customFontKey);
    } else {
      await prefs.setString(_customFontKey, customFontFile);
    }
    // verticalText and readingDirection are per-book — not saved globally.
    await prefs.setInt(_horizontalPaddingKey, settings.horizontalPadding);
    await prefs.setInt(_verticalPaddingKey, settings.verticalPadding);
    await prefs.setDouble(_lineHeightKey, settings.lineHeight);
    await prefs.setDouble(_letterSpacingKey, settings.letterSpacing);
    await prefs.setDouble(_swipeSensitivityKey, settings.swipeSensitivity);
    await prefs.setDouble(
      _mangaPageTurnEdgeZoneWidthKey,
      settings.mangaPageTurnEdgeZoneWidthFraction,
    );
    await prefs.setString(_colorModeKey, settings.colorMode.storageValue);
    await prefs.setBool(_keepScreenOnKey, settings.keepScreenOn);
    await prefs.setDouble(_sepiaIntensityKey, settings.sepiaIntensity);
    await prefs.setBool(_disableLinksKey, settings.disableLinks);
    await prefs.setBool(_smallKanaFuriganaKey, settings.smallKanaFurigana);
    await prefs.setString(_furiganaModeKey, settings.furiganaMode.storageValue);
    await prefs.setInt(_furiganaJlptLevelKey, settings.furiganaJlptLevel);
    await prefs.setInt(
      _furiganaWanikaniMinStageKey,
      settings.furiganaWanikaniMinStage,
    );
    await prefs.setBool(_splitVerticalTextKey, settings.splitVerticalText);
    await prefs.setBool(_scrollViewKey, settings.scrollView);
    await prefs.setString(
      _mangaViewModeKey,
      settings.mangaViewMode.storageValue,
    );
    await prefs.setString(
      _mangaReadingDirectionKey,
      settings.mangaReadingDirection.storageValue,
    );
    await prefs.setBool(_mangaAutoCropKey, settings.mangaAutoCrop);
    await prefs.setBool(
      _mangaTransparentLookupKey,
      settings.mangaTransparentLookup,
    );
    await prefs.setBool(_mangaDetectSpreadsKey, settings.mangaDetectSpreads);
    await prefs.setString(
      _mangaBackgroundKey,
      settings.mangaBackground.storageValue,
    );
    await prefs.setBool(_readerAnimationsKey, settings.readerAnimations);
    await prefs.setBool(_epubTwoPageKey, settings.epubTwoPage);
    await prefs.setString(
      _volumeKeyPageTurnKey,
      settings.volumeKeyPageTurn.storageValue,
    );
    // An absent key means "follow the system brightness".
    final brightness = settings.brightness;
    if (brightness == null) {
      await prefs.remove(_brightnessKey);
    } else {
      await prefs.setDouble(_brightnessKey, brightness);
    }
  }
}
