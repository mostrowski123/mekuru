// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Mekuru';

  @override
  String get navLibrary => 'Библиотека';

  @override
  String get navDictionary => 'Словарь';

  @override
  String get navVocabulary => 'Слова';

  @override
  String get navYou => 'Вы';

  @override
  String get navRecent => 'Недавние';

  @override
  String get navStats => 'Статистика';

  @override
  String get navFreeBooks => 'Бесплатные';

  @override
  String get recentlyReadTitle => 'Недавно открытые';

  @override
  String get recentlyReadEmpty => 'Здесь появятся книги, которые вы откроете.';

  @override
  String recentlyReadDaysAgo({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
      zero: 'Сегодня',
    );
    return '$_temp0';
  }

  @override
  String get settingsNavBarTitle => 'Панель навигации';

  @override
  String get navBarEditorHint =>
      'Перетащите, чтобы изменить порядок. Не больше 5 вкладок. «Библиотека» видна всегда. Скрытые вкладки открываются из настроек.';

  @override
  String get navBarLibraryNote => 'Видна всегда';

  @override
  String get navBarYouNote =>
      'Если скрыты и «Вы», и «Настройки», настройки открываются с верхней панели библиотеки.';

  @override
  String get settingsSectionHiddenTabs => 'Скрытые вкладки';

  @override
  String get commonHelp => 'Справка';

  @override
  String get commonImport => 'Импорт';

  @override
  String get commonOpenNow => 'Открыть';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonClose => 'Закрыть';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonDelete => 'Удалить';

  @override
  String get commonDownload => 'Скачать';

  @override
  String get commonOpenDictionary => 'Открыть словарь';

  @override
  String get commonManageDictionaries => 'Управление словарями';

  @override
  String get commonClearAll => 'Очистить всё';

  @override
  String get commonClearSearch => 'Очистить поиск';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonRetry => 'Повторить';

  @override
  String get commonOk => 'ОК';

  @override
  String get commonDone => 'Готово';

  @override
  String get commonUndo => 'Отменить';

  @override
  String get commonUnlock => 'Разблокировать';

  @override
  String get commonOpenSettings => 'Открыть настройки';

  @override
  String get commonOpenDownloads => 'Открыть загрузки';

  @override
  String get commonGotIt => 'Понятно';

  @override
  String get settingsInfoTooltip => 'Что это делает?';

  @override
  String get commonNoFilePicker =>
      'На этом устройстве нет средства выбора файлов, поэтому Mekuru не может открывать здесь файлы из памяти.';

  @override
  String get commonPickedFileUnreadable =>
      'Mekuru не удалось прочитать выбранный файл. Выберите его ещё раз или откройте из другого приложения или папки.';

  @override
  String ankidroidAlreadyInDeck({required String deck}) {
    return 'Уже есть в «$deck»';
  }

  @override
  String libraryBatchImportProgress({
    required int current,
    required int total,
  }) {
    return 'Импорт: $current из $total…';
  }

  @override
  String libraryImportedBooks({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировано $count книги',
      many: 'Импортировано $count книг',
      few: 'Импортировано $count книги',
      one: 'Импортирована $count книга',
    );
    return '$_temp0';
  }

  @override
  String libraryImportPartial({required int succeeded, required int total}) {
    return 'Импортировано $succeeded из $total.';
  }

  @override
  String libraryImportFailedFile({
    required String file,
    required String reason,
  }) {
    return 'Не удалось импортировать $file: $reason';
  }

  @override
  String get libraryImportReasonPasswordProtected => 'Файл защищён паролем.';

  @override
  String get libraryImportReasonSolidRar =>
      'Этот файл RAR использует непрерывное (solid) сжатие старой версии RAR, которое Mekuru не поддерживает. Упакуйте страницы в файл CBZ (ZIP) и импортируйте его.';

  @override
  String get libraryImportReasonDamaged =>
      'Файл повреждён или имеет неподходящий формат.';

  @override
  String get libraryImportReasonNoPages =>
      'Страницы или изображения не найдены.';

  @override
  String libraryImportReasonImagesMissing({required String folder}) {
    return 'Изображения страниц не найдены. Поместите их в папку «$folder» рядом с этим файлом.';
  }

  @override
  String get libraryImportReasonInICloud =>
      'Некоторые файлы ещё находятся в iCloud, и скачать их не удалось. В приложении «Файлы» нажмите и удерживайте папку, выберите «Загрузить сейчас», а затем повторите импорт.';

  @override
  String get libraryImportReasonUnsupported =>
      'Этот тип файлов не поддерживается.';

  @override
  String get libraryImportReasonDictionary =>
      'Это словарь, а не книга. Импортируйте его в разделе «Управление словарями».';

  @override
  String get libraryImportReasonBackup =>
      'Это резервная копия Mekuru, а не книга. Восстановите её в разделе «Резервные копии» в настройках.';

  @override
  String get libraryImportReasonUnreadable => 'Не удалось прочитать файл.';

  @override
  String get libraryImportReasonUnknown => 'Что-то пошло не так.';

  @override
  String librarySortTooltip({required String label}) {
    return 'Сортировка: $label';
  }

  @override
  String get libraryEmptyTitle => 'Библиотека ждёт первую книгу';

  @override
  String get libraryEmptySubtitle =>
      'Импортируйте что-нибудь для чтения, установите словарь — и через несколько минут вы сможете сохранять слова.';

  @override
  String get libraryFreeBooksLink => 'Бесплатные книги';

  @override
  String get libraryImportEpub => 'Импорт EPUB';

  @override
  String get libraryImportManga => 'Импорт манги';

  @override
  String get libraryGetDictionaries => 'Скачать словари';

  @override
  String get libraryContinueReading => 'Продолжить чтение';

  @override
  String get libraryRestoreBackup => 'Восстановить из копии';

  @override
  String get librarySupportedMediaTitle => 'Поддерживаемые форматы';

  @override
  String get libraryEpubBooksTitle => 'Книги EPUB';

  @override
  String get libraryEpubBooksDescription =>
      'Поддерживаются обычные файлы .epub. Нажмите кнопку + и выберите «Импорт EPUB», чтобы добавить книгу с устройства.';

  @override
  String get libraryMokuroTitle => 'Манга Mokuro';

  @override
  String get libraryMokuroDescription =>
      'Чтобы импортировать мангу, выберите папку, а затем файл .mokuro или .html. Изображения страниц загружаются из соседней папки с тем же именем.';

  @override
  String get libraryMokuroFormatDescription =>
      'Файл .mokuro создаёт программа mokuro: она распознаёт японский текст на страницах манги с помощью OCR.';

  @override
  String get libraryLearnHowToCreateMokuroFiles => 'Как создать файлы .mokuro';

  @override
  String get librarySortBy => 'Сортировка';

  @override
  String get librarySortDateImported => 'По дате импорта';

  @override
  String get librarySortRecentlyRead => 'Недавно открытые';

  @override
  String get librarySortAlphabetical => 'По алфавиту';

  @override
  String get libraryImportTitle => 'Импорт';

  @override
  String get libraryImportEpubSubtitle => 'Импортировать файл EPUB';

  @override
  String get libraryLargeImportWarnTitle => 'Большая книга';

  @override
  String libraryLargeImportWarnBody({required int sizeMb}) {
    return 'Размер самой большой из выбранных книг — $sizeMb МБ. На этом устройстве мало памяти, поэтому очень большие книги могут не открыться. Всё равно импортировать?';
  }

  @override
  String get libraryLargeImportWarnAction => 'Импортировать';

  @override
  String get libraryFileNameTooLong =>
      'Имя файла слишком длинное, и открыть его не удаётся. Сократите имя и попробуйте ещё раз.';

  @override
  String get libraryImportMangaSubtitle =>
      'Выберите архив с мангой или папку Mokuro';

  @override
  String get libraryImportPdf => 'Импорт PDF';

  @override
  String get libraryImportPdfSubtitle => 'Импортировать файл PDF';

  @override
  String get pdfScannedTitle => 'Похоже, этот PDF — скан';

  @override
  String pdfScannedBody({required String title}) {
    return 'Mekuru не находит текста в «$title»: страницы здесь — картинки, как в скане, поэтому нажимать на слова пока нельзя. Книгу всё равно можно читать постранично.\n\nPDF с настоящим текстом, как у большинства электронных книг, работают сразу. Для сканов есть OCR (функция Pro): он распознаёт текст, и на слова можно будет нажимать.';
  }

  @override
  String libraryImportFromServer({required String serverName}) {
    return 'Скачать с сервера $serverName';
  }

  @override
  String get libraryImportMangaTitle => 'Импорт манги';

  @override
  String get libraryImportMangaDescription =>
      'Что импортировать: архив с мангой (CBZ, CBR, ZIP или RAR) или папку, экспортированную из Mokuro?';

  @override
  String get libraryImportMokuroFolder => 'Папка Mokuro';

  @override
  String get libraryImportMokuroFolderSubtitle =>
      'Выберите папку с файлами .mokuro или .html и папками или архивами с изображениями к ним. Вложенные папки тоже проверяются.';

  @override
  String get libraryWhatIsMokuro => 'Что такое Mokuro?';

  @override
  String get libraryImportCbzArchive => 'Архив с мангой';

  @override
  String get libraryImportCbzArchiveSubtitle =>
      'Импортировать файл .cbz, .cbr, .zip или .rar со страницами манги';

  @override
  String get libraryImportedWithoutOcrMessage =>
      'Импортировано без OCR. Чтобы на страницах появился текст, импортируйте результат внешнего OCR (например, .mokuro).';

  @override
  String get libraryCouldNotOpenMokuroProjectPage =>
      'Не удалось открыть страницу проекта Mokuro.';

  @override
  String get libraryNoMangaManifestFound =>
      'В выбранной папке и вложенных в неё нет файлов .mokuro или .html.';

  @override
  String get librarySelectedFolder => 'Выбранная папка';

  @override
  String libraryMangaFilesFound({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count файла манги',
      many: 'Найдено $count файлов манги',
      few: 'Найдено $count файла манги',
      one: 'Найден $count файл манги',
    );
    return '$_temp0';
  }

  @override
  String get dictionarySearchHint => 'Кандзи, кана или ромадзи';

  @override
  String get dictionaryNoDictionariesTitle => 'Нет импортированных словарей';

  @override
  String get dictionaryNoDictionariesSubtitle =>
      'Установите стартовый набор или импортируйте свои словари Yomitan, чтобы начать поиск.';

  @override
  String get dictionaryRecommendedStarterPack =>
      'Рекомендуемый стартовый набор';

  @override
  String get dictionaryNoEnabledTitle => 'Все словари выключены';

  @override
  String get dictionaryNoEnabledSubtitle =>
      'Чтобы искать слова, включите хотя бы один словарь или установите рекомендуемый стартовый набор.';

  @override
  String get dictionaryEnableDictionaries => 'Включить словари';

  @override
  String get dictionaryStarterPack => 'Стартовый набор';

  @override
  String get dictionaryNoResultsFound => 'Ничего не найдено.';

  @override
  String get dictionarySearchForAWord => 'Найдите слово';

  @override
  String get dictionarySearchForAWordSubtitle =>
      'Можно использовать кандзи, хирагану, катакану или ромадзи';

  @override
  String get dictionaryRecent => 'Недавние';

  @override
  String dictionarySavedWord({required String expression}) {
    return 'Сохранено: «$expression»';
  }

  @override
  String get dictionaryWordAlreadyExistsInVocab =>
      'Слово уже есть в списке слов';

  @override
  String dictionaryCopiedWord({required String expression}) {
    return 'Скопировано: «$expression»';
  }

  @override
  String get dictionaryWordAlreadyExistsInAnki =>
      'Слово уже есть в колоде по умолчанию';

  @override
  String dictionaryAddedToAnki({required String expression}) {
    return '«$expression» добавлено в Anki';
  }

  @override
  String dictionarySentToAnkiMobile({required String expression}) {
    return '«$expression» отправлено в AnkiMobile';
  }

  @override
  String get dictionaryCopyTooltip => 'Копировать';

  @override
  String get dictionaryAlreadyInAnkiTooltip =>
      'Уже есть в колоде Anki по умолчанию. Удерживайте, чтобы всё равно добавить';

  @override
  String get dictionaryCheckingAnkiTooltip =>
      'Проверка колоды Anki по умолчанию';

  @override
  String dictionarySendToAnkiTooltip({required String app}) {
    return 'Отправить в $app';
  }

  @override
  String get dictionaryAlreadyInVocabTooltip => 'Уже в списке слов';

  @override
  String get dictionarySaveToVocabularyTooltip => 'Сохранить слово';

  @override
  String get dictionaryVeryCommon => 'Очень частое';

  @override
  String get dictionaryCommon => 'Частое';

  @override
  String get dictionaryUncommon => 'Нечастое';

  @override
  String get dictionaryRare => 'Редкое';

  @override
  String get dictionaryOnyomiLabel => 'Онъёми: ';

  @override
  String get dictionaryKunyomiLabel => 'Кунъёми: ';

  @override
  String dictionaryKanjiStrokeCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count черты',
      many: '$count черт',
      few: '$count черты',
      one: '$count черта',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryAnimateStrokeOrderTooltip => 'Показать порядок черт';

  @override
  String get vocabularySearchSavedWordsHint => 'Поиск по сохранённым словам';

  @override
  String get vocabularyExportCsvTooltip => 'Экспорт в CSV';

  @override
  String get vocabularyEmptyTitle => 'Сохранённых слов пока нет';

  @override
  String get vocabularyEmptySubtitle =>
      'Сохраняйте слова из словаря или прямо во время чтения — они появятся здесь вместе с контекстом.';

  @override
  String vocabularyNoMatches({required String query}) {
    return 'Ничего не найдено: «$query»';
  }

  @override
  String get vocabularyNoMatchesSubtitle =>
      'Попробуйте само слово, его чтение или часть определения.';

  @override
  String vocabularySelectedCount({required int count}) {
    return 'Выбрано: $count';
  }

  @override
  String get vocabularyDeselectAllTooltip => 'Снять выделение';

  @override
  String get vocabularySelectAllTooltip => 'Выбрать все';

  @override
  String get vocabularyExportSelectedTooltip => 'Экспортировать выбранные';

  @override
  String get vocabularyCsvExported => 'CSV экспортирован';

  @override
  String get vocabularyNoDefinition => 'Нет определения';

  @override
  String get vocabularyContextLabel => 'Контекст:';

  @override
  String vocabularyAddedOn({required String date}) {
    return 'Добавлено: $date';
  }

  @override
  String get vocabularyTabSaved => 'Сохранённые';

  @override
  String get vocabularyTabLookedUp => 'Просмотренные';

  @override
  String get vocabularySearchLookedUpHint => 'Поиск по просмотренным словам';

  @override
  String vocabularyLookedUpTimes({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Просмотрено $count раза',
      many: 'Просмотрено $count раз',
      few: 'Просмотрено $count раза',
      one: 'Просмотрено $count раз',
    );
    return '$_temp0';
  }

  @override
  String get vocabularySortMostLookedUp => 'Самые просматриваемые';

  @override
  String get vocabularyHistoryEmptyTitle => 'Просмотренных слов пока нет';

  @override
  String get vocabularyHistoryEmptySubtitle =>
      'Здесь появятся слова, на которые вы нажимаете во время чтения. Вы сможете найти их снова и сохранить те, которые хотите выучить.';

  @override
  String get vocabularyClearHistory => 'Очистить историю';

  @override
  String get vocabularyClearHistoryBody =>
      'Все просмотренные слова будут удалены из списка. Сохранённые слова останутся.';

  @override
  String vocabularyDeletedWord({required String expression}) {
    return 'Удалено: «$expression»';
  }

  @override
  String ocrPagesProgress({required int completed, required int total}) {
    return '$completed/$total стр.';
  }

  @override
  String ocrEtaSecondsRemaining({required int seconds}) {
    return 'Осталось ~$seconds с';
  }

  @override
  String ocrEtaMinutesRemaining({required int minutes}) {
    return 'Осталось ~$minutes мин';
  }

  @override
  String ocrEtaHoursMinutesRemaining({
    required int hours,
    required int minutes,
  }) {
    return 'Осталось ~$hours ч $minutes мин';
  }

  @override
  String get ocrPaused => 'OCR приостановлен';

  @override
  String get ocrComplete => 'OCR завершён';

  @override
  String get ocrFailed => 'Ошибка OCR';

  @override
  String get ocrTapForDetails => 'Нажмите, чтобы узнать подробности';

  @override
  String get ocrCustomServerRequiredTitle => 'Нужен свой сервер OCR';

  @override
  String get ocrCustomServerRequiredBody =>
      'Удалённый OCR манги теперь работает через ваш собственный сервер. Откройте настройки и укажите адрес сервера OCR и его общий ключ.';

  @override
  String get ocrCustomServerKeyRequiredTitle => 'Нужно настроить свой сервер';

  @override
  String get ocrCustomServerKeyRequiredBody =>
      'Для своего сервера OCR нужен общий ключ. Откройте настройку «Свой сервер OCR» и введите то же значение AUTH_API_KEY, что задано на сервере.';

  @override
  String get proTitle => 'Pro';

  @override
  String get proPurchaseConfirmed => 'Покупка подтверждена!';

  @override
  String get proUnlockOnceTitle => 'Pro — одна покупка навсегда';

  @override
  String get proStatusUnlocked => 'Разблокировано';

  @override
  String get proStatusLocked => 'Заблокировано';

  @override
  String get proUnlockDescription =>
      'Дополнительные возможности для чтения за разовую покупку.';

  @override
  String get proRestorePurchase => 'Восстановить покупку';

  @override
  String get proFeatureAutoCropTitle => 'Автообрезка';

  @override
  String get proFeatureAutoCropDescription =>
      'Обрезает пустые поля страниц манги после разовой настройки для каждой книги.';

  @override
  String get proFeatureHighlightsTitle => 'Выделения в книгах';

  @override
  String get proFeatureHighlightsDescription =>
      'Сохраняйте выделенные фрагменты книг EPUB и возвращайтесь к ним.';

  @override
  String get proFeatureLocalOcrTitle => 'OCR на устройстве';

  @override
  String get proFeatureLocalOcrDescription =>
      'Распознавание текста манги без интернета, прямо на телефоне: модель manga-ocr от kha-white и Comic Text Detector. Это тяжёлая работа: скорость сильно зависит от телефона, а батарея садится быстрее. Проверьте своё устройство перед покупкой.';

  @override
  String get proFeatureLocalOcrDescriptionIos =>
      'Распознавание текста манги без интернета, прямо на устройстве, с помощью технологии Apple. Сканирование продолжается, когда вы выходите из Mekuru, и приостанавливается, если его остановит iOS.';

  @override
  String get proFeatureCustomOcrTitle => 'Свой сервер OCR';

  @override
  String get proFeatureCustomOcrDescription =>
      'Распознавайте мангу удалённо на своём сервере со своим общим ключом.';

  @override
  String get proServerRepo => 'Репозиторий сервера';

  @override
  String get proActiveTitle => 'У вас есть Mekuru Pro';

  @override
  String get proActiveSubtitle =>
      'Покупка активна на этом устройстве. Все функции Pro доступны.';

  @override
  String get proUnlock => 'Купить Pro';

  @override
  String proUnlockWithPrice({required String price}) {
    return 'Купить Pro за $price';
  }

  @override
  String get downloadsTitle => 'Загрузки';

  @override
  String get downloadsRecommendedStarterPackTitle =>
      'Рекомендуемый стартовый набор';

  @override
  String get downloadsRecommendedStarterPackSubtitle =>
      'Установите Jitendex вместе с данными о частоте слов — так быстрее всего начать.';

  @override
  String get downloadsStarterPackJmdict => 'JMdict (английский)';

  @override
  String get downloadsStarterPackWordFrequency => 'Частота слов';

  @override
  String downloadsStarterPackMobileDataBody({required String size}) {
    return 'Размер словарей — около $size. Вы используете мобильный интернет или точку доступа, поэтому загрузка может расходовать трафик вашего тарифа.';
  }

  @override
  String get downloadsInstallStarterPack => 'Установить стартовый набор';

  @override
  String get downloadsSectionDictionaries => 'Словари';

  @override
  String get downloadsSectionAssets => 'Дополнительные данные';

  @override
  String downloadsDownloadingPercent({required int percent}) {
    return 'Загрузка… $percent%';
  }

  @override
  String get downloadsImporting => 'Импорт…';

  @override
  String get downloadsExtractingFiles => 'Распаковка файлов…';

  @override
  String get downloadsJpdbAttribution =>
      'Данные о частоте слов — JPDB (jpdb.io), распространяет Kuuuube.';

  @override
  String get commonListSeparator => ', ';

  @override
  String get downloadsEdrdgAttributionSuffix =>
      ' — Electronic Dictionary Research and Development Group (EDRDG), лицензия CC BY-SA 4.0.';

  @override
  String get downloadsKanjiVgAttributionPrefix =>
      'Данные о порядке черт кандзи: ';

  @override
  String get downloadsKanjiVgAttributionSuffix =>
      ' (Ulrich Apel), лицензия CC BY-SA 3.0.';

  @override
  String get downloadsUniDicAttributionPrefix => 'На основе ';

  @override
  String get downloadsUniDicAttributionSuffix =>
      ' (NINJAL), распространяется по тройной лицензии BSD/GPL/LGPL.';

  @override
  String get downloadsKanjiStrokeOrderTitle => 'Порядок черт кандзи';

  @override
  String downloadsKanjiStrokeOrderDownloaded({required int count}) {
    return 'Загружено файлов с порядком черт: $count';
  }

  @override
  String get downloadsKanjiStrokeOrderDescription =>
      'Скачать данные о порядке черт кандзи из KanjiVG';

  @override
  String downloadsKanjiStrokeOrderMobileDataBody({required String size}) {
    return 'Размер данных о порядке черт — около $size. Вы используете мобильный интернет или точку доступа, поэтому загрузка может расходовать трафик вашего тарифа.';
  }

  @override
  String get downloadsDeleteKanjiDataTooltip => 'Удалить данные о кандзи';

  @override
  String get downloadsDeleteKanjiDataTitle => 'Удаление данных о кандзи';

  @override
  String get downloadsDeleteKanjiDataBody =>
      'Удалить все скачанные файлы с порядком черт кандзи? Их можно будет скачать снова.';

  @override
  String get downloadsWordFrequencyDownloaded => 'Данные о частоте загружены';

  @override
  String get downloadsWordFrequencyDescription =>
      'Скачать данные о частоте слов для упорядочивания результатов поиска';

  @override
  String get downloadsDeleteFrequencyDataTooltip => 'Удалить данные о частоте';

  @override
  String get downloadsDeleteFrequencyDataTitle => 'Удаление данных о частоте';

  @override
  String get downloadsDeleteFrequencyDataBody =>
      'Удалить данные о частоте слов? Результаты поиска больше не будут упорядочены по частоте. Данные можно будет скачать снова.';

  @override
  String get downloadsJmdictDownloaded => 'Японско-английский словарь загружен';

  @override
  String get downloadsJmdictDescription => 'Скачать японско-английский словарь';

  @override
  String get downloadsDeleteJmdictTooltip => 'Удалить JMdict';

  @override
  String get downloadsChooseJmdictVariant => 'Выберите вариант JMdict';

  @override
  String get downloadsJmdictStandardSubtitle => 'Стандартный словарь (~15 МБ)';

  @override
  String get downloadsJmdictExamplesTitle => 'JMdict (английский) с примерами';

  @override
  String get downloadsJmdictExamplesSubtitle =>
      'С примерами предложений (~18 МБ)';

  @override
  String get downloadsDeleteJmdictTitle => 'Удаление JMdict';

  @override
  String get downloadsDeleteJmdictBody =>
      'Удалить JMdict и все его статьи? Словарь можно будет скачать снова.';

  @override
  String get downloadsKanjidicDownloaded => 'Словарь кандзи загружен';

  @override
  String get downloadsKanjidicDescription => 'Скачать словарь кандзи';

  @override
  String get downloadsDeleteKanjidicTooltip => 'Удалить KANJIDIC';

  @override
  String get downloadsDeleteKanjidicTitle => 'Удаление KANJIDIC';

  @override
  String get downloadsDeleteKanjidicBody =>
      'Удалить KANJIDIC и все его статьи? Словарь можно будет скачать снова.';

  @override
  String get downloadsEnhancedFuriganaTitle => 'Улучшенный словарь фуриганы';

  @override
  String get downloadsEnhancedFuriganaInstalled =>
      'Включён. Если изменений не видно, перезапустите приложение.';

  @override
  String get downloadsEnhancedFuriganaUseTitle =>
      'Использовать улучшенный словарь';

  @override
  String get downloadsEnhancedFuriganaUseSubtitle =>
      'Влияет только на точность чтений: фуригана от этого не появляется и не скрывается. Выключите, если слова перестали открываться по нажатию: загруженные файлы сохранятся, и словарь можно снова включить в любой момент. Чтобы применить, перезапустите приложение.';

  @override
  String get downloadsEnhancedFuriganaDescription =>
      'Повышает точность чтений в создаваемой фуригане и при поиске слов (ещё около 10 000 слов). Фуригану не включает и не выключает. Загрузка 45 МБ, на устройстве 250 МБ.';

  @override
  String get downloadsEnhancedFuriganaRemoveTooltip =>
      'Удалить улучшенный словарь';

  @override
  String downloadsEnhancedFuriganaDownloadingPercent({required int percent}) {
    return 'Загрузка улучшенного словаря… $percent%';
  }

  @override
  String get downloadsEnhancedFuriganaExtracting => 'Распаковка…';

  @override
  String get downloadsEnhancedFuriganaConfirmRemoveTitle =>
      'Удалить улучшенный словарь?';

  @override
  String get downloadsEnhancedFuriganaConfirmRemoveBody =>
      'Освободится около 250 МБ. При следующем запуске приложение вернётся к встроенному словарю. Скачать его снова можно на этом экране.';

  @override
  String get commonClear => 'Очистить';

  @override
  String get commonShow => 'Показать';

  @override
  String get commonHide => 'Скрыть';

  @override
  String get commonSubmit => 'Отправить';

  @override
  String get commonLoading => 'Загрузка…';

  @override
  String get commonError => 'Ошибка';

  @override
  String get commonRestore => 'Восстановить';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsSectionGeneral => 'Общие';

  @override
  String get settingsAppLanguageTitle => 'Язык приложения';

  @override
  String settingsAppLanguageSystemValue({required String language}) {
    return 'Как в системе ($language)';
  }

  @override
  String get settingsAppLanguageEnglish => 'English';

  @override
  String get settingsAppLanguageSpanish => 'Español';

  @override
  String get settingsAppLanguageIndonesian => 'Bahasa Indonesia';

  @override
  String get settingsAppLanguageJapanese => '日本語';

  @override
  String get settingsAppLanguageRussian => 'Русский';

  @override
  String get settingsAppLanguageSimplifiedChinese => '简体中文';

  @override
  String get settingsSectionAppearance => 'Оформление';

  @override
  String get settingsSectionDictionary => 'Словарь';

  @override
  String get settingsSectionVocabularyExport => 'Слова и экспорт';

  @override
  String get settingsSectionServerSync => 'Синхронизация с сервером';

  @override
  String get settingsServerSyncTitle => 'Серверы книг';

  @override
  String get settingsServerSyncSubtitle =>
      'Просмотр и синхронизация с Komga или Kavita';

  @override
  String get settingsSectionPro => 'Pro';

  @override
  String get settingsSectionDownloads => 'Загрузки';

  @override
  String get settingsSectionBackupRestore => 'Резервные копии';

  @override
  String get settingsSectionAboutFeedback => 'О приложении и отзывы';

  @override
  String get settingsStartupScreenTitle => 'Начальный экран';

  @override
  String get settingsStartupScreenLastRead => 'Последняя книга';

  @override
  String get settingsThemeTitle => 'Тема';

  @override
  String get settingsThemeLight => 'Светлая';

  @override
  String get settingsThemeDark => 'Тёмная';

  @override
  String get settingsThemeSystemDefault => 'Как в системе';

  @override
  String get settingsColorThemeTitle => 'Цветовая тема';

  @override
  String get settingsPureBlackTitle => 'Чисто чёрный фон в тёмной теме';

  @override
  String get settingsPureBlackSubtitle =>
      'Для экранов AMOLED: чёрный фон в тёмном режиме и на тёмных страницах при чтении';

  @override
  String get settingsLibraryColumnsTitle => 'Столбцы в библиотеке';

  @override
  String get settingsLibraryColumnsAuto => 'Авто';

  @override
  String get settingsColorThemeMekuruRed => 'Красный Mekuru';

  @override
  String get settingsColorThemeIndigo => 'Индиго';

  @override
  String get settingsColorThemeTeal => 'Бирюзовый';

  @override
  String get settingsColorThemeDeepPurple => 'Тёмно-фиолетовый';

  @override
  String get settingsColorThemeBlue => 'Синий';

  @override
  String get settingsColorThemeGreen => 'Зелёный';

  @override
  String get settingsColorThemeOrange => 'Оранжевый';

  @override
  String get settingsColorThemePink => 'Розовый';

  @override
  String get settingsColorThemeBlueGrey => 'Серо-синий';

  @override
  String get settingsFontSizeTitle => 'Размер шрифта';

  @override
  String settingsPointsValue({required int points}) {
    return '$points пт';
  }

  @override
  String get settingsColorModeTitle => 'Цветовой режим';

  @override
  String get settingsColorModeNormal => 'Обычный';

  @override
  String get settingsColorModeSepia => 'Сепия';

  @override
  String get settingsColorModeDark => 'Тёмный';

  @override
  String get settingsFontFamilyTitle => 'Шрифт';

  @override
  String get settingsFontFamilyBook => 'Как в книге';

  @override
  String get settingsFontFamilyMincho => 'Минтё';

  @override
  String get settingsFontFamilyGothic => 'Готик';

  @override
  String get settingsFontAdd => 'Добавить шрифт…';

  @override
  String get settingsFontAddNotAFont => 'Этот файл — не шрифт.';

  @override
  String get settingsFontAddCollection =>
      'Коллекции шрифтов (.ttc) не поддерживаются. Выберите файл .ttf или .otf.';

  @override
  String get settingsFontAddTooLarge =>
      'Этот шрифт слишком большой (больше 29,99 МБ).';

  @override
  String get settingsFontAddFailed => 'Не удалось добавить шрифт.';

  @override
  String get settingsFontRemoveTooltip => 'Удалить шрифт';

  @override
  String get settingsFontRemoveTitle => 'Удалить шрифт?';

  @override
  String settingsFontRemoveBody({required String name}) {
    return 'Шрифт «$name» будет удалён из Mekuru. Исходный файл останется на месте.';
  }

  @override
  String get settingsSepiaIntensityTitle => 'Насыщенность сепии';

  @override
  String get settingsKeepScreenOnTitle => 'Не выключать экран';

  @override
  String get settingsKeepScreenOnSubtitle => 'Экран не гаснет во время чтения';

  @override
  String settingsHorizontalMarginValue({required int pixels}) {
    return 'Поля по горизонтали: $pixels px';
  }

  @override
  String settingsVerticalMarginValue({required int pixels}) {
    return 'Поля по вертикали: $pixels px';
  }

  @override
  String get settingsLineSpacingTitle => 'Межстрочный интервал';

  @override
  String get settingsLetterSpacingTitle => 'Межбуквенный интервал';

  @override
  String get settingsSpacingBook => 'Как в книге';

  @override
  String settingsLineSpacingValue({required double value}) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String valueString = valueNumberFormat.format(value);

    return '$valueString';
  }

  @override
  String settingsLetterSpacingValue({required int percent}) {
    return '+$percent%';
  }

  @override
  String get settingsSwipeSensitivityTitle => 'Чувствительность смахивания';

  @override
  String settingsPercentValue({required int percent}) {
    return '$percent%';
  }

  @override
  String get settingsSwipeSensitivityHint =>
      'Меньше значение — короче движение пальца';

  @override
  String get settingsManageDictionariesSubtitle =>
      'Импорт, порядок, включение и выключение';

  @override
  String get settingsLookupFontSizeTitle => 'Размер шрифта в словаре';

  @override
  String get settingsFilterRomanLetterEntriesTitle =>
      'Скрывать английские заголовки';

  @override
  String get settingsFilterRomanLetterEntriesSubtitle =>
      'По запросу «dog» показывать 犬, а не английское слово «dog»';

  @override
  String get settingsAutoFocusSearchTitle => 'Сразу открывать поиск';

  @override
  String get settingsAutoFocusSearchSubtitle =>
      'Показывать клавиатуру при переходе на вкладку «Словарь»';

  @override
  String settingsAnkiDroidIntegrationTitle({required String app}) {
    return 'Интеграция с $app';
  }

  @override
  String get settingsAnkiDroidIntegrationSubtitle =>
      'Тип записи, колода и соответствие полей';

  @override
  String get settingsProUnavailableSubtitle =>
      'Сервисы Pro временно недоступны.';

  @override
  String get settingsProSubtitle =>
      'Автообрезка, выделения в книгах и OCR манги';

  @override
  String get settingsWhiteThresholdTitle => 'Порог белого';

  @override
  String settingsWhiteThresholdSubtitle({required int threshold}) {
    return '$threshold (чем меньше значение, тем больше почти белых помех игнорируется)';
  }

  @override
  String get settingsCustomOcrServerTitle => 'Свой сервер OCR';

  @override
  String get settingsCustomOcrServerNotConfigured =>
      'Не настроен. Укажите адрес своего сервера и общий ключ.';

  @override
  String settingsCustomOcrServerConfigured({required String url}) {
    return '$url\nУкажите тот же общий ключ, что задан на сервере.';
  }

  @override
  String get settingsCustomOcrServerUrlLabel => 'Адрес сервера';

  @override
  String get settingsCustomOcrServerUrlHint => 'http://192.168.1.100:8000';

  @override
  String get settingsCustomOcrServerLearnHow => 'Как запустить свой сервер';

  @override
  String get settingsCustomOcrServerTestAction => 'Проверить соединение';

  @override
  String get settingsCustomOcrServerTesting => 'Проверка соединения…';

  @override
  String settingsCustomOcrServerHealthy({required String status}) {
    return 'Соединение установлено. Ответ /health: $status.';
  }

  @override
  String get settingsCustomOcrServerKeyLabel => 'Общий ключ';

  @override
  String get settingsCustomOcrServerKeyHint => 'Обязательный AUTH_API_KEY';

  @override
  String get settingsCustomOcrServerDescription =>
      'Введите тот же общий ключ AUTH_API_KEY, что использует ваш сервер OCR. Mekuru отправляет его как Authorization: Bearer <key> в запросах удалённого OCR манги.';

  @override
  String get settingsCustomOcrServerUrlRequired => 'Введите адрес сервера.';

  @override
  String get settingsCustomOcrServerUrlInvalid =>
      'Введите полный адрес сервера, начиная с http:// или https://.';

  @override
  String get settingsCustomOcrServerUrlSpacesOrSymbols =>
      'Уберите из адреса сервера пробелы и символы вроде < >.';

  @override
  String get settingsCustomOcrServerAllowSelfSigned =>
      'Принимать самоподписанный сертификат';

  @override
  String get settingsCustomOcrServerAllowSelfSignedSubtitle =>
      'Для сервера https:// с собственным сертификатом. Mekuru будет принимать любой сертификат этого сервера.';

  @override
  String get settingsCustomOcrServerKeyRequired =>
      'Для своего сервера нужен общий ключ.';

  @override
  String get settingsDownloadsSubtitle => 'Словари, данные о кандзи и другое';

  @override
  String get settingsBackupRestoreTitle => 'Резервные копии';

  @override
  String get settingsBackupRestoreSubtitle =>
      'Сохранение и восстановление данных';

  @override
  String get settingsSendFeedbackSubtitle =>
      'Сообщить об ошибке или предложить функцию';

  @override
  String get settingsFeedbackThanks => 'Спасибо за отзыв!';

  @override
  String get settingsFeedbackFailed =>
      'Не удалось отправить отзыв. Попробуйте ещё раз.';

  @override
  String get settingsRateMekuruTitle => 'Оценить Mekuru';

  @override
  String get settingsRateMekuruSubtitle => 'Нравится Mekuru? Оставьте отзыв';

  @override
  String get settingsDocumentationTitle => 'Документация';

  @override
  String get settingsDocumentationSubtitle => 'Руководства и инструкции';

  @override
  String get settingsAboutMekuruTitle => 'О Mekuru';

  @override
  String get settingsAboutMekuruSubtitle => 'Версия, лицензии и другое';

  @override
  String get feedbackTitle => 'Отправить отзыв';

  @override
  String get feedbackNameLabel => 'Имя';

  @override
  String get feedbackNameHint => 'Ваше имя';

  @override
  String get feedbackEmailLabel => 'Эл. почта';

  @override
  String get feedbackEmailHint => 'your@email.com';

  @override
  String get feedbackMessageLabel => 'Сообщение';

  @override
  String get feedbackRequired => '(обязательно)';

  @override
  String get feedbackMessageHint =>
      'Опишите ошибку или функцию, которой вам не хватает…';

  @override
  String get feedbackMessageRequiredError => 'Введите сообщение';

  @override
  String get backupTitle => 'Резервные копии';

  @override
  String get backupSectionBackup => 'Копия данных чтения';

  @override
  String get backupCreateNowTitle => 'Создать копию данных чтения';

  @override
  String get backupCreateNowSubtitle =>
      'Сохраняет настройки, прогресс чтения, закладки, выделения, слова и статистику в небольшой файл .mekuru. Книги, манга и словари в него не входят.';

  @override
  String get backupExportTitle => 'Экспорт копии данных чтения (.mekuru)';

  @override
  String get backupExportSubtitle =>
      'Сохранить последнюю копию данных чтения в выбранный вами файл.';

  @override
  String get backupScopeNoteTitle => 'Два вида резервных копий';

  @override
  String get backupScopeNoteBody =>
      'Копия данных чтения (.mekuru): небольшой файл с настройками, порядком словарей, закладками, выделениями, словами и статистикой чтения. При импорте данные добавляются к тому, что уже есть в Mekuru. Полная копия (.zip): всё сразу, включая книги, мангу и словари. При восстановлении она заменяет все данные Mekuru на этом устройстве.';

  @override
  String get backupScopeNoteRestore =>
      'После импорта данных чтения снова импортируйте те же книги EPUB или мангу, и их история вернётся. История времени чтения восстанавливается, только если на этом устройстве её ещё нет; статистика слов объединяется. Настройки совпадающих словарей можно применить позже в разделе «Управление словарями».';

  @override
  String get backupAutoBackupIntervalTitle => 'Как часто создавать копии';

  @override
  String get backupIntervalOff => 'Выкл.';

  @override
  String get backupIntervalDaily => 'Ежедневно';

  @override
  String get backupIntervalWeekly => 'Еженедельно';

  @override
  String get backupImportFileTitle => 'Импорт данных чтения (.mekuru)';

  @override
  String get backupImportFileSubtitle =>
      'Добавляет в Mekuru настройки, прогресс, закладки, выделения и слова из файла .mekuru. Снова импортируйте те же книги EPUB или мангу, чтобы вернуть их историю.';

  @override
  String get backupSectionHistory => 'История копий данных чтения';

  @override
  String get backupNoBackupsYet => 'Копий данных чтения пока нет';

  @override
  String get backupCreatedSuccess => 'Копия данных чтения создана';

  @override
  String get backupNoBackupsToExport =>
      'Нет копий данных чтения для экспорта. Сначала создайте копию.';

  @override
  String get backupExportedSuccess => 'Копия данных чтения экспортирована';

  @override
  String get backupInvalidFile =>
      'Выберите файл копии данных чтения (.mekuru).';

  @override
  String backupBooksUpdatedFromBackup({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count книги обновлено из копии',
      many: '$count книг обновлено из копии',
      few: '$count книги обновлены из копии',
      one: '$count книга обновлена из копии',
    );
    return '$_temp0';
  }

  @override
  String get backupConflictDialogTitle => 'Конфликтующие книги';

  @override
  String get backupConflictDialogBody =>
      'У этих книг уже есть данные чтения. Выберите, какие заменить данными из копии:';

  @override
  String backupConflictInBackup({required String progress}) {
    return 'В копии: $progress';
  }

  @override
  String backupConflictOnDevice({required String progress}) {
    return 'На этом устройстве: $progress';
  }

  @override
  String get backupConflictSkipAll => 'Пропустить все';

  @override
  String backupConflictOverwriteSelected({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Заменить $count',
      many: 'Заменить $count',
      few: 'Заменить $count',
      one: 'Заменить $count',
    );
    return '$_temp0';
  }

  @override
  String get backupBookTypeEpub => 'EPUB';

  @override
  String get backupBookTypeManga => 'Манга';

  @override
  String get backupRestoreSummarySettingsRestored => 'Настройки восстановлены';

  @override
  String get backupRestoreSummarySettingsPartial =>
      'Часть настроек восстановить не удалось';

  @override
  String backupRestoreSummaryWords({required int added, required int skipped}) {
    return 'Слов добавлено: $added, пропущено: $skipped';
  }

  @override
  String backupRestoreSummaryBooksRestored({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Восстановлено $count книги',
      many: 'Восстановлено $count книг',
      few: 'Восстановлено $count книги',
      one: 'Восстановлена $count книга',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreSummaryBooksPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count книги ждут повторного импорта тех же файлов EPUB или манги',
      many: '$count книг ждут повторного импорта тех же файлов EPUB или манги',
      few: '$count книги ждут повторного импорта тех же файлов EPUB или манги',
      one: '$count книга ждёт повторного импорта того же файла EPUB или манги',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreComplete => 'Восстановление завершено';

  @override
  String get backupRestoreDialogTitle => 'Импортировать данные чтения?';

  @override
  String backupRestoreDialogBody({required String fileName}) {
    return 'Настройки и данные чтения из $fileName — закладки, выделения, списки слов и прогресс — будут добавлены в Mekuru. Файлы книг, манги и словарей не восстанавливаются. После импорта снова импортируйте те же книги EPUB или мангу, чтобы вернуть их историю. История времени чтения восстанавливается, только если на этом устройстве её ещё нет; статистика слов объединяется. Текущие настройки будут заменены.';
  }

  @override
  String get backupQueueDictionaryPreferencesTitle =>
      'Отложить настройки словарей из этой копии';

  @override
  String get backupQueueDictionaryPreferencesBody =>
      'Порядок и включение совпадающих словарей можно применить позже в разделе «Управление словарями».';

  @override
  String backupRestoreSummaryDictionaryPreferencesQueued({
    required int matching,
    required int missing,
  }) {
    return 'Настройки словарей отложены: готовы к применению — $matching, отсутствуют и будут пропущены — $missing';
  }

  @override
  String get backupRestoreSummaryDictionaryPreferencesSkipped =>
      'Настройки словарей не отложены';

  @override
  String get backupDeleteDialogTitle => 'Удалить копию?';

  @override
  String backupDeleteDialogBody({required String fileName}) {
    return 'Удалить $fileName? Это действие нельзя отменить.';
  }

  @override
  String get backupHistoryTypeAuto => 'Автоматическая копия';

  @override
  String get backupHistoryTypeManual => 'Копия, созданная вручную';

  @override
  String get readerDismiss => 'Закрыть';

  @override
  String get readerLoadTimeout =>
      'Книга загружается слишком долго. Нажмите «Повторить».';

  @override
  String get readerStorageFullPlaceNotSaved =>
      'На устройстве закончилось место, поэтому Mekuru не может запомнить, где вы остановились в этой книге. Освободите немного места.';

  @override
  String get readerUserFontFailed =>
      'Не удалось загрузить этот шрифт, показан шрифт книги.';

  @override
  String get readerVerticalTextNonNativeWarning =>
      'Эта книга не рассчитана на вертикальный текст. Возможны ошибки отображения.';

  @override
  String get readerHorizontalTextNonNativeWarning =>
      'Эта книга рассчитана на вертикальный текст. В горизонтальном режиме возможны ошибки отображения.';

  @override
  String get readerBookmarkRemoved => 'Закладка удалена';

  @override
  String get readerDictionaryLoading =>
      'Словарь ещё загружается — попробуйте через пару секунд.';

  @override
  String get readerDictionaryUnavailable =>
      'Не удалось загрузить словарь. Перезапустите приложение и попробуйте ещё раз.';

  @override
  String get readerPageBookmarked => 'Страница добавлена в закладки';

  @override
  String get readerTableOfContents => 'Оглавление';

  @override
  String get readerRemoveBookmarkTooltip => 'Удалить закладку';

  @override
  String get readerBookmarkPageTooltip => 'Добавить закладку';

  @override
  String get readerViewBookmarksTooltip => 'Показать закладки';

  @override
  String get readerHighlightsTooltip => 'Выделения';

  @override
  String get readerQuickSettings => 'Быстрые настройки';

  @override
  String get readerBrightnessFollowSystem => 'Яркость как в системе';

  @override
  String get readerBrightnessTitle => 'Яркость';

  @override
  String get readerSettingsSectionDisplay => 'Отображение';

  @override
  String get readerSettingsSectionBehavior => 'Поведение';

  @override
  String get readerFuriganaTitle => 'Фуригана';

  @override
  String get readerFuriganaOff => 'Выкл.';

  @override
  String get readerFuriganaBook => 'Как в книге';

  @override
  String get readerFuriganaAllKanji => 'Все кандзи';

  @override
  String get readerFuriganaAboveLevel => 'JLPT';

  @override
  String get readerFuriganaJlptLevelTitle => 'Фуригана для кандзи выше уровня';

  @override
  String get readerSmallKanaFuriganaTitle => 'Маленькая кана в фуригане';

  @override
  String get readerSmallKanaFuriganaSubtitle => 'Показывать いっしょ, а не いつしよ';

  @override
  String get readerSmallKanaFuriganaInfo =>
      'В некоторых старых книгах фуригана набрана каной обычного размера, и 一緒 читается как いつしよ. С этой настройкой Mekuru показывает いっしょ, если так же читает это слово сам. Файл книги не меняется.';

  @override
  String get readerAllSettingsTooltip => 'Все настройки';

  @override
  String get mangaSettingsSectionReading => 'Чтение';

  @override
  String get mangaSettingsSectionImage => 'Изображение';

  @override
  String get mangaSettingsSectionLookup => 'Поиск слов';

  @override
  String get mangaViewModeTitle => 'Вид страниц';

  @override
  String get readerAnimationsTitle => 'Анимация';

  @override
  String get readerAnimationsSubtitle =>
      'Выключите для экранов на электронных чернилах';

  @override
  String get settingsReadingTitle => 'Настройки чтения';

  @override
  String get settingsSectionReading => 'Чтение';

  @override
  String get settingsReadingSubtitle =>
      'Размер текста, цвета, поля и настройки манги';

  @override
  String get settingsReadingSectionShared => 'Все книги';

  @override
  String get settingsReadingSectionEpub => 'EPUB';

  @override
  String get settingsReadingSectionManga => 'Манга';

  @override
  String get settingsReadingEpubSubtitle =>
      'Текст, страница, фуригана и управление';

  @override
  String get settingsReadingMangaSubtitle =>
      'Вид страниц, фон и перелистывание';

  @override
  String get settingsReadingLookupTitle => 'Окно словаря';

  @override
  String get settingsReadingLookupSubtitle => 'Размер текста и прозрачность';

  @override
  String get settingsReadingBothTitle => 'Для EPUB и манги';

  @override
  String get settingsReadingBothSubtitle =>
      'Экран, анимация и кнопки громкости';

  @override
  String get settingsReadingBothSubtitleIos => 'Экран и анимация';

  @override
  String get settingsReadingHeaderText => 'Текст';

  @override
  String get settingsReadingHeaderPage => 'Страница';

  @override
  String get settingsReadingHeaderControls => 'Управление';

  @override
  String get settingsReadingHeaderDefaults => 'По умолчанию';

  @override
  String get settingsReadingMangaDefaultsHint =>
      'Если выбрать другой вариант во время чтения, он сохранится только для этой манги.';

  @override
  String get readerVerticalTextTitle => 'Вертикальный текст';

  @override
  String get readerSplitVerticalTextTitle => 'Делить вертикальный текст';

  @override
  String get readerSplitVerticalTextSubtitle =>
      'Два блока текста друг над другом на странице';

  @override
  String get readerTwoPageTitle => 'Две страницы на широких экранах';

  @override
  String get readerScrollViewTitle => 'Прокрутка';

  @override
  String get readerScrollViewSubtitle =>
      'Прокручивать главу целиком, а не листать страницы';

  @override
  String get readerThisBook => 'Эта книга';

  @override
  String get readerReadingDirectionTitle => 'Направление чтения';

  @override
  String get readerReadingDirectionRtl => 'Справа налево';

  @override
  String get readerReadingDirectionLtr => 'Слева направо';

  @override
  String get readerDisableLinksTitle => 'Отключить ссылки';

  @override
  String get readerDisableLinksSubtitle =>
      'Нажатие на текст ссылки ищет слово, а не переходит по ссылке';

  @override
  String get readerHighlightSelectionTooltip => 'Выделить фрагмент';

  @override
  String get commonCopy => 'Копировать';

  @override
  String get commonContinue => 'Продолжить';

  @override
  String get commonNotSelected => 'Не выбрано';

  @override
  String get commonUnknown => 'Неизвестно';

  @override
  String get commonRename => 'Переименовать';

  @override
  String get commonTitleLabel => 'Название';

  @override
  String get libraryBookmarksTitle => 'Закладки';

  @override
  String get libraryChangeCoverAction => 'Сменить обложку';

  @override
  String get libraryExportFuriganaTitle => 'Экспорт в EPUB';

  @override
  String get libraryExportFuriganaDialogTitle =>
      'Фуригана в экспортируемой книге';

  @override
  String get libraryExportFuriganaMatchBook => 'Как в издании';

  @override
  String get libraryExportFuriganaAboveLevel => 'Кандзи выше уровня JLPT';

  @override
  String get libraryExportFuriganaNone => 'Без фуриганы (убрать имеющуюся)';

  @override
  String get libraryExportFuriganaAction => 'Экспортировать';

  @override
  String get libraryExportFuriganaProgress => 'Подготовка EPUB…';

  @override
  String get libraryExportFuriganaDone => 'EPUB экспортирован';

  @override
  String get libraryExportFuriganaUnavailable =>
      'Фуригана сейчас недоступна — попробуйте чуть позже';

  @override
  String get libraryConvertToMangaTitle => 'Преобразовать в мангу';

  @override
  String get libraryConvertToMangaSubtitle =>
      'Для манги в EPUB, где каждая страница — изображение';

  @override
  String get libraryConvertToMangaConfirmTitle => 'Преобразовать в мангу?';

  @override
  String get libraryConvertToMangaConfirmBody =>
      'Книга будет открываться в режиме манги, но искать слова нажатием не получится, пока страницы не пройдут OCR. Запустите OCR из меню книги через свой сервер (Mekuru Pro) или экспортируйте книгу в CBZ и обработайте её в mokuro. Копия EPUB в приложении будет удалена, а позиция чтения — сброшена. Чтобы вернуть всё как было, импортируйте исходный файл снова.';

  @override
  String get libraryConvertToMangaAction => 'Преобразовать';

  @override
  String get libraryConvertToMangaProgress => 'Преобразование…';

  @override
  String get libraryConvertToMangaDone => 'Преобразовано в мангу';

  @override
  String get libraryConvertToMangaNotEligible =>
      'Этот EPUB не похож на мангу: его страницы — не отдельные изображения';

  @override
  String get libraryExportCbzTitle => 'Экспорт в CBZ';

  @override
  String get libraryExportCbzSubtitle =>
      'Поделиться страницами в виде архива комиксов';

  @override
  String get libraryExportCbzProgress => 'Подготовка CBZ…';

  @override
  String get libraryExportCbzDone => 'CBZ экспортирован';

  @override
  String get libraryExportCbzEmpty => 'Нет страниц для экспорта';

  @override
  String get libraryExportCbzSafUnsupported =>
      'Изображения этой книги хранятся вне приложения, поэтому экспортировать её нельзя';

  @override
  String get libraryFolderEmpty =>
      'Здесь пока нет книг. Нажмите и удерживайте книгу в библиотеке, затем выберите «Добавить в коллекцию».';

  @override
  String get librarySelectTooltip => 'Выбрать';

  @override
  String librarySelectedCount({required int count}) {
    return 'Выбрано: $count';
  }

  @override
  String get librarySelectAllTooltip => 'Выбрать все';

  @override
  String get libraryDeselectAllTooltip => 'Снять выделение';

  @override
  String get libraryRemoveFromFolderAction => 'Убрать из этой папки';

  @override
  String get commonAdd => 'Добавить';

  @override
  String get libraryAddToCollectionAction => 'Добавить в коллекцию';

  @override
  String get libraryAddToFavorites => 'Добавить в избранное';

  @override
  String get libraryRemoveFromFavorites => 'Убрать из избранного';

  @override
  String get libraryFavoriteBadge => 'В избранном';

  @override
  String get libraryNewCollectionAction => 'Новая коллекция';

  @override
  String get libraryCollectionNameLabel => 'Название';

  @override
  String get libraryRenameCollectionTitle => 'Переименовать коллекцию';

  @override
  String get libraryDeleteCollectionConfirmTitle => 'Удалить коллекцию?';

  @override
  String libraryDeleteCollectionConfirmBody({required String name}) {
    return 'Коллекция «$name» будет удалена. Книги останутся в библиотеке.';
  }

  @override
  String libraryRemoveFromFolderConfirmTitle({required int count}) {
    return 'Убрать выбранные книги ($count) из этой папки?';
  }

  @override
  String get libraryRemoveFromFolderConfirmBody =>
      'Книги останутся в библиотеке.';

  @override
  String get commonRemove => 'Убрать';

  @override
  String get libraryRenameBookTitle => 'Переименовать книгу';

  @override
  String get libraryDeleteBookTitle => 'Удаление книги';

  @override
  String libraryDeleteBookBody({required String title}) {
    return 'Удалить «$title» из библиотеки?';
  }

  @override
  String get dictionaryManagerTitle => 'Управление словарями';

  @override
  String get dictionaryManagerImportTooltip => 'Импортировать словарь';

  @override
  String get dictionaryManagerEmptySubtitle =>
      'Нажмите +, чтобы импортировать словарь Yomitan (.zip)\nили коллекцию (.json)';

  @override
  String get dictionaryManagerBrowseDownloads => 'Открыть загрузки';

  @override
  String get dictionaryManagerBrowseDownloadsCaption =>
      'Скачать словари и другие данные';

  @override
  String dictionaryManagerImportedOn({required String date}) {
    return 'Импортирован $date';
  }

  @override
  String get dictionaryManagerSupportedFormatsTitle => 'Поддерживаемые форматы';

  @override
  String get dictionaryManagerSupportedFormatsYomitan =>
      'Словарь Yomitan (.zip)\nПодойдёт любой словарь, который можно импортировать в Yomitan. Это файлы .zip с файлами JSON внутри (term bank).';

  @override
  String get dictionaryManagerSupportedFormatsCollection =>
      'Коллекция Yomitan (.json)\nЭкспорт базы данных Dexie с несколькими словарями в одном файле. Его можно создать в настройках Yomitan, в разделе Backup.';

  @override
  String get dictionaryManagerOrderTitle => 'Порядок словарей';

  @override
  String get dictionaryManagerOrderBody =>
      'Перетаскивайте словари за значок слева, чтобы изменить порядок. В том же порядке показываются определения, когда вы нажимаете на слово во время чтения.';

  @override
  String get dictionaryManagerPendingBackupTitle =>
      'Настройки словарей из копии готовы';

  @override
  String get dictionaryManagerPendingBackupBody =>
      'Применить порядок и включение словарей из восстановленной копии. Отсутствующие словари будут пропущены.';

  @override
  String dictionaryManagerPendingBackupMatching({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Установлено $count совпадающих словаря',
      many: 'Установлено $count совпадающих словарей',
      few: 'Установлено $count совпадающих словаря',
      one: 'Установлен $count совпадающий словарь',
      zero: 'Нет установленных совпадающих словарей',
    );
    return '$_temp0';
  }

  @override
  String dictionaryManagerPendingBackupMissing({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count словаря отсутствуют и будут пропущены',
      many: '$count словарей отсутствуют и будут пропущены',
      few: '$count словаря отсутствуют и будут пропущены',
      one: '$count словарь отсутствует и будет пропущен',
      zero: 'Все словари на месте',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryManagerPendingBackupNoMatches =>
      'Чтобы применить настройки из копии, установите хотя бы один совпадающий словарь.';

  @override
  String get dictionaryManagerPendingBackupApplyButton =>
      'Применить настройки из копии';

  @override
  String get dictionaryManagerPendingBackupWarningTitle =>
      'Заменить текущие настройки словарей?';

  @override
  String get dictionaryManagerPendingBackupWarningBody =>
      'Порядок и включение совпадающих словарей будут заменены. Отсутствующие словари будут пропущены.';

  @override
  String dictionaryManagerPendingBackupApplied({
    required int applied,
    required int missing,
  }) {
    return 'Настройки из копии применены (словарей: $applied). Пропущено отсутствующих словарей: $missing.';
  }

  @override
  String get dictionaryManagerEnablingTitle => 'Включение и выключение';

  @override
  String get dictionaryManagerEnablingBody =>
      'Включайте и выключайте словари переключателем. В выключенных словарях слова не ищутся.';

  @override
  String get dictionaryManagerFindingTitle => 'Где найти словари';

  @override
  String get dictionaryManagerFindingPrefix =>
      'Подходящие словари можно найти на ';

  @override
  String get dictionaryManagerDeleteTitle => 'Удаление словаря';

  @override
  String dictionaryManagerDeleteBody({required String name}) {
    return 'Удалить «$name» и все его статьи?\nЭто действие нельзя отменить.';
  }

  @override
  String get ankidroidDataSourceExpression => 'Слово';

  @override
  String get ankidroidDataSourceReading => 'Чтение';

  @override
  String get ankidroidDataSourceFurigana => 'Фуригана (формат Anki)';

  @override
  String get ankidroidDataSourceGlossary => 'Определение / значение';

  @override
  String get ankidroidDataSourceSentenceContext => 'Предложение (контекст)';

  @override
  String get ankidroidDataSourceFrequency => 'Ранг по частоте';

  @override
  String get ankidroidDataSourceDictionaryName => 'Название словаря';

  @override
  String get ankidroidDataSourcePitchAccent => 'Тоновое ударение';

  @override
  String get ankidroidDataSourceEmpty => '(Пусто)';

  @override
  String get ankidroidPermissionNotGrantedLong =>
      'Нет разрешения на доступ к AnkiDroid. Убедитесь, что AnkiDroid установлен, и попробуйте ещё раз.';

  @override
  String get ankidroidCouldNotConnectLong =>
      'Не удалось подключиться к AnkiDroid. Убедитесь, что AnkiDroid установлен и запущен.';

  @override
  String get ankidroidPermissionNotGrantedShort =>
      'Нет разрешения на доступ к AnkiDroid.';

  @override
  String ankidroidCouldNotConnectShort({required String app}) {
    return 'Не удалось подключиться к $app.';
  }

  @override
  String ankidroidFailedToAddNote({required String app}) {
    return 'Не удалось добавить запись. Убедитесь, что $app работает, а выбранные тип записи и колода ещё существуют.';
  }

  @override
  String get ankidroidSettingsNoteTypeSection => 'Тип записи';

  @override
  String get ankidroidSettingsNoteTypeTitle => 'Тип записи Anki';

  @override
  String get ankidroidSettingsDefaultDeckSection => 'Колода по умолчанию';

  @override
  String get ankidroidSettingsTargetDeckTitle => 'Колода для карточек';

  @override
  String get ankidroidSettingsFieldMappingSection => 'Соответствие полей';

  @override
  String get ankidroidSettingsFieldMappingHelp =>
      'Это поля вашего типа записи Anki. Нажмите на поле, чтобы выбрать, чем Mekuru его заполнит.';

  @override
  String get ankidroidSettingsDefaultTagsSection => 'Метки по умолчанию';

  @override
  String get ankidroidSettingsDefaultTagsHelp =>
      'Метки через запятую, которые добавляются к каждой экспортированной записи.';

  @override
  String get ankidroidTagsHint => 'mekuru, japanese';

  @override
  String get ankidroidSettingsSelectNoteType => 'Выберите тип записи';

  @override
  String get ankidroidSettingsSelectDeck => 'Выберите колоду';

  @override
  String ankidroidSettingsMapFieldTo({required String ankiFieldName}) {
    return 'Чем заполнить «$ankiFieldName»:';
  }

  @override
  String ankidroidSettingsMapPreviewLookedUp({required String word}) {
    return 'В примерах показано слово «$word», которое вы искали.';
  }

  @override
  String ankidroidSettingsMapPreviewExample({required String word}) {
    return 'В примерах показано слово «$word».';
  }

  @override
  String ankidroidCardSettingsTooltip({required String app}) {
    return 'Настройки $app в Mekuru';
  }

  @override
  String get ankidroidCardDeckTitle => 'Колода';

  @override
  String get ankidroidCardTagsTitle => 'Метки';

  @override
  String get ankidroidCardAddToAnki => 'Добавить в Anki';

  @override
  String ankidroidNoteTypeMissing({required String app}) {
    return 'Выбранного типа записи больше нет в Anki. Выберите другой в настройках $app в Mekuru.';
  }

  @override
  String ankidroidStaleMappingBanner({required String fields}) {
    return 'Некоторых сопоставленных полей больше нет в Anki: $fields. Нажмите, чтобы исправить соответствие полей.';
  }

  @override
  String ankidroidMissingInAnki({required String name}) {
    return '$name — больше нет в Anki';
  }

  @override
  String ankidroidStaleFieldSubtitle({required String source}) {
    return 'Больше нет в Anki — было сопоставлено с «$source»';
  }

  @override
  String ankidroidReassignFieldTo({required String source}) {
    return 'Перенести «$source» в поле:';
  }

  @override
  String get mangaReaderSettingsTitle => 'Настройки чтения';

  @override
  String get mangaViewModeSingle => 'Страница';

  @override
  String get mangaViewModeSpread => 'Разворот';

  @override
  String get mangaViewModeScroll => 'Прокрутка';

  @override
  String get mangaAutoCropSubtitle => 'Убирать пустые поля';

  @override
  String get mangaAutoCropInfo =>
      'Обрезает белые поля вокруг страниц, чтобы рисунок занимал больше места на экране. Файлы изображений не меняются.\n\nЕсли обрезается слишком много или слишком мало, измените «Порог белого» в разделе «Настройки» › «Настройки чтения» › «Манга», а затем нажмите «Повторить автообрезку».';

  @override
  String get mangaAutoCropRerunTitle => 'Повторить автообрезку';

  @override
  String get mangaAutoCropRerunSubtitle =>
      'Заново проверить все страницы этой книги';

  @override
  String get mangaTransparentLookupTitle => 'Прозрачное окно словаря';

  @override
  String get mangaTransparentLookupSubtitle =>
      'Сквозь окно словаря видна страница';

  @override
  String get mangaPageTurnEdgeZoneTitle => 'Зона листания у края';

  @override
  String get mangaPageTurnEdgeZoneSubtitle =>
      'Какая часть экрана у каждого края отведена для перелистывания.';

  @override
  String get mangaDebugWordOverlayTitle => 'Отладка: границы слов';

  @override
  String get mangaDebugWordOverlaySubtitle => 'Показывать рамки вокруг слов';

  @override
  String get mangaAutoCropComputeTitle => 'Рассчитать автообрезку?';

  @override
  String get mangaAutoCropComputeBody =>
      'Перед включением автообрезки нужно проверить все страницы этой книги. Это может занять минуту.';

  @override
  String get mangaAutoCropRerunDialogTitle => 'Повторить автообрезку?';

  @override
  String get mangaAutoCropRerunDialogBody =>
      'Все страницы этой книги будут проверены заново, а сохранённые границы обрезки — заменены. Это может занять минуту.';

  @override
  String get mangaAutoCropComputingProgress =>
      'Расчёт границ автообрезки. Это может занять минуту.';

  @override
  String get mangaAutoCropRecomputingProgress =>
      'Повторный расчёт границ автообрезки. Это может занять минуту.';

  @override
  String get mangaAutoCropBoundsRefreshed => 'Границы автообрезки обновлены.';

  @override
  String get mangaAutoCropSetupFailed =>
      'Не удалось настроить автообрезку. Попробуйте ещё раз.';

  @override
  String get ocrRunActionTitle => 'Запустить OCR';

  @override
  String get ocrRemoveActionTitle => 'Удалить OCR';

  @override
  String get ocrRemoveBody =>
      'Удалить весь текст OCR и разметку слов из этой манги? OCR можно будет запустить снова.';

  @override
  String get ocrRemoveSubtitle => 'Удалить весь текст OCR из этой книги';

  @override
  String get ocrRemovedFromBook => 'OCR удалён из этой книги';

  @override
  String get ocrRestoreOriginalMokuroBody =>
      'Удалить текущий OCR и вернуть исходный OCR, импортированный из файла Mokuro/HTML?';

  @override
  String get ocrRestoreOriginalMokuroSubtitle =>
      'Удалить текущий OCR и вернуть исходный из файла Mokuro/HTML';

  @override
  String get ocrRemovePdfSubtitle =>
      'Удалить добавленный к этому PDF текст OCR; собственный текст PDF останется';

  @override
  String get ocrRemovePdfBody =>
      'Удалить добавленный к этому PDF текст OCR? Собственный текст PDF останется.';

  @override
  String get ocrOriginalMokuroRestored =>
      'Исходный OCR из файла Mokuro/HTML восстановлен';

  @override
  String get readerEditNoteTitle => 'Изменить заметку';

  @override
  String get readerAddNoteHint => 'Добавьте заметку…';

  @override
  String get readerCopiedToClipboard => 'Скопировано в буфер обмена';

  @override
  String get aboutPrivacyPolicyTitle => 'Политика конфиденциальности';

  @override
  String get aboutPrivacyPolicySubtitle =>
      'Как Mekuru обращается с локальными данными и данными OCR';

  @override
  String get aboutOpenSourceLicensesTitle => 'Лицензии открытого ПО';

  @override
  String get aboutOpenSourceLicensesSubtitle =>
      'Лицензии используемых библиотек';

  @override
  String get aboutTagline => '«листать страницы»';

  @override
  String get aboutEpubJsLicenseTitle => 'Лицензия epub.js';

  @override
  String get downloadsKanjidicTitle => 'KANJIDIC';

  @override
  String get readerBookmarksTitle => 'Закладки';

  @override
  String get readerNoBookmarksYet =>
      'Закладок пока нет.\nЧтобы добавить закладку, нажмите её значок во время чтения.';

  @override
  String get readerNoHighlightsYet =>
      'Выделений пока нет.\nЧтобы добавить выделение, выберите текст во время чтения.';

  @override
  String readerBookmarkProgressDate({
    required String progress,
    required String date,
  }) {
    return '$progress — $date';
  }

  @override
  String aboutVersion({required String version}) {
    return 'Версия $version';
  }

  @override
  String get aboutDescription =>
      'Программа для чтения EPUB, созданная прежде всего для японского: вертикальный текст, словарь без интернета и сохранение слов.';

  @override
  String get attributionsTitle => 'Источники и авторы';

  @override
  String get aboutAttributionsTitle => 'Источники и авторы';

  @override
  String get aboutAttributionsSubtitle =>
      'Источники данных, лицензии и благодарности';

  @override
  String get attributionUniDicTitle => 'UniDic';

  @override
  String get attributionUniDicDescription =>
      'Морфологический анализ для улучшенной фуриганы основан на UniDic — корпусном словаре Национального института японского языка и лингвистики (NINJAL).';

  @override
  String get attributionUniDicLicense =>
      'Распространяется по тройной лицензии BSD/GPL/LGPL.';

  @override
  String get aboutKanjiVgTitle => 'KanjiVG';

  @override
  String get aboutKanjiVgDescription =>
      'Данные о порядке черт кандзи предоставлены проектом KanjiVG, который создал Ulrich Apel.';

  @override
  String get aboutLicensedUnderPrefix => 'Распространяется по лицензии ';

  @override
  String get aboutLicenseSuffix => '.';

  @override
  String get aboutProjectLabel => 'Проект: ';

  @override
  String get aboutSourceLabel => 'Источник: ';

  @override
  String get aboutJpdbTitle => 'Частотный словарь JPDB';

  @override
  String get aboutJpdbDescription =>
      'Данные о частоте слов взяты из частотного словаря JPDB, который Kuuuube распространяет через yomitan-dictionaries.';

  @override
  String get aboutDataSourceLabel => 'Источник данных: ';

  @override
  String get aboutDictionaryLabel => 'Словарь: ';

  @override
  String get aboutJmdictKanjidicTitle => 'JMdict, JMnedict и KANJIDIC';

  @override
  String get aboutJmdictKanjidicDescriptionPrefix =>
      'Данные японско-многоязычного словаря предоставлены проектом JMdict/EDICT, а данные словаря кандзи — проектом KANJIDIC. Оба создали Jim Breen и ';

  @override
  String get aboutJmdictLabel => 'JMdict: ';

  @override
  String get aboutKanjidicLabel => 'KANJIDIC: ';

  @override
  String get aboutEpubJsTitle => 'epub.js';

  @override
  String get aboutEpubJsDescription =>
      'EPUB отображается с помощью epub.js — библиотеки JavaScript с открытым кодом для чтения EPUB.';

  @override
  String get dictionaryPartOfSpeechNoun => 'Существительное';

  @override
  String get dictionaryPartOfSpeechPronoun => 'Местоимение';

  @override
  String get dictionaryPartOfSpeechPrefix => 'Префикс';

  @override
  String get dictionaryPartOfSpeechSuffix => 'Суффикс';

  @override
  String get dictionaryPartOfSpeechCounter => 'Счётный суффикс';

  @override
  String get dictionaryPartOfSpeechNumeric => 'Числительное';

  @override
  String get dictionaryPartOfSpeechExpression => 'Выражение';

  @override
  String get dictionaryPartOfSpeechInterjection => 'Междометие';

  @override
  String get dictionaryPartOfSpeechConjunction => 'Союз';

  @override
  String get dictionaryPartOfSpeechParticle => 'Частица';

  @override
  String get dictionaryPartOfSpeechCopula => 'Связка';

  @override
  String get dictionaryPartOfSpeechAuxiliary => 'Вспомогательное слово';

  @override
  String get dictionaryPartOfSpeechAuxiliaryVerb => 'Вспомогательный глагол';

  @override
  String get dictionaryPartOfSpeechAuxiliaryAdjective =>
      'Вспомогательное прилагательное';

  @override
  String get dictionaryPartOfSpeechIAdjective => 'И-прилагательное';

  @override
  String get dictionaryPartOfSpeechNaAdjective => 'На-прилагательное';

  @override
  String get dictionaryPartOfSpeechNoAdjective => 'Но-прилагательное';

  @override
  String get dictionaryPartOfSpeechPreNounAdjectival => 'Приименное слово';

  @override
  String get dictionaryPartOfSpeechAdverb => 'Наречие';

  @override
  String get dictionaryPartOfSpeechToAdverb => 'Наречие с «то»';

  @override
  String get dictionaryPartOfSpeechAdverbialNoun => 'Наречное существительное';

  @override
  String get dictionaryPartOfSpeechSuruVerb => 'Глагол с «суру»';

  @override
  String get dictionaryPartOfSpeechKuruVerb => 'Глагол «куру»';

  @override
  String get dictionaryPartOfSpeechIchidanVerb => 'Глагол итидан';

  @override
  String get dictionaryPartOfSpeechGodanVerb => 'Глагол годан';

  @override
  String get dictionaryPartOfSpeechZuruVerb => 'Глагол на «дзуру»';

  @override
  String get dictionaryPartOfSpeechIntransitiveVerb => 'Непереходный глагол';

  @override
  String get dictionaryPartOfSpeechTransitiveVerb => 'Переходный глагол';

  @override
  String get statsHeroReadingTime => 'Время чтения';

  @override
  String get statsHeroCharactersRead => 'Прочитано знаков';

  @override
  String get statsHeroWordsAdded => 'Добавлено слов';

  @override
  String get statsFormatAll => 'Все';

  @override
  String get statsFormatEpub => 'EPUB';

  @override
  String get statsFormatManga => 'Манга';

  @override
  String get statsPeriodWeek => 'Неделя';

  @override
  String get statsPeriodMonth => 'Месяц';

  @override
  String get statsPeriodYear => 'Год';

  @override
  String get statsPeriodAll => 'Всё время';

  @override
  String get statsUnavailable => 'Статистика чтения сейчас недоступна.';

  @override
  String get statsHeatmapTitle => 'Активность чтения';

  @override
  String get statsHeatmapLegendLess => 'Меньше';

  @override
  String get statsHeatmapLegendMore => 'Больше';

  @override
  String get statsHeatmapLookups => 'Обращения к словарю';

  @override
  String get statsBestDayMarker => 'Лучший день';

  @override
  String statsVolumePageCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count страницы',
      many: '$count страниц',
      few: '$count страницы',
      one: '$count страница',
    );
    return '$_temp0';
  }

  @override
  String get statsLookupRateTitle => 'Частота обращений к словарю';

  @override
  String get statsLookupRateSubtitle => 'Обращений к словарю на 1000 знаков';

  @override
  String get statsVocabGrowthTitle => 'Рост словарного запаса';

  @override
  String statsVocabWordCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count слова',
      many: '$count слов',
      few: '$count слова',
      one: '$count слово',
    );
    return '$_temp0';
  }

  @override
  String statsDurationHoursMinutes({required int hours, required int minutes}) {
    return '$hours ч $minutes мин';
  }

  @override
  String statsDurationMinutes({required int minutes}) {
    return '$minutes мин';
  }

  @override
  String get mangaReaderFailedToLoad => 'Не удалось загрузить мангу';

  @override
  String get mangaReaderNoPages => 'Страницы не найдены';

  @override
  String get serverSettingsSyncNow => 'Синхронизировать';

  @override
  String serverSettingsConnectionSubtitle({
    required String serverType,
    required String baseUrl,
  }) {
    return '$serverType · $baseUrl';
  }

  @override
  String get serverSettingsDisabled => 'выключен';

  @override
  String get serverSettingsLinkExisting => 'Связать имеющиеся книги';

  @override
  String get serverSettingsEdit => 'Изменить';

  @override
  String get serverSettingsEmptyHint =>
      'Подключите свой сервер Komga или Kavita, чтобы просматривать и скачивать его книги и синхронизировать прогресс чтения.';

  @override
  String get serverSettingsAddServer => 'Добавить сервер';

  @override
  String get serverSettingsMatching => 'Поиск совпадений в библиотеке…';

  @override
  String get serverSettingsNoMatches =>
      'Новых совпадений нет — книги можно связать и на странице сервера';

  @override
  String serverSettingsLinkedCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Связано $count книги, прогресс синхронизирован',
      many: 'Связано $count книг, прогресс синхронизирован',
      few: 'Связано $count книги, прогресс синхронизирован',
      one: 'Связана $count книга, прогресс синхронизирован',
    );
    return '$_temp0';
  }

  @override
  String serverSettingsLinkFailed({required String reason}) {
    return 'Не удалось связать книги: $reason';
  }

  @override
  String get serverSettingsSyncing => 'Синхронизация…';

  @override
  String serverSettingsSyncedWithFailures({
    required int pushed,
    required int failed,
  }) {
    return 'Синхронизировано книг: $pushed, с ошибкой: $failed';
  }

  @override
  String serverSettingsSynced({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Синхронизировано $count книги',
      many: 'Синхронизировано $count книг',
      few: 'Синхронизировано $count книги',
      one: 'Синхронизирована $count книга',
    );
    return '$_temp0';
  }

  @override
  String get serverSettingsAlreadyInSync => 'Всё уже синхронизировано';

  @override
  String get serverDialogEditTitle => 'Изменение сервера';

  @override
  String get serverDialogNameLabel => 'Название';

  @override
  String get serverDialogNameHint => 'Мой сервер';

  @override
  String get serverDialogUrlLabel => 'Адрес сервера';

  @override
  String get serverDialogUrlHint => 'https://server:port';

  @override
  String get serverDialogSecretLabel => 'Ключ API';

  @override
  String get serverDialogSecretLabelKomga => 'Ключ API (или имя:пароль)';

  @override
  String get serverDialogSecretKeepHint => 'Оставьте пустым, чтобы не менять';

  @override
  String get serverDialogEnabled => 'Включён';

  @override
  String get serverDialogAllowSelfSigned =>
      'Принимать самоподписанный сертификат';

  @override
  String get serverDialogAllowSelfSignedSubtitle =>
      'Для сервера https:// с собственным сертификатом. Mekuru будет принимать любой сертификат этого сервера.';

  @override
  String get serverDialogConnectionOk => 'Соединение установлено';

  @override
  String serverDialogConnectionFailed({required String reason}) {
    return 'Ошибка: $reason';
  }

  @override
  String get serverDialogTest => 'Проверить';

  @override
  String get serverDialogRemoveTitle => 'Удалить сервер?';

  @override
  String get serverDialogRemoveBody =>
      'Скачанные книги и прогресс чтения останутся на устройстве — удаляется только связь с сервером.';

  @override
  String get serverBrowseNoLibraries => 'На этом сервере нет библиотек';

  @override
  String get serverBrowseSearchHint => 'Поиск на сервере';

  @override
  String get serverBrowseNoSeries => 'Серии не найдены';

  @override
  String serverBrowseBookCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count книги',
      many: '$count книг',
      few: '$count книги',
      one: '$count книга',
    );
    return '$_temp0';
  }

  @override
  String get serverBrowseAlreadyInLibraryTitle =>
      'Эта книга уже есть на устройстве';

  @override
  String serverBrowseAlreadyInLibraryBody({required String title}) {
    return 'Свяжите «$title» с сервером, чтобы синхронизировать прогресс чтения, или скачайте отдельную копию.';
  }

  @override
  String get serverBrowseDownloadAnyway => 'Всё равно скачать';

  @override
  String get serverBrowseLinkExistingCopy => 'Связать имеющуюся';

  @override
  String serverBrowseLinked({required String title}) {
    return 'Связано: «$title»';
  }

  @override
  String serverBrowseAddedToLibrary({required String title}) {
    return 'Книга «$title» добавлена в библиотеку!';
  }

  @override
  String serverBrowseDownloadFailed({required String reason}) {
    return 'Не удалось скачать: $reason';
  }

  @override
  String get serverBrowseDownloadStopped => 'Загрузка остановлена';

  @override
  String get serverCertificateUntrusted =>
      'Сертификат сервера не является доверенным. Если это собственный (самоподписанный) сертификат, включите «Принимать самоподписанный сертификат».';

  @override
  String get serverErrorSignInRejected =>
      'Сервер не принял ключ API или пароль.';

  @override
  String get serverErrorUnreachable =>
      'Не удалось связаться с сервером. Проверьте адрес и подключение.';

  @override
  String serverErrorStatus({required int status}) {
    return 'Сервер вернул ошибку $status.';
  }

  @override
  String backgroundWorkDownloading({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Загрузка $count книги',
      many: 'Загрузка $count книг',
      few: 'Загрузка $count книг',
      one: 'Загрузка $count книги',
    );
    return '$_temp0';
  }

  @override
  String backgroundWorkScanning({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Распознавание текста в $count книги',
      many: 'Распознавание текста в $count книгах',
      few: 'Распознавание текста в $count книгах',
      one: 'Распознавание текста в $count книге',
    );
    return '$_temp0';
  }

  @override
  String backgroundWorkPercent({required int percent}) {
    return 'Готово $percent%';
  }

  @override
  String get serverBrowseBookGone => 'Этой книги больше нет на устройстве';

  @override
  String serverLinkDropped({required String title}) {
    return 'Книги «$title» больше нет на сервере, поэтому синхронизация прекращена. Свяжите её заново в списке книг сервера.';
  }

  @override
  String get serverBrowseNoBooks => 'В этой серии нет книг';

  @override
  String serverBrowsePageCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count страницы',
      many: '$count страниц',
      few: '$count страницы',
      one: '$count страница',
    );
    return '$_temp0';
  }

  @override
  String get backupReadingDataBadge => '.mekuru';

  @override
  String get backupFullBadge => '.zip';

  @override
  String get backupWrongKindFullBackup =>
      'Это файл .zip, а не копия данных чтения. Если это полная копия Mekuru, выберите «Восстановить полную копию».';

  @override
  String get backupWrongKindReadingData =>
      'Это копия данных чтения (.mekuru), а не полная копия. Выберите «Импорт данных чтения».';

  @override
  String get backupFullSectionTitle => 'Полная копия';

  @override
  String get backupFullScopeBody =>
      'Всё в одном большом файле .zip: книги, манга, словари, шрифты, настройки и данные чтения. При восстановлении заменяются все данные Mekuru на этом устройстве; другие приложения и файлы не затрагиваются. Создаётся только вручную.';

  @override
  String get backupFullNotIncluded =>
      'Не входят: данные о порядке черт KanjiVG, модели OCR и модели перевода (их можно снова скачать в настройках), а также история копий данных чтения.';

  @override
  String get backupFullNotIncludedIos =>
      'Не входят: данные о порядке черт KanjiVG и модели OCR (их можно снова скачать в настройках), а также история копий данных чтения.';

  @override
  String get backupFullExportTitle => 'Экспорт полной копии (.zip)…';

  @override
  String get backupFullExportSubtitle =>
      'Выберите папку. Файл может занимать несколько гигабайт; копирование идёт в фоне, а его ход виден в уведомлении.';

  @override
  String get backupFullRestoreTitle => 'Восстановить полную копию (.zip)…';

  @override
  String get backupFullRestoreSubtitle =>
      'Заменяет все данные Mekuru на этом устройстве содержимым полной копии. Работает в фоне; когда файлы скопируются, Mekuru закроется.';

  @override
  String get backupFullReplacesChip => 'Заменяет данные Mekuru';

  @override
  String get backupFullProgressPreparing => 'Подготовка…';

  @override
  String backupFullProgressBytes({
    required String done,
    required String total,
  }) {
    return '$done из $total';
  }

  @override
  String backupFullExported({required String size}) {
    return 'Полная копия сохранена ($size)';
  }

  @override
  String backupFullExportedWithSkipped({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Полная копия сохранена; $count файла не удалось прочитать, они пропущены',
      many:
          'Полная копия сохранена; $count файлов не удалось прочитать, они пропущены',
      few:
          'Полная копия сохранена; $count файла не удалось прочитать, они пропущены',
      one:
          'Полная копия сохранена; $count файл не удалось прочитать, он пропущен',
    );
    return '$_temp0';
  }

  @override
  String get backupFullCancelled => 'Отменено. Ничего не изменилось.';

  @override
  String get backupFullBusy =>
      'Импорт книги ещё не закончен. Дождитесь его окончания и попробуйте ещё раз.';

  @override
  String backupFullNotEnoughSpace({required String size}) {
    return 'На устройстве не хватает места. Нужно ещё около $size.';
  }

  @override
  String backupFullTooNew({required String version}) {
    return 'Эта полная копия создана в Mekuru $version. Обновите Mekuru и попробуйте ещё раз.';
  }

  @override
  String get backupFullInvalid => 'Этот файл — не полная копия Mekuru.';

  @override
  String get backupFullPendingRestore =>
      'Предыдущее полное восстановление ещё не завершено. Сначала полностью закройте Mekuru и откройте снова.';

  @override
  String get backupFullFailed => 'Создание полной копии прервалось.';

  @override
  String get backupFullRestoreFailed => 'Полное восстановление прервалось.';

  @override
  String get backupFullFailedFolder =>
      'Mekuru больше не может записывать в выбранную папку. Начните копирование заново и выберите папку.';

  @override
  String get backupFullFailedFileMoved =>
      'Незаконченный файл копии переместили или удалили. Начните копирование заново и не трогайте файл, пока оно не закончится.';

  @override
  String get backupFullFailedStorage =>
      'Mekuru не удалось прочитать или записать файл на этом устройстве. Проверьте, хватает ли свободного места, и попробуйте ещё раз.';

  @override
  String get backupFullFailedSource =>
      'Mekuru больше не может открыть файл копии. Проверьте, что он лежит там же, где вы его выбрали, и начните восстановление заново.';

  @override
  String get backupFullFailedStuck =>
      'Работа несколько раз останавливалась на одном месте, поэтому Mekuru её прекратил. Попробуйте ещё раз.';

  @override
  String get backupFullFailedStaging =>
      'Некоторых файлов, скопированных для восстановления, не оказалось на месте. Восстановите копию ещё раз.';

  @override
  String get backupFullReviewTitle => 'Проверка полной копии';

  @override
  String get backupFullReviewInFile => 'В этом файле';

  @override
  String backupFullReviewCreated({
    required String date,
    required String version,
  }) {
    return 'Создано $date в Mekuru $version';
  }

  @override
  String backupFullCountBooks({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count книги',
      many: '$count книг',
      few: '$count книги',
      one: '$count книга',
    );
    return '$_temp0';
  }

  @override
  String backupFullCountDictionaries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count словаря',
      many: '$count словарей',
      few: '$count словаря',
      one: '$count словарь',
    );
    return '$_temp0';
  }

  @override
  String backupFullReviewExternalManga({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count манги были связаны с папками вне Mekuru. Их страницы есть в этой копии и будут храниться внутри Mekuru.',
      many:
          '$count манг были связаны с папками вне Mekuru. Их страницы есть в этой копии и будут храниться внутри Mekuru.',
      few:
          '$count манги были связаны с папками вне Mekuru. Их страницы есть в этой копии и будут храниться внутри Mekuru.',
      one:
          '$count манга была связана с папкой вне Mekuru. Её страницы есть в этой копии и будут храниться внутри Mekuru.',
    );
    return '$_temp0';
  }

  @override
  String get backupFullReviewOnDevice => 'Сейчас в Mekuru на этом устройстве';

  @override
  String get backupFullReviewContinue => 'Продолжить';

  @override
  String get backupFullReplaceTitle => 'Удалить данные Mekuru и заменить их?';

  @override
  String backupFullReplaceBody({
    required String books,
    required String dictionaries,
  }) {
    return 'Всё, что сейчас есть в Mekuru на этом устройстве, будет удалено: $books, $dictionaries, все настройки Mekuru и данные чтения. Вне Mekuru ничего не изменится. Это действие нельзя отменить. Mekuru закроется; откройте его снова, чтобы закончить.';
  }

  @override
  String get backupFullReplaceAcknowledge =>
      'Я понимаю, что данные Mekuru на этом устройстве будут удалены';

  @override
  String get backupFullReplaceConfirm => 'Удалить данные Mekuru и заменить';

  @override
  String get backupFullRestartTitle => 'Сейчас Mekuru закроется';

  @override
  String get backupFullRestartBody =>
      'Полная копия готова. Чтобы завершить восстановление, Mekuru закроется; откройте его снова, и вы увидите восстановленную библиотеку.';

  @override
  String get backupFullRestartButton => 'Закрыть Mekuru';

  @override
  String get backupFullExportSubtitleIos =>
      'Файл может занимать несколько гигабайт. Не закрывайте Mekuru, пока он записывается; в конце вы выберете, куда его сохранить.';

  @override
  String get backupFullRestoreSubtitleIos =>
      'Заменяет все данные Mekuru на этом устройстве содержимым полной копии. Не закрывайте Mekuru, пока копируются файлы; в конце он перезагрузится.';

  @override
  String backupFullReplaceBodyIos({
    required String books,
    required String dictionaries,
  }) {
    return 'Всё, что сейчас есть в Mekuru на этом устройстве, будет удалено: $books, $dictionaries, все настройки Mekuru и данные чтения. Вне Mekuru ничего не изменится. Это действие нельзя отменить. В конце Mekuru перезагрузится, чтобы закончить.';
  }

  @override
  String get backupFullReloadTitle => 'Сейчас Mekuru перезагрузится';

  @override
  String get backupFullReloadBody =>
      'Полная копия готова. Чтобы завершить восстановление, Mekuru перезагрузится и откроет восстановленную библиотеку.';

  @override
  String get backupFullReloadButton => 'Перезагрузить Mekuru';

  @override
  String get backupFullRestoreComplete => 'Полное восстановление завершено';

  @override
  String backupFullRestoreBootFailed({required String reason}) {
    return '$reason Прежние данные сохранены.';
  }

  @override
  String get backupFullJobExportTitle => 'Создание копии';

  @override
  String get backupFullJobRestoreTitle => 'Восстановление';

  @override
  String get backupFullJobPhaseWriting => 'Запись копии…';

  @override
  String get backupFullJobPhaseChecking => 'Проверка уже скопированных файлов…';

  @override
  String get backupFullJobPhaseExtracting => 'Копирование файлов…';

  @override
  String get backupFullJobPhaseFinishing => 'Завершение…';

  @override
  String get backupFullJobPhaseResuming => 'Возобновление…';

  @override
  String backupFullJobPaused({required String reason}) {
    return '$reason Mekuru попробует ещё раз, когда вы его снова откроете.';
  }

  @override
  String get backupFullJobBackgroundHint =>
      'Работа продолжится, даже если вы выйдете из Mekuru. Её ход виден и в уведомлениях.';

  @override
  String get backupFullJobBackgroundHintIos =>
      'Не закрывайте Mekuru и не сворачивайте его до конца работы. Экран всё это время не гаснет.';

  @override
  String get backupFullJobCancelConfirmExport =>
      'Остановить копирование? Всё, что уже записано, будет удалено.';

  @override
  String get backupFullJobCancelConfirmRestore =>
      'Остановить восстановление? В Mekuru пока ничего не изменилось; скопированные файлы будут удалены.';

  @override
  String get backupFullJobKeepGoing => 'Продолжить';

  @override
  String get backupFullJobStop => 'Остановить';

  @override
  String get backupFullJobDone => 'Готово';

  @override
  String get backupFullSaveButton => 'Сохранить копию…';

  @override
  String get backupFullJobClose => 'Закрыть';

  @override
  String get backupFullJobRenameFailed =>
      'Файл сохранён с временным именем, которое заканчивается на .partial. Перед восстановлением переименуйте его, чтобы имя заканчивалось на .zip.';

  @override
  String get backupFullIncomplete =>
      'Файл неполный или повреждён. Скопируйте его заново оттуда, где он был сохранён.';

  @override
  String get readerFuriganaWanikani => 'WaniKani';

  @override
  String get readerFuriganaWanikaniStageTitle => 'Скрывать фуригану с этапа';

  @override
  String get wanikaniStageApprentice => 'Apprentice и выше';

  @override
  String get wanikaniStageGuru => 'Guru и выше';

  @override
  String get wanikaniStageMaster => 'Master и выше';

  @override
  String get wanikaniStageEnlightened => 'Enlightened и выше';

  @override
  String get wanikaniStageBurned => 'Burned';

  @override
  String get readerFuriganaWanikaniLinkPrompt => 'Связать аккаунт WaniKani';

  @override
  String get settingsWanikaniSubtitle =>
      'Скрывать фуригану для выученных кандзи';

  @override
  String settingsWanikaniLinkedAs({required String username}) {
    return 'Аккаунт: $username';
  }

  @override
  String get wanikaniSettingsIntro =>
      'Вставьте токен API WaniKani (достаточно токена только для чтения). Mekuru скачает этап SRS каждого кандзи и скроет фуригану у слов, состоящих только из знакомых вам кандзи.';

  @override
  String get wanikaniSettingsTokenLabel => 'Токен API';

  @override
  String get wanikaniSettingsGetToken => 'Получить токен API';

  @override
  String get wanikaniSettingsLink => 'Связать аккаунт';

  @override
  String get wanikaniSettingsUnlink => 'Отвязать';

  @override
  String get wanikaniSettingsUnlinkConfirm =>
      'Отвязать WaniKani? Mekuru забудет токен и список кандзи.';

  @override
  String get wanikaniSettingsSyncNow => 'Синхронизировать';

  @override
  String wanikaniSettingsStatus({required int level, required int count}) {
    return 'Уровень $level · синхронизировано кандзи: $count';
  }

  @override
  String wanikaniSettingsLastSynced({required String time}) {
    return 'Последняя синхронизация: $time';
  }

  @override
  String get wanikaniSettingsRestoredNoToken =>
      'Список кандзи восстановлен из копии. Свяжите аккаунт снова, чтобы он обновлялся.';

  @override
  String get wanikaniSettingsThresholdCaption =>
      'В настройках чтения выберите WaniKani в пункте «Фуригана», чтобы указать, для каких кандзи её скрывать.';

  @override
  String wanikaniSettingsSyncDone({required int count}) {
    return 'Синхронизировано кандзи: $count';
  }

  @override
  String get wanikaniErrorTokenInvalid =>
      'WaniKani не принял этот токен. Создайте новый и попробуйте ещё раз.';

  @override
  String get wanikaniErrorNetwork =>
      'Не удалось связаться с WaniKani. Проверьте подключение.';

  @override
  String get wanikaniErrorRateLimited =>
      'WaniKani ограничивает число запросов. Попробуйте через минуту.';

  @override
  String get wanikaniErrorGeneric =>
      'Не удалось синхронизировать WaniKani. Попробуйте позже.';

  @override
  String get libraryExportFuriganaWanikani =>
      'Кандзи, ещё не выученные в WaniKani';

  @override
  String get readerFuriganaWanikaniStagePickerTitle =>
      'Скрывать фуригану для кандзи с этапа';

  @override
  String get localOcrRecognize => 'Распознать текст';

  @override
  String get localOcrRecognizeQuick =>
      'Распознать эту страницу. Удерживайте, чтобы открыть другие варианты';

  @override
  String localOcrQuickStartedOnDevice({
    required int count,
    required String pages,
  }) {
    return 'Распознавание на устройстве: стр. $pages';
  }

  @override
  String localOcrQuickStartedRemote({
    required int count,
    required String pages,
  }) {
    return 'Распознавание на вашем сервере OCR: стр. $pages';
  }

  @override
  String get localOcrOptions => 'Варианты';

  @override
  String get localOcrAlreadyDone => 'На этой странице уже есть OCR';

  @override
  String get localOcrOnDevice => 'На устройстве';

  @override
  String get localOcrOnDeviceSubtitle => 'Без интернета после загрузки моделей';

  @override
  String get localOcrOnDeviceSubtitleIos =>
      'Без интернета, с помощью распознавания текста Apple. Сканирование продолжается, когда вы выходите из Mekuru, и приостанавливается, если его остановит iOS.';

  @override
  String get localOcrRemote => 'На сервере';

  @override
  String get localOcrRemoteSubtitle =>
      'Использует ваш сервер OCR с его обычными требованиями к доступу';

  @override
  String get localOcrEntireManga => 'Вся манга';

  @override
  String localOcrThisPage({required int page}) {
    return 'Страница $page';
  }

  @override
  String localOcrCoverage({required int done, required int total}) {
    return 'OCR уже есть на $done из $total страниц';
  }

  @override
  String get localOcrMissingOnly => 'Только страницы без OCR';

  @override
  String get localOcrReplace => 'Заменить имеющийся OCR';

  @override
  String get localOcrReplaceDescription =>
      'Прежний результат хранится, пока страница не распознана заново. Уже заменённые страницы останутся, даже если вы отмените сканирование.';

  @override
  String get localOcrChargingOnly => 'Только во время зарядки';

  @override
  String localOcrStartPages({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Распознать $count страницы',
      many: 'Распознать $count страниц',
      few: 'Распознать $count страницы',
      one: 'Распознать $count страницу',
    );
    return '$_temp0';
  }

  @override
  String get localOcrNothingToDo =>
      'На выбранных страницах уже есть OCR. Чтобы отсканировать их снова, выберите «Заменить имеющийся OCR».';

  @override
  String get localOcrModelTitle => 'OCR японской манги — manga-ocr';

  @override
  String get localOcrModelDescription =>
      'Распознавание японской манги без интернета. Изображения страниц не покидают устройство. Для работы нужен Mekuru Pro, но скачать модели и проверить своё устройство может любой.';

  @override
  String get localOcrModelDescriptionIos =>
      'Необязательно. Распознавание текста Apple находит и читает текст манги и без этой модели; с ней manga-ocr читает точнее. Изображения страниц не покидают устройство.';

  @override
  String localOcrDownloadSize({required String done, required String total}) {
    return 'Загружено $done / $total';
  }

  @override
  String get localOcrDownloadRequired =>
      'Скачайте модели OCR в разделе «Настройки» → «Загрузки», затем вернитесь сюда и начните.';

  @override
  String get localOcrModelsMissingBody =>
      'Для OCR на устройстве сначала нужно скачать модели. Откройте «Загрузки», скачайте их, затем вернитесь и снова нажмите OCR.';

  @override
  String get localOcrModelReady =>
      'Модели установлены · работает без интернета';

  @override
  String get localOcrModelVerifying => 'Проверка файлов моделей…';

  @override
  String get localOcrUnsupported =>
      'Для OCR на устройстве нужен поддерживаемый 64-битный ARM-процессор и Android. OCR на сервере по-прежнему доступен.';

  @override
  String get localOcrPause => 'Приостановить';

  @override
  String get localOcrResume => 'Возобновить';

  @override
  String get localOcrCancelJob => 'Отменить сканирование';

  @override
  String get localOcrCancelDescription =>
      'Остановить это сканирование? Оставшиеся страницы не будут обработаны. Готовый OCR сохранится.';

  @override
  String get localOcrPaused => 'Приостановлено';

  @override
  String get localOcrQueued => 'В очереди';

  @override
  String get localOcrPreparing => 'Подготовка моделей…';

  @override
  String get localOcrDetecting => 'Поиск текста…';

  @override
  String get localOcrRecognizing => 'Распознавание текста…';

  @override
  String get localOcrPausing => 'Приостановка…';

  @override
  String get localOcrCancelling => 'Отмена…';

  @override
  String get localOcrCancelled =>
      'Сканирование отменено · готовый OCR сохранён';

  @override
  String get localOcrCompleted => 'OCR завершён';

  @override
  String get localOcrCompletedErrors => 'Завершено с ошибками на страницах';

  @override
  String get localOcrFailed => 'OCR остановлен из-за повторяющихся ошибок';

  @override
  String localOcrProgress({required int processed, required int total}) {
    return 'Обработано страниц: $processed / $total';
  }

  @override
  String localOcrOutcomeCounts({
    required int succeeded,
    required int skipped,
    required int failed,
  }) {
    return 'Сохранено: $succeeded · пропущено: $skipped · с ошибкой: $failed';
  }

  @override
  String get localOcrRetryFailed => 'Повторить страницы с ошибками';

  @override
  String get localOcrDismiss => 'Закрыть';

  @override
  String get localOcrInterrupted =>
      'Сканирование прервалось. Нажмите «Возобновить», чтобы продолжить с сохранённого места.';

  @override
  String get localOcrLowMemory =>
      'Приостановлено: на устройстве мало оперативной памяти. Закройте другие приложения, прежде чем продолжить.';

  @override
  String get localOcrTooHot =>
      'Приостановлено: устройство перегрелось. Дайте ему остыть, прежде чем продолжить.';

  @override
  String get localOcrLowBattery =>
      'Приостановлено: заряд батареи ниже 15%. Зарядите устройство, прежде чем продолжить.';

  @override
  String get localOcrChargingRequired =>
      'Подключите зарядку, прежде чем продолжить сканирование.';

  @override
  String get localOcrBackgroundLimit =>
      'Android остановил работу в фоне. Откройте Mekuru и возобновите сканирование.';

  @override
  String get localOcrRuntimeError =>
      'OCR не смог продолжить работу на этом устройстве. Прогресс сохранён.';

  @override
  String get localOcrAccessLost =>
      'Не удалось прочитать изображение манги. Верните доступ к папке, прежде чем повторить.';

  @override
  String get localOcrStorageFull =>
      'Недостаточно свободного места, чтобы продолжить.';

  @override
  String get localOcrBusy =>
      'Для этой манги уже идёт OCR. Приостановите или отмените его, прежде чем запускать новый.';

  @override
  String get localOcrModelBusy =>
      'Остановите OCR и загрузки, прежде чем менять установленные модели.';

  @override
  String get localOcrLicenseTitle => 'Модели и среда выполнения OCR манги';

  @override
  String get localOcrLicenseRecognizer =>
      'manga-ocr, автор kha-white. Используется для распознавания текста. Apache-2.0.';

  @override
  String get localOcrLicenseDetector =>
      'Comic Text Detector, авторы dmMaze и участники проекта. Используется для поиска текста в манге. Проект под GPL-3.0; см. сведения о происхождении файлов и исходном коде.';

  @override
  String get localOcrLicenseRuntime =>
      'ONNX Runtime, авторы Microsoft и участники проекта; OpenCV, авторы — участники OpenCV. Используются для вычислений на устройстве и обработки изображений.';

  @override
  String get localOcrLicenseOpen => 'Лицензия и сведения об исходном коде';

  @override
  String get localOcrPageErrors => 'Ошибки на страницах';

  @override
  String localOcrPageError({required int page, required String reason}) {
    return 'Страница $page: $reason';
  }

  @override
  String get localOcrModelCorrupt =>
      'Файлы моделей не прошли проверку. Удалите модели OCR и скачайте их снова.';

  @override
  String get localOcrMobileDownloadTitle => 'Скачать через мобильный интернет?';

  @override
  String localOcrMobileDownloadBody({required String size}) {
    return 'Размер модели OCR — $size. Вы используете мобильный интернет или точку доступа, поэтому загрузка может расходовать трафик вашего тарифа. Уже скачанная часть будет использована.';
  }

  @override
  String get localOcrWifiLostIos =>
      'Загрузка остановилась: отключился Wi-Fi. Готовые файлы сохранены. Нажмите «Скачать», чтобы продолжить.';

  @override
  String get localOcrWaitingWifi =>
      'Ожидание Wi-Fi. Чтобы использовать мобильный интернет, отмените и возобновите загрузку.';

  @override
  String get localOcrDownloadQueued => 'Ожидание загрузки…';

  @override
  String get mobileDataVpnTitle => 'Скачать через VPN?';

  @override
  String mobileDataVpnBody({required String size}) {
    return 'Вы подключены через VPN, поэтому Mekuru не может определить, пойдёт ли эта загрузка ($size) через мобильный интернет.';
  }

  @override
  String get localOcrEstimating => 'Оценка оставшегося времени…';

  @override
  String localOcrReadingRegions({required int done, required int total}) {
    return 'Прочитано областей текста: $done / $total';
  }

  @override
  String localOcrCurrentPage({required int page}) {
    return 'Распознавание страницы $page';
  }

  @override
  String get localOcrCopyDiagnostics => 'Копировать диагностику OCR';

  @override
  String get localOcrDiagnosticsCopied => 'Диагностика OCR скопирована';

  @override
  String get localOcrSpeedTest => 'Проверить скорость устройства';

  @override
  String get localOcrSpeedTestRunning => 'Проверка скорости OCR на устройстве…';

  @override
  String localOcrSpeedTestResult({
    required String pageSeconds,
    required int minutes,
  }) {
    return 'Около $pageSeconds с на страницу · том на 200 страниц займёт около $minutes мин';
  }

  @override
  String get localOcrSpeedTestCancelled => 'Проверка скорости отменена';

  @override
  String get ankiConnectAddressLabel => 'Адрес AnkiConnect';

  @override
  String get ankiConnectSetupHelp =>
      'В Anki на компьютере установите дополнение AnkiConnect (код 2055492159), укажите \"webBindAddress\": \"0.0.0.0\" в его настройках и перезапустите Anki. Это устройство и компьютер должны быть в одной сети; если появится запрос, разрешите доступ к локальной сети. Затем введите адрес компьютера, например http://192.168.1.20:8765.';

  @override
  String get ankiConnectInvalidAddress =>
      'Введите адрес вида http://192.168.1.20:8765';

  @override
  String get ankiConnectConnect => 'Подключиться';

  @override
  String get ankiConnectCouldNotConnect =>
      'Не удалось подключиться к Anki. Проверьте адрес и убедитесь, что Anki запущен на компьютере.';

  @override
  String get ankiBackendLabel => 'Куда отправлять карточки';

  @override
  String get ankiBackendAnkiMobile => 'AnkiMobile (это устройство)';

  @override
  String get ankiBackendAnkiConnect => 'Anki на компьютере (AnkiConnect)';

  @override
  String get ankiMobileSetupHelp =>
      'AnkiMobile не сообщает другим приложениям свои типы записей, колоды и поля, поэтому введите их здесь. Названия должны точно совпадать с названиями в AnkiMobile.';

  @override
  String get ankiMobileNoteTypeLabel => 'Тип записи';

  @override
  String get ankiMobileDeckLabel => 'Колода';

  @override
  String get ankiMobileFieldNamesLabel => 'Названия полей через запятую';

  @override
  String get ankiMobileNamesRequired =>
      'Введите тип записи, колоду и хотя бы одно поле.';

  @override
  String get ankiMobileCouldNotOpen =>
      'Не удалось открыть AnkiMobile. Убедитесь, что он установлен на этом устройстве.';

  @override
  String get catalogTitle => 'Другие словари';

  @override
  String get catalogEntrySubtitle =>
      'Имена, толковые словари, другие языки и не только';

  @override
  String get catalogSectionJapaneseEnglish => 'Японско-английские';

  @override
  String get catalogSectionJapaneseJapanese => 'Толковые японские';

  @override
  String get catalogSectionNames => 'Имена';

  @override
  String get catalogSectionOtherLanguages => 'Другие языки';

  @override
  String get catalogJitendexDescription =>
      'Современный японско-английский словарь на основе JMdict с примерами предложений и более наглядным оформлением.';

  @override
  String get catalogWiktionaryEnglishDescription =>
      'Японские слова из английского Викисловаря: этимология, грамматические пометы и примеры.';

  @override
  String get catalogWiktionaryJapaneseDescription =>
      'Толковый словарь из японского Викисловаря. Определения на японском.';

  @override
  String get catalogWiktionaryChineseDescription =>
      'Японские слова из китайского Викисловаря с определениями на китайском.';

  @override
  String get catalogJmnedictDescription =>
      'Чтения японских имён и названий: люди, места, компании и не только.';

  @override
  String get catalogJmdictLanguageDescription =>
      'JMdict с определениями на этом языке.';

  @override
  String get catalogKanjidicLanguageDescription =>
      'Значения кандзи на этом языке, онные и кунные чтения.';

  @override
  String catalogSizes({required String download, required String installed}) {
    return 'Загрузка $download · около $installed на устройстве';
  }

  @override
  String catalogMobileDataBody({required String size}) {
    return 'Размер этого словаря — около $size. Вы используете мобильный интернет или точку доступа, поэтому загрузка может расходовать трафик вашего тарифа.';
  }

  @override
  String get dictionaryDownloadWifiLost =>
      'Загрузка остановилась: отключился Wi-Fi. Нажмите «Скачать», чтобы попробовать ещё раз.';

  @override
  String get downloadWifiLostShort =>
      'Загрузка остановилась: отключился Wi-Fi.';

  @override
  String get downloadStoppedInBackground =>
      'Загрузка остановилась, потому что Mekuru был в фоне. Нажмите «Скачать», чтобы продолжить.';

  @override
  String get catalogFindMoreTitle => 'Где найти ещё словари';

  @override
  String get catalogFindMoreBody =>
      'На этих сайтах перечислено гораздо больше словарей Yomitan, в том числе те, которые Mekuru не может скачать сам. Скачайте файл словаря .zip и импортируйте его кнопкой + в разделе «Управление словарями».';

  @override
  String get dictionaryManagerMoreDictionariesTooltip => 'Другие словари';

  @override
  String get aboutCatalogDictionariesTitle => 'Jitendex и Викисловарь';

  @override
  String get aboutCatalogDictionariesDescription =>
      'Jitendex (автор Stephen Kraus) создан на основе JMdict и примеров предложений проекта Tatoeba (CC BY 2.0 FR). Словари Викисловаря созданы на его основе проектами wiktextract, Kaikki.org и Wiktionary to Yomitan.';

  @override
  String get aboutJmnedictLabel => 'JMnedict: ';

  @override
  String dictionaryManagerImportedOnVersion({
    required String date,
    required String version,
  }) {
    return 'Импортирован $date · версия $version';
  }

  @override
  String get dictionaryImportParsingCollection => 'Чтение коллекции…';

  @override
  String dictionaryImportImportingCollection({
    required String name,
    required int current,
    required int total,
  }) {
    return 'Импорт: $name… (словарь $current из $total)';
  }

  @override
  String dictionaryImportImportingEntries({
    required int processed,
    required int total,
  }) {
    return 'Импорт… $processed/$total';
  }

  @override
  String get dictionaryImportFinishing => 'Завершение… это может занять минуту';

  @override
  String dictionaryImportEntriesProgress({
    required int processed,
    required int total,
  }) {
    return 'Статей: $processed/$total';
  }

  @override
  String dictionaryImportedEntries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировано $count статьи!',
      many: 'Импортировано $count статей!',
      few: 'Импортировано $count статьи!',
      one: 'Импортирована $count статья!',
    );
    return '$_temp0';
  }

  @override
  String dictionaryImportedCollection({
    required int dictionaries,
    required int entries,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      dictionaries,
      locale: localeName,
      other: 'Импортировано $dictionaries словаря (статей: $entries)',
      many: 'Импортировано $dictionaries словарей (статей: $entries)',
      few: 'Импортировано $dictionaries словаря (статей: $entries)',
      one: 'Импортирован $dictionaries словарь (статей: $entries)',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryImportNoneInCollection => 'В коллекции нет словарей';

  @override
  String backgroundWorkDictionaries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Загрузка $count словаря',
      many: 'Загрузка $count словарей',
      few: 'Загрузка $count словарей',
      one: 'Загрузка $count словаря',
    );
    return '$_temp0';
  }

  @override
  String get catalogJmdictInstalledTitle => 'У вас уже есть JMdict';

  @override
  String get catalogJmdictInstalledBody =>
      'Jitendex создан на основе JMdict, поэтому с обоими словарями большинство определений будет показываться дважды. У Jitendex более наглядное оформление и есть примеры предложений.\n\nЕсли нажать «Заменить JMdict», он будет удалён, когда установится Jitendex. Снова скачать JMdict можно в любой момент в разделе «Другие словари».';

  @override
  String get catalogReplaceJmdict => 'Заменить JMdict';

  @override
  String youFreeBooksSubtitle({required int classics, required int readers}) {
    final intl.NumberFormat classicsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String classicsString = classicsNumberFormat.format(classics);

    return 'Классика: $classicsString+, адаптированные книги: $readers';
  }

  @override
  String youStatsSubtitle({required String duration}) {
    return '$duration за неделю';
  }

  @override
  String get youSettingsSubtitle => 'Чтение, словари, резервные копии и другое';

  @override
  String get statsScreenTitle => 'Статистика чтения';

  @override
  String get libraryFreeBooksTipInApp =>
      'Совет: бесплатные японские книги, от адаптированных до классики, можно скачать прямо в приложении.';

  @override
  String get freeBooksTitle => 'Бесплатные книги';

  @override
  String get freeBooksSearchHint => 'Поиск по названию или автору';

  @override
  String get freeBooksNoResults =>
      'Подходящих книг нет. Попробуйте убрать часть фильтров.';

  @override
  String get freeBooksCatalogFailed => 'Не удалось загрузить список книг.';

  @override
  String get freeBooksSortPopular => 'Сначала популярные';

  @override
  String get freeBooksSortEasiest => 'Сначала лёгкие';

  @override
  String get freeBooksSortHardest => 'Сначала сложные';

  @override
  String get freeBooksSortShortest => 'Сначала короткие';

  @override
  String get freeBooksSortLongest => 'Сначала длинные';

  @override
  String get freeBooksSortByTitle => 'По названию (порядок каны)';

  @override
  String get freeBooksSortByAuthor => 'По автору (порядок каны)';

  @override
  String get freeBooksLevel => 'Уровень';

  @override
  String freeBooksLevelEstimate({required int level}) {
    return '~N$level';
  }

  @override
  String get freeBooksLevelBeyondN1 => 'Сложнее N1';

  @override
  String get freeBooksLevelEstimateNote =>
      'Уровни — это оценка по кандзи и длине предложений в книге, а не официальные уровни JLPT.';

  @override
  String get freeBooksEstimatedLevel => 'Примерный уровень';

  @override
  String get freeBooksLength => 'Объём';

  @override
  String get freeBooksLengthNote =>
      'Время чтения рассчитано на среднюю скорость изучающих язык.';

  @override
  String get freeBooksLengthUnder10Minutes => 'До 10 мин';

  @override
  String get freeBooksLengthUnder30Minutes => '10–30 мин';

  @override
  String get freeBooksLengthUnder1Hour => '30–60 мин';

  @override
  String get freeBooksLengthUnder3Hours => '1–3 часа';

  @override
  String get freeBooksLengthLonger => 'Больше 3 часов';

  @override
  String freeBooksLengthAtLearnerPace({
    required String time,
    required int characters,
  }) {
    final intl.NumberFormat charactersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String charactersString = charactersNumberFormat.format(characters);

    return 'Около $time при средней скорости изучающих язык · знаков: $charactersString';
  }

  @override
  String get freeBooksGenre => 'Жанр';

  @override
  String get freeBooksGenreFiction => 'Художественная проза';

  @override
  String get freeBooksGenreChildren => 'Детские рассказы';

  @override
  String get freeBooksGenrePoetry => 'Поэзия';

  @override
  String get freeBooksGenrePlays => 'Пьесы';

  @override
  String get freeBooksGenreEssays => 'Эссе';

  @override
  String get freeBooksGenreDiaries => 'Дневники и путешествия';

  @override
  String get freeBooksGenreHistory => 'История и биографии';

  @override
  String get freeBooksGenrePhilosophy => 'Философия и религия';

  @override
  String get freeBooksGenreNonfiction => 'Другой нон-фикшн';

  @override
  String get freeBooksGenreOther => 'Другое';

  @override
  String get freeBooksSpelling => 'Орфография';

  @override
  String get freeBooksSpellingNote =>
      'В довоенной орфографии используются старые формы каны или кандзи — изучающим язык она даётся гораздо труднее.';

  @override
  String get freeBooksSpellingModern => 'Современная';

  @override
  String get freeBooksSpellingOldKana => 'Довоенная кана';

  @override
  String get freeBooksSpellingOldKanji => 'Довоенные кандзи и кана';

  @override
  String get freeBooksSpellingOther => 'Другая';

  @override
  String get freeBooksHideInLibrary => 'Скрыть книги из моей библиотеки';

  @override
  String freeBooksResultCount({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString книги',
      many: '$countString книг',
      few: '$countString книги',
      one: '$countString книга',
    );
    return '$_temp0';
  }

  @override
  String get freeBooksClearFilters => 'Сбросить фильтры';

  @override
  String get freeBooksEasyPicks => 'Что полегче';

  @override
  String get freeBooksInLibrary => 'В библиотеке';

  @override
  String get freeBooksViewOnAozora => 'Открыть на сайте Аодзора бунко';

  @override
  String get freeBooksDownloading => 'Загрузка…';

  @override
  String get freeBooksRead => 'Читать';

  @override
  String get freeBooksDownloadFailed =>
      'Не удалось скачать книгу. Возможно, сайт перегружен или пропало соединение; попробуйте ещё раз.';

  @override
  String get freeBooksImportFailed =>
      'Mekuru не удалось добавить эту книгу в библиотеку.';

  @override
  String get freeBooksAozoraAttribution =>
      'Из Аодзора бунко — бесплатной библиотеки японских книг, набранных добровольцами. Их имена указаны на последней странице каждой книги.';

  @override
  String get freeBooksTabGradedReaders => 'Адаптированные книги';

  @override
  String get freeBooksTabAozora => 'Аодзора бунко';

  @override
  String get freeBooksTadokuSearchHint => 'Поиск адаптированных книг';

  @override
  String get freeBooksTadokuLevelStart => 'Старт';

  @override
  String get freeBooksTadokuPagesOnly => 'Только страницы';

  @override
  String get freeBooksTadokuPagesOnlyNote =>
      'PDF этой книги состоит из картинок, поэтому нажимать на слова нельзя. Это исправит OCR (функция Pro).';

  @override
  String get freeBooksTadokuAudio =>
      'Аудиозапись можно послушать на tadoku.org.';

  @override
  String get freeBooksViewOnTadoku => 'Открыть на tadoku.org';

  @override
  String get freeBooksTadokuLicense => 'Лицензия: CC BY-NC-ND 4.0';

  @override
  String freeBooksTadokuLevel({required int level}) {
    return 'L$level';
  }

  @override
  String freeBooksTadokuLevelJlpt({required int level, required String jlpt}) {
    return 'L$level · $jlpt';
  }

  @override
  String freeBooksTadokuCharacters({required int characters}) {
    final intl.NumberFormat charactersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String charactersString = charactersNumberFormat.format(characters);

    return 'знаков: $charactersString';
  }

  @override
  String freeBooksTadokuAttribution({required String publisher}) {
    return 'Адаптированная книга от NPO Tadoku Supporters ($publisher), бесплатно по лицензии CC BY-NC-ND 4.0. Mekuru скачивает её с tadoku.org без изменений.';
  }

  @override
  String get attributionFreeBooksTitle => 'Бесплатные книги';

  @override
  String get attributionFreeBooksDescription =>
      'Классика взята из Аодзора бунко, чей каталог доступен по лицензии CC BY 4.0. Уровень и объём книг оценены по набору данных aozorabunko-clean (CC BY 4.0). Адаптированные книги созданы NPO Tadoku Supporters, доступны по лицензии CC BY-NC-ND 4.0 и скачиваются с tadoku.org без изменений.';

  @override
  String readingProgressPercent({required int percent}) {
    return 'Прочитано $percent%';
  }

  @override
  String get libraryBookOptions => 'Действия с книгой';

  @override
  String get highlightColorYellow => 'Жёлтый';

  @override
  String get readerSelectSentence => 'Выбрать предложение целиком';

  @override
  String readerPageOf({required int page, required int total}) {
    return 'Страница $page из $total';
  }

  @override
  String get readerNextPage => 'Следующая страница';

  @override
  String get readerPreviousPage => 'Предыдущая страница';

  @override
  String get readerShowHideControls =>
      'показать или скрыть элементы управления';

  @override
  String get readerSeekBarLabel => 'Позиция чтения';

  @override
  String get readerVolumeKeysTitle => 'Листать кнопками громкости';

  @override
  String get readerVolumeKeysDownNext => 'Вниз: далее';

  @override
  String get readerVolumeKeysUpNext => 'Вверх: далее';

  @override
  String get ndlTextModelTitle => 'Чтение сканов книг — NDLOCR-Lite';

  @override
  String get ndlTextModelDescription =>
      'OCR на устройстве использует эту модель для книг, импортированных из PDF: длинные строки текста она читает намного точнее. Она нужна для отсканированных адаптированных книг из раздела «Бесплатные книги». Изображения страниц не покидают устройство.';

  @override
  String get ndlTextModelPromptTitle => 'Нужна модель «Чтение сканов книг»';

  @override
  String ndlTextModelPromptBody({required String size}) {
    return 'Эта бесплатная книга состоит из отсканированных страниц текста. OCR на устройстве читает их с помощью модели «Чтение сканов книг»; её можно скачать в разделе «Загрузки» ($size).';
  }

  @override
  String get localOcrLicenseNdl =>
      'Модель распознавания текста NDLOCR-Lite © Национальная парламентская библиотека Японии (国立国会図書館). Используется без изменений для чтения сканов книг. CC BY 4.0.';

  @override
  String get lookupTabDictionary => 'Словарь';

  @override
  String get lookupTabSentence => 'Предложение';

  @override
  String get sentenceTranslationTapToShow => 'Нажмите, чтобы показать перевод';

  @override
  String sentenceTranslationDownload({required String size}) {
    return 'Скачайте модель перевода с японского ($size), чтобы переводить предложения без интернета.';
  }

  @override
  String get sentenceTranslationDownloadIos =>
      'Для перевода нужен японский языковой пакет Apple.';

  @override
  String get sentenceTranslationUnsupported =>
      'Перевод предложений недоступен на этом устройстве.';

  @override
  String get sentenceTranslationFailed =>
      'Не удалось перевести это предложение.';

  @override
  String get sentenceTranslationEngine => 'Машинный перевод';

  @override
  String get sentenceTranslationEngineIos => 'Переведено Apple';

  @override
  String get sentenceTranslationEdit => 'Изменить предложение';

  @override
  String get sentenceTranslateElsewhere => 'Перевести в другом приложении';

  @override
  String get sentenceTranslateElsewhereIos => 'Поделиться';

  @override
  String get sentenceTranslateElsewhereChooser => 'Перевести с помощью';

  @override
  String get sentenceTranslateElsewhereNone =>
      'На этом устройстве нет приложения для перевода текста';

  @override
  String get settingsSentenceTranslationTitle => 'Перевод предложений';

  @override
  String get settingsSentenceTranslationShown => 'Показывать перевод';

  @override
  String get settingsSentenceTranslationHidden => 'Скрывать до нажатия';

  @override
  String get settingsSentenceTranslationOff => 'Выкл.';

  @override
  String get downloadsSentenceTranslationTitle => 'Перевод с японского';

  @override
  String get downloadsSentenceTranslationSubtitle =>
      'Переводит без интернета предложение, в котором встретилось слово.';

  @override
  String get ankidroidDataSourceSentenceTranslation => 'Перевод предложения';

  @override
  String get attributionFirefoxTranslationsTitle => 'Firefox Translations';

  @override
  String get attributionFirefoxTranslationsDescription =>
      'На Android предложения переводит движок Firefox Translations от Mozilla; он и его модели работают на вашем устройстве.';

  @override
  String get sentenceTranslationLowMemoryTitle =>
      'Этому телефону может быть тяжело';

  @override
  String get sentenceTranslationLowMemoryBody =>
      'Для перевода предложений нужно около 250 МБ оперативной памяти. На этом телефоне он может работать медленно или приводить к закрытию Mekuru. Если так случится, отключите его в разделе «Настройки» › «Перевод предложений».';

  @override
  String get sentenceTranslationTurnOff => 'Отключить';

  @override
  String get settingsTranslationModelTitle => 'Модель перевода';

  @override
  String get translationModelStandard => 'Стандартная';

  @override
  String get translationModelHigh => 'Высокое качество';

  @override
  String translationModelStandardOption({required String size}) {
    return 'Стандартная ($size)';
  }

  @override
  String translationModelHighOption({required String size}) {
    return 'Высокое качество ($size)';
  }

  @override
  String translationHighQualityDownloading({required String percent}) {
    return 'Высокое качество: загрузка $percent%';
  }

  @override
  String translationModelHighDownloadFirst({required String size}) {
    return 'Ещё не загружена. Нажмите, чтобы скачать ($size).';
  }

  @override
  String get translationHighQualityNotReady =>
      'Модель высокого качества ещё не готова, используется стандартная.';

  @override
  String get translationHighQualityCouldNotLoad =>
      'Не удалось загрузить модель высокого качества, используется стандартная.';

  @override
  String get translationHighQualityTooSlow =>
      'Модель высокого качества отвечает слишком долго, пока используется стандартная.';

  @override
  String get translationHighQualityStarting =>
      'Запуск модели высокого качества. Первый перевод может занять немного времени.';

  @override
  String get translationHighQualityDownloadFailedTitle =>
      'Не удалось скачать модель высокого качества';

  @override
  String get translationHighQualityDownloadFailedBody =>
      'Попробуйте ещё раз в разделе «Загрузки» в Mekuru.';

  @override
  String get translationHighQualityNeedsStandard =>
      'Не удалось загрузить модель высокого качества. Чтобы перевести это предложение, скачайте стандартную.';

  @override
  String get translationHighQualityLowMemoryBody =>
      'Модели высокого качества нужно около 2 ГБ оперативной памяти. На этом телефоне она может работать медленно или приводить к закрытию Mekuru. Если так случится, вернитесь к стандартной в разделе «Настройки» › «Модель перевода».';

  @override
  String get translationHighQualityUseStandard => 'Оставить стандартную';

  @override
  String get downloadsHighQualityTitle => 'Перевод высокого качества (Gemma 4)';

  @override
  String get downloadsHighQualitySubtitle =>
      'Более крупная модель, которая лучше переводит предложения. Для телефонов с большим объёмом памяти.';

  @override
  String get attributionGemmaTitle => 'Gemma 4';

  @override
  String get attributionGemmaDescription =>
      'На Android модель перевода высокого качества — это Gemma 4 от Google; она работает на вашем устройстве с помощью LiteRT-LM.';

  @override
  String translationMobileDataBody({required String size}) {
    return 'Размер модели перевода — около $size. Вы используете мобильный интернет или точку доступа, поэтому загрузка может расходовать трафик вашего тарифа.';
  }

  @override
  String get serverBrowseDownloadInterrupted =>
      'Загрузка прервалась. Скачайте книгу ещё раз.';

  @override
  String get serverErrorConnectionGone =>
      'Подключение к серверу удалено или выключено.';

  @override
  String get ocrErrorCertificateUntrusted =>
      'Сертификат сервера OCR не является доверенным. Если это собственный (самоподписанный) сертификат, включите «Принимать самоподписанный сертификат» в настройке «Свой сервер OCR».';

  @override
  String get ocrErrorAuthFailed =>
      'Ошибка авторизации. Проверьте общий ключ в настройке «Свой сервер OCR».';

  @override
  String get ocrErrorJobForbidden =>
      'Это задание OCR принадлежит другому аккаунту. Запустите OCR заново.';

  @override
  String get ocrErrorNoCredits => 'Недостаточно кредитов OCR.';

  @override
  String get ocrErrorJobNotFound =>
      'Задание OCR не найдено. Запустите OCR заново.';

  @override
  String get ocrErrorJobInactive =>
      'Задание OCR больше не активно. Запустите OCR заново.';

  @override
  String ocrErrorRejected({required String details}) {
    return 'Сервер OCR отклонил запрос: $details';
  }

  @override
  String ocrErrorServer({required int status}) {
    return 'Ошибка сервера OCR ($status). Возможно, сервер не работает или неправильно настроен.';
  }

  @override
  String get ocrErrorConnectFailed =>
      'Не удалось подключиться к серверу OCR. Проверьте его адрес и убедитесь, что он запущен.';

  @override
  String get ocrErrorTimedOut =>
      'Сервер OCR не отвечает (время ожидания истекло).';

  @override
  String get ocrErrorHostNotFound =>
      'Не удалось найти сервер OCR по этому адресу. Проверьте адрес сервера.';

  @override
  String ocrErrorStatus({required int status, required String details}) {
    return 'Сервер OCR вернул ошибку $status: $details';
  }

  @override
  String get ocrErrorMalformedResponse =>
      'Mekuru не понимает ответ сервера OCR. Убедитесь, что адрес ведёт на совместимый сервер OCR.';

  @override
  String get ocrErrorServerUrlInvalid =>
      'Неверный адрес сервера OCR. Укажите полный адрес, начиная с http:// или https://.';

  @override
  String get ocrErrorSignInFailed => 'Не удалось войти в сервис OCR.';

  @override
  String ocrErrorPageImageMissing({required String path}) {
    return 'Не удалось прочитать изображение манги «$path». Проверьте, что папка с изображениями на месте.';
  }

  @override
  String ocrErrorPageImageAccessLost({required String path}) {
    return 'Не удалось прочитать изображение манги «$path» из выбранной папки. Если доступ к папке изменился, импортируйте мангу снова.';
  }

  @override
  String get ocrErrorRecognitionFailed => 'Не удалось распознать текст.';

  @override
  String get localOcrImageUnsupported =>
      'Формат или размер изображения страницы не подходит для OCR.';

  @override
  String get localOcrTooManyFailures =>
      'Ошибки на нескольких страницах подряд, поэтому сканирование остановлено. Прогресс сохранён.';

  @override
  String get localOcrBookChanged =>
      'Манга изменилась, или её файлы пропали. Начните сканирование заново.';

  @override
  String get localOcrStillRunning =>
      'OCR ещё работает или останавливается. Немного подождите и попробуйте ещё раз.';

  @override
  String get localOcrJobEnded =>
      'Это сканирование уже остановлено или завершено.';

  @override
  String get localOcrDownloadNetwork =>
      'Не удалось подключиться для загрузки. Проверьте интернет и попробуйте ещё раз.';

  @override
  String get localOcrDownloadDamaged =>
      'Скачанный файл повреждён. Скачайте его ещё раз.';

  @override
  String get localOcrModelInstallFailed =>
      'Не удалось установить скачанные модели. Попробуйте ещё раз.';

  @override
  String get proErrorLoadAccess =>
      'Не удалось проверить доступ к Pro. Попробуйте позже.';

  @override
  String get proErrorOffline =>
      'Нет подключения к интернету. Проверьте соединение и попробуйте ещё раз.';

  @override
  String get proErrorSignInRequired =>
      'Чтобы пользоваться платными функциями OCR, войдите через Google.';

  @override
  String get proErrorAppCheck =>
      'Серверу не удалось проверить подлинность Mekuru. Подождите несколько минут и попробуйте ещё раз.';

  @override
  String proErrorStore({required String store}) {
    return 'Не удалось связаться с $store. Попробуйте позже.';
  }

  @override
  String get proErrorPurchasesUnavailable =>
      'Покупки недоступны на этом устройстве.';

  @override
  String get proErrorPurchaseNotStarted =>
      'Не удалось начать покупку. Попробуйте ещё раз.';

  @override
  String proErrorPurchaseTimeout({required String store}) {
    return '$store не завершил покупку вовремя. Если деньги списались, нажмите «Восстановить покупку».';
  }

  @override
  String get proPurchasePending =>
      'Платёж обрабатывается. Как только он будет подтверждён, Pro разблокируется автоматически.';

  @override
  String get proErrorPaymentDeclined =>
      'Не удалось провести платёж. Попробуйте другой способ оплаты.';

  @override
  String get proErrorPurchaseCancelled => 'Покупка отменена.';

  @override
  String get proErrorPurchaseNotConfirmed =>
      'Не удалось подтвердить покупку. Нажмите «Восстановить покупку», чтобы попробовать ещё раз.';

  @override
  String get proRestoreNothingFound =>
      'У аккаунта Google, с которым вы вошли в Google Play, нет покупки Pro.';

  @override
  String get proRestoreNothingFoundIos =>
      'У аккаунта Apple, с которым вы вошли в App Store, нет покупки Pro.';

  @override
  String get proErrorSignInCancelled => 'Вход через Google отменён.';

  @override
  String get proErrorTooManySignIns =>
      'Слишком много попыток входа. Подождите несколько минут и попробуйте ещё раз.';

  @override
  String settingsCustomOcrServerUnhealthy({required String status}) {
    return 'Соединение установлено, но /health вернул статус «$status» вместо «ok».';
  }

  @override
  String get downloadInterrupted =>
      'Загрузка прервалась. Нажмите «Скачать», чтобы попробовать ещё раз.';

  @override
  String get downloadsDownloadComplete => 'Загрузка завершена.';

  @override
  String get downloadsDeleted => 'Удалено.';

  @override
  String get downloadsDeleteFailed =>
      'Не удалось удалить файлы. Попробуйте ещё раз.';

  @override
  String get downloadsEnhancedFuriganaInstalledRestart =>
      'Улучшенный словарь установлен. Перезапустите приложение, чтобы его использовать.';

  @override
  String get downloadsEnhancedFuriganaInstalledLowRam =>
      'Улучшенный словарь установлен. Чтобы его использовать, выключите режим экономии памяти и перезапустите приложение.';

  @override
  String get downloadsEnhancedFuriganaRemoved =>
      'Улучшенный словарь удалён. Перезапустите приложение, чтобы вернуться к встроенному словарю.';

  @override
  String get downloadNotFinished =>
      'Загрузка не завершилась. Попробуйте ещё раз.';

  @override
  String get commonNoSaveDialog =>
      'На этом устройстве нет средства выбора файлов, поэтому Mekuru не может сохранять здесь файлы в память.';

  @override
  String get downloadWaitingConnection => 'Ожидание подключения к интернету.';

  @override
  String get downloadRetrying => 'Загрузка прервалась. Скоро попробуем снова…';

  @override
  String get downloadsWordFrequencySwitchedOff =>
      'Данные о частоте установлены, но выключены. Чтобы упорядочивать по ним результаты поиска, включите их в разделе «Управление словарями».';

  @override
  String get localOcrCouldNotContinue =>
      'OCR не смог продолжить работу. Попробуйте ещё раз.';

  @override
  String get serverErrorUnreadable =>
      'Mekuru не понимает ответ сервера. Убедитесь, что адрес ведёт на ваш сервер Komga или Kavita.';

  @override
  String get serverErrorUnknown =>
      'Не удалось выполнить запрос. Попробуйте ещё раз.';

  @override
  String get serverErrorSecureConnection =>
      'Не удалось установить защищённое соединение с сервером. Если он не использует https, начните адрес с http://.';

  @override
  String get dictionaryImportUnreadable =>
      'Этот файл не удалось прочитать как словарь. Импортируйте словарь Yomitan (.zip) или коллекцию (.json).';

  @override
  String get dictionaryImportFailed =>
      'Не удалось импортировать словарь. Попробуйте ещё раз.';

  @override
  String get settingsLowRamModeTitle => 'Режим экономии памяти';

  @override
  String get settingsLowRamModeSubtitle =>
      'Для устройств с электронными чернилами и устройств с 4 ГБ оперативной памяти или меньше';

  @override
  String get lowRamModeHintTitle => 'Включить режим экономии памяти?';

  @override
  String get lowRamModeHintBody =>
      'На этом устройстве 4 ГБ оперативной памяти или меньше. В режиме экономии памяти Mekuru занимает меньше памяти, поэтому Android реже закрывает его, когда вы переключаетесь между приложениями. Отключаются перевод предложений, OCR на устройстве, улучшенный словарь фуриганы и анимация. Изменить это можно в разделе «Настройки» › «Режим экономии памяти».';

  @override
  String get lowRamModeHintDontShowAgain => 'Больше не показывать';

  @override
  String get lowRamModeTurnOn => 'Включить';

  @override
  String get lowRamModeNotNow => 'Не сейчас';

  @override
  String get lowRamModeCloseBody =>
      'Улучшенный словарь фуриганы занимает около 250 МБ оперативной памяти, пока Mekuru не закроется. Закройте Mekuru, чтобы освободить её, а затем откройте снова.';

  @override
  String get lowRamModeCloseNow => 'Закрыть Mekuru';

  @override
  String get lowRamModeOffHere => 'Выключено в режиме экономии памяти';

  @override
  String get readerSearchTooltip => 'Поиск в книге';

  @override
  String get readerSearchHint => 'Искать в этой книге';

  @override
  String get readerSearchNoResults => 'В этой книге ничего не найдено';

  @override
  String readerSearchResultCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count совпадения',
      many: '$count совпадений',
      few: '$count совпадения',
      one: '$count совпадение',
    );
    return '$_temp0';
  }

  @override
  String readerSearchResultsCapped({required int count}) {
    return 'Показаны первые совпадения: $count';
  }

  @override
  String get mangaDetectSpreadsTitle => 'Определять развороты';

  @override
  String get mangaDetectSpreadsSubtitle =>
      'Показывать широкие страницы отдельно в режиме «Разворот»';

  @override
  String get mangaShiftSpreadsTitle => 'Сдвинуть пары на страницу';

  @override
  String get mangaShiftSpreadsSubtitle =>
      'Для книг, где страницы неправильно разбиты на пары';

  @override
  String get mangaBackgroundTitle => 'Фон';

  @override
  String get mangaBackgroundBlack => 'Чёрный';

  @override
  String get mangaBackgroundGray => 'Серый';

  @override
  String get mangaBackgroundWhite => 'Белый';

  @override
  String get mangaBackgroundAuto => 'Авто';

  @override
  String get mangaBackgroundBlur => 'Размытие';

  @override
  String get readerAddNote => 'Добавить заметку';

  @override
  String get libraryDeleteBookFailed =>
      'Не удалось удалить книгу. Она осталась в библиотеке. Попробуйте ещё раз.';

  @override
  String get readerBookmarkDeleteFailed =>
      'Не удалось удалить закладку. Попробуйте ещё раз.';

  @override
  String get readerHighlightDeleteFailed =>
      'Не удалось удалить выделение. Попробуйте ещё раз.';

  @override
  String get readerNoteSaveFailed =>
      'Не удалось сохранить заметку. Попробуйте ещё раз.';

  @override
  String get commonLoadFailed =>
      'Не удалось загрузить. Закройте Mekuru и откройте снова.';

  @override
  String get commonSearchFailed =>
      'Не удалось выполнить поиск. Попробуйте ещё раз.';

  @override
  String commonExportFailed({required String format}) {
    return 'Не удалось экспортировать $format. Попробуйте ещё раз.';
  }

  @override
  String get ocrDeleteFailed =>
      'Не удалось удалить текст OCR. Попробуйте ещё раз.';

  @override
  String get libraryConvertToMangaFailed =>
      'Не удалось преобразовать книгу. Попробуйте ещё раз.';

  @override
  String get libraryCoverChangeFailed =>
      'Не удалось сменить обложку. Попробуйте ещё раз.';

  @override
  String get libraryReadFolderFailed =>
      'Не удалось прочитать папку. Выберите её ещё раз.';

  @override
  String get backupFullJobExportDoneTitle => 'Копия создана';

  @override
  String get backupFullNotSavedTitle => 'Копия ещё не сохранена';

  @override
  String backupFullNotSaved({required String size}) {
    return 'Полная копия ($size) готова, но ещё не сохранена. Выберите, куда её сохранить.';
  }

  @override
  String get backupFullDiscardButton => 'Закрыть без сохранения';

  @override
  String get backupFullDiscardConfirm =>
      'Удалить эту копию? Вы её ещё нигде не сохранили.';

  @override
  String get backupFullJobRestoreDoneTitle => 'Всё готово к восстановлению';

  @override
  String get backupNotCreated =>
      'Не удалось создать копию. Попробуйте ещё раз.';

  @override
  String get backupExportNotFinished =>
      'Не удалось экспортировать копию. Попробуйте ещё раз.';

  @override
  String get backupFileNotOpened =>
      'Не удалось открыть файл. Попробуйте ещё раз.';

  @override
  String get backupRestoreNotFinished =>
      'Не удалось восстановить данные из копии. Попробуйте ещё раз.';

  @override
  String get backupTooNew =>
      'Эта копия создана в более новой версии Mekuru. Обновите Mekuru и попробуйте ещё раз.';

  @override
  String get backupFileUnreadable =>
      'Этот файл копии не удаётся прочитать. Выберите другой.';

  @override
  String get backupApplyNotFinished =>
      'Не удалось обновить книги из копии. Попробуйте ещё раз.';

  @override
  String get backupFullNotStarted =>
      'Не удалось начать создание полной копии. Попробуйте ещё раз.';

  @override
  String get backupFullRestoreNotStarted =>
      'Не удалось начать полное восстановление. Попробуйте ещё раз.';

  @override
  String get dictionaryManagerPendingBackupFailed =>
      'Не удалось применить настройки из копии. Попробуйте ещё раз.';

  @override
  String get libraryFavoriteChangeFailed =>
      'Не удалось изменить избранное. Попробуйте ещё раз.';

  @override
  String get libraryRenameBookFailed =>
      'Не удалось переименовать книгу. Попробуйте ещё раз.';

  @override
  String get libraryRenameCollectionFailed =>
      'Не удалось переименовать коллекцию. Попробуйте ещё раз.';

  @override
  String get libraryDeleteCollectionFailed =>
      'Не удалось удалить коллекцию. Попробуйте ещё раз.';

  @override
  String get libraryCreateCollectionFailed =>
      'Не удалось создать коллекцию. Попробуйте ещё раз.';

  @override
  String get libraryCollectionChangeFailed =>
      'Не удалось сохранить изменения в коллекциях. Попробуйте ещё раз.';

  @override
  String get mangaPageImageLoadFailed =>
      'Не удалось загрузить изображение этой страницы.';

  @override
  String get mangaReaderPagesMissing =>
      'Данные страниц этой манги пропали. Импортируйте мангу снова.';

  @override
  String get readerStoppedWhileOpening =>
      'При открытии книги произошёл сбой. Нажмите «Повторить», чтобы попробовать ещё раз.';

  @override
  String get readerBookFileUnreadable =>
      'Файл этой книги пропал или не читается. Импортируйте книгу снова.';

  @override
  String get readerCouldNotOpen =>
      'Не удалось открыть книгу. Нажмите «Повторить», чтобы попробовать ещё раз.';

  @override
  String get userDictionaryName => 'Мои определения';

  @override
  String get userDictionarySubtitle => 'Определения, которые вы добавили';

  @override
  String get userDictionaryDeleteBody =>
      'Удалить «Мои определения»?\nВсе определения, которые вы написали, будут потеряны. Это действие нельзя отменить.';

  @override
  String get userDefinitionAdd => 'Добавить своё определение';

  @override
  String get userDefinitionEdit => 'Изменить своё определение';

  @override
  String get userDefinitionTermLabel => 'Слово';

  @override
  String get userDefinitionReadingLabel => 'Чтение (необязательно)';

  @override
  String get userDefinitionDefinitionLabel => 'Определение';

  @override
  String userDefinitionDeleteTitle({required String term}) {
    return 'Удалить ваше определение слова «$term»?';
  }

  @override
  String get wordAudioPlayTooltip => 'Прослушать слово';

  @override
  String get wordAudioFailed => 'Не удалось воспроизвести это слово.';

  @override
  String wordAudioMobileBody({required String size}) {
    return 'Для озвучки слов нужен список слов ($size). Вы используете мобильный интернет или точку доступа, поэтому загрузка может расходовать трафик вашего тарифа.';
  }

  @override
  String get wordAudioTitle => 'Озвучка слов';

  @override
  String get wordAudioDescription =>
      'Слова из словаря читает вслух голос, созданный ИИ. Этот список слов скачивается один раз; затем звук каждого слова загружается, когда вы нажимаете на значок динамика. Тоновое ударение — токийское; у редких слов возможны ошибки.';

  @override
  String get wordAudioReady =>
      'Список слов установлен. Нажмите на значок динамика рядом со словом.';

  @override
  String get aboutWordAudioTitle => 'Озвучка слов';

  @override
  String get aboutWordAudioDescription =>
      'Озвучка слов создана ИИ с помощью Google Cloud Text-to-Speech. Это не запись живого голоса. Тоновое ударение — токийское; у редких слов возможны ошибки.';

  @override
  String get aboutWordAudioVoiceLabel => 'Голос: ';

  @override
  String get aboutWordAudioAccentsLabel => 'Тоновое ударение: ';

  @override
  String get aboutWordAudioOtherAccentsLabel => 'Ударение остальных слов: ';

  @override
  String get aboutWordAudioWordsLabel => 'Список слов: ';

  @override
  String get ankidroidDataSourceWordAudio => 'Озвучка слова';

  @override
  String get ankidroidWordAudioPreview => 'Аудио этого слова';

  @override
  String ankidroidPitchGraphPreview({required String readings}) {
    return 'График тонового ударения: $readings';
  }

  @override
  String get wordAudioAnkiFailed =>
      'Карточка отправлена без звука: не удалось добавить аудио этого слова.';

  @override
  String get wordAudioPackTitle => 'Озвучка слов без интернета';

  @override
  String get wordAudioPackDescription =>
      'Аудио всех слов на этом устройстве: динамик и карточки Anki работают без подключения.';

  @override
  String get wordAudioPackReady =>
      'Установлено. Озвучка слов работает без интернета.';

  @override
  String wordAudioPackWarning({required String size}) {
    return 'Размер загрузки — $size, файлы останутся на устройстве. Озвучка работает и без этого: тогда каждое слово загружается, когда вы нажимаете на значок динамика.';
  }

  @override
  String wordAudioPackMobileBody({required String size}) {
    return 'Размер набора для работы без интернета — $size. Вы используете мобильный интернет или точку доступа, поэтому загрузка может расходовать трафик вашего тарифа.';
  }

  @override
  String get wordAudioPackFailedTitle => 'Не удалось скачать озвучку слов';

  @override
  String get backgroundWorkWordAudio => 'Загрузка озвучки слов';

  @override
  String get dictionarySearchByRadical => 'Поиск по радикалам';

  @override
  String get radicalPickerHint => 'Нажимайте на части, которые видите в кандзи';

  @override
  String radicalPickerMatches({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString подходящих кандзи',
      many: '$countString подходящих кандзи',
      few: '$countString подходящих кандзи',
      one: '$countString подходящий кандзи',
    );
    return '$_temp0';
  }

  @override
  String get aboutRadkfileLabel => 'Поиск по радикалам (RADKFILE/KRADFILE): ';

  @override
  String get dictionarySearchByHandwriting => 'Нарисовать кандзи';

  @override
  String get handwritingHint =>
      'Напишите один кандзи, по возможности соблюдая порядок черт';

  @override
  String get handwritingUndoStroke => 'Отменить черту';

  @override
  String handwritingMobileDataBody({required String size}) {
    return 'Размер модели рукописного ввода — около $size. Вы используете мобильный интернет или точку доступа, поэтому загрузка может расходовать трафик вашего тарифа.';
  }

  @override
  String get downloadsHandwritingTitle => 'Распознавание рукописного ввода';

  @override
  String downloadsHandwritingDescription({required String size}) {
    return 'Рисуйте кандзи, чтобы найти их в словаре. Модель Google ML Kit, около $size';
  }

  @override
  String get downloadsHandwritingDownloaded =>
      'Рисуйте кандзи при поиске в словаре';

  @override
  String get downloadsDeleteHandwritingTooltip =>
      'Удалить модель рукописного ввода';

  @override
  String get downloadsDeleteHandwritingTitle =>
      'Удаление модели рукописного ввода';

  @override
  String get downloadsDeleteHandwritingBody =>
      'Удалить модель распознавания рукописного ввода? Её можно будет скачать снова.';

  @override
  String get downloadsHandwritingAttributionPrefix =>
      'Распознавание рукописного ввода: ';
}
