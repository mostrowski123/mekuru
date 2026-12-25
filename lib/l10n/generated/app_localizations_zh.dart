// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Mekuru';

  @override
  String get navLibrary => '书库';

  @override
  String get navDictionary => '词典';

  @override
  String get navVocabulary => '生词本';

  @override
  String get navYou => '我的';

  @override
  String get navRecent => '最近';

  @override
  String get navStats => '统计';

  @override
  String get navFreeBooks => '免费书籍';

  @override
  String get recentlyReadTitle => '最近阅读';

  @override
  String get recentlyReadEmpty => '你打开过的书会显示在这里。';

  @override
  String recentlyReadDaysAgo({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天前',
      one: '昨天',
      zero: '今天',
    );
    return '$_temp0';
  }

  @override
  String get settingsNavBarTitle => '导航栏';

  @override
  String get navBarEditorHint => '拖动可调整顺序。最多 5 个标签页。书库始终显示。隐藏的标签页可在设置中打开。';

  @override
  String get navBarLibraryNote => '始终显示';

  @override
  String get navBarYouNote => '同时隐藏“我的”和“设置”时，设置会出现在书库的顶部栏中。';

  @override
  String get settingsSectionHiddenTabs => '隐藏的标签页';

  @override
  String get commonHelp => '帮助';

  @override
  String get commonImport => '导入';

  @override
  String get commonOpenNow => '立即打开';

  @override
  String get commonCancel => '取消';

  @override
  String get commonClose => '关闭';

  @override
  String get commonSave => '保存';

  @override
  String get commonDelete => '删除';

  @override
  String get commonDownload => '下载';

  @override
  String get commonOpenDictionary => '打开词典';

  @override
  String get commonManageDictionaries => '管理词典';

  @override
  String get commonClearAll => '全部清除';

  @override
  String get commonClearSearch => '清除搜索';

  @override
  String get commonBack => '返回';

  @override
  String get commonRetry => '重试';

  @override
  String get commonOk => '确定';

  @override
  String get commonDone => '完成';

  @override
  String get commonUndo => '撤销';

  @override
  String get commonUnlock => '解锁';

  @override
  String get commonOpenSettings => '打开设置';

  @override
  String get commonOpenDownloads => '打开下载';

  @override
  String get commonGotIt => '知道了';

  @override
  String get settingsInfoTooltip => '这有什么作用？';

  @override
  String get commonNoFilePicker => '此设备没有文件选择器，因此 Mekuru 无法在此打开存储中的文件。';

  @override
  String get commonPickedFileUnreadable =>
      'Mekuru 无法读取你选择的文件。请重新选择，或从其他应用或文件夹中选择。';

  @override
  String ankidroidAlreadyInDeck({required String deck}) {
    return '已存在于“$deck”';
  }

  @override
  String libraryBatchImportProgress({
    required int current,
    required int total,
  }) {
    return '正在导入第 $current 个，共 $total 个…';
  }

  @override
  String libraryImportedBooks({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已导入 $count 本书',
      one: '已导入 $count 本书',
    );
    return '$_temp0';
  }

  @override
  String libraryImportPartial({required int succeeded, required int total}) {
    return '已导入 $succeeded 个，共 $total 个。';
  }

  @override
  String libraryImportFailedFile({
    required String file,
    required String reason,
  }) {
    return '无法导入 $file：$reason';
  }

  @override
  String get libraryImportReasonPasswordProtected => '此文件受密码保护。';

  @override
  String get libraryImportReasonSolidRar =>
      '此 RAR 文件使用旧版 RAR 的固实压缩，Mekuru 无法打开。请将页面重新打包为 CBZ（ZIP）文件后再导入。';

  @override
  String get libraryImportReasonDamaged => '文件已损坏或格式不正确。';

  @override
  String get libraryImportReasonNoPages => '未找到任何页面或图片。';

  @override
  String libraryImportReasonImagesMissing({required String folder}) {
    return '未找到页面图片。请将图片放在此文件旁名为“$folder”的文件夹中。';
  }

  @override
  String get libraryImportReasonInICloud =>
      '部分文件仍在 iCloud 中，无法下载。请在“文件”App 中按住该文件夹，轻点“立即下载”，然后重新导入。';

  @override
  String get libraryImportReasonUnsupported => '不支持此文件类型。';

  @override
  String get libraryImportReasonDictionary => '这是词典，不是书籍。请在“词典管理”中导入。';

  @override
  String get libraryImportReasonBackup => '这是 Mekuru 的备份，不是书籍。请在设置的“备份与恢复”中恢复。';

  @override
  String get libraryImportReasonUnreadable => '无法读取该文件。';

  @override
  String get libraryImportReasonUnknown => '出了点问题。';

  @override
  String librarySortTooltip({required String label}) {
    return '排序：$label';
  }

  @override
  String get libraryEmptyTitle => '你的书库已准备好迎接第一本书';

  @override
  String get libraryEmptySubtitle => '导入一些可阅读的内容，安装词典，几分钟内就可以开始保存单词。';

  @override
  String get libraryFreeBooksLink => '浏览免费书籍';

  @override
  String get libraryImportEpub => '导入EPUB';

  @override
  String get libraryImportManga => '导入漫画';

  @override
  String get libraryGetDictionaries => '获取词典';

  @override
  String get libraryContinueReading => '继续阅读';

  @override
  String get libraryRestoreBackup => '恢复备份';

  @override
  String get librarySupportedMediaTitle => '支持的媒体格式';

  @override
  String get libraryEpubBooksTitle => 'EPUB电子书';

  @override
  String get libraryEpubBooksDescription =>
      '支持标准.epub文件。点击“+”按钮并选择“导入EPUB”即可从设备添加。';

  @override
  String get libraryMokuroTitle => 'Mokuro漫画';

  @override
  String get libraryMokuroDescription =>
      '通过选择文件夹，然后选择.mokuro或.html文件来导入漫画。页面图片将从同名的相邻文件夹加载。';

  @override
  String get libraryMokuroFormatDescription =>
      '.mokuro文件由mokuro工具生成，该工具对漫画页面进行OCR以提取日文文本。';

  @override
  String get libraryLearnHowToCreateMokuroFiles => '了解如何创建.mokuro文件';

  @override
  String get librarySortBy => '排序方式';

  @override
  String get librarySortDateImported => '导入日期';

  @override
  String get librarySortRecentlyRead => '最近阅读';

  @override
  String get librarySortAlphabetical => '按字母顺序';

  @override
  String get libraryImportTitle => '导入';

  @override
  String get libraryImportEpubSubtitle => '导入EPUB文件';

  @override
  String get libraryLargeImportWarnTitle => '书籍较大';

  @override
  String libraryLargeImportWarnBody({required int sizeMb}) {
    return '所选的最大书籍为 $sizeMb MB。此设备内存有限，过大的书籍可能无法在阅读器中打开。仍要导入吗？';
  }

  @override
  String get libraryLargeImportWarnAction => '仍然导入';

  @override
  String get libraryFileNameTooLong => '文件名过长，无法打开。请将文件重命名为较短的名称，然后重试。';

  @override
  String get libraryImportMangaSubtitle => '选择漫画压缩包或 Mokuro 文件夹';

  @override
  String get libraryImportPdf => '导入 PDF';

  @override
  String get libraryImportPdfSubtitle => '导入 PDF 文件';

  @override
  String get pdfScannedTitle => '这个 PDF 看起来是扫描件';

  @override
  String pdfScannedBody({required String title}) {
    return 'Mekuru 在“$title”中找不到可读取的文字：它的页面是图片，就像扫描件一样，所以暂时无法点击其中的词语。你仍然可以逐页阅读。\n\n用文字制作的 PDF（例如大多数电子书）可以直接使用。对于扫描件，OCR（Pro 功能）可以识别其中的文字，让词语可以点击。';
  }

  @override
  String libraryImportFromServer({required String serverName}) {
    return '从 $serverName 下载';
  }

  @override
  String get libraryImportMangaTitle => '导入漫画';

  @override
  String get libraryImportMangaDescription =>
      '请选择要导入漫画压缩包（CBZ、CBR、ZIP 或 RAR）还是 Mokuro 导出的文件夹。';

  @override
  String get libraryImportMokuroFolder => 'Mokuro 文件夹';

  @override
  String get libraryImportMokuroFolderSubtitle =>
      '请选择包含 .mokuro 或 .html 文件及其图片文件夹或压缩包的文件夹，子文件夹也会被搜索。';

  @override
  String get libraryWhatIsMokuro => '什么是 Mokuro？';

  @override
  String get libraryImportCbzArchive => '漫画压缩包';

  @override
  String get libraryImportCbzArchiveSubtitle =>
      '导入包含漫画页面的 .cbz、.cbr、.zip 或 .rar 文件';

  @override
  String get libraryImportedWithoutOcrMessage =>
      '已导入，但未包含 OCR。要获得文本覆盖层，请导入外部 OCR 输出（如 .mokuro）。';

  @override
  String get libraryCouldNotOpenMokuroProjectPage => '无法打开 Mokuro 项目页面。';

  @override
  String get libraryNoMangaManifestFound =>
      '在选定的文件夹及其子文件夹中未找到 .mokuro 或 .html 文件。';

  @override
  String get librarySelectedFolder => '已选择文件夹';

  @override
  String libraryMangaFilesFound({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '找到$count个漫画文件',
      one: '找到$count个漫画文件',
    );
    return '$_temp0';
  }

  @override
  String get dictionarySearchHint => '可用汉字、假名或罗马音搜索...';

  @override
  String get dictionaryNoDictionariesTitle => '尚未导入词典';

  @override
  String get dictionaryNoDictionariesSubtitle =>
      '安装入门词包或导入你自己的 Yomitan 词典后即可开始搜索。';

  @override
  String get dictionaryRecommendedStarterPack => '推荐入门词包';

  @override
  String get dictionaryNoEnabledTitle => '你的词典已关闭';

  @override
  String get dictionaryNoEnabledSubtitle => '至少启用一个词典以完成查词，或安装推荐入门词包。';

  @override
  String get dictionaryEnableDictionaries => '启用词典';

  @override
  String get dictionaryStarterPack => '入门词包';

  @override
  String get dictionaryNoResultsFound => '未找到结果。';

  @override
  String get dictionarySearchForAWord => '查找单词';

  @override
  String get dictionarySearchForAWordSubtitle => '可输入汉字、平假名、片假名或罗马音';

  @override
  String get dictionaryRecent => '最近';

  @override
  String dictionarySavedWord({required String expression}) {
    return '已保存“$expression”';
  }

  @override
  String get dictionaryWordAlreadyExistsInVocab => '单词已存在于词汇列表';

  @override
  String dictionaryCopiedWord({required String expression}) {
    return '已复制“$expression”';
  }

  @override
  String get dictionaryWordAlreadyExistsInAnki => '单词已存在于默认牌组';

  @override
  String dictionaryAddedToAnki({required String expression}) {
    return '已将“$expression”添加到Anki';
  }

  @override
  String dictionarySentToAnkiMobile({required String expression}) {
    return '已将“$expression”发送到AnkiMobile';
  }

  @override
  String get dictionaryCopyTooltip => '复制';

  @override
  String get dictionaryAlreadyInAnkiTooltip => '已在默认Anki牌组。长按可强制添加';

  @override
  String get dictionaryCheckingAnkiTooltip => '正在检查默认Anki牌组';

  @override
  String dictionarySendToAnkiTooltip({required String app}) {
    return '发送到$app';
  }

  @override
  String get dictionaryAlreadyInVocabTooltip => '已在单词本';

  @override
  String get dictionarySaveToVocabularyTooltip => '保存到单词本';

  @override
  String get dictionaryVeryCommon => '非常常见';

  @override
  String get dictionaryCommon => '常见';

  @override
  String get dictionaryUncommon => '不常见';

  @override
  String get dictionaryRare => '罕见';

  @override
  String get dictionaryOnyomiLabel => '音读：';

  @override
  String get dictionaryKunyomiLabel => '训读：';

  @override
  String dictionaryKanjiStrokeCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count画',
      one: '$count画',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryAnimateStrokeOrderTooltip => '演示笔顺';

  @override
  String get vocabularySearchSavedWordsHint => '搜索已保存单词';

  @override
  String get vocabularyExportCsvTooltip => '导出CSV';

  @override
  String get vocabularyEmptyTitle => '还没有已保存的单词';

  @override
  String get vocabularyEmptySubtitle => '通过词典查询或阅读时保存单词，它们会带有上下文显示在这里。';

  @override
  String vocabularyNoMatches({required String query}) {
    return '未找到与“$query”匹配的内容';
  }

  @override
  String get vocabularyNoMatchesSubtitle => '请尝试表达、读音或释义片段。';

  @override
  String vocabularySelectedCount({required int count}) {
    return '已选$count个';
  }

  @override
  String get vocabularyDeselectAllTooltip => '取消全选';

  @override
  String get vocabularySelectAllTooltip => '全选';

  @override
  String get vocabularyExportSelectedTooltip => '导出已选';

  @override
  String get vocabularyCsvExported => 'CSV 已导出';

  @override
  String get vocabularyNoDefinition => '暂无释义';

  @override
  String get vocabularyContextLabel => '上下文：';

  @override
  String vocabularyAddedOn({required String date}) {
    return '添加时间：$date';
  }

  @override
  String get vocabularyTabSaved => '已保存';

  @override
  String get vocabularyTabLookedUp => '查过的词';

  @override
  String get vocabularySearchLookedUpHint => '搜索查过的单词';

  @override
  String vocabularyLookedUpTimes({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查过 $count 次',
      one: '查过 $count 次',
    );
    return '$_temp0';
  }

  @override
  String get vocabularySortMostLookedUp => '查询最多';

  @override
  String get vocabularyHistoryEmptyTitle => '还没有查过的单词';

  @override
  String get vocabularyHistoryEmptySubtitle =>
      '阅读时点按的单词会列在这里，方便你再次找到，并保存想学的单词。';

  @override
  String get vocabularyClearHistory => '清除历史记录';

  @override
  String get vocabularyClearHistoryBody => '列表中所有查过的单词都会被移除。已保存的单词会保留。';

  @override
  String vocabularyDeletedWord({required String expression}) {
    return '已删除“$expression”';
  }

  @override
  String ocrPagesProgress({required int completed, required int total}) {
    return '$completed/$total 页';
  }

  @override
  String ocrEtaSecondsRemaining({required int seconds}) {
    return '约剩余 $seconds 秒';
  }

  @override
  String ocrEtaMinutesRemaining({required int minutes}) {
    return '约剩余 $minutes 分钟';
  }

  @override
  String ocrEtaHoursMinutesRemaining({
    required int hours,
    required int minutes,
  }) {
    return '约剩余 $hours 小时 $minutes 分钟';
  }

  @override
  String get ocrPaused => 'OCR 已暂停';

  @override
  String get ocrComplete => 'OCR 完成';

  @override
  String get ocrFailed => 'OCR 失败';

  @override
  String get ocrTapForDetails => '点击查看详情';

  @override
  String get ocrCustomServerRequiredTitle => '需要自定义 OCR 服务器';

  @override
  String get ocrCustomServerRequiredBody =>
      '远程漫画 OCR 现在需要使用您自己的服务器。请在设置中添加自定义 OCR 服务器地址和匹配的共享密钥。';

  @override
  String get ocrCustomServerKeyRequiredTitle => '需要自定义服务器设置';

  @override
  String get ocrCustomServerKeyRequiredBody =>
      '自定义 OCR 服务器需要共享密钥。请在自定义 OCR 服务器设置中输入与您的服务器一致的 AUTH_API_KEY。';

  @override
  String get proTitle => '专业版';

  @override
  String get proPurchaseConfirmed => '您的购买已确认！';

  @override
  String get proUnlockOnceTitle => '一次性解锁专业版';

  @override
  String get proStatusUnlocked => '已解锁';

  @override
  String get proStatusLocked => '未解锁';

  @override
  String get proUnlockDescription => '一次性购买，解锁阅读增强功能。';

  @override
  String get proRestorePurchase => '恢复购买';

  @override
  String get proFeatureAutoCropTitle => '自动裁边';

  @override
  String get proFeatureAutoCropDescription => '每本书设置一次后，自动裁剪漫画页面的空白边缘。';

  @override
  String get proFeatureHighlightsTitle => '书籍高亮';

  @override
  String get proFeatureHighlightsDescription => '在阅读 EPUB 书籍时保存并回顾高亮内容。';

  @override
  String get proFeatureLocalOcrTitle => '设备端 OCR';

  @override
  String get proFeatureLocalOcrDescription =>
      '在手机上使用 kha-white 的 manga-ocr 模型和 Comic Text Detector 离线识别漫画文字。这是一项繁重的工作：速度因手机而异，差别很大，而且很耗电。购买前请先测试你的设备。';

  @override
  String get proFeatureLocalOcrDescriptionIos =>
      '使用 Apple 文字识别在设备上离线识别漫画文字。即使离开 Mekuru，扫描也会继续；如果被 iOS 停止，扫描会暂停。';

  @override
  String get proFeatureCustomOcrTitle => '自定义 OCR 服务器';

  @override
  String get proFeatureCustomOcrDescription => '使用你自己的服务器和共享密钥进行远程漫画 OCR。';

  @override
  String get proServerRepo => '服务器仓库';

  @override
  String get proActiveTitle => '您已拥有 Mekuru Pro';

  @override
  String get proActiveSubtitle => '您的购买已在此设备上生效，所有 Pro 功能均已解锁。';

  @override
  String get proUnlock => '解锁 Pro 版';

  @override
  String proUnlockWithPrice({required String price}) {
    return '解锁 Pro 版 $price';
  }

  @override
  String get downloadsTitle => '下载';

  @override
  String get downloadsRecommendedStarterPackTitle => '推荐入门包';

  @override
  String get downloadsRecommendedStarterPackSubtitle =>
      '一起安装 Jitendex 和词频数据，实现最快速设置。';

  @override
  String get downloadsStarterPackJmdict => 'JMdict 英文版';

  @override
  String get downloadsStarterPackWordFrequency => '词频';

  @override
  String downloadsStarterPackMobileDataBody({required String size}) {
    return '这些词典大小约为 $size。你正在使用移动数据或热点，下载可能会消耗你的流量。';
  }

  @override
  String get downloadsInstallStarterPack => '安装入门包';

  @override
  String get downloadsSectionDictionaries => '词典';

  @override
  String get downloadsSectionAssets => '资源';

  @override
  String downloadsDownloadingPercent({required int percent}) {
    return '正在下载…$percent%';
  }

  @override
  String get downloadsImporting => '正在导入…';

  @override
  String get downloadsExtractingFiles => '正在解压文件…';

  @override
  String get downloadsJpdbAttribution => '词频数据来自 JPDB（jpdb.io），由 Kuuuube 分发。';

  @override
  String get commonListSeparator => '、';

  @override
  String get downloadsEdrdgAttributionSuffix =>
      ' 由电子词典研究开发组（EDRDG）制作，采用 CC BY-SA 4.0 许可。';

  @override
  String get downloadsKanjiVgAttributionPrefix => '汉字笔顺数据来自 ';

  @override
  String get downloadsKanjiVgAttributionSuffix =>
      '（Ulrich Apel），采用 CC BY-SA 3.0 许可。';

  @override
  String get downloadsUniDicAttributionPrefix => '由 ';

  @override
  String get downloadsUniDicAttributionSuffix =>
      '（NINJAL）提供支持，以 BSD/GPL/LGPL 三重许可发布。';

  @override
  String get downloadsKanjiStrokeOrderTitle => '汉字笔顺';

  @override
  String downloadsKanjiStrokeOrderDownloaded({required int count}) {
    return '已下载 $count 个笔顺文件';
  }

  @override
  String get downloadsKanjiStrokeOrderDescription => '从 KanjiVG 下载汉字笔顺数据';

  @override
  String downloadsKanjiStrokeOrderMobileDataBody({required String size}) {
    return '笔顺数据大小约为 $size。你正在使用移动数据或热点，下载可能会消耗你的流量。';
  }

  @override
  String get downloadsDeleteKanjiDataTooltip => '删除汉字数据';

  @override
  String get downloadsDeleteKanjiDataTitle => '删除汉字数据';

  @override
  String get downloadsDeleteKanjiDataBody => '删除所有已下载的汉字笔顺文件？您可以稍后重新下载。';

  @override
  String get downloadsWordFrequencyDownloaded => '词频数据已下载';

  @override
  String get downloadsWordFrequencyDescription => '下载词频数据，用于搜索排名';

  @override
  String get downloadsDeleteFrequencyDataTooltip => '删除词频数据';

  @override
  String get downloadsDeleteFrequencyDataTitle => '删除词频数据';

  @override
  String get downloadsDeleteFrequencyDataBody =>
      '删除词频数据？搜索结果将不再按词频排序。您可以稍后重新下载。';

  @override
  String get downloadsJmdictDownloaded => '日英词典已下载';

  @override
  String get downloadsJmdictDescription => '下载日英词典';

  @override
  String get downloadsDeleteJmdictTooltip => '删除 JMdict';

  @override
  String get downloadsChooseJmdictVariant => '选择 JMdict 版本';

  @override
  String get downloadsJmdictStandardSubtitle => '标准词典（约 15 MB）';

  @override
  String get downloadsJmdictExamplesTitle => 'JMdict 英文带例句';

  @override
  String get downloadsJmdictExamplesSubtitle => '包含例句（约 18 MB）';

  @override
  String get downloadsDeleteJmdictTitle => '删除 JMdict';

  @override
  String get downloadsDeleteJmdictBody => '删除 JMdict 及其所有词条？您可以稍后重新下载。';

  @override
  String get downloadsKanjidicDownloaded => '汉字字典已下载';

  @override
  String get downloadsKanjidicDescription => '下载汉字字典';

  @override
  String get downloadsDeleteKanjidicTooltip => '删除 KANJIDIC';

  @override
  String get downloadsDeleteKanjidicTitle => '删除 KANJIDIC';

  @override
  String get downloadsDeleteKanjidicBody => '删除 KANJIDIC 及其所有词条？您可以稍后重新下载。';

  @override
  String get downloadsEnhancedFuriganaTitle => '增强振假名词典';

  @override
  String get downloadsEnhancedFuriganaInstalled => '已启用。如果更改尚未生效，请重启应用。';

  @override
  String get downloadsEnhancedFuriganaUseTitle => '使用增强词典';

  @override
  String get downloadsEnhancedFuriganaUseSubtitle =>
      '这只影响读音的准确度，不会显示或隐藏振假名。如果点按单词失效，请将其关闭；下载的词典会保留，可随时重新启用。重启应用后生效。';

  @override
  String get downloadsEnhancedFuriganaDescription =>
      '提高生成振假名和查词的读音准确度（约 10,000 个额外词条）。不会开启或关闭振假名显示。下载 45 MB，占用 250 MB 存储空间。';

  @override
  String get downloadsEnhancedFuriganaRemoveTooltip => '移除增强词典';

  @override
  String downloadsEnhancedFuriganaDownloadingPercent({required int percent}) {
    return '正在下载增强词典... $percent%';
  }

  @override
  String get downloadsEnhancedFuriganaExtracting => '正在解压...';

  @override
  String get downloadsEnhancedFuriganaConfirmRemoveTitle => '移除增强词典？';

  @override
  String get downloadsEnhancedFuriganaConfirmRemoveBody =>
      '此操作将释放约 250 MB 存储空间。下次启动时，应用将回退至内置词典。您可以稍后从此页面重新下载。';

  @override
  String get commonClear => '清除';

  @override
  String get commonShow => '显示';

  @override
  String get commonHide => '隐藏';

  @override
  String get commonSubmit => '提交';

  @override
  String get commonLoading => '加载中...';

  @override
  String get commonError => '错误';

  @override
  String get commonRestore => '恢复';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsSectionGeneral => '通用';

  @override
  String get settingsAppLanguageTitle => '应用语言';

  @override
  String settingsAppLanguageSystemValue({required String language}) {
    return '系统默认（$language）';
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
  String get settingsSectionAppearance => '外观';

  @override
  String get settingsSectionDictionary => '词典';

  @override
  String get settingsSectionVocabularyExport => '词汇与导出';

  @override
  String get settingsSectionServerSync => '服务器同步';

  @override
  String get settingsServerSyncTitle => '图书服务器';

  @override
  String get settingsServerSyncSubtitle => '浏览并同步 Komga 或 Kavita';

  @override
  String get settingsSectionPro => '专业版';

  @override
  String get settingsSectionDownloads => '下载';

  @override
  String get settingsSectionBackupRestore => '备份与恢复';

  @override
  String get settingsSectionAboutFeedback => '关于与反馈';

  @override
  String get settingsStartupScreenTitle => '启动界面';

  @override
  String get settingsStartupScreenLastRead => '上次阅读';

  @override
  String get settingsThemeTitle => '主题';

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsThemeSystemDefault => '系统默认';

  @override
  String get settingsColorThemeTitle => '配色主题';

  @override
  String get settingsPureBlackTitle => '纯黑深色主题';

  @override
  String get settingsPureBlackSubtitle => '适用于 AMOLED 屏幕：深色模式和阅读器深色页面使用纯黑背景';

  @override
  String get settingsLibraryColumnsTitle => '书库列数';

  @override
  String get settingsLibraryColumnsAuto => '自动';

  @override
  String get settingsColorThemeMekuruRed => 'Mekuru红';

  @override
  String get settingsColorThemeIndigo => '靛蓝';

  @override
  String get settingsColorThemeTeal => '青色';

  @override
  String get settingsColorThemeDeepPurple => '深紫色';

  @override
  String get settingsColorThemeBlue => '蓝色';

  @override
  String get settingsColorThemeGreen => '绿色';

  @override
  String get settingsColorThemeOrange => '橙色';

  @override
  String get settingsColorThemePink => '粉色';

  @override
  String get settingsColorThemeBlueGrey => '蓝灰色';

  @override
  String get settingsFontSizeTitle => '字体大小';

  @override
  String settingsPointsValue({required int points}) {
    return '$points 磅';
  }

  @override
  String get settingsColorModeTitle => '色彩模式';

  @override
  String get settingsColorModeNormal => '正常';

  @override
  String get settingsColorModeSepia => '仿古色';

  @override
  String get settingsColorModeDark => '深色';

  @override
  String get settingsFontFamilyTitle => '字体';

  @override
  String get settingsFontFamilyBook => '书籍默认';

  @override
  String get settingsFontFamilyMincho => '明朝体';

  @override
  String get settingsFontFamilyGothic => '黑体';

  @override
  String get settingsFontAdd => '添加字体…';

  @override
  String get settingsFontAddNotAFont => '此文件不是字体。';

  @override
  String get settingsFontAddCollection => '不支持字体集（.ttc）。请选择 .ttf 或 .otf 文件。';

  @override
  String get settingsFontAddTooLarge => '此字体太大（超过 29.99 MB）。';

  @override
  String get settingsFontAddFailed => '无法添加此字体。';

  @override
  String get settingsFontRemoveTooltip => '移除字体';

  @override
  String get settingsFontRemoveTitle => '移除字体？';

  @override
  String settingsFontRemoveBody({required String name}) {
    return '“$name”将从 Mekuru 中移除。你添加它时所用的文件不受影响。';
  }

  @override
  String get settingsSepiaIntensityTitle => '仿古色强度';

  @override
  String get settingsKeepScreenOnTitle => '保持屏幕常亮';

  @override
  String get settingsKeepScreenOnSubtitle => '阅读时防止屏幕休眠';

  @override
  String settingsHorizontalMarginValue({required int pixels}) {
    return '左右边距：${pixels}px';
  }

  @override
  String settingsVerticalMarginValue({required int pixels}) {
    return '上下边距：${pixels}px';
  }

  @override
  String get settingsLineSpacingTitle => '行距';

  @override
  String get settingsLetterSpacingTitle => '字距';

  @override
  String get settingsSpacingBook => '书籍默认';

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
  String get settingsSwipeSensitivityTitle => '滑动灵敏度';

  @override
  String settingsPercentValue({required int percent}) {
    return '$percent%';
  }

  @override
  String get settingsSwipeSensitivityHint => '数值越低滑动所需手指移动越小';

  @override
  String get settingsManageDictionariesSubtitle => '导入、排序、启用/禁用';

  @override
  String get settingsLookupFontSizeTitle => '查词字体大小';

  @override
  String get settingsFilterRomanLetterEntriesTitle => '隐藏英文词头';

  @override
  String get settingsFilterRomanLetterEntriesSubtitle =>
      '搜索“dog”时显示“犬”，而不是英文单词“dog”';

  @override
  String get settingsAutoFocusSearchTitle => '自动聚焦搜索框';

  @override
  String get settingsAutoFocusSearchSubtitle => '切换到词典页时自动打开键盘';

  @override
  String settingsAnkiDroidIntegrationTitle({required String app}) {
    return '$app 集成';
  }

  @override
  String get settingsAnkiDroidIntegrationSubtitle => '配置笔记类型、牌组和字段映射';

  @override
  String get settingsProUnavailableSubtitle => '专业版服务暂时不可用。';

  @override
  String get settingsProSubtitle => '解锁自动裁边、书籍高亮和漫画 OCR';

  @override
  String get settingsWhiteThresholdTitle => '白色阈值';

  @override
  String settingsWhiteThresholdSubtitle({required int threshold}) {
    return '$threshold（值越低，忽略更多近白杂质）';
  }

  @override
  String get settingsCustomOcrServerTitle => '自定义 OCR 服务器';

  @override
  String get settingsCustomOcrServerNotConfigured => '未配置。请添加您的服务器 URL 和共享密钥。';

  @override
  String settingsCustomOcrServerConfigured({required String url}) {
    return '$url\n请使用您服务器配置的相同共享密钥。';
  }

  @override
  String get settingsCustomOcrServerUrlLabel => '服务器 URL';

  @override
  String get settingsCustomOcrServerUrlHint => 'http://192.168.1.100:8000';

  @override
  String get settingsCustomOcrServerLearnHow => '了解如何运行自有服务器';

  @override
  String get settingsCustomOcrServerTestAction => '测试连接';

  @override
  String get settingsCustomOcrServerTesting => '正在测试连接...';

  @override
  String settingsCustomOcrServerHealthy({required String status}) {
    return '已连接。/health 返回状态：$status。';
  }

  @override
  String get settingsCustomOcrServerKeyLabel => '自定义共享密钥';

  @override
  String get settingsCustomOcrServerKeyHint => '需要 AUTH_API_KEY';

  @override
  String get settingsCustomOcrServerDescription =>
      '请填写与您的 OCR 服务器相同的 AUTH_API_KEY。Mekuru 会以 Authorization: Bearer <key> 的形式发送远程漫画 OCR 请求。';

  @override
  String get settingsCustomOcrServerUrlRequired => '请输入服务器 URL。';

  @override
  String get settingsCustomOcrServerUrlInvalid =>
      '请输入完整的 http:// 或 https:// 服务器 URL。';

  @override
  String get settingsCustomOcrServerUrlSpacesOrSymbols =>
      '请删除服务器地址中的空格和 < > 等符号。';

  @override
  String get settingsCustomOcrServerAllowSelfSigned => '接受自签名证书';

  @override
  String get settingsCustomOcrServerAllowSelfSignedSubtitle =>
      '适用于使用自有证书的 https:// 服务器。Mekuru 将接受该服务器出示的任何证书。';

  @override
  String get settingsCustomOcrServerKeyRequired => '自定义服务器需要共享密钥。';

  @override
  String get settingsDownloadsSubtitle => '词典、汉字数据等';

  @override
  String get settingsBackupRestoreTitle => '备份与恢复';

  @override
  String get settingsBackupRestoreSubtitle => '备份和恢复您的数据';

  @override
  String get settingsSendFeedbackSubtitle => '报告错误或建议新功能';

  @override
  String get settingsFeedbackThanks => '感谢您的反馈！';

  @override
  String get settingsFeedbackFailed => '反馈发送失败，请重试。';

  @override
  String get settingsRateMekuruTitle => '为 Mekuru 评分';

  @override
  String get settingsRateMekuruSubtitle => '喜欢 Mekuru？写条评价吧';

  @override
  String get settingsDocumentationTitle => '文档';

  @override
  String get settingsDocumentationSubtitle => '指南和操作文章';

  @override
  String get settingsAboutMekuruTitle => '关于Mekuru';

  @override
  String get settingsAboutMekuruSubtitle => '版本、许可证等信息';

  @override
  String get feedbackTitle => '发送反馈';

  @override
  String get feedbackNameLabel => '姓名';

  @override
  String get feedbackNameHint => '你的名字';

  @override
  String get feedbackEmailLabel => '邮箱';

  @override
  String get feedbackEmailHint => 'your@email.com';

  @override
  String get feedbackMessageLabel => '留言';

  @override
  String get feedbackRequired => '（必填）';

  @override
  String get feedbackMessageHint => '请描述你的问题或功能建议...';

  @override
  String get feedbackMessageRequiredError => '请输入留言内容';

  @override
  String get backupTitle => '备份与恢复';

  @override
  String get backupSectionBackup => '阅读数据备份';

  @override
  String get backupCreateNowTitle => '创建阅读数据备份';

  @override
  String get backupCreateNowSubtitle =>
      '将您的设置、阅读进度、书签、高亮、词汇和统计保存到一个小巧的 .mekuru 文件中。不包含书籍、漫画和词典。';

  @override
  String get backupExportTitle => '导出阅读数据备份（.mekuru）';

  @override
  String get backupExportSubtitle => '将最新的阅读数据备份保存到您选择的文件。';

  @override
  String get backupScopeNoteTitle => '两种备份';

  @override
  String get backupScopeNoteBody =>
      '阅读数据备份（.mekuru）：一个小文件，包含您的设置、词典排序、书签、高亮、词汇和阅读统计。导入时会与 Mekuru 中已有的数据合并。完整备份（.zip）：包含全部内容，包括您的书籍、漫画和词典。恢复时会替换此设备上 Mekuru 中的所有内容。';

  @override
  String get backupScopeNoteRestore =>
      '导入阅读数据后，重新导入相同的 EPUB 或漫画内容，其记录就会恢复。阅读时长记录仅在此设备尚无记录时才会恢复；词汇统计则会与现有数据合并。匹配的词典设置可稍后在“词典管理”中应用。';

  @override
  String get backupAutoBackupIntervalTitle => '自动备份间隔';

  @override
  String get backupIntervalOff => '关闭';

  @override
  String get backupIntervalDaily => '每日';

  @override
  String get backupIntervalWeekly => '每周';

  @override
  String get backupImportFileTitle => '导入阅读数据（.mekuru）';

  @override
  String get backupImportFileSubtitle =>
      '将 .mekuru 文件中的设置、进度、书签、高亮和词汇合并到 Mekuru 中。重新导入相同的 EPUB 或漫画内容即可恢复其记录。';

  @override
  String get backupSectionHistory => '阅读数据备份历史';

  @override
  String get backupNoBackupsYet => '暂无阅读数据备份';

  @override
  String get backupCreatedSuccess => '阅读数据备份已创建';

  @override
  String get backupNoBackupsToExport => '没有可导出的阅读数据备份，请先创建。';

  @override
  String get backupExportedSuccess => '阅读数据备份已导出';

  @override
  String get backupInvalidFile => '请选择一个 .mekuru 阅读数据备份文件。';

  @override
  String backupBooksUpdatedFromBackup({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 本书已通过备份更新',
      one: '$count 本书已通过备份更新',
    );
    return '$_temp0';
  }

  @override
  String get backupConflictDialogTitle => '书籍冲突';

  @override
  String get backupConflictDialogBody => '以下书籍已存在阅读数据。请选择要用备份数据覆盖的书籍：';

  @override
  String backupConflictInBackup({required String progress}) {
    return '备份中：$progress';
  }

  @override
  String backupConflictOnDevice({required String progress}) {
    return '此设备上：$progress';
  }

  @override
  String get backupConflictSkipAll => '全部跳过';

  @override
  String backupConflictOverwriteSelected({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '覆盖 $count 本',
      one: '覆盖 $count 本',
    );
    return '$_temp0';
  }

  @override
  String get backupBookTypeEpub => 'EPUB';

  @override
  String get backupBookTypeManga => '漫画';

  @override
  String get backupRestoreSummarySettingsRestored => '设置已恢复';

  @override
  String get backupRestoreSummarySettingsPartial => '部分设置无法恢复';

  @override
  String backupRestoreSummaryWords({required int added, required int skipped}) {
    return '已添加 $added 个单词，跳过 $skipped 个';
  }

  @override
  String backupRestoreSummaryBooksRestored({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 本书已恢复',
      one: '$count 本书已恢复',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreSummaryBooksPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 本书正在等待重新导入相同的 EPUB 或漫画内容',
      one: '$count 本书正在等待重新导入相同的 EPUB 或漫画内容',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreComplete => '恢复完成';

  @override
  String get backupRestoreDialogTitle => '导入阅读数据？';

  @override
  String backupRestoreDialogBody({required String fileName}) {
    return '这会将 $fileName 中的设置和阅读数据合并到 Mekuru 中：书签、高亮、词汇表和进度。它不会恢复书籍、漫画或词典文件。导入后，请重新导入相同的 EPUB 或漫画内容以找回其记录。阅读时长记录仅在此设备尚无记录时才会恢复；词汇统计则会与现有数据合并。您当前的设置将被覆盖。';
  }

  @override
  String get backupQueueDictionaryPreferencesTitle => '将此备份中的词典设置加入队列';

  @override
  String get backupQueueDictionaryPreferencesBody => '之后可在词典管理中应用匹配词典的排序和启用状态。';

  @override
  String backupRestoreSummaryDictionaryPreferencesQueued({
    required int matching,
    required int missing,
  }) {
    return '词典设置已加入队列：$matching 项可应用，$missing 项缺失并将跳过';
  }

  @override
  String get backupRestoreSummaryDictionaryPreferencesSkipped => '词典设置未加入队列';

  @override
  String get backupDeleteDialogTitle => '删除备份？';

  @override
  String backupDeleteDialogBody({required String fileName}) {
    return '删除 $fileName？此操作无法撤销。';
  }

  @override
  String get backupHistoryTypeAuto => '自动备份';

  @override
  String get backupHistoryTypeManual => '手动备份';

  @override
  String get readerDismiss => '关闭';

  @override
  String get readerLoadTimeout => '阅读器加载时间过长。点击重试。';

  @override
  String get readerStorageFullPlaceNotSaved =>
      '此设备的存储空间已满，在你释放一些空间之前，Mekuru 无法保存这本书的阅读位置。';

  @override
  String get readerUserFontFailed => '无法加载此字体，正在显示书籍自带的字体。';

  @override
  String get readerVerticalTextNonNativeWarning => '此书最初未为竖排文本设计，可能会出现显示问题。';

  @override
  String get readerHorizontalTextNonNativeWarning =>
      '此书最初为竖排文本设计，横排模式下可能会出现显示问题。';

  @override
  String get readerBookmarkRemoved => '书签已移除';

  @override
  String get readerDictionaryLoading => '词典仍在加载中，请稍后再试。';

  @override
  String get readerDictionaryUnavailable => '词典加载失败。请重启应用后重试。';

  @override
  String get readerPageBookmarked => '已添加书签';

  @override
  String get readerTableOfContents => '目录';

  @override
  String get readerRemoveBookmarkTooltip => '移除书签';

  @override
  String get readerBookmarkPageTooltip => '添加书签';

  @override
  String get readerViewBookmarksTooltip => '查看书签';

  @override
  String get readerHighlightsTooltip => '高亮';

  @override
  String get readerQuickSettings => '快速设置';

  @override
  String get readerBrightnessFollowSystem => '跟随系统亮度';

  @override
  String get readerBrightnessTitle => '亮度';

  @override
  String get readerSettingsSectionDisplay => '显示';

  @override
  String get readerSettingsSectionBehavior => '行为';

  @override
  String get readerFuriganaTitle => '振假名';

  @override
  String get readerFuriganaOff => '关闭';

  @override
  String get readerFuriganaBook => '原书';

  @override
  String get readerFuriganaAllKanji => '所有汉字';

  @override
  String get readerFuriganaAboveLevel => 'JLPT';

  @override
  String get readerFuriganaJlptLevelTitle => '为高于此等级的汉字注音';

  @override
  String get readerSmallKanaFuriganaTitle => '振假名中的小假名';

  @override
  String get readerSmallKanaFuriganaSubtitle => '显示为 いっしょ，而不是 いつしよ';

  @override
  String get readerSmallKanaFuriganaInfo =>
      '有些旧书用正常大小的假名印刷振假名，所以「一緒」读作 いつしよ。开启后，书中的振假名与 Mekuru 自己对该词的读音一致时，会显示为 いっしょ。书的文件不会被修改。';

  @override
  String get readerAllSettingsTooltip => '所有设置';

  @override
  String get mangaSettingsSectionReading => '阅读';

  @override
  String get mangaSettingsSectionImage => '图像';

  @override
  String get mangaSettingsSectionLookup => '查词';

  @override
  String get mangaViewModeTitle => '浏览模式';

  @override
  String get readerAnimationsTitle => '动画效果';

  @override
  String get readerAnimationsSubtitle => '电子墨水屏建议关闭';

  @override
  String get settingsReadingTitle => '阅读器设置';

  @override
  String get settingsSectionReading => '阅读';

  @override
  String get settingsReadingSubtitle => '字号、颜色、页边距及漫画默认设置';

  @override
  String get settingsReadingSectionShared => '所有书籍';

  @override
  String get settingsReadingSectionEpub => 'EPUB';

  @override
  String get settingsReadingSectionManga => '漫画';

  @override
  String get settingsReadingEpubSubtitle => '文字、页面、振假名和操作';

  @override
  String get settingsReadingMangaSubtitle => '浏览模式、背景和翻页';

  @override
  String get settingsReadingLookupTitle => '词典面板';

  @override
  String get settingsReadingLookupSubtitle => '字号和透明度';

  @override
  String get settingsReadingBothTitle => 'EPUB 和漫画通用';

  @override
  String get settingsReadingBothSubtitle => '屏幕、动画效果和音量键';

  @override
  String get settingsReadingBothSubtitleIos => '屏幕和动画效果';

  @override
  String get settingsReadingHeaderText => '文字';

  @override
  String get settingsReadingHeaderPage => '页面';

  @override
  String get settingsReadingHeaderControls => '操作';

  @override
  String get settingsReadingHeaderDefaults => '默认设置';

  @override
  String get settingsReadingMangaDefaultsHint => '阅读某部漫画时更改后，该漫画会保留自己的设置。';

  @override
  String get readerVerticalTextTitle => '竖排文本';

  @override
  String get readerSplitVerticalTextTitle => '分栏竖排';

  @override
  String get readerSplitVerticalTextSubtitle => '每页显示上下两栏文本';

  @override
  String get readerTwoPageTitle => '宽屏双页显示';

  @override
  String get readerScrollViewTitle => '滚动视图';

  @override
  String get readerScrollViewSubtitle => '滑动浏览每一章，而不是翻页';

  @override
  String get readerThisBook => '本书';

  @override
  String get readerReadingDirectionTitle => '阅读方向';

  @override
  String get readerReadingDirectionRtl => '从右到左';

  @override
  String get readerReadingDirectionLtr => '从左到右';

  @override
  String get readerDisableLinksTitle => '禁用链接';

  @override
  String get readerDisableLinksSubtitle => '点击已链接的文本以查词，而不是跳转';

  @override
  String get readerHighlightSelectionTooltip => '高亮所选内容';

  @override
  String get commonCopy => '复制';

  @override
  String get commonContinue => '继续';

  @override
  String get commonNotSelected => '未选择';

  @override
  String get commonUnknown => '未知';

  @override
  String get commonRename => '重命名';

  @override
  String get commonTitleLabel => '标题';

  @override
  String get libraryBookmarksTitle => '书签';

  @override
  String get libraryChangeCoverAction => '更换封面';

  @override
  String get libraryExportFuriganaTitle => '导出为 EPUB';

  @override
  String get libraryExportFuriganaDialogTitle => '导出图书中的振假名';

  @override
  String get libraryExportFuriganaMatchBook => '与原书一致';

  @override
  String get libraryExportFuriganaAboveLevel => '高于 JLPT 等级的汉字';

  @override
  String get libraryExportFuriganaNone => '不添加（并移除原有）';

  @override
  String get libraryExportFuriganaAction => '导出';

  @override
  String get libraryExportFuriganaProgress => '正在准备 EPUB…';

  @override
  String get libraryExportFuriganaDone => '已导出 EPUB';

  @override
  String get libraryExportFuriganaUnavailable => '振假名引擎不可用，请稍后再试';

  @override
  String get libraryConvertToMangaTitle => '转换为漫画';

  @override
  String get libraryConvertToMangaSubtitle => '适用于每页都是一张图片的漫画 EPUB';

  @override
  String get libraryConvertToMangaConfirmTitle => '转换为漫画？';

  @override
  String get libraryConvertToMangaConfirmBody =>
      '转换后书籍会在漫画阅读器中打开，但在页面获得 OCR 数据之前，点按查词无法使用——可使用 Mekuru Pro 的自托管服务器从书籍菜单运行 OCR，或将书籍导出为 CBZ 并用 mokuro 处理。应用中存储的 EPUB 副本会被删除，阅读位置会重置。如需撤销，请重新导入原始文件。';

  @override
  String get libraryConvertToMangaAction => '转换';

  @override
  String get libraryConvertToMangaProgress => '正在转换…';

  @override
  String get libraryConvertToMangaDone => '已转换为漫画';

  @override
  String get libraryConvertToMangaNotEligible => '这个 EPUB 看起来不是漫画——它的页面不是单张图片';

  @override
  String get libraryExportCbzTitle => '导出为 CBZ';

  @override
  String get libraryExportCbzSubtitle => '将页面图片分享为漫画压缩包';

  @override
  String get libraryExportCbzProgress => '正在准备 CBZ…';

  @override
  String get libraryExportCbzDone => 'CBZ 已导出';

  @override
  String get libraryExportCbzEmpty => '没有可导出的页面';

  @override
  String get libraryExportCbzSafUnsupported => '这本书的图片存储在应用之外，因此无法导出';

  @override
  String get libraryFolderEmpty => '这里还没有图书。长按书库中的图书，然后选择“添加到收藏集”。';

  @override
  String get librarySelectTooltip => '选择';

  @override
  String librarySelectedCount({required int count}) {
    return '已选 $count 本';
  }

  @override
  String get librarySelectAllTooltip => '全选';

  @override
  String get libraryDeselectAllTooltip => '取消全选';

  @override
  String get libraryRemoveFromFolderAction => '从此收藏集中移除';

  @override
  String get commonAdd => '添加';

  @override
  String get libraryAddToCollectionAction => '添加到收藏集';

  @override
  String get libraryAddToFavorites => '设为星标';

  @override
  String get libraryRemoveFromFavorites => '取消星标';

  @override
  String get libraryFavoriteBadge => '星标';

  @override
  String get libraryNewCollectionAction => '新建收藏集';

  @override
  String get libraryCollectionNameLabel => '名称';

  @override
  String get libraryRenameCollectionTitle => '重命名收藏集';

  @override
  String get libraryDeleteCollectionConfirmTitle => '删除收藏集？';

  @override
  String libraryDeleteCollectionConfirmBody({required String name}) {
    return '将删除“$name”。图书仍会保留在书库中。';
  }

  @override
  String libraryRemoveFromFolderConfirmTitle({required int count}) {
    return '从此收藏集中移除 $count 本书？';
  }

  @override
  String get libraryRemoveFromFolderConfirmBody => '图书仍会保留在书库中。';

  @override
  String get commonRemove => '移除';

  @override
  String get libraryRenameBookTitle => '重命名图书';

  @override
  String get libraryDeleteBookTitle => '删除图书';

  @override
  String libraryDeleteBookBody({required String title}) {
    return '从您的书库中删除“$title”？';
  }

  @override
  String get dictionaryManagerTitle => '词典管理';

  @override
  String get dictionaryManagerImportTooltip => '导入词典';

  @override
  String get dictionaryManagerEmptySubtitle =>
      '点击 + 导入一个 Yomitan 词典（.zip）\n或词典集合（.json）';

  @override
  String get dictionaryManagerBrowseDownloads => '浏览下载';

  @override
  String get dictionaryManagerBrowseDownloadsCaption => '下载词典和其他资源';

  @override
  String dictionaryManagerImportedOn({required String date}) {
    return '已导入 $date';
  }

  @override
  String get dictionaryManagerSupportedFormatsTitle => '支持的格式';

  @override
  String get dictionaryManagerSupportedFormatsYomitan =>
      'Yomitan 词典（.zip）\n支持可导入到 Yomitan 的所有词典。这些是包含词库 JSON 文件的 .zip 文件。';

  @override
  String get dictionaryManagerSupportedFormatsCollection =>
      'Yomitan 集合（.json）\n包含多个词典的 Dexie 数据库导出文件。你可以在 Yomitan 的设置中通过“备份”导出此文件。';

  @override
  String get dictionaryManagerOrderTitle => '词典顺序';

  @override
  String get dictionaryManagerOrderBody =>
      '使用左侧的拖动柄拖动词典进行排序。这里的顺序决定你阅读时点击单词时词典释义的显示顺序。';

  @override
  String get dictionaryManagerPendingBackupTitle => '备份的词典设置已就绪';

  @override
  String get dictionaryManagerPendingBackupBody =>
      '应用已恢复备份中保存的词典排序和启用状态。缺失的词典将被跳过。';

  @override
  String dictionaryManagerPendingBackupMatching({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已安装 $count 个匹配的词典',
      one: '已安装 1 个匹配的词典',
      zero: '已安装 0 个匹配的词典',
    );
    return '$_temp0';
  }

  @override
  String dictionaryManagerPendingBackupMissing({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '缺失 $count 个词典，将被跳过',
      one: '缺失 1 个词典，将被跳过',
      zero: '缺失 0 个词典',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryManagerPendingBackupNoMatches =>
      '请至少安装一个匹配的词典，才能应用这些备份设置。';

  @override
  String get dictionaryManagerPendingBackupApplyButton => '应用备份设置';

  @override
  String get dictionaryManagerPendingBackupWarningTitle => '覆盖当前的词典设置？';

  @override
  String get dictionaryManagerPendingBackupWarningBody =>
      '这将覆盖匹配词典当前的排序及启用或禁用状态。缺失的词典将被跳过。';

  @override
  String dictionaryManagerPendingBackupApplied({
    required int applied,
    required int missing,
  }) {
    return '已将备份设置应用到 $applied 个词典，跳过 $missing 个缺失的词典。';
  }

  @override
  String get dictionaryManagerEnablingTitle => '启用与禁用';

  @override
  String get dictionaryManagerEnablingBody => '使用开关按钮启用或禁用词典。禁用的词典不会在查词时被检索。';

  @override
  String get dictionaryManagerFindingTitle => '查找词典';

  @override
  String get dictionaryManagerFindingPrefix => '在此处浏览兼容词典 ';

  @override
  String get dictionaryManagerDeleteTitle => '删除词典';

  @override
  String dictionaryManagerDeleteBody({required String name}) {
    return '删除“$name”及其所有词条？\n此操作不可撤销。';
  }

  @override
  String get ankidroidDataSourceExpression => '表达式';

  @override
  String get ankidroidDataSourceReading => '读音';

  @override
  String get ankidroidDataSourceFurigana => '振假名（Anki 格式）';

  @override
  String get ankidroidDataSourceGlossary => '释义/含义';

  @override
  String get ankidroidDataSourceSentenceContext => '例句上下文';

  @override
  String get ankidroidDataSourceFrequency => '频率排名';

  @override
  String get ankidroidDataSourceDictionaryName => '词典名称';

  @override
  String get ankidroidDataSourcePitchAccent => '音调';

  @override
  String get ankidroidDataSourceEmpty => '（空）';

  @override
  String get ankidroidPermissionNotGrantedLong =>
      '未授予 AnkiDroid 权限。请确保已安装 AnkiDroid 后重试。';

  @override
  String get ankidroidCouldNotConnectLong =>
      '无法连接到 AnkiDroid。请确保已安装并正在运行 AnkiDroid。';

  @override
  String get ankidroidPermissionNotGrantedShort => '未授予 AnkiDroid 权限。';

  @override
  String ankidroidCouldNotConnectShort({required String app}) {
    return '无法连接到 $app。';
  }

  @override
  String ankidroidFailedToAddNote({required String app}) {
    return '添加笔记失败。请确认 $app 正在运行，所选笔记类型和牌组仍然存在。';
  }

  @override
  String get ankidroidSettingsNoteTypeSection => '笔记类型';

  @override
  String get ankidroidSettingsNoteTypeTitle => 'Anki 笔记类型';

  @override
  String get ankidroidSettingsDefaultDeckSection => '默认牌组';

  @override
  String get ankidroidSettingsTargetDeckTitle => '目标牌组';

  @override
  String get ankidroidSettingsFieldMappingSection => '字段映射';

  @override
  String get ankidroidSettingsFieldMappingHelp =>
      '这些是你的 Anki 笔记类型中的字段。点按一个字段，选择 Mekuru 要填入的内容。';

  @override
  String get ankidroidSettingsDefaultTagsSection => '默认标签';

  @override
  String get ankidroidSettingsDefaultTagsHelp => '每条导出笔记都会添加以逗号分隔的标签。';

  @override
  String get ankidroidTagsHint => 'mekuru, japanese';

  @override
  String get ankidroidSettingsSelectNoteType => '选择笔记类型';

  @override
  String get ankidroidSettingsSelectDeck => '选择牌组';

  @override
  String ankidroidSettingsMapFieldTo({required String ankiFieldName}) {
    return '将“$ankiFieldName”映射为：';
  }

  @override
  String ankidroidSettingsMapPreviewLookedUp({required String word}) {
    return '预览使用你查询的词“$word”。';
  }

  @override
  String ankidroidSettingsMapPreviewExample({required String word}) {
    return '预览使用示例词“$word”。';
  }

  @override
  String ankidroidCardSettingsTooltip({required String app}) {
    return 'Mekuru 的 $app 设置';
  }

  @override
  String get ankidroidCardDeckTitle => '牌组';

  @override
  String get ankidroidCardTagsTitle => '标签';

  @override
  String get ankidroidCardAddToAnki => '添加到 Anki';

  @override
  String ankidroidNoteTypeMissing({required String app}) {
    return '配置的笔记类型在 Anki 中已不存在。请在 Mekuru 的 $app 设置中重新选择。';
  }

  @override
  String ankidroidStaleMappingBanner({required String fields}) {
    return '部分已映射的字段在 Anki 中已不存在：$fields。点按以修复字段映射。';
  }

  @override
  String ankidroidMissingInAnki({required String name}) {
    return '$name — 在 Anki 中已不存在';
  }

  @override
  String ankidroidStaleFieldSubtitle({required String source}) {
    return '在 Anki 中已不存在 — 映射到 $source';
  }

  @override
  String ankidroidReassignFieldTo({required String source}) {
    return '将“$source”移至：';
  }

  @override
  String get mangaReaderSettingsTitle => '阅读器设置';

  @override
  String get mangaViewModeSingle => '单页';

  @override
  String get mangaViewModeSpread => '双页';

  @override
  String get mangaViewModeScroll => '滚动';

  @override
  String get mangaAutoCropSubtitle => '移除空白边距';

  @override
  String get mangaAutoCropInfo =>
      '去掉每页四周的白色边距，让画面占据更多屏幕。你的图片文件不会被修改。\n\n如果裁得太多或太少，请在“设置 › 阅读器设置 › 漫画”中调整“白色阈值”，然后点按“重新执行自动裁边”。';

  @override
  String get mangaAutoCropRerunTitle => '重新执行自动裁边';

  @override
  String get mangaAutoCropRerunSubtitle => '重新扫描本书的每一页图片';

  @override
  String get mangaTransparentLookupTitle => '透明查词';

  @override
  String get mangaTransparentLookupSubtitle => '半透明字典面板';

  @override
  String get mangaPageTurnEdgeZoneTitle => '翻页边缘区域';

  @override
  String get mangaPageTurnEdgeZoneSubtitle => '控制设备两侧边缘各有多少区域用于翻页。';

  @override
  String get mangaDebugWordOverlayTitle => '调试词语覆盖层';

  @override
  String get mangaDebugWordOverlaySubtitle => '显示单词边框';

  @override
  String get mangaAutoCropComputeTitle => '计算自动裁边？';

  @override
  String get mangaAutoCropComputeBody => '自动裁边需要先扫描本书的所有页面图片，才能启用。可能需要几分钟。';

  @override
  String get mangaAutoCropRerunDialogTitle => '重新执行自动裁边？';

  @override
  String get mangaAutoCropRerunDialogBody =>
      '自动裁边将重新扫描本书的每一页图片，并替换已保存的裁切范围。可能需要几分钟。';

  @override
  String get mangaAutoCropComputingProgress => '正在计算自动裁边范围，可能需要几分钟。';

  @override
  String get mangaAutoCropRecomputingProgress => '正在重新计算自动裁边范围，可能需要几分钟。';

  @override
  String get mangaAutoCropBoundsRefreshed => '自动裁边范围已刷新。';

  @override
  String get mangaAutoCropSetupFailed => '无法设置自动裁边。请重试。';

  @override
  String get ocrRunActionTitle => '运行 OCR';

  @override
  String get ocrRemoveActionTitle => '删除 OCR';

  @override
  String get ocrRemoveBody => '要删除这本漫画中的全部 OCR 文本和词语遮罩吗？您以后可以再次运行 OCR。';

  @override
  String get ocrRemoveSubtitle => '删除这本书中的全部 OCR 文本';

  @override
  String get ocrRemovedFromBook => '已从本书删除 OCR';

  @override
  String get ocrRestoreOriginalMokuroBody =>
      '要删除当前 OCR，并恢复从 Mokuro/HTML 文件导入的原始 OCR 吗？';

  @override
  String get ocrRestoreOriginalMokuroSubtitle =>
      '删除当前 OCR 并恢复原始 Mokuro/HTML OCR';

  @override
  String get ocrRemovePdfSubtitle => '删除添加到这个 PDF 的 OCR 文本；PDF 自带的文本会保留';

  @override
  String get ocrRemovePdfBody => '要删除添加到这个 PDF 的 OCR 文本吗？PDF 自带的文本会保留。';

  @override
  String get ocrOriginalMokuroRestored => '已恢复原始 Mokuro/HTML OCR';

  @override
  String get readerEditNoteTitle => '编辑笔记';

  @override
  String get readerAddNoteHint => '添加笔记...';

  @override
  String get readerCopiedToClipboard => '已复制到剪贴板';

  @override
  String get aboutPrivacyPolicyTitle => '隐私政策';

  @override
  String get aboutPrivacyPolicySubtitle => '查看 Mekuru 如何处理本地与 OCR 数据';

  @override
  String get aboutOpenSourceLicensesTitle => '开源许可证';

  @override
  String get aboutOpenSourceLicensesSubtitle => '查看依赖项的许可证';

  @override
  String get aboutTagline => '“翻页”';

  @override
  String get aboutEpubJsLicenseTitle => 'epub.js 许可证';

  @override
  String get downloadsKanjidicTitle => 'KANJIDIC';

  @override
  String get readerBookmarksTitle => '书签';

  @override
  String get readerNoBookmarksYet => '还没有书签。\n阅读时点击书签图标即可添加。';

  @override
  String get readerNoHighlightsYet => '还没有高亮。\n阅读时选择文字即可添加。';

  @override
  String readerBookmarkProgressDate({
    required String progress,
    required String date,
  }) {
    return '$progress - $date';
  }

  @override
  String aboutVersion({required String version}) {
    return '版本 $version';
  }

  @override
  String get aboutDescription => '一款以日语为主的EPUB阅读器，支持竖排、离线词典和词汇管理。';

  @override
  String get attributionsTitle => '致谢';

  @override
  String get aboutAttributionsTitle => '致谢';

  @override
  String get aboutAttributionsSubtitle => '数据来源、许可证与致谢';

  @override
  String get attributionUniDicTitle => 'UniDic';

  @override
  String get attributionUniDicDescription =>
      '增强振假名形态素分析由 UniDic 提供，该语料库词典由日本国立国语研究所（NINJAL）维护。';

  @override
  String get attributionUniDicLicense => '依 BSD/GPL/LGPL 三重许可证分发。';

  @override
  String get aboutKanjiVgTitle => 'KanjiVG';

  @override
  String get aboutKanjiVgDescription => '汉字笔顺数据由Ulrich Apel创建的KanjiVG项目提供。';

  @override
  String get aboutLicensedUnderPrefix => '授权协议：';

  @override
  String get aboutLicenseSuffix => ' 协议。';

  @override
  String get aboutProjectLabel => '项目：';

  @override
  String get aboutSourceLabel => '来源：';

  @override
  String get aboutJpdbTitle => 'JPDB 词频词典';

  @override
  String get aboutJpdbDescription =>
      '词频数据由JPDB词频词典提供，通过Kuuuube的yomitan-dictionaries分发。';

  @override
  String get aboutDataSourceLabel => '数据来源：';

  @override
  String get aboutDictionaryLabel => '词典：';

  @override
  String get aboutJmdictKanjidicTitle => 'JMdict, JMnedict & KANJIDIC';

  @override
  String get aboutJmdictKanjidicDescriptionPrefix =>
      '日语多语种词典数据由JMdict/EDICT项目提供，汉字词典数据由KANJIDIC项目提供，二者均由Jim Breen和';

  @override
  String get aboutJmdictLabel => 'JMdict：';

  @override
  String get aboutKanjidicLabel => 'KANJIDIC：';

  @override
  String get aboutEpubJsTitle => 'epub.js';

  @override
  String get aboutEpubJsDescription =>
      'EPUB渲染由epub.js驱动，这是一款开源的JavaScript EPUB阅读库。';

  @override
  String get dictionaryPartOfSpeechNoun => '名词';

  @override
  String get dictionaryPartOfSpeechPronoun => '代词';

  @override
  String get dictionaryPartOfSpeechPrefix => '前缀';

  @override
  String get dictionaryPartOfSpeechSuffix => '后缀';

  @override
  String get dictionaryPartOfSpeechCounter => '量词';

  @override
  String get dictionaryPartOfSpeechNumeric => '数词';

  @override
  String get dictionaryPartOfSpeechExpression => '惯用语';

  @override
  String get dictionaryPartOfSpeechInterjection => '感叹词';

  @override
  String get dictionaryPartOfSpeechConjunction => '连词';

  @override
  String get dictionaryPartOfSpeechParticle => '助词';

  @override
  String get dictionaryPartOfSpeechCopula => '系词';

  @override
  String get dictionaryPartOfSpeechAuxiliary => '辅助词';

  @override
  String get dictionaryPartOfSpeechAuxiliaryVerb => '助动词';

  @override
  String get dictionaryPartOfSpeechAuxiliaryAdjective => '补助形容词';

  @override
  String get dictionaryPartOfSpeechIAdjective => 'い形容词';

  @override
  String get dictionaryPartOfSpeechNaAdjective => 'な形容词';

  @override
  String get dictionaryPartOfSpeechNoAdjective => 'の形容词';

  @override
  String get dictionaryPartOfSpeechPreNounAdjectival => '连体词';

  @override
  String get dictionaryPartOfSpeechAdverb => '副词';

  @override
  String get dictionaryPartOfSpeechToAdverb => 'と副词';

  @override
  String get dictionaryPartOfSpeechAdverbialNoun => '副词性名词';

  @override
  String get dictionaryPartOfSpeechSuruVerb => 'サ变动词';

  @override
  String get dictionaryPartOfSpeechKuruVerb => 'カ变动词';

  @override
  String get dictionaryPartOfSpeechIchidanVerb => '一段动词';

  @override
  String get dictionaryPartOfSpeechGodanVerb => '五段动词';

  @override
  String get dictionaryPartOfSpeechZuruVerb => 'ザ变动词';

  @override
  String get dictionaryPartOfSpeechIntransitiveVerb => '自动词';

  @override
  String get dictionaryPartOfSpeechTransitiveVerb => '他动词';

  @override
  String get statsHeroReadingTime => '阅读时长';

  @override
  String get statsHeroCharactersRead => '阅读字数';

  @override
  String get statsHeroWordsAdded => '新增单词';

  @override
  String get statsFormatAll => '全部';

  @override
  String get statsFormatEpub => 'EPUB';

  @override
  String get statsFormatManga => '漫画';

  @override
  String get statsPeriodWeek => '周';

  @override
  String get statsPeriodMonth => '月';

  @override
  String get statsPeriodYear => '年';

  @override
  String get statsPeriodAll => '全部';

  @override
  String get statsUnavailable => '阅读统计目前不可用。';

  @override
  String get statsHeatmapTitle => '阅读活动';

  @override
  String get statsHeatmapLegendLess => '少';

  @override
  String get statsHeatmapLegendMore => '多';

  @override
  String get statsHeatmapLookups => '查词次数';

  @override
  String get statsBestDayMarker => '最佳日';

  @override
  String statsVolumePageCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 页',
      one: '$count 页',
    );
    return '$_temp0';
  }

  @override
  String get statsLookupRateTitle => '查词频率';

  @override
  String get statsLookupRateSubtitle => '每 1000 字的查词次数';

  @override
  String get statsVocabGrowthTitle => '词汇增长';

  @override
  String statsVocabWordCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个单词',
      one: '$count 个单词',
    );
    return '$_temp0';
  }

  @override
  String statsDurationHoursMinutes({required int hours, required int minutes}) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String statsDurationMinutes({required int minutes}) {
    return '$minutes 分钟';
  }

  @override
  String get mangaReaderFailedToLoad => '无法加载漫画';

  @override
  String get mangaReaderNoPages => '未找到页面';

  @override
  String get serverSettingsSyncNow => '立即同步';

  @override
  String serverSettingsConnectionSubtitle({
    required String serverType,
    required String baseUrl,
  }) {
    return '$serverType · $baseUrl';
  }

  @override
  String get serverSettingsDisabled => '已禁用';

  @override
  String get serverSettingsLinkExisting => '关联已有图书';

  @override
  String get serverSettingsEdit => '编辑';

  @override
  String get serverSettingsEmptyHint =>
      '连接自托管的 Komga 或 Kavita 服务器，即可浏览并下载其中的图书，并保持阅读进度同步。';

  @override
  String get serverSettingsAddServer => '添加服务器';

  @override
  String get serverSettingsMatching => '正在匹配你的书库…';

  @override
  String get serverSettingsNoMatches => '未找到新的匹配项；也可以在服务器浏览器中关联图书';

  @override
  String serverSettingsLinkedCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已关联 $count 本书并同步了阅读进度',
      one: '已关联 $count 本书并同步了阅读进度',
    );
    return '$_temp0';
  }

  @override
  String serverSettingsLinkFailed({required String reason}) {
    return '关联失败：$reason';
  }

  @override
  String get serverSettingsSyncing => '正在同步…';

  @override
  String serverSettingsSyncedWithFailures({
    required int pushed,
    required int failed,
  }) {
    return '已同步 $pushed 本书，$failed 本失败';
  }

  @override
  String serverSettingsSynced({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已同步 $count 本书',
      one: '已同步 $count 本书',
    );
    return '$_temp0';
  }

  @override
  String get serverSettingsAlreadyInSync => '所有内容均已同步';

  @override
  String get serverDialogEditTitle => '编辑服务器';

  @override
  String get serverDialogNameLabel => '名称';

  @override
  String get serverDialogNameHint => '我的服务器';

  @override
  String get serverDialogUrlLabel => '服务器 URL';

  @override
  String get serverDialogUrlHint => 'https://server:port';

  @override
  String get serverDialogSecretLabel => 'API 密钥';

  @override
  String get serverDialogSecretLabelKomga => 'API 密钥（或 用户名:密码）';

  @override
  String get serverDialogSecretKeepHint => '留空则保留当前密钥';

  @override
  String get serverDialogEnabled => '已启用';

  @override
  String get serverDialogAllowSelfSigned => '接受自签名证书';

  @override
  String get serverDialogAllowSelfSignedSubtitle =>
      '适用于使用自有证书的 https:// 服务器。Mekuru 将接受该服务器出示的任何证书。';

  @override
  String get serverDialogConnectionOk => '连接正常';

  @override
  String serverDialogConnectionFailed({required String reason}) {
    return '失败：$reason';
  }

  @override
  String get serverDialogTest => '测试';

  @override
  String get serverDialogRemoveTitle => '移除服务器？';

  @override
  String get serverDialogRemoveBody => '已下载的图书和阅读进度会保留在此设备上，只会移除与服务器的关联。';

  @override
  String get serverBrowseNoLibraries => '此服务器上没有书库';

  @override
  String get serverBrowseSearchHint => '搜索此服务器';

  @override
  String get serverBrowseNoSeries => '未找到系列';

  @override
  String serverBrowseBookCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 本书',
      one: '$count 本书',
    );
    return '$_temp0';
  }

  @override
  String get serverBrowseAlreadyInLibraryTitle => '此设备上已有这本书';

  @override
  String serverBrowseAlreadyInLibraryBody({required String title}) {
    return '关联“$title”以便与服务器同步阅读进度，或另外下载一份副本。';
  }

  @override
  String get serverBrowseDownloadAnyway => '仍然下载';

  @override
  String get serverBrowseLinkExistingCopy => '关联已有副本';

  @override
  String serverBrowseLinked({required String title}) {
    return '已关联“$title”';
  }

  @override
  String serverBrowseAddedToLibrary({required String title}) {
    return '“$title”已添加到书库！';
  }

  @override
  String serverBrowseDownloadFailed({required String reason}) {
    return '下载失败：$reason';
  }

  @override
  String get serverBrowseDownloadStopped => '下载已停止';

  @override
  String get serverCertificateUntrusted =>
      '服务器证书不受信任。如果它使用自有（自签名）证书，请打开“接受自签名证书”。';

  @override
  String get serverErrorSignInRejected => '服务器拒绝了 API 密钥或密码。';

  @override
  String get serverErrorUnreachable => '无法连接服务器。请检查 URL 和网络连接。';

  @override
  String serverErrorStatus({required int status}) {
    return '服务器返回错误 $status。';
  }

  @override
  String backgroundWorkDownloading({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在下载 $count 本书',
    );
    return '$_temp0';
  }

  @override
  String backgroundWorkScanning({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在识别 $count 本书的文字',
    );
    return '$_temp0';
  }

  @override
  String backgroundWorkPercent({required int percent}) {
    return '已完成 $percent%';
  }

  @override
  String get serverBrowseBookGone => '这本书已不在此设备上';

  @override
  String serverLinkDropped({required String title}) {
    return '“$title”已不在服务器上，因此已停止同步。请在服务器的图书列表中重新关联。';
  }

  @override
  String get serverBrowseNoBooks => '此系列中没有图书';

  @override
  String serverBrowsePageCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 页',
      one: '$count 页',
    );
    return '$_temp0';
  }

  @override
  String get backupReadingDataBadge => '.mekuru';

  @override
  String get backupFullBadge => '.zip';

  @override
  String get backupWrongKindFullBackup =>
      '这是一个 .zip 文件，不是阅读数据备份。如果它是 Mekuru 的完整备份，请改用“恢复完整备份”。';

  @override
  String get backupWrongKindReadingData =>
      '这是阅读数据备份（.mekuru），不是完整备份。请改用“导入阅读数据”。';

  @override
  String get backupFullSectionTitle => '完整备份';

  @override
  String get backupFullScopeBody =>
      '所有内容都在一个较大的 .zip 文件中：书籍、漫画、词典、字体、设置和阅读数据。恢复时会替换此设备上 Mekuru 中的所有内容；其他应用和文件不受影响。仅支持手动操作。';

  @override
  String get backupFullNotIncluded =>
      '不包含：已下载的 KanjiVG 笔顺数据、OCR 模型和翻译模型（可在设置中重新下载），以及阅读数据备份历史。';

  @override
  String get backupFullNotIncludedIos =>
      '不包含：已下载的 KanjiVG 笔顺数据和 OCR 模型（可在设置中重新下载），以及阅读数据备份历史。';

  @override
  String get backupFullExportTitle => '导出完整备份（.zip）…';

  @override
  String get backupFullExportSubtitle =>
      '选择一个文件夹。文件可能有数 GB 大小；备份会在后台持续运行，并在通知中显示进度。';

  @override
  String get backupFullRestoreTitle => '恢复完整备份（.zip）…';

  @override
  String get backupFullRestoreSubtitle =>
      '用完整备份的内容替换此设备上 Mekuru 中的所有内容。在后台运行；文件复制完成后 Mekuru 会关闭。';

  @override
  String get backupFullReplacesChip => '替换 Mekuru 的数据';

  @override
  String get backupFullProgressPreparing => '正在准备…';

  @override
  String backupFullProgressBytes({
    required String done,
    required String total,
  }) {
    return '$done / $total';
  }

  @override
  String backupFullExported({required String size}) {
    return '完整备份已保存（$size）';
  }

  @override
  String backupFullExportedWithSkipped({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完整备份已保存；$count 个文件无法读取，已跳过',
      one: '完整备份已保存；$count 个文件无法读取，已跳过',
    );
    return '$_temp0';
  }

  @override
  String get backupFullCancelled => '已取消。未做任何更改。';

  @override
  String get backupFullBusy => '书籍导入仍在进行中。请等待其完成后再试。';

  @override
  String backupFullNotEnoughSpace({required String size}) {
    return '此设备上的可用空间不足。还需要约 $size。';
  }

  @override
  String backupFullTooNew({required String version}) {
    return '此完整备份由 Mekuru $version 创建。请更新 Mekuru 后再试。';
  }

  @override
  String get backupFullInvalid => '此文件不是 Mekuru 的完整备份。';

  @override
  String get backupFullPendingRestore => '上一次完整恢复仍在等待完成。请先完全关闭 Mekuru 并重新打开。';

  @override
  String get backupFullFailed => '完整备份在完成前停止了。';

  @override
  String get backupFullRestoreFailed => '完整恢复在完成前停止了。';

  @override
  String get backupFullFailedFolder => 'Mekuru 无法再写入你选择的文件夹。请重新开始备份并选择一个文件夹。';

  @override
  String get backupFullFailedFileMoved =>
      '未完成的备份文件被移动或删除了。请重新开始备份，并在完成前不要移动该文件。';

  @override
  String get backupFullFailedStorage => 'Mekuru 无法在此设备上读写文件。请确认有足够的可用空间，然后重试。';

  @override
  String get backupFullFailedSource =>
      'Mekuru 无法再打开备份文件。请确认它仍在你选择它的位置，然后重新开始恢复。';

  @override
  String get backupFullFailedStuck => '它多次停止且没有任何进展，因此 Mekuru 已将其结束。请重试。';

  @override
  String get backupFullFailedStaging => '为恢复而复制的部分文件丢失了。请重新恢复备份。';

  @override
  String get backupFullReviewTitle => '查看完整备份';

  @override
  String get backupFullReviewInFile => '此文件中';

  @override
  String backupFullReviewCreated({
    required String date,
    required String version,
  }) {
    return '由 Mekuru $version 创建于 $date';
  }

  @override
  String backupFullCountBooks({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 本书',
      one: '$count 本书',
    );
    return '$_temp0';
  }

  @override
  String backupFullCountDictionaries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部词典',
      one: '$count 部词典',
    );
    return '$_temp0';
  }

  @override
  String backupFullReviewExternalManga({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部漫画关联自 Mekuru 之外的文件夹。其页面已包含在此备份中，将保存到 Mekuru 内。',
      one: '$count 部漫画关联自 Mekuru 之外的文件夹。其页面已包含在此备份中，将保存到 Mekuru 内。',
    );
    return '$_temp0';
  }

  @override
  String get backupFullReviewOnDevice => '此设备上 Mekuru 中现有';

  @override
  String get backupFullReviewContinue => '继续';

  @override
  String get backupFullReplaceTitle => '删除 Mekuru 的数据并替换？';

  @override
  String backupFullReplaceBody({
    required String books,
    required String dictionaries,
  }) {
    return '此设备上 Mekuru 中现有的所有内容都将被删除：$books、$dictionaries，以及 Mekuru 的全部设置和阅读数据。Mekuru 之外的内容不受影响。此操作无法撤销。Mekuru 将会关闭；请重新打开以完成恢复。';
  }

  @override
  String get backupFullReplaceAcknowledge => '我了解此设备上 Mekuru 的数据将被删除';

  @override
  String get backupFullReplaceConfirm => '删除 Mekuru 数据并替换';

  @override
  String get backupFullRestartTitle => 'Mekuru 即将关闭';

  @override
  String get backupFullRestartBody =>
      '完整备份已就绪。Mekuru 将关闭以完成恢复；再次打开即可继续使用已恢复的书库。';

  @override
  String get backupFullRestartButton => '关闭 Mekuru';

  @override
  String get backupFullExportSubtitleIos =>
      '文件可能有数 GB 大小。写入期间请保持 Mekuru 打开；完成后由你选择保存位置。';

  @override
  String get backupFullRestoreSubtitleIos =>
      '用完整备份的内容替换此设备上 Mekuru 中的所有内容。复制文件期间请保持 Mekuru 打开；完成后会重新加载。';

  @override
  String backupFullReplaceBodyIos({
    required String books,
    required String dictionaries,
  }) {
    return '此设备上 Mekuru 中现有的所有内容都将被删除：$books、$dictionaries，以及 Mekuru 的全部设置和阅读数据。Mekuru 之外的内容不受影响。此操作无法撤销。Mekuru 会在最后重新加载以完成恢复。';
  }

  @override
  String get backupFullReloadTitle => 'Mekuru 即将重新加载';

  @override
  String get backupFullReloadBody => '完整备份已就绪。Mekuru 将重新加载以完成恢复，然后打开已恢复的书库。';

  @override
  String get backupFullReloadButton => '重新加载 Mekuru';

  @override
  String get backupFullRestoreComplete => '完整恢复已完成';

  @override
  String backupFullRestoreBootFailed({required String reason}) {
    return '$reason已保留你之前的数据。';
  }

  @override
  String get backupFullJobExportTitle => '正在备份';

  @override
  String get backupFullJobRestoreTitle => '正在恢复';

  @override
  String get backupFullJobPhaseWriting => '正在写入备份…';

  @override
  String get backupFullJobPhaseChecking => '正在检查已复制的文件…';

  @override
  String get backupFullJobPhaseExtracting => '正在复制文件…';

  @override
  String get backupFullJobPhaseFinishing => '正在完成…';

  @override
  String get backupFullJobPhaseResuming => '正在继续…';

  @override
  String backupFullJobPaused({required String reason}) {
    return '$reason重新打开 Mekuru 时会再次尝试。';
  }

  @override
  String get backupFullJobBackgroundHint => '即使离开 Mekuru，此操作也会继续运行。进度也会显示在通知中。';

  @override
  String get backupFullJobBackgroundHintIos =>
      '在此操作完成前，请保持 Mekuru 在屏幕上打开。运行期间屏幕会保持常亮。';

  @override
  String get backupFullJobCancelConfirmExport => '停止备份？目前已写入的内容将被删除。';

  @override
  String get backupFullJobCancelConfirmRestore =>
      '停止恢复？Mekuru 中尚未有任何更改；已复制的文件将被删除。';

  @override
  String get backupFullJobKeepGoing => '继续';

  @override
  String get backupFullJobStop => '停止';

  @override
  String get backupFullJobDone => '完成';

  @override
  String get backupFullSaveButton => '保存备份…';

  @override
  String get backupFullJobClose => '关闭';

  @override
  String get backupFullJobRenameFailed =>
      '文件已用以 .partial 结尾的临时名称保存。请先将其重命名为以 .zip 结尾，再从中恢复。';

  @override
  String get backupFullIncomplete => '此文件不完整或已损坏。请从其保存位置重新复制。';

  @override
  String get readerFuriganaWanikani => 'WaniKani';

  @override
  String get readerFuriganaWanikaniStageTitle => '隐藏振假名的起始阶段';

  @override
  String get wanikaniStageApprentice => 'Apprentice 及以上';

  @override
  String get wanikaniStageGuru => 'Guru 及以上';

  @override
  String get wanikaniStageMaster => 'Master 及以上';

  @override
  String get wanikaniStageEnlightened => 'Enlightened 及以上';

  @override
  String get wanikaniStageBurned => 'Burned';

  @override
  String get readerFuriganaWanikaniLinkPrompt => '关联你的 WaniKani 账号';

  @override
  String get settingsWanikaniSubtitle => '隐藏你已学会的汉字的振假名';

  @override
  String settingsWanikaniLinkedAs({required String username}) {
    return '已关联为 $username';
  }

  @override
  String get wanikaniSettingsIntro =>
      '粘贴 WaniKani API 令牌（只读令牌即可）。Mekuru 会下载每个汉字的 SRS 阶段，并隐藏仅由你已掌握的汉字组成的词语的振假名。';

  @override
  String get wanikaniSettingsTokenLabel => 'API 令牌';

  @override
  String get wanikaniSettingsGetToken => '获取 API 令牌';

  @override
  String get wanikaniSettingsLink => '关联账号';

  @override
  String get wanikaniSettingsUnlink => '取消关联';

  @override
  String get wanikaniSettingsUnlinkConfirm =>
      '取消关联 WaniKani？Mekuru 将忘记令牌和汉字列表。';

  @override
  String get wanikaniSettingsSyncNow => '立即同步';

  @override
  String wanikaniSettingsStatus({required int level, required int count}) {
    return '等级 $level · 已同步 $count 个汉字';
  }

  @override
  String wanikaniSettingsLastSynced({required String time}) {
    return '上次同步：$time';
  }

  @override
  String get wanikaniSettingsRestoredNoToken => '汉字列表已从备份恢复。重新关联以保持更新。';

  @override
  String get wanikaniSettingsThresholdCaption =>
      '在阅读器设置的“振假名”中选择 WaniKani，以决定隐藏哪些汉字的振假名。';

  @override
  String wanikaniSettingsSyncDone({required int count}) {
    return '已同步 $count 个汉字';
  }

  @override
  String get wanikaniErrorTokenInvalid => 'WaniKani 拒绝了此令牌。请新建一个后重试。';

  @override
  String get wanikaniErrorNetwork => '无法连接 WaniKani。请检查网络连接。';

  @override
  String get wanikaniErrorRateLimited => 'WaniKani 正在限制请求频率。请一分钟后重试。';

  @override
  String get wanikaniErrorGeneric => 'WaniKani 同步失败。请稍后重试。';

  @override
  String get libraryExportFuriganaWanikani => 'WaniKani 上尚未掌握的汉字';

  @override
  String get readerFuriganaWanikaniStagePickerTitle => '隐藏此阶段及以上汉字的振假名';

  @override
  String get localOcrRecognize => '识别文字';

  @override
  String get localOcrRecognizeQuick => '识别本页。长按查看更多选项';

  @override
  String localOcrQuickStartedOnDevice({
    required int count,
    required String pages,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在设备端识别第 $pages 页',
      one: '正在设备端识别第 $pages 页',
    );
    return '$_temp0';
  }

  @override
  String localOcrQuickStartedRemote({
    required int count,
    required String pages,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在你的 OCR 服务器上识别第 $pages 页',
      one: '正在你的 OCR 服务器上识别第 $pages 页',
    );
    return '$_temp0';
  }

  @override
  String get localOcrOptions => '选项';

  @override
  String get localOcrAlreadyDone => '本页已有 OCR';

  @override
  String get localOcrOnDevice => '设备端';

  @override
  String get localOcrOnDeviceSubtitle => '下载模型后可离线使用';

  @override
  String get localOcrOnDeviceSubtitleIos =>
      '离线使用 Apple 文字识别。即使离开 Mekuru，扫描也会继续；如果被 iOS 停止，扫描会暂停。';

  @override
  String get localOcrRemote => '远程';

  @override
  String get localOcrRemoteSubtitle => '使用你的 OCR 服务器及其现有的访问要求';

  @override
  String get localOcrEntireManga => '整部漫画';

  @override
  String localOcrThisPage({required int page}) {
    return '第 $page 页';
  }

  @override
  String localOcrCoverage({required int done, required int total}) {
    return '$total 页中已有 $done 页完成 OCR';
  }

  @override
  String get localOcrMissingOnly => '仅限没有 OCR 的页面';

  @override
  String get localOcrReplace => '替换现有 OCR';

  @override
  String get localOcrReplaceDescription => '在每次替换成功之前，现有结果会保留。取消时已完成的替换会保留。';

  @override
  String get localOcrChargingOnly => '仅在充电时';

  @override
  String localOcrStartPages({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '识别 $count 页',
      one: '识别 $count 页',
    );
    return '$_temp0';
  }

  @override
  String get localOcrNothingToDo => '所选页面已有 OCR。选择“替换现有 OCR”可重新扫描。';

  @override
  String get localOcrModelTitle => '日语漫画 OCR — manga-ocr';

  @override
  String get localOcrModelDescription =>
      '离线识别日语漫画。页面图片不会离开你的设备。使用需要 Mekuru Pro，但任何人都可以先下载模型来测试自己的设备。';

  @override
  String get localOcrModelDescriptionIos =>
      '可选。没有它时由 Apple 文字识别查找并读取漫画文字；安装后由 manga-ocr 更准确地读取文字。页面图像不会离开你的设备。';

  @override
  String localOcrDownloadSize({required String done, required String total}) {
    return '已下载 $done / $total';
  }

  @override
  String get localOcrDownloadRequired => '请在“设置 → 下载”中下载 OCR 模型，然后回到这里开始。';

  @override
  String get localOcrModelsMissingBody =>
      '设备端 OCR 需要先下载模型。请打开“下载”获取模型，然后回到这里再次点按 OCR。';

  @override
  String get localOcrModelReady => '模型已安装 · 可离线使用';

  @override
  String get localOcrModelVerifying => '正在验证模型文件…';

  @override
  String get localOcrUnsupported =>
      '设备端 OCR 需要受支持的 64 位 ARM Android 设备。远程 OCR 仍然可用。';

  @override
  String get localOcrPause => '暂停';

  @override
  String get localOcrResume => '继续';

  @override
  String get localOcrCancelJob => '取消扫描';

  @override
  String get localOcrCancelDescription => '停止此次扫描并放弃剩余工作？已完成的 OCR 会保留。';

  @override
  String get localOcrPaused => '已暂停';

  @override
  String get localOcrQueued => '排队中';

  @override
  String get localOcrPreparing => '正在准备模型…';

  @override
  String get localOcrDetecting => '正在查找文字…';

  @override
  String get localOcrRecognizing => '正在识别文字…';

  @override
  String get localOcrPausing => '正在暂停…';

  @override
  String get localOcrCancelling => '正在取消…';

  @override
  String get localOcrCancelled => '扫描已取消 · 已完成的 OCR 已保留';

  @override
  String get localOcrCompleted => 'OCR 完成';

  @override
  String get localOcrCompletedErrors => '已完成，但部分页面出错';

  @override
  String get localOcrFailed => '页面反复出错，OCR 已停止';

  @override
  String localOcrProgress({required int processed, required int total}) {
    return '已处理 $processed / $total 页';
  }

  @override
  String localOcrOutcomeCounts({
    required int succeeded,
    required int skipped,
    required int failed,
  }) {
    return '$succeeded 页已保存 · $skipped 页已跳过 · $failed 页失败';
  }

  @override
  String get localOcrRetryFailed => '重试失败的页面';

  @override
  String get localOcrDismiss => '关闭';

  @override
  String get localOcrInterrupted => '扫描已中断。点击“继续”可从已保存的进度接着进行。';

  @override
  String get localOcrLowMemory => '设备内存不足，已暂停。请关闭其他应用后再继续。';

  @override
  String get localOcrTooHot => '设备温度过高，已暂停。请等待设备冷却后再继续。';

  @override
  String get localOcrLowBattery => '电量低于 15%，已暂停。请为设备充电后再继续。';

  @override
  String get localOcrChargingRequired => '请连接充电器后再继续此次扫描。';

  @override
  String get localOcrBackgroundLimit => 'Android 已停止后台处理。请打开 Mekuru 并继续扫描。';

  @override
  String get localOcrRuntimeError => 'OCR 运行时无法在此设备上继续。进度已保存。';

  @override
  String get localOcrAccessLost => '无法读取某张漫画图片。请恢复文件夹访问权限后再重试。';

  @override
  String get localOcrStorageFull => '可用存储空间不足，无法继续。';

  @override
  String get localOcrBusy => '这部漫画已有一个 OCR 任务。请先暂停或取消，再开始新的任务。';

  @override
  String get localOcrModelBusy => '请先停止正在进行的 OCR 和下载，再更改已安装的模型。';

  @override
  String get localOcrLicenseTitle => '漫画 OCR 模型与运行时';

  @override
  String get localOcrLicenseRecognizer =>
      'manga-ocr，作者 kha-white。用于文字识别。Apache-2.0。';

  @override
  String get localOcrLicenseDetector =>
      'Comic Text Detector，作者 dmMaze 及贡献者。用于漫画文字检测。GPL-3.0 项目；请参阅构件来源和源代码声明。';

  @override
  String get localOcrLicenseRuntime =>
      'ONNX Runtime，由 Microsoft 及贡献者开发；OpenCV，由 OpenCV 贡献者开发。用于本地推理和图像处理。';

  @override
  String get localOcrLicenseOpen => '查看许可证和源代码声明';

  @override
  String get localOcrPageErrors => '页面错误';

  @override
  String localOcrPageError({required int page, required String reason}) {
    return '第 $page 页：$reason';
  }

  @override
  String get localOcrModelCorrupt => '模型文件未通过验证。请移除并重新下载 OCR 模型。';

  @override
  String get localOcrMobileDownloadTitle => '使用移动数据下载？';

  @override
  String localOcrMobileDownloadBody({required String size}) {
    return 'OCR 模型大小为 $size。你正在使用移动数据或热点，下载可能会消耗你的流量。已保存的下载进度会被复用。';
  }

  @override
  String get localOcrWifiLostIos => 'Wi-Fi 已断开，下载已停止。已完成的文件会保留。点按“下载”继续。';

  @override
  String get localOcrWaitingWifi => '正在等待 Wi-Fi。取消后再继续即可使用移动数据。';

  @override
  String get localOcrDownloadQueued => '等待下载…';

  @override
  String get mobileDataVpnTitle => '通过 VPN 下载？';

  @override
  String mobileDataVpnBody({required String size}) {
    return '你正通过 VPN 连接，因此 Mekuru 无法判断这次下载（$size）是否会使用移动数据。';
  }

  @override
  String get localOcrEstimating => '正在估算剩余时间…';

  @override
  String localOcrReadingRegions({required int done, required int total}) {
    return '已读取 $done / $total 个文字区域';
  }

  @override
  String localOcrCurrentPage({required int page}) {
    return '正在识别第 $page 页';
  }

  @override
  String get localOcrCopyDiagnostics => '复制 OCR 诊断信息';

  @override
  String get localOcrDiagnosticsCopied => '已复制 OCR 诊断信息';

  @override
  String get localOcrSpeedTest => '测试设备速度';

  @override
  String get localOcrSpeedTestRunning => '正在测试设备端 OCR 速度…';

  @override
  String localOcrSpeedTestResult({
    required String pageSeconds,
    required int minutes,
  }) {
    return '每页约 $pageSeconds 秒 · 200 页的一卷约需 $minutes 分钟';
  }

  @override
  String get localOcrSpeedTestCancelled => '已取消速度测试';

  @override
  String get ankiConnectAddressLabel => 'AnkiConnect 地址';

  @override
  String get ankiConnectSetupHelp =>
      '在电脑上的 Anki 中安装 AnkiConnect 插件（代码 2055492159），在插件配置中设置 \"webBindAddress\": \"0.0.0.0\"，然后重启 Anki。请让本设备与电脑处于同一网络，并在提示时允许访问本地网络。然后输入电脑的地址，例如 http://192.168.1.20:8765。';

  @override
  String get ankiConnectInvalidAddress => '请输入类似 http://192.168.1.20:8765 的地址';

  @override
  String get ankiConnectConnect => '连接';

  @override
  String get ankiConnectCouldNotConnect =>
      '无法连接到 Anki。请检查地址，并确认电脑上的 Anki 正在运行。';

  @override
  String get ankiBackendLabel => '卡片发送到';

  @override
  String get ankiBackendAnkiMobile => 'AnkiMobile（本设备）';

  @override
  String get ankiBackendAnkiConnect => '电脑上的 Anki（AnkiConnect）';

  @override
  String get ankiMobileSetupHelp =>
      'AnkiMobile 无法向其他应用提供笔记类型、牌组和字段，请在此手动输入。名称必须与 AnkiMobile 中的完全一致。';

  @override
  String get ankiMobileNoteTypeLabel => '笔记类型';

  @override
  String get ankiMobileDeckLabel => '牌组';

  @override
  String get ankiMobileFieldNamesLabel => '字段名称，用逗号分隔';

  @override
  String get ankiMobileNamesRequired => '请输入笔记类型、牌组和至少一个字段名称。';

  @override
  String get ankiMobileCouldNotOpen => '无法打开 AnkiMobile。请确认本设备已安装该应用。';

  @override
  String get catalogTitle => '更多词典';

  @override
  String get catalogEntrySubtitle => '专有名词、日日词典、其他语言等';

  @override
  String get catalogSectionJapaneseEnglish => '日英词典';

  @override
  String get catalogSectionJapaneseJapanese => '日日词典';

  @override
  String get catalogSectionNames => '专有名词';

  @override
  String get catalogSectionOtherLanguages => '其他语言';

  @override
  String get catalogJitendexDescription => '基于 JMdict 的现代日英词典，附有例句，排版更清晰。';

  @override
  String get catalogWiktionaryEnglishDescription =>
      '来自英文 Wiktionary 的日语词汇，附有词源、语法说明和例句。';

  @override
  String get catalogWiktionaryJapaneseDescription =>
      '来自日文 Wiktionary 的日日词典。释义为日语。';

  @override
  String get catalogWiktionaryChineseDescription =>
      '来自中文 Wiktionary 的日语词汇，释义为中文。';

  @override
  String get catalogJmnedictDescription => '日语专有名词的读音：人名、地名、公司名等。';

  @override
  String get catalogJmdictLanguageDescription => '释义为该语言的 JMdict。';

  @override
  String get catalogKanjidicLanguageDescription => '该语言的汉字释义，附音读和训读。';

  @override
  String catalogSizes({required String download, required String installed}) {
    return '下载 $download · 设备上约占 $installed';
  }

  @override
  String catalogMobileDataBody({required String size}) {
    return '该词典大小约为 $size。你正在使用移动数据或热点，下载可能会消耗你的流量。';
  }

  @override
  String get dictionaryDownloadWifiLost => 'Wi-Fi 已断开，下载已停止。点按“下载”重试。';

  @override
  String get downloadWifiLostShort => 'Wi-Fi 已断开，下载已停止。';

  @override
  String get downloadStoppedInBackground => 'Mekuru 在后台时下载已停止。点按“下载”以继续。';

  @override
  String get catalogFindMoreTitle => '查找更多词典';

  @override
  String get catalogFindMoreBody =>
      '这些网站列出了更多 Yomitan 词典，包括 Mekuru 无法为你下载的词典。下载词典的 .zip 文件，然后在词典管理中点击 + 按钮导入。';

  @override
  String get dictionaryManagerMoreDictionariesTooltip => '更多词典';

  @override
  String get aboutCatalogDictionariesTitle => 'Jitendex & Wiktionary';

  @override
  String get aboutCatalogDictionariesDescription =>
      'Jitendex 由 Stephen Kraus 制作，基于 JMdict 以及 Tatoeba 项目的例句（CC BY 2.0 FR）。Wiktionary 词典由 wiktextract、Kaikki.org 和 Wiktionary to Yomitan 项目根据 Wiktionary 构建。';

  @override
  String get aboutJmnedictLabel => 'JMnedict：';

  @override
  String dictionaryManagerImportedOnVersion({
    required String date,
    required String version,
  }) {
    return '已导入 $date · 版本 $version';
  }

  @override
  String get dictionaryImportParsingCollection => '正在解析词典集合…';

  @override
  String dictionaryImportImportingCollection({
    required String name,
    required int current,
    required int total,
  }) {
    return '正在导入 $name…（$current/$total 个词典）';
  }

  @override
  String dictionaryImportImportingEntries({
    required int processed,
    required int total,
  }) {
    return '正在导入… $processed/$total';
  }

  @override
  String get dictionaryImportFinishing => '即将完成…可能需要一分钟';

  @override
  String dictionaryImportEntriesProgress({
    required int processed,
    required int total,
  }) {
    return '$processed/$total 个词条';
  }

  @override
  String dictionaryImportedEntries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '成功导入 $count 个词条！',
      one: '成功导入 1 个词条！',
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
      other: '已导入 $dictionaries 个词典（$entries 个词条）',
      one: '已导入 1 个词典（$entries 个词条）',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryImportNoneInCollection => '词典集合中未找到词典';

  @override
  String backgroundWorkDictionaries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在下载 $count 个词典',
      one: '正在下载 1 个词典',
    );
    return '$_temp0';
  }

  @override
  String get catalogJmdictInstalledTitle => '你已安装 JMdict';

  @override
  String get catalogJmdictInstalledBody =>
      'Jitendex 基于 JMdict，因此同时安装两者时，大多数释义会显示两次。Jitendex 排版更清晰，并附有例句。\n\n选择“替换 JMdict”后，JMdict 会在 Jitendex 安装完成时删除。你可以随时从“更多词典”重新下载 JMdict。';

  @override
  String get catalogReplaceJmdict => '替换 JMdict';

  @override
  String youFreeBooksSubtitle({required int classics, required int readers}) {
    final intl.NumberFormat classicsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String classicsString = classicsNumberFormat.format(classics);

    return '$classicsString+ 部经典名著和 $readers 本分级读物';
  }

  @override
  String youStatsSubtitle({required String duration}) {
    return '本周 $duration';
  }

  @override
  String get youSettingsSubtitle => '阅读器、词典、备份等';

  @override
  String get statsScreenTitle => '阅读统计';

  @override
  String get libraryFreeBooksTipInApp => '提示：在应用内即可获取免费日文书籍，从分级读物到经典名著应有尽有。';

  @override
  String get freeBooksTitle => '免费书籍';

  @override
  String get freeBooksSearchHint => '搜索书名或作者';

  @override
  String get freeBooksNoResults => '没有符合条件的书。试试清除一些筛选条件。';

  @override
  String get freeBooksCatalogFailed => '无法加载书单。';

  @override
  String get freeBooksSortPopular => '最受欢迎';

  @override
  String get freeBooksSortEasiest => '最简单的在前';

  @override
  String get freeBooksSortHardest => '最难的在前';

  @override
  String get freeBooksSortShortest => '最短的在前';

  @override
  String get freeBooksSortLongest => '最长的在前';

  @override
  String get freeBooksSortByTitle => '书名（假名顺序）';

  @override
  String get freeBooksSortByAuthor => '作者（假名顺序）';

  @override
  String get freeBooksLevel => '等级';

  @override
  String freeBooksLevelEstimate({required int level}) {
    return '~N$level';
  }

  @override
  String get freeBooksLevelBeyondN1 => '高于 N1';

  @override
  String get freeBooksLevelEstimateNote => '等级是根据每本书的汉字和句子长度估算的，并非 JLPT 官方评级。';

  @override
  String get freeBooksEstimatedLevel => '估计等级';

  @override
  String get freeBooksLength => '篇幅';

  @override
  String get freeBooksLengthNote => '阅读时间按一般学习者的速度计算。';

  @override
  String get freeBooksLengthUnder10Minutes => '10 分钟以内';

  @override
  String get freeBooksLengthUnder30Minutes => '10–30 分钟';

  @override
  String get freeBooksLengthUnder1Hour => '30–60 分钟';

  @override
  String get freeBooksLengthUnder3Hours => '1–3 小时';

  @override
  String get freeBooksLengthLonger => '3 小时以上';

  @override
  String freeBooksLengthAtLearnerPace({
    required String time,
    required int characters,
  }) {
    final intl.NumberFormat charactersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String charactersString = charactersNumberFormat.format(characters);

    return '按一般学习者的速度约 $time · $charactersString 字';
  }

  @override
  String get freeBooksGenre => '类型';

  @override
  String get freeBooksGenreFiction => '小说';

  @override
  String get freeBooksGenreChildren => '儿童故事';

  @override
  String get freeBooksGenrePoetry => '诗歌';

  @override
  String get freeBooksGenrePlays => '戏剧';

  @override
  String get freeBooksGenreEssays => '随笔';

  @override
  String get freeBooksGenreDiaries => '日记与游记';

  @override
  String get freeBooksGenreHistory => '历史与传记';

  @override
  String get freeBooksGenrePhilosophy => '哲学与宗教';

  @override
  String get freeBooksGenreNonfiction => '其他非虚构';

  @override
  String get freeBooksGenreOther => '其他';

  @override
  String get freeBooksSpelling => '用字';

  @override
  String get freeBooksSpellingNote => '战前用字使用旧假名或旧字体汉字，对学习者来说难得多。';

  @override
  String get freeBooksSpellingModern => '现代';

  @override
  String get freeBooksSpellingOldKana => '战前假名';

  @override
  String get freeBooksSpellingOldKanji => '战前汉字与假名';

  @override
  String get freeBooksSpellingOther => '其他';

  @override
  String get freeBooksHideInLibrary => '隐藏书库中已有的书';

  @override
  String freeBooksResultCount({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 本书',
      one: '$countString 本书',
    );
    return '$_temp0';
  }

  @override
  String get freeBooksClearFilters => '清除筛选';

  @override
  String get freeBooksEasyPicks => '简单精选';

  @override
  String get freeBooksInLibrary => '已在书库中';

  @override
  String get freeBooksViewOnAozora => '在青空文库查看';

  @override
  String get freeBooksDownloading => '正在下载…';

  @override
  String get freeBooksRead => '阅读';

  @override
  String get freeBooksDownloadFailed => '无法下载这本书。网站可能繁忙，或连接已中断；请重试。';

  @override
  String get freeBooksImportFailed => 'Mekuru 无法将这本书添加到书库。';

  @override
  String get freeBooksAozoraAttribution =>
      '来自青空文库，一个由志愿者录入日文书籍的免费图书馆。每本书的最后一页都保留了他们的署名。';

  @override
  String get freeBooksTabGradedReaders => '分级读物';

  @override
  String get freeBooksTabAozora => '青空文库';

  @override
  String get freeBooksTadokuSearchHint => '搜索分级读物';

  @override
  String get freeBooksTadokuLevelStart => '起步';

  @override
  String get freeBooksTadokuPagesOnly => '仅页面';

  @override
  String get freeBooksTadokuPagesOnlyNote =>
      '这本书的 PDF 是页面图片，所以无法点击其中的词语。使用 OCR（Pro 功能）后即可点击。';

  @override
  String get freeBooksTadokuAudio => '可在 tadoku.org 播放它的音频。';

  @override
  String get freeBooksViewOnTadoku => '在 tadoku.org 查看';

  @override
  String get freeBooksTadokuLicense => '许可：CC BY-NC-ND 4.0';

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

    return '$charactersString 字';
  }

  @override
  String freeBooksTadokuAttribution({required String publisher}) {
    return '分级读物由 NPO Tadoku Supporters（$publisher）出版，依据 CC BY-NC-ND 4.0 免费提供。Mekuru 从 tadoku.org 原样下载。';
  }

  @override
  String get attributionFreeBooksTitle => '免费书籍';

  @override
  String get attributionFreeBooksDescription =>
      '经典名著来自青空文库，其目录依据 CC BY 4.0 共享。它们的阅读等级和篇幅使用 aozorabunko-clean 数据集（CC BY 4.0）估算。分级读物由 NPO Tadoku Supporters 出版，依据 CC BY-NC-ND 4.0 共享，并从 tadoku.org 原样下载。';

  @override
  String readingProgressPercent({required int percent}) {
    return '已读 $percent%';
  }

  @override
  String get libraryBookOptions => '书籍选项';

  @override
  String get highlightColorYellow => '黄色';

  @override
  String get readerSelectSentence => '选择整句';

  @override
  String readerPageOf({required int page, required int total}) {
    return '第 $page 页，共 $total 页';
  }

  @override
  String get readerNextPage => '下一页';

  @override
  String get readerPreviousPage => '上一页';

  @override
  String get readerShowHideControls => '显示或隐藏控件';

  @override
  String get readerSeekBarLabel => '阅读位置';

  @override
  String get readerVolumeKeysTitle => '音量键翻页';

  @override
  String get readerVolumeKeysDownNext => '下键：下一页';

  @override
  String get readerVolumeKeysUpNext => '上键：下一页';

  @override
  String get ndlTextModelTitle => '扫描书籍识别 — NDLOCR-Lite';

  @override
  String get ndlTextModelDescription =>
      '设备端 OCR 会用它识别从 PDF 导入的书籍，它能更准确地读取较长的文字行。“免费书籍”中的扫描版分级读物需要它。页面图像不会离开你的设备。';

  @override
  String get ndlTextModelPromptTitle => '需要扫描书籍识别';

  @override
  String ndlTextModelPromptBody({required String size}) {
    return '这本免费书籍由扫描的文字页面组成。设备端 OCR 需要用扫描书籍识别来读取它们，大小为 $size，可在“下载”中获取。';
  }

  @override
  String get localOcrLicenseNdl =>
      'NDLOCR-Lite 文字识别模型 © 日本国立国会图书馆（国立国会図書館）。未经修改，用于读取扫描书籍。CC BY 4.0。';

  @override
  String get lookupTabDictionary => '词典';

  @override
  String get lookupTabSentence => '句子';

  @override
  String get sentenceTranslationTapToShow => '点按以显示译文';

  @override
  String sentenceTranslationDownload({required String size}) {
    return '下载日语翻译（$size），即可离线翻译句子。';
  }

  @override
  String get sentenceTranslationDownloadIos => '翻译需要 Apple 的日语语言包。';

  @override
  String get sentenceTranslationUnsupported => '此设备不支持句子翻译。';

  @override
  String get sentenceTranslationFailed => '无法翻译这个句子。';

  @override
  String get sentenceTranslationEngine => '机器翻译';

  @override
  String get sentenceTranslationEngineIos => '由 Apple 翻译';

  @override
  String get sentenceTranslationEdit => '编辑句子';

  @override
  String get sentenceTranslateElsewhere => '在其他应用中翻译';

  @override
  String get sentenceTranslateElsewhereIos => '分享';

  @override
  String get sentenceTranslateElsewhereChooser => '选择翻译应用';

  @override
  String get sentenceTranslateElsewhereNone => '此设备上没有可以翻译文本的应用';

  @override
  String get settingsSentenceTranslationTitle => '句子翻译';

  @override
  String get settingsSentenceTranslationShown => '显示译文';

  @override
  String get settingsSentenceTranslationHidden => '点按后显示';

  @override
  String get settingsSentenceTranslationOff => '关闭';

  @override
  String get downloadsSentenceTranslationTitle => '日语翻译';

  @override
  String get downloadsSentenceTranslationSubtitle => '离线翻译所查词语所在的句子。';

  @override
  String get ankidroidDataSourceSentenceTranslation => '句子译文';

  @override
  String get attributionFirefoxTranslationsTitle => 'Firefox Translations';

  @override
  String get attributionFirefoxTranslationsDescription =>
      '在 Android 上，句子翻译使用 Mozilla 的 Firefox Translations 引擎和模型，在你的设备上运行。';

  @override
  String get sentenceTranslationLowMemoryTitle => '此手机可能运行吃力';

  @override
  String get sentenceTranslationLowMemoryBody =>
      '句子翻译需要约 250 MB 内存。在此手机上可能会很慢，或导致 Mekuru 关闭。如果出现这种情况，请在“设置 › 句子翻译”中将其关闭。';

  @override
  String get sentenceTranslationTurnOff => '关闭';

  @override
  String get settingsTranslationModelTitle => '翻译模型';

  @override
  String get translationModelStandard => '标准';

  @override
  String get translationModelHigh => '高质量';

  @override
  String translationModelStandardOption({required String size}) {
    return '标准（$size）';
  }

  @override
  String translationModelHighOption({required String size}) {
    return '高质量（$size）';
  }

  @override
  String translationHighQualityDownloading({required String percent}) {
    return '高质量：正在下载 $percent%';
  }

  @override
  String translationModelHighDownloadFirst({required String size}) {
    return '尚未下载。点按下载（$size）。';
  }

  @override
  String get translationHighQualityNotReady => '高质量模型尚未就绪，正在使用标准模型。';

  @override
  String get translationHighQualityCouldNotLoad => '高质量模型无法加载，正在使用标准模型。';

  @override
  String get translationHighQualityTooSlow => '高质量模型耗时过长，暂时使用标准模型。';

  @override
  String get translationHighQualityStarting => '正在启动高质量模型，首次翻译可能需要一点时间。';

  @override
  String get translationHighQualityDownloadFailedTitle => '高质量模型下载失败';

  @override
  String get translationHighQualityDownloadFailedBody => '请在 Mekuru 的“下载”中重试。';

  @override
  String get translationHighQualityNeedsStandard => '高质量模型无法加载。下载标准模型即可翻译这句话。';

  @override
  String get translationHighQualityLowMemoryBody =>
      '高质量模型需要约 2 GB 内存。在此手机上可能会很慢，或导致 Mekuru 关闭。如果出现这种情况，请在“设置 › 翻译模型”中切换回标准。';

  @override
  String get translationHighQualityUseStandard => '使用标准';

  @override
  String get downloadsHighQualityTitle => '高质量翻译（Gemma 4）';

  @override
  String get downloadsHighQualitySubtitle => '更大的模型，句子翻译效果更好，适合内存充足的手机。';

  @override
  String get attributionGemmaTitle => 'Gemma 4';

  @override
  String get attributionGemmaDescription =>
      '在 Android 上，高质量翻译模型是 Google 的 Gemma 4，通过 LiteRT-LM 在你的设备上运行。';

  @override
  String translationMobileDataBody({required String size}) {
    return '翻译模型大小约为 $size。你正在使用移动数据或热点，下载可能会消耗你的流量。';
  }

  @override
  String get serverBrowseDownloadInterrupted => '下载已中断。请重新下载这本书。';

  @override
  String get serverErrorConnectionGone => '服务器连接已被删除或停用。';

  @override
  String get ocrErrorCertificateUntrusted =>
      'OCR 服务器的证书不受信任。如果它使用自有（自签名）证书，请在自定义 OCR 服务器设置中打开“接受自签名证书”。';

  @override
  String get ocrErrorAuthFailed => '身份验证失败。请在自定义 OCR 服务器设置中检查共享密钥。';

  @override
  String get ocrErrorJobForbidden => '此 OCR 任务属于其他账户。请重新开始 OCR。';

  @override
  String get ocrErrorNoCredits => 'OCR 点数不足。';

  @override
  String get ocrErrorJobNotFound => '找不到 OCR 任务。请重新开始 OCR。';

  @override
  String get ocrErrorJobInactive => 'OCR 任务已失效。请重新开始 OCR。';

  @override
  String ocrErrorRejected({required String details}) {
    return 'OCR 服务器拒绝了请求：$details';
  }

  @override
  String ocrErrorServer({required int status}) {
    return 'OCR 服务器错误（$status）。服务器可能已停止运行或配置有误。';
  }

  @override
  String get ocrErrorConnectFailed => '无法连接 OCR 服务器。请检查服务器 URL，并确认服务器正在运行。';

  @override
  String get ocrErrorTimedOut => 'OCR 服务器没有响应（已超时）。';

  @override
  String get ocrErrorHostNotFound => '找不到 OCR 服务器的地址。请检查服务器 URL。';

  @override
  String ocrErrorStatus({required int status, required String details}) {
    return 'OCR 服务器返回错误 $status：$details';
  }

  @override
  String get ocrErrorMalformedResponse =>
      'OCR 服务器返回了 Mekuru 无法读取的响应。请确认服务器 URL 指向兼容的 OCR 服务器。';

  @override
  String get ocrErrorServerUrlInvalid =>
      'OCR 服务器 URL 无效。请使用以 http:// 或 https:// 开头的完整 URL。';

  @override
  String get ocrErrorSignInFailed => '无法登录 OCR 服务。';

  @override
  String ocrErrorPageImageMissing({required String path}) {
    return '无法读取漫画图片“$path”。请确认漫画的图片文件夹仍然存在。';
  }

  @override
  String ocrErrorPageImageAccessLost({required String path}) {
    return '无法从你选择的文件夹读取漫画图片“$path”。如果文件夹的访问权限有变，请重新导入漫画。';
  }

  @override
  String get ocrErrorRecognitionFailed => '文字识别失败。';

  @override
  String get localOcrImageUnsupported => '此页图片的格式或尺寸无法用于 OCR。';

  @override
  String get localOcrTooManyFailures => '连续多页识别失败，扫描已停止。进度已保存。';

  @override
  String get localOcrBookChanged => '漫画已更改或文件缺失。请重新开始扫描。';

  @override
  String get localOcrStillRunning => 'OCR 仍在运行或正在停止。请稍后再试。';

  @override
  String get localOcrJobEnded => '此扫描已停止或已完成。';

  @override
  String get localOcrDownloadNetwork => '下载无法连接。请检查网络连接后重试。';

  @override
  String get localOcrDownloadDamaged => '下载的文件已损坏。请重新下载。';

  @override
  String get localOcrModelInstallFailed => '无法安装下载的模型。请重试。';

  @override
  String get proErrorLoadAccess => '无法检查你的 Pro 权限。请稍后再试。';

  @override
  String get proErrorOffline => '没有网络连接。请检查网络连接后重试。';

  @override
  String get proErrorSignInRequired => '使用 OCR 付费功能前，请先使用 Google 登录。';

  @override
  String get proErrorAppCheck => 'Mekuru 无法向服务器完成验证。请等待几分钟后重试。';

  @override
  String proErrorStore({required String store}) {
    return '无法连接 $store。请稍后再试。';
  }

  @override
  String get proErrorPurchasesUnavailable => '此设备不支持购买。';

  @override
  String get proErrorPurchaseNotStarted => '购买未能开始。请重试。';

  @override
  String proErrorPurchaseTimeout({required String store}) {
    return '$store 未能及时完成购买。如果已扣款，请点按“恢复购买”。';
  }

  @override
  String get proPurchasePending => '你的付款正在处理中。确认后将自动解锁 Pro。';

  @override
  String get proErrorPaymentDeclined => '无法处理你的付款。请尝试其他付款方式。';

  @override
  String get proErrorPurchaseCancelled => '购买已取消。';

  @override
  String get proErrorPurchaseNotConfirmed => '无法确认这笔购买。请点按“恢复购买”重试。';

  @override
  String get proRestoreNothingFound =>
      '在 Google Play 当前登录的 Google 账号下未找到 Pro 购买记录。';

  @override
  String get proRestoreNothingFoundIos =>
      '在 App Store 当前登录的 Apple 账户下未找到 Pro 购买记录。';

  @override
  String get proErrorSignInCancelled => 'Google 登录已取消。';

  @override
  String get proErrorTooManySignIns => '最近的登录尝试过多。请等待几分钟后再试。';

  @override
  String settingsCustomOcrServerUnhealthy({required String status}) {
    return '已连接，但 /health 返回的状态是“$status”，而不是“ok”。';
  }

  @override
  String get downloadInterrupted => '下载已中断。请点按“下载”重试。';

  @override
  String get downloadsDownloadComplete => '下载完成。';

  @override
  String get downloadsDeleted => '已删除。';

  @override
  String get downloadsDeleteFailed => '无法删除文件。请重试。';

  @override
  String get downloadsEnhancedFuriganaInstalledRestart => '增强词典已安装。请重启应用以启用。';

  @override
  String get downloadsEnhancedFuriganaInstalledLowRam =>
      '增强词典已安装。请关闭低内存模式并重启应用以启用。';

  @override
  String get downloadsEnhancedFuriganaRemoved => '增强词典已移除。请重启应用以切换回内置词典。';

  @override
  String get downloadNotFinished => '下载未完成。请重试。';

  @override
  String get commonNoSaveDialog => '此设备没有文件选择器，因此 Mekuru 无法在此将文件保存到存储中。';

  @override
  String get downloadWaitingConnection => '正在等待网络连接。';

  @override
  String get downloadRetrying => '下载已中断。即将重试…';

  @override
  String get downloadsWordFrequencySwitchedOff =>
      '已安装，但已关闭。请在“管理词典”中启用它，用于搜索排名。';

  @override
  String get localOcrCouldNotContinue => 'OCR 无法继续。请重试。';

  @override
  String get serverErrorUnreadable =>
      '服务器返回了 Mekuru 无法读取的响应。请确认 URL 指向您的 Komga 或 Kavita 服务器。';

  @override
  String get serverErrorUnknown => '无法完成请求。请重试。';

  @override
  String get serverErrorSecureConnection =>
      '无法与服务器建立安全连接。如果服务器未使用 https，请让地址以 http:// 开头。';

  @override
  String get dictionaryImportUnreadable =>
      '无法将此文件读取为词典。请导入 Yomitan 词典（.zip）或词典集合（.json）。';

  @override
  String get dictionaryImportFailed => '无法导入词典。请重试。';

  @override
  String get settingsLowRamModeTitle => '低内存模式';

  @override
  String get settingsLowRamModeSubtitle => '适用于电子墨水屏阅读器和内存不超过 4 GB 的设备';

  @override
  String get lowRamModeHintTitle => '开启低内存模式？';

  @override
  String get lowRamModeHintBody =>
      '此设备的内存不超过 4 GB。低内存模式会让 Mekuru 占用更少内存，这样你切换应用时，Android 不太会将它关闭。此模式会关闭句子翻译、设备端 OCR、增强振假名词典和动画。你可以在“设置 › 低内存模式”中更改。';

  @override
  String get lowRamModeHintDontShowAgain => '不再显示';

  @override
  String get lowRamModeTurnOn => '开启';

  @override
  String get lowRamModeNotNow => '暂不';

  @override
  String get lowRamModeCloseBody =>
      '增强振假名词典在 Mekuru 关闭前会一直占用约 250 MB 内存。现在关闭 Mekuru 即可释放，然后再重新打开。';

  @override
  String get lowRamModeCloseNow => '立即关闭 Mekuru';

  @override
  String get lowRamModeOffHere => '低内存模式下已关闭';

  @override
  String get readerSearchTooltip => '在书中搜索';

  @override
  String get readerSearchHint => '搜索本书';

  @override
  String get readerSearchNoResults => '本书中没有匹配项';

  @override
  String readerSearchResultCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个匹配项',
      one: '1 个匹配项',
    );
    return '$_temp0';
  }

  @override
  String readerSearchResultsCapped({required int count}) {
    return '仅显示前 $count 个匹配项';
  }

  @override
  String get mangaDetectSpreadsTitle => '检测跨页';

  @override
  String get mangaDetectSpreadsSubtitle => '在双页模式中单独显示宽页面';

  @override
  String get mangaShiftSpreadsTitle => '配对后移一页';

  @override
  String get mangaShiftSpreadsSubtitle => '适用于页面配对错误的书';

  @override
  String get mangaBackgroundTitle => '背景';

  @override
  String get mangaBackgroundBlack => '黑色';

  @override
  String get mangaBackgroundGray => '灰色';

  @override
  String get mangaBackgroundWhite => '白色';

  @override
  String get mangaBackgroundAuto => '自动';

  @override
  String get mangaBackgroundBlur => '模糊';

  @override
  String get readerAddNote => '添加笔记';

  @override
  String get libraryDeleteBookFailed => '无法删除这本书。它仍在你的书库中。请重试。';

  @override
  String get readerBookmarkDeleteFailed => '无法删除书签。请重试。';

  @override
  String get readerHighlightDeleteFailed => '无法删除高亮。请重试。';

  @override
  String get readerNoteSaveFailed => '无法保存笔记。请重试。';

  @override
  String get commonLoadFailed => '无法加载。请关闭 Mekuru 后重新打开。';

  @override
  String get commonSearchFailed => '搜索失败。请重试。';

  @override
  String commonExportFailed({required String format}) {
    return '无法导出 $format。请重试。';
  }

  @override
  String get ocrDeleteFailed => '无法删除 OCR 文本。请重试。';

  @override
  String get libraryConvertToMangaFailed => '无法转换这本书。请重试。';

  @override
  String get libraryCoverChangeFailed => '无法更换封面。请重试。';

  @override
  String get libraryReadFolderFailed => '无法读取文件夹。请重新选择。';

  @override
  String get backupFullJobExportDoneTitle => '备份完成';

  @override
  String get backupFullNotSavedTitle => '备份尚未保存';

  @override
  String backupFullNotSaved({required String size}) {
    return '完整备份（$size）已就绪，但尚未保存。请选择保存位置。';
  }

  @override
  String get backupFullDiscardButton => '不保存并关闭';

  @override
  String get backupFullDiscardConfirm => '删除此备份？它尚未保存到任何位置。';

  @override
  String get backupFullJobRestoreDoneTitle => '恢复已就绪';

  @override
  String get backupNotCreated => '无法创建备份。请重试。';

  @override
  String get backupExportNotFinished => '无法导出备份。请重试。';

  @override
  String get backupFileNotOpened => '无法打开文件。请重试。';

  @override
  String get backupRestoreNotFinished => '无法恢复备份。请重试。';

  @override
  String get backupTooNew => '此备份由较新版本的 Mekuru 创建。请更新 Mekuru 后再试。';

  @override
  String get backupFileUnreadable => '无法读取此备份文件。请选择其他文件。';

  @override
  String get backupApplyNotFinished => '无法从备份更新书籍。请重试。';

  @override
  String get backupFullNotStarted => '无法开始完整备份。请重试。';

  @override
  String get backupFullRestoreNotStarted => '无法开始完整恢复。请重试。';

  @override
  String get dictionaryManagerPendingBackupFailed => '无法应用备份设置。请重试。';

  @override
  String get libraryFavoriteChangeFailed => '无法更改星标。请重试。';

  @override
  String get libraryRenameBookFailed => '无法重命名图书。请重试。';

  @override
  String get libraryRenameCollectionFailed => '无法重命名收藏集。请重试。';

  @override
  String get libraryDeleteCollectionFailed => '无法删除收藏集。请重试。';

  @override
  String get libraryCreateCollectionFailed => '无法创建收藏集。请重试。';

  @override
  String get libraryCollectionChangeFailed => '无法保存对收藏集的更改。请重试。';

  @override
  String get mangaPageImageLoadFailed => '无法加载此页的图片。';

  @override
  String get mangaReaderPagesMissing => '此漫画的页面数据丢失。请重新导入漫画。';

  @override
  String get readerStoppedWhileOpening => '阅读器在打开图书时停止运行。点击重试。';

  @override
  String get readerBookFileUnreadable => '此书的文件丢失或无法读取。请重新导入此书。';

  @override
  String get readerCouldNotOpen => '无法打开此书。点击重试。';

  @override
  String get userDictionaryName => '我的释义';

  @override
  String get userDictionarySubtitle => '您添加的释义';

  @override
  String get userDictionaryDeleteBody => '删除“我的释义”？\n您自己编写的所有释义都将丢失。此操作无法撤销。';

  @override
  String get userDefinitionAdd => '添加我的释义';

  @override
  String get userDefinitionEdit => '编辑我的释义';

  @override
  String get userDefinitionTermLabel => '单词';

  @override
  String get userDefinitionReadingLabel => '读音（可选）';

  @override
  String get userDefinitionDefinitionLabel => '释义';

  @override
  String userDefinitionDeleteTitle({required String term}) {
    return '删除您对“$term”的释义？';
  }

  @override
  String get wordAudioPlayTooltip => '播放单词音频';

  @override
  String get wordAudioFailed => '无法播放这个单词的音频。';

  @override
  String wordAudioMobileBody({required String size}) {
    return '单词音频需要大小为 $size 的单词列表。你正在使用移动数据或热点，下载可能会消耗你的流量。';
  }

  @override
  String get wordAudioTitle => '单词音频';

  @override
  String get wordAudioDescription =>
      '由 AI 语音朗读词典中的单词。这个单词列表只需下载一次；之后点按扬声器时才下载对应单词的音频。音调为东京方言，较少见的单词可能不准确。';

  @override
  String get wordAudioReady => '单词列表已安装。查词时点按扬声器即可。';

  @override
  String get aboutWordAudioTitle => '单词音频';

  @override
  String get aboutWordAudioDescription =>
      '单词音频由 AI 使用 Google Cloud Text-to-Speech 生成，并非真人录音。音调为东京方言，较少见的单词可能不准确。';

  @override
  String get aboutWordAudioVoiceLabel => '声音：';

  @override
  String get aboutWordAudioAccentsLabel => '音调：';

  @override
  String get aboutWordAudioOtherAccentsLabel => '其他单词的音调：';

  @override
  String get aboutWordAudioWordsLabel => '单词列表：';

  @override
  String get ankidroidDataSourceWordAudio => '单词音频';

  @override
  String get ankidroidWordAudioPreview => '这个单词的音频';

  @override
  String ankidroidPitchGraphPreview({required String readings}) {
    return '$readings 的音调图';
  }

  @override
  String get wordAudioAnkiFailed => '无法添加单词音频，卡片已在没有音频的情况下发送。';

  @override
  String get wordAudioPackTitle => '单词音频离线包';

  @override
  String get wordAudioPackDescription => '将所有单词的音频保存到此设备，扬声器和 Anki 卡片无需联网即可使用。';

  @override
  String get wordAudioPackReady => '已安装。单词音频可离线使用。';

  @override
  String wordAudioPackWarning({required String size}) {
    return '此下载大小为 $size，会保存在你的设备上。没有它也能使用单词音频：点按扬声器时才下载对应单词的音频。';
  }

  @override
  String wordAudioPackMobileBody({required String size}) {
    return '离线包大小为 $size。你正在使用移动数据或热点，下载可能会消耗你的流量。';
  }

  @override
  String get wordAudioPackFailedTitle => '单词音频下载失败';

  @override
  String get backgroundWorkWordAudio => '正在下载单词音频';

  @override
  String get dictionarySearchByRadical => '按部首搜索';

  @override
  String get radicalPickerHint => '点按汉字中能看到的部件';

  @override
  String radicalPickerMatches({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 个汉字符合',
      one: '$countString 个汉字符合',
    );
    return '$_temp0';
  }

  @override
  String get aboutRadkfileLabel => '部首搜索（RADKFILE/KRADFILE）：';

  @override
  String get dictionarySearchByHandwriting => '手写汉字';

  @override
  String get handwritingHint => '写一个汉字，尽量按笔顺书写';

  @override
  String get handwritingUndoStroke => '撤销一笔';

  @override
  String handwritingMobileDataBody({required String size}) {
    return '手写模型约 $size。你正在使用移动数据或热点，下载可能会消耗你的流量。';
  }

  @override
  String get downloadsHandwritingTitle => '手写识别';

  @override
  String downloadsHandwritingDescription({required String size}) {
    return '手写汉字来查词。Google 的 ML Kit 模型，约 $size';
  }

  @override
  String get downloadsHandwritingDownloaded => '可在词典搜索和查词中手写汉字';

  @override
  String get downloadsDeleteHandwritingTooltip => '删除手写模型';

  @override
  String get downloadsDeleteHandwritingTitle => '删除手写模型';

  @override
  String get downloadsDeleteHandwritingBody => '删除手写识别模型？你之后可以重新下载。';

  @override
  String get downloadsHandwritingAttributionPrefix => '手写识别：';
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get appTitle => 'Mekuru';

  @override
  String get navLibrary => '书库';

  @override
  String get navDictionary => '词典';

  @override
  String get navVocabulary => '生词本';

  @override
  String get navYou => '我的';

  @override
  String get navRecent => '最近';

  @override
  String get navStats => '统计';

  @override
  String get navFreeBooks => '免费书籍';

  @override
  String get recentlyReadTitle => '最近阅读';

  @override
  String get recentlyReadEmpty => '你打开过的书会显示在这里。';

  @override
  String recentlyReadDaysAgo({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天前',
      one: '昨天',
      zero: '今天',
    );
    return '$_temp0';
  }

  @override
  String get settingsNavBarTitle => '导航栏';

  @override
  String get navBarEditorHint => '拖动可调整顺序。最多 5 个标签页。书库始终显示。隐藏的标签页可在设置中打开。';

  @override
  String get navBarLibraryNote => '始终显示';

  @override
  String get navBarYouNote => '同时隐藏“我的”和“设置”时，设置会出现在书库的顶部栏中。';

  @override
  String get settingsSectionHiddenTabs => '隐藏的标签页';

  @override
  String get commonHelp => '帮助';

  @override
  String get commonImport => '导入';

  @override
  String get commonOpenNow => '立即打开';

  @override
  String get commonCancel => '取消';

  @override
  String get commonClose => '关闭';

  @override
  String get commonSave => '保存';

  @override
  String get commonDelete => '删除';

  @override
  String get commonDownload => '下载';

  @override
  String get commonOpenDictionary => '打开词典';

  @override
  String get commonManageDictionaries => '管理词典';

  @override
  String get commonClearAll => '全部清除';

  @override
  String get commonClearSearch => '清除搜索';

  @override
  String get commonBack => '返回';

  @override
  String get commonRetry => '重试';

  @override
  String get commonOk => '确定';

  @override
  String get commonDone => '完成';

  @override
  String get commonUndo => '撤销';

  @override
  String get commonUnlock => '解锁';

  @override
  String get commonOpenSettings => '打开设置';

  @override
  String get commonOpenDownloads => '打开下载';

  @override
  String get commonGotIt => '知道了';

  @override
  String get settingsInfoTooltip => '这有什么作用？';

  @override
  String get commonNoFilePicker => '此设备没有文件选择器，因此 Mekuru 无法在此打开存储中的文件。';

  @override
  String get commonPickedFileUnreadable =>
      'Mekuru 无法读取你选择的文件。请重新选择，或从其他应用或文件夹中选择。';

  @override
  String ankidroidAlreadyInDeck({required String deck}) {
    return '已存在于“$deck”';
  }

  @override
  String libraryBatchImportProgress({
    required int current,
    required int total,
  }) {
    return '正在导入第 $current 个，共 $total 个…';
  }

  @override
  String libraryImportedBooks({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已导入 $count 本书',
      one: '已导入 $count 本书',
    );
    return '$_temp0';
  }

  @override
  String libraryImportPartial({required int succeeded, required int total}) {
    return '已导入 $succeeded 个，共 $total 个。';
  }

  @override
  String libraryImportFailedFile({
    required String file,
    required String reason,
  }) {
    return '无法导入 $file：$reason';
  }

  @override
  String get libraryImportReasonPasswordProtected => '此文件受密码保护。';

  @override
  String get libraryImportReasonSolidRar =>
      '此 RAR 文件使用旧版 RAR 的固实压缩，Mekuru 无法打开。请将页面重新打包为 CBZ（ZIP）文件后再导入。';

  @override
  String get libraryImportReasonDamaged => '文件已损坏或格式不正确。';

  @override
  String get libraryImportReasonNoPages => '未找到任何页面或图片。';

  @override
  String libraryImportReasonImagesMissing({required String folder}) {
    return '未找到页面图片。请将图片放在此文件旁名为“$folder”的文件夹中。';
  }

  @override
  String get libraryImportReasonInICloud =>
      '部分文件仍在 iCloud 中，无法下载。请在“文件”App 中按住该文件夹，轻点“立即下载”，然后重新导入。';

  @override
  String get libraryImportReasonUnsupported => '不支持此文件类型。';

  @override
  String get libraryImportReasonDictionary => '这是词典，不是书籍。请在“词典管理”中导入。';

  @override
  String get libraryImportReasonBackup => '这是 Mekuru 的备份，不是书籍。请在设置的“备份与恢复”中恢复。';

  @override
  String get libraryImportReasonUnreadable => '无法读取该文件。';

  @override
  String get libraryImportReasonUnknown => '出了点问题。';

  @override
  String librarySortTooltip({required String label}) {
    return '排序：$label';
  }

  @override
  String get libraryEmptyTitle => '你的书库已准备好迎接第一本书';

  @override
  String get libraryEmptySubtitle => '导入一些可阅读的内容，安装词典，几分钟内就可以开始保存单词。';

  @override
  String get libraryFreeBooksLink => '浏览免费书籍';

  @override
  String get libraryImportEpub => '导入EPUB';

  @override
  String get libraryImportManga => '导入漫画';

  @override
  String get libraryGetDictionaries => '获取词典';

  @override
  String get libraryContinueReading => '继续阅读';

  @override
  String get libraryRestoreBackup => '恢复备份';

  @override
  String get librarySupportedMediaTitle => '支持的媒体格式';

  @override
  String get libraryEpubBooksTitle => 'EPUB电子书';

  @override
  String get libraryEpubBooksDescription =>
      '支持标准.epub文件。点击“+”按钮并选择“导入EPUB”即可从设备添加。';

  @override
  String get libraryMokuroTitle => 'Mokuro漫画';

  @override
  String get libraryMokuroDescription =>
      '通过选择文件夹，然后选择.mokuro或.html文件来导入漫画。页面图片将从同名的相邻文件夹加载。';

  @override
  String get libraryMokuroFormatDescription =>
      '.mokuro文件由mokuro工具生成，该工具对漫画页面进行OCR以提取日文文本。';

  @override
  String get libraryLearnHowToCreateMokuroFiles => '了解如何创建.mokuro文件';

  @override
  String get librarySortBy => '排序方式';

  @override
  String get librarySortDateImported => '导入日期';

  @override
  String get librarySortRecentlyRead => '最近阅读';

  @override
  String get librarySortAlphabetical => '按字母顺序';

  @override
  String get libraryImportTitle => '导入';

  @override
  String get libraryImportEpubSubtitle => '导入EPUB文件';

  @override
  String get libraryLargeImportWarnTitle => '书籍较大';

  @override
  String libraryLargeImportWarnBody({required int sizeMb}) {
    return '所选的最大书籍为 $sizeMb MB。此设备内存有限，过大的书籍可能无法在阅读器中打开。仍要导入吗？';
  }

  @override
  String get libraryLargeImportWarnAction => '仍然导入';

  @override
  String get libraryFileNameTooLong => '文件名过长，无法打开。请将文件重命名为较短的名称，然后重试。';

  @override
  String get libraryImportMangaSubtitle => '选择漫画压缩包或 Mokuro 文件夹';

  @override
  String get libraryImportPdf => '导入 PDF';

  @override
  String get libraryImportPdfSubtitle => '导入 PDF 文件';

  @override
  String get pdfScannedTitle => '这个 PDF 看起来是扫描件';

  @override
  String pdfScannedBody({required String title}) {
    return 'Mekuru 在“$title”中找不到可读取的文字：它的页面是图片，就像扫描件一样，所以暂时无法点击其中的词语。你仍然可以逐页阅读。\n\n用文字制作的 PDF（例如大多数电子书）可以直接使用。对于扫描件，OCR（Pro 功能）可以识别其中的文字，让词语可以点击。';
  }

  @override
  String libraryImportFromServer({required String serverName}) {
    return '从 $serverName 下载';
  }

  @override
  String get libraryImportMangaTitle => '导入漫画';

  @override
  String get libraryImportMangaDescription =>
      '请选择要导入漫画压缩包（CBZ、CBR、ZIP 或 RAR）还是 Mokuro 导出的文件夹。';

  @override
  String get libraryImportMokuroFolder => 'Mokuro 文件夹';

  @override
  String get libraryImportMokuroFolderSubtitle =>
      '请选择包含 .mokuro 或 .html 文件及其图片文件夹或压缩包的文件夹，子文件夹也会被搜索。';

  @override
  String get libraryWhatIsMokuro => '什么是 Mokuro？';

  @override
  String get libraryImportCbzArchive => '漫画压缩包';

  @override
  String get libraryImportCbzArchiveSubtitle =>
      '导入包含漫画页面的 .cbz、.cbr、.zip 或 .rar 文件';

  @override
  String get libraryImportedWithoutOcrMessage =>
      '已导入，但未包含 OCR。要获得文本覆盖层，请导入外部 OCR 输出（如 .mokuro）。';

  @override
  String get libraryCouldNotOpenMokuroProjectPage => '无法打开 Mokuro 项目页面。';

  @override
  String get libraryNoMangaManifestFound =>
      '在选定的文件夹及其子文件夹中未找到 .mokuro 或 .html 文件。';

  @override
  String get librarySelectedFolder => '已选择文件夹';

  @override
  String libraryMangaFilesFound({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '找到$count个漫画文件',
      one: '找到$count个漫画文件',
    );
    return '$_temp0';
  }

  @override
  String get dictionarySearchHint => '可用汉字、假名或罗马音搜索...';

  @override
  String get dictionaryNoDictionariesTitle => '尚未导入词典';

  @override
  String get dictionaryNoDictionariesSubtitle =>
      '安装入门词包或导入你自己的 Yomitan 词典后即可开始搜索。';

  @override
  String get dictionaryRecommendedStarterPack => '推荐入门词包';

  @override
  String get dictionaryNoEnabledTitle => '你的词典已关闭';

  @override
  String get dictionaryNoEnabledSubtitle => '至少启用一个词典以完成查词，或安装推荐入门词包。';

  @override
  String get dictionaryEnableDictionaries => '启用词典';

  @override
  String get dictionaryStarterPack => '入门词包';

  @override
  String get dictionaryNoResultsFound => '未找到结果。';

  @override
  String get dictionarySearchForAWord => '查找单词';

  @override
  String get dictionarySearchForAWordSubtitle => '可输入汉字、平假名、片假名或罗马音';

  @override
  String get dictionaryRecent => '最近';

  @override
  String dictionarySavedWord({required String expression}) {
    return '已保存“$expression”';
  }

  @override
  String get dictionaryWordAlreadyExistsInVocab => '单词已存在于词汇列表';

  @override
  String dictionaryCopiedWord({required String expression}) {
    return '已复制“$expression”';
  }

  @override
  String get dictionaryWordAlreadyExistsInAnki => '单词已存在于默认牌组';

  @override
  String dictionaryAddedToAnki({required String expression}) {
    return '已将“$expression”添加到Anki';
  }

  @override
  String dictionarySentToAnkiMobile({required String expression}) {
    return '已将“$expression”发送到AnkiMobile';
  }

  @override
  String get dictionaryCopyTooltip => '复制';

  @override
  String get dictionaryAlreadyInAnkiTooltip => '已在默认Anki牌组。长按可强制添加';

  @override
  String get dictionaryCheckingAnkiTooltip => '正在检查默认Anki牌组';

  @override
  String dictionarySendToAnkiTooltip({required String app}) {
    return '发送到$app';
  }

  @override
  String get dictionaryAlreadyInVocabTooltip => '已在单词本';

  @override
  String get dictionarySaveToVocabularyTooltip => '保存到单词本';

  @override
  String get dictionaryVeryCommon => '非常常见';

  @override
  String get dictionaryCommon => '常见';

  @override
  String get dictionaryUncommon => '不常见';

  @override
  String get dictionaryRare => '罕见';

  @override
  String get dictionaryOnyomiLabel => '音读：';

  @override
  String get dictionaryKunyomiLabel => '训读：';

  @override
  String dictionaryKanjiStrokeCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count画',
      one: '$count画',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryAnimateStrokeOrderTooltip => '演示笔顺';

  @override
  String get vocabularySearchSavedWordsHint => '搜索已保存单词';

  @override
  String get vocabularyExportCsvTooltip => '导出CSV';

  @override
  String get vocabularyEmptyTitle => '还没有已保存的单词';

  @override
  String get vocabularyEmptySubtitle => '通过词典查询或阅读时保存单词，它们会带有上下文显示在这里。';

  @override
  String vocabularyNoMatches({required String query}) {
    return '未找到与“$query”匹配的内容';
  }

  @override
  String get vocabularyNoMatchesSubtitle => '请尝试表达、读音或释义片段。';

  @override
  String vocabularySelectedCount({required int count}) {
    return '已选$count个';
  }

  @override
  String get vocabularyDeselectAllTooltip => '取消全选';

  @override
  String get vocabularySelectAllTooltip => '全选';

  @override
  String get vocabularyExportSelectedTooltip => '导出已选';

  @override
  String get vocabularyCsvExported => 'CSV 已导出';

  @override
  String get vocabularyNoDefinition => '暂无释义';

  @override
  String get vocabularyContextLabel => '上下文：';

  @override
  String vocabularyAddedOn({required String date}) {
    return '添加时间：$date';
  }

  @override
  String get vocabularyTabSaved => '已保存';

  @override
  String get vocabularyTabLookedUp => '查过的词';

  @override
  String get vocabularySearchLookedUpHint => '搜索查过的单词';

  @override
  String vocabularyLookedUpTimes({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '查过 $count 次',
      one: '查过 $count 次',
    );
    return '$_temp0';
  }

  @override
  String get vocabularySortMostLookedUp => '查询最多';

  @override
  String get vocabularyHistoryEmptyTitle => '还没有查过的单词';

  @override
  String get vocabularyHistoryEmptySubtitle =>
      '阅读时点按的单词会列在这里，方便你再次找到，并保存想学的单词。';

  @override
  String get vocabularyClearHistory => '清除历史记录';

  @override
  String get vocabularyClearHistoryBody => '列表中所有查过的单词都会被移除。已保存的单词会保留。';

  @override
  String vocabularyDeletedWord({required String expression}) {
    return '已删除“$expression”';
  }

  @override
  String ocrPagesProgress({required int completed, required int total}) {
    return '$completed/$total 页';
  }

  @override
  String ocrEtaSecondsRemaining({required int seconds}) {
    return '约剩余 $seconds 秒';
  }

  @override
  String ocrEtaMinutesRemaining({required int minutes}) {
    return '约剩余 $minutes 分钟';
  }

  @override
  String ocrEtaHoursMinutesRemaining({
    required int hours,
    required int minutes,
  }) {
    return '约剩余 $hours 小时 $minutes 分钟';
  }

  @override
  String get ocrPaused => 'OCR 已暂停';

  @override
  String get ocrComplete => 'OCR 完成';

  @override
  String get ocrFailed => 'OCR 失败';

  @override
  String get ocrTapForDetails => '点击查看详情';

  @override
  String get ocrCustomServerRequiredTitle => '需要自定义 OCR 服务器';

  @override
  String get ocrCustomServerRequiredBody =>
      '远程漫画 OCR 现在需要使用您自己的服务器。请在设置中添加自定义 OCR 服务器地址和匹配的共享密钥。';

  @override
  String get ocrCustomServerKeyRequiredTitle => '需要自定义服务器设置';

  @override
  String get ocrCustomServerKeyRequiredBody =>
      '自定义 OCR 服务器需要共享密钥。请在自定义 OCR 服务器设置中输入与您的服务器一致的 AUTH_API_KEY。';

  @override
  String get proTitle => '专业版';

  @override
  String get proPurchaseConfirmed => '您的购买已确认！';

  @override
  String get proUnlockOnceTitle => '一次性解锁专业版';

  @override
  String get proStatusUnlocked => '已解锁';

  @override
  String get proStatusLocked => '未解锁';

  @override
  String get proUnlockDescription => '一次性购买，解锁阅读增强功能。';

  @override
  String get proRestorePurchase => '恢复购买';

  @override
  String get proFeatureAutoCropTitle => '自动裁边';

  @override
  String get proFeatureAutoCropDescription => '每本书设置一次后，自动裁剪漫画页面的空白边缘。';

  @override
  String get proFeatureHighlightsTitle => '书籍高亮';

  @override
  String get proFeatureHighlightsDescription => '在阅读 EPUB 书籍时保存并回顾高亮内容。';

  @override
  String get proFeatureLocalOcrTitle => '设备端 OCR';

  @override
  String get proFeatureLocalOcrDescription =>
      '在手机上使用 kha-white 的 manga-ocr 模型和 Comic Text Detector 离线识别漫画文字。这是一项繁重的工作：速度因手机而异，差别很大，而且很耗电。购买前请先测试你的设备。';

  @override
  String get proFeatureLocalOcrDescriptionIos =>
      '使用 Apple 文字识别在设备上离线识别漫画文字。即使离开 Mekuru，扫描也会继续；如果被 iOS 停止，扫描会暂停。';

  @override
  String get proFeatureCustomOcrTitle => '自定义 OCR 服务器';

  @override
  String get proFeatureCustomOcrDescription => '使用你自己的服务器和共享密钥进行远程漫画 OCR。';

  @override
  String get proServerRepo => '服务器仓库';

  @override
  String get proActiveTitle => '您已拥有 Mekuru Pro';

  @override
  String get proActiveSubtitle => '您的购买已在此设备上生效，所有 Pro 功能均已解锁。';

  @override
  String get proUnlock => '解锁 Pro 版';

  @override
  String proUnlockWithPrice({required String price}) {
    return '解锁 Pro 版 $price';
  }

  @override
  String get downloadsTitle => '下载';

  @override
  String get downloadsRecommendedStarterPackTitle => '推荐入门包';

  @override
  String get downloadsRecommendedStarterPackSubtitle =>
      '一起安装 Jitendex 和词频数据，实现最快速设置。';

  @override
  String get downloadsStarterPackJmdict => 'JMdict 英文版';

  @override
  String get downloadsStarterPackWordFrequency => '词频';

  @override
  String downloadsStarterPackMobileDataBody({required String size}) {
    return '这些词典大小约为 $size。你正在使用移动数据或热点，下载可能会消耗你的流量。';
  }

  @override
  String get downloadsInstallStarterPack => '安装入门包';

  @override
  String get downloadsSectionDictionaries => '词典';

  @override
  String get downloadsSectionAssets => '资源';

  @override
  String downloadsDownloadingPercent({required int percent}) {
    return '正在下载…$percent%';
  }

  @override
  String get downloadsImporting => '正在导入…';

  @override
  String get downloadsExtractingFiles => '正在解压文件…';

  @override
  String get downloadsJpdbAttribution => '词频数据来自 JPDB（jpdb.io），由 Kuuuube 分发。';

  @override
  String get commonListSeparator => '、';

  @override
  String get downloadsEdrdgAttributionSuffix =>
      ' 由电子词典研究开发组（EDRDG）制作，采用 CC BY-SA 4.0 许可。';

  @override
  String get downloadsKanjiVgAttributionPrefix => '汉字笔顺数据来自 ';

  @override
  String get downloadsKanjiVgAttributionSuffix =>
      '（Ulrich Apel），采用 CC BY-SA 3.0 许可。';

  @override
  String get downloadsUniDicAttributionPrefix => '由 ';

  @override
  String get downloadsUniDicAttributionSuffix =>
      '（NINJAL）提供支持，以 BSD/GPL/LGPL 三重许可发布。';

  @override
  String get downloadsKanjiStrokeOrderTitle => '汉字笔顺';

  @override
  String downloadsKanjiStrokeOrderDownloaded({required int count}) {
    return '已下载 $count 个笔顺文件';
  }

  @override
  String get downloadsKanjiStrokeOrderDescription => '从 KanjiVG 下载汉字笔顺数据';

  @override
  String downloadsKanjiStrokeOrderMobileDataBody({required String size}) {
    return '笔顺数据大小约为 $size。你正在使用移动数据或热点，下载可能会消耗你的流量。';
  }

  @override
  String get downloadsDeleteKanjiDataTooltip => '删除汉字数据';

  @override
  String get downloadsDeleteKanjiDataTitle => '删除汉字数据';

  @override
  String get downloadsDeleteKanjiDataBody => '删除所有已下载的汉字笔顺文件？您可以稍后重新下载。';

  @override
  String get downloadsWordFrequencyDownloaded => '词频数据已下载';

  @override
  String get downloadsWordFrequencyDescription => '下载词频数据，用于搜索排名';

  @override
  String get downloadsDeleteFrequencyDataTooltip => '删除词频数据';

  @override
  String get downloadsDeleteFrequencyDataTitle => '删除词频数据';

  @override
  String get downloadsDeleteFrequencyDataBody =>
      '删除词频数据？搜索结果将不再按词频排序。您可以稍后重新下载。';

  @override
  String get downloadsJmdictDownloaded => '日英词典已下载';

  @override
  String get downloadsJmdictDescription => '下载日英词典';

  @override
  String get downloadsDeleteJmdictTooltip => '删除 JMdict';

  @override
  String get downloadsChooseJmdictVariant => '选择 JMdict 版本';

  @override
  String get downloadsJmdictStandardSubtitle => '标准词典（约 15 MB）';

  @override
  String get downloadsJmdictExamplesTitle => 'JMdict 英文带例句';

  @override
  String get downloadsJmdictExamplesSubtitle => '包含例句（约 18 MB）';

  @override
  String get downloadsDeleteJmdictTitle => '删除 JMdict';

  @override
  String get downloadsDeleteJmdictBody => '删除 JMdict 及其所有词条？您可以稍后重新下载。';

  @override
  String get downloadsKanjidicDownloaded => '汉字字典已下载';

  @override
  String get downloadsKanjidicDescription => '下载汉字字典';

  @override
  String get downloadsDeleteKanjidicTooltip => '删除 KANJIDIC';

  @override
  String get downloadsDeleteKanjidicTitle => '删除 KANJIDIC';

  @override
  String get downloadsDeleteKanjidicBody => '删除 KANJIDIC 及其所有词条？您可以稍后重新下载。';

  @override
  String get downloadsEnhancedFuriganaTitle => '增强振假名词典';

  @override
  String get downloadsEnhancedFuriganaInstalled => '已启用。如果更改尚未生效，请重启应用。';

  @override
  String get downloadsEnhancedFuriganaUseTitle => '使用增强词典';

  @override
  String get downloadsEnhancedFuriganaUseSubtitle =>
      '这只影响读音的准确度，不会显示或隐藏振假名。如果点按单词失效，请将其关闭；下载的词典会保留，可随时重新启用。重启应用后生效。';

  @override
  String get downloadsEnhancedFuriganaDescription =>
      '提高生成振假名和查词的读音准确度（约 10,000 个额外词条）。不会开启或关闭振假名显示。下载 45 MB，占用 250 MB 存储空间。';

  @override
  String get downloadsEnhancedFuriganaRemoveTooltip => '移除增强词典';

  @override
  String downloadsEnhancedFuriganaDownloadingPercent({required int percent}) {
    return '正在下载增强词典... $percent%';
  }

  @override
  String get downloadsEnhancedFuriganaExtracting => '正在解压...';

  @override
  String get downloadsEnhancedFuriganaConfirmRemoveTitle => '移除增强词典？';

  @override
  String get downloadsEnhancedFuriganaConfirmRemoveBody =>
      '此操作将释放约 250 MB 存储空间。下次启动时，应用将回退至内置词典。您可以稍后从此页面重新下载。';

  @override
  String get commonClear => '清除';

  @override
  String get commonShow => '显示';

  @override
  String get commonHide => '隐藏';

  @override
  String get commonSubmit => '提交';

  @override
  String get commonLoading => '加载中...';

  @override
  String get commonError => '错误';

  @override
  String get commonRestore => '恢复';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsSectionGeneral => '通用';

  @override
  String get settingsAppLanguageTitle => '应用语言';

  @override
  String settingsAppLanguageSystemValue({required String language}) {
    return '系统默认（$language）';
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
  String get settingsSectionAppearance => '外观';

  @override
  String get settingsSectionDictionary => '词典';

  @override
  String get settingsSectionVocabularyExport => '词汇与导出';

  @override
  String get settingsSectionServerSync => '服务器同步';

  @override
  String get settingsServerSyncTitle => '图书服务器';

  @override
  String get settingsServerSyncSubtitle => '浏览并同步 Komga 或 Kavita';

  @override
  String get settingsSectionPro => '专业版';

  @override
  String get settingsSectionDownloads => '下载';

  @override
  String get settingsSectionBackupRestore => '备份与恢复';

  @override
  String get settingsSectionAboutFeedback => '关于与反馈';

  @override
  String get settingsStartupScreenTitle => '启动界面';

  @override
  String get settingsStartupScreenLastRead => '上次阅读';

  @override
  String get settingsThemeTitle => '主题';

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsThemeSystemDefault => '系统默认';

  @override
  String get settingsColorThemeTitle => '配色主题';

  @override
  String get settingsPureBlackTitle => '纯黑深色主题';

  @override
  String get settingsPureBlackSubtitle => '适用于 AMOLED 屏幕：深色模式和阅读器深色页面使用纯黑背景';

  @override
  String get settingsLibraryColumnsTitle => '书库列数';

  @override
  String get settingsLibraryColumnsAuto => '自动';

  @override
  String get settingsColorThemeMekuruRed => 'Mekuru红';

  @override
  String get settingsColorThemeIndigo => '靛蓝';

  @override
  String get settingsColorThemeTeal => '青色';

  @override
  String get settingsColorThemeDeepPurple => '深紫色';

  @override
  String get settingsColorThemeBlue => '蓝色';

  @override
  String get settingsColorThemeGreen => '绿色';

  @override
  String get settingsColorThemeOrange => '橙色';

  @override
  String get settingsColorThemePink => '粉色';

  @override
  String get settingsColorThemeBlueGrey => '蓝灰色';

  @override
  String get settingsFontSizeTitle => '字体大小';

  @override
  String settingsPointsValue({required int points}) {
    return '$points 磅';
  }

  @override
  String get settingsColorModeTitle => '色彩模式';

  @override
  String get settingsColorModeNormal => '正常';

  @override
  String get settingsColorModeSepia => '仿古色';

  @override
  String get settingsColorModeDark => '深色';

  @override
  String get settingsFontFamilyTitle => '字体';

  @override
  String get settingsFontFamilyBook => '书籍默认';

  @override
  String get settingsFontFamilyMincho => '明朝体';

  @override
  String get settingsFontFamilyGothic => '黑体';

  @override
  String get settingsFontAdd => '添加字体…';

  @override
  String get settingsFontAddNotAFont => '此文件不是字体。';

  @override
  String get settingsFontAddCollection => '不支持字体集（.ttc）。请选择 .ttf 或 .otf 文件。';

  @override
  String get settingsFontAddTooLarge => '此字体太大（超过 29.99 MB）。';

  @override
  String get settingsFontAddFailed => '无法添加此字体。';

  @override
  String get settingsFontRemoveTooltip => '移除字体';

  @override
  String get settingsFontRemoveTitle => '移除字体？';

  @override
  String settingsFontRemoveBody({required String name}) {
    return '“$name”将从 Mekuru 中移除。你添加它时所用的文件不受影响。';
  }

  @override
  String get settingsSepiaIntensityTitle => '仿古色强度';

  @override
  String get settingsKeepScreenOnTitle => '保持屏幕常亮';

  @override
  String get settingsKeepScreenOnSubtitle => '阅读时防止屏幕休眠';

  @override
  String settingsHorizontalMarginValue({required int pixels}) {
    return '左右边距：${pixels}px';
  }

  @override
  String settingsVerticalMarginValue({required int pixels}) {
    return '上下边距：${pixels}px';
  }

  @override
  String get settingsLineSpacingTitle => '行距';

  @override
  String get settingsLetterSpacingTitle => '字距';

  @override
  String get settingsSpacingBook => '书籍默认';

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
  String get settingsSwipeSensitivityTitle => '滑动灵敏度';

  @override
  String settingsPercentValue({required int percent}) {
    return '$percent%';
  }

  @override
  String get settingsSwipeSensitivityHint => '数值越低滑动所需手指移动越小';

  @override
  String get settingsManageDictionariesSubtitle => '导入、排序、启用/禁用';

  @override
  String get settingsLookupFontSizeTitle => '查词字体大小';

  @override
  String get settingsFilterRomanLetterEntriesTitle => '隐藏英文词头';

  @override
  String get settingsFilterRomanLetterEntriesSubtitle =>
      '搜索“dog”时显示“犬”，而不是英文单词“dog”';

  @override
  String get settingsAutoFocusSearchTitle => '自动聚焦搜索框';

  @override
  String get settingsAutoFocusSearchSubtitle => '切换到词典页时自动打开键盘';

  @override
  String settingsAnkiDroidIntegrationTitle({required String app}) {
    return '$app 集成';
  }

  @override
  String get settingsAnkiDroidIntegrationSubtitle => '配置笔记类型、牌组和字段映射';

  @override
  String get settingsProUnavailableSubtitle => '专业版服务暂时不可用。';

  @override
  String get settingsProSubtitle => '解锁自动裁边、书籍高亮和漫画 OCR';

  @override
  String get settingsWhiteThresholdTitle => '白色阈值';

  @override
  String settingsWhiteThresholdSubtitle({required int threshold}) {
    return '$threshold（值越低，忽略更多近白杂质）';
  }

  @override
  String get settingsCustomOcrServerTitle => '自定义 OCR 服务器';

  @override
  String get settingsCustomOcrServerNotConfigured => '未配置。请添加您的服务器 URL 和共享密钥。';

  @override
  String settingsCustomOcrServerConfigured({required String url}) {
    return '$url\n请使用您服务器配置的相同共享密钥。';
  }

  @override
  String get settingsCustomOcrServerUrlLabel => '服务器 URL';

  @override
  String get settingsCustomOcrServerUrlHint => 'http://192.168.1.100:8000';

  @override
  String get settingsCustomOcrServerLearnHow => '了解如何运行自有服务器';

  @override
  String get settingsCustomOcrServerTestAction => '测试连接';

  @override
  String get settingsCustomOcrServerTesting => '正在测试连接...';

  @override
  String settingsCustomOcrServerHealthy({required String status}) {
    return '已连接。/health 返回状态：$status。';
  }

  @override
  String get settingsCustomOcrServerKeyLabel => '自定义共享密钥';

  @override
  String get settingsCustomOcrServerKeyHint => '需要 AUTH_API_KEY';

  @override
  String get settingsCustomOcrServerDescription =>
      '请填写与您的 OCR 服务器相同的 AUTH_API_KEY。Mekuru 会以 Authorization: Bearer <key> 的形式发送远程漫画 OCR 请求。';

  @override
  String get settingsCustomOcrServerUrlRequired => '请输入服务器 URL。';

  @override
  String get settingsCustomOcrServerUrlInvalid =>
      '请输入完整的 http:// 或 https:// 服务器 URL。';

  @override
  String get settingsCustomOcrServerUrlSpacesOrSymbols =>
      '请删除服务器地址中的空格和 < > 等符号。';

  @override
  String get settingsCustomOcrServerAllowSelfSigned => '接受自签名证书';

  @override
  String get settingsCustomOcrServerAllowSelfSignedSubtitle =>
      '适用于使用自有证书的 https:// 服务器。Mekuru 将接受该服务器出示的任何证书。';

  @override
  String get settingsCustomOcrServerKeyRequired => '自定义服务器需要共享密钥。';

  @override
  String get settingsDownloadsSubtitle => '词典、汉字数据等';

  @override
  String get settingsBackupRestoreTitle => '备份与恢复';

  @override
  String get settingsBackupRestoreSubtitle => '备份和恢复您的数据';

  @override
  String get settingsSendFeedbackSubtitle => '报告错误或建议新功能';

  @override
  String get settingsFeedbackThanks => '感谢您的反馈！';

  @override
  String get settingsFeedbackFailed => '反馈发送失败，请重试。';

  @override
  String get settingsRateMekuruTitle => '为 Mekuru 评分';

  @override
  String get settingsRateMekuruSubtitle => '喜欢 Mekuru？写条评价吧';

  @override
  String get settingsDocumentationTitle => '文档';

  @override
  String get settingsDocumentationSubtitle => '指南和操作文章';

  @override
  String get settingsAboutMekuruTitle => '关于Mekuru';

  @override
  String get settingsAboutMekuruSubtitle => '版本、许可证等信息';

  @override
  String get feedbackTitle => '发送反馈';

  @override
  String get feedbackNameLabel => '姓名';

  @override
  String get feedbackNameHint => '你的名字';

  @override
  String get feedbackEmailLabel => '邮箱';

  @override
  String get feedbackEmailHint => 'your@email.com';

  @override
  String get feedbackMessageLabel => '留言';

  @override
  String get feedbackRequired => '（必填）';

  @override
  String get feedbackMessageHint => '请描述你的问题或功能建议...';

  @override
  String get feedbackMessageRequiredError => '请输入留言内容';

  @override
  String get backupTitle => '备份与恢复';

  @override
  String get backupSectionBackup => '阅读数据备份';

  @override
  String get backupCreateNowTitle => '创建阅读数据备份';

  @override
  String get backupCreateNowSubtitle =>
      '将您的设置、阅读进度、书签、高亮、词汇和统计保存到一个小巧的 .mekuru 文件中。不包含书籍、漫画和词典。';

  @override
  String get backupExportTitle => '导出阅读数据备份（.mekuru）';

  @override
  String get backupExportSubtitle => '将最新的阅读数据备份保存到您选择的文件。';

  @override
  String get backupScopeNoteTitle => '两种备份';

  @override
  String get backupScopeNoteBody =>
      '阅读数据备份（.mekuru）：一个小文件，包含您的设置、词典排序、书签、高亮、词汇和阅读统计。导入时会与 Mekuru 中已有的数据合并。完整备份（.zip）：包含全部内容，包括您的书籍、漫画和词典。恢复时会替换此设备上 Mekuru 中的所有内容。';

  @override
  String get backupScopeNoteRestore =>
      '导入阅读数据后，重新导入相同的 EPUB 或漫画内容，其记录就会恢复。阅读时长记录仅在此设备尚无记录时才会恢复；词汇统计则会与现有数据合并。匹配的词典设置可稍后在“词典管理”中应用。';

  @override
  String get backupAutoBackupIntervalTitle => '自动备份间隔';

  @override
  String get backupIntervalOff => '关闭';

  @override
  String get backupIntervalDaily => '每日';

  @override
  String get backupIntervalWeekly => '每周';

  @override
  String get backupImportFileTitle => '导入阅读数据（.mekuru）';

  @override
  String get backupImportFileSubtitle =>
      '将 .mekuru 文件中的设置、进度、书签、高亮和词汇合并到 Mekuru 中。重新导入相同的 EPUB 或漫画内容即可恢复其记录。';

  @override
  String get backupSectionHistory => '阅读数据备份历史';

  @override
  String get backupNoBackupsYet => '暂无阅读数据备份';

  @override
  String get backupCreatedSuccess => '阅读数据备份已创建';

  @override
  String get backupNoBackupsToExport => '没有可导出的阅读数据备份，请先创建。';

  @override
  String get backupExportedSuccess => '阅读数据备份已导出';

  @override
  String get backupInvalidFile => '请选择一个 .mekuru 阅读数据备份文件。';

  @override
  String backupBooksUpdatedFromBackup({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 本书已通过备份更新',
      one: '$count 本书已通过备份更新',
    );
    return '$_temp0';
  }

  @override
  String get backupConflictDialogTitle => '书籍冲突';

  @override
  String get backupConflictDialogBody => '以下书籍已存在阅读数据。请选择要用备份数据覆盖的书籍：';

  @override
  String backupConflictInBackup({required String progress}) {
    return '备份中：$progress';
  }

  @override
  String backupConflictOnDevice({required String progress}) {
    return '此设备上：$progress';
  }

  @override
  String get backupConflictSkipAll => '全部跳过';

  @override
  String backupConflictOverwriteSelected({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '覆盖 $count 本',
      one: '覆盖 $count 本',
    );
    return '$_temp0';
  }

  @override
  String get backupBookTypeEpub => 'EPUB';

  @override
  String get backupBookTypeManga => '漫画';

  @override
  String get backupRestoreSummarySettingsRestored => '设置已恢复';

  @override
  String get backupRestoreSummarySettingsPartial => '部分设置无法恢复';

  @override
  String backupRestoreSummaryWords({required int added, required int skipped}) {
    return '已添加 $added 个单词，跳过 $skipped 个';
  }

  @override
  String backupRestoreSummaryBooksRestored({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 本书已恢复',
      one: '$count 本书已恢复',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreSummaryBooksPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 本书正在等待重新导入相同的 EPUB 或漫画内容',
      one: '$count 本书正在等待重新导入相同的 EPUB 或漫画内容',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreComplete => '恢复完成';

  @override
  String get backupRestoreDialogTitle => '导入阅读数据？';

  @override
  String backupRestoreDialogBody({required String fileName}) {
    return '这会将 $fileName 中的设置和阅读数据合并到 Mekuru 中：书签、高亮、词汇表和进度。它不会恢复书籍、漫画或词典文件。导入后，请重新导入相同的 EPUB 或漫画内容以找回其记录。阅读时长记录仅在此设备尚无记录时才会恢复；词汇统计则会与现有数据合并。您当前的设置将被覆盖。';
  }

  @override
  String get backupQueueDictionaryPreferencesTitle => '将此备份中的词典设置加入队列';

  @override
  String get backupQueueDictionaryPreferencesBody => '之后可在词典管理中应用匹配词典的排序和启用状态。';

  @override
  String backupRestoreSummaryDictionaryPreferencesQueued({
    required int matching,
    required int missing,
  }) {
    return '词典设置已加入队列：$matching 项可应用，$missing 项缺失并将跳过';
  }

  @override
  String get backupRestoreSummaryDictionaryPreferencesSkipped => '词典设置未加入队列';

  @override
  String get backupDeleteDialogTitle => '删除备份？';

  @override
  String backupDeleteDialogBody({required String fileName}) {
    return '删除 $fileName？此操作无法撤销。';
  }

  @override
  String get backupHistoryTypeAuto => '自动备份';

  @override
  String get backupHistoryTypeManual => '手动备份';

  @override
  String get readerDismiss => '关闭';

  @override
  String get readerLoadTimeout => '阅读器加载时间过长。点击重试。';

  @override
  String get readerStorageFullPlaceNotSaved =>
      '此设备的存储空间已满，在你释放一些空间之前，Mekuru 无法保存这本书的阅读位置。';

  @override
  String get readerUserFontFailed => '无法加载此字体，正在显示书籍自带的字体。';

  @override
  String get readerVerticalTextNonNativeWarning => '此书最初未为竖排文本设计，可能会出现显示问题。';

  @override
  String get readerHorizontalTextNonNativeWarning =>
      '此书最初为竖排文本设计，横排模式下可能会出现显示问题。';

  @override
  String get readerBookmarkRemoved => '书签已移除';

  @override
  String get readerDictionaryLoading => '词典仍在加载中，请稍后再试。';

  @override
  String get readerDictionaryUnavailable => '词典加载失败。请重启应用后重试。';

  @override
  String get readerPageBookmarked => '已添加书签';

  @override
  String get readerTableOfContents => '目录';

  @override
  String get readerRemoveBookmarkTooltip => '移除书签';

  @override
  String get readerBookmarkPageTooltip => '添加书签';

  @override
  String get readerViewBookmarksTooltip => '查看书签';

  @override
  String get readerHighlightsTooltip => '高亮';

  @override
  String get readerQuickSettings => '快速设置';

  @override
  String get readerBrightnessFollowSystem => '跟随系统亮度';

  @override
  String get readerBrightnessTitle => '亮度';

  @override
  String get readerSettingsSectionDisplay => '显示';

  @override
  String get readerSettingsSectionBehavior => '行为';

  @override
  String get readerFuriganaTitle => '振假名';

  @override
  String get readerFuriganaOff => '关闭';

  @override
  String get readerFuriganaBook => '原书';

  @override
  String get readerFuriganaAllKanji => '所有汉字';

  @override
  String get readerFuriganaAboveLevel => 'JLPT';

  @override
  String get readerFuriganaJlptLevelTitle => '为高于此等级的汉字注音';

  @override
  String get readerSmallKanaFuriganaTitle => '振假名中的小假名';

  @override
  String get readerSmallKanaFuriganaSubtitle => '显示为 いっしょ，而不是 いつしよ';

  @override
  String get readerSmallKanaFuriganaInfo =>
      '有些旧书用正常大小的假名印刷振假名，所以「一緒」读作 いつしよ。开启后，书中的振假名与 Mekuru 自己对该词的读音一致时，会显示为 いっしょ。书的文件不会被修改。';

  @override
  String get readerAllSettingsTooltip => '所有设置';

  @override
  String get mangaSettingsSectionReading => '阅读';

  @override
  String get mangaSettingsSectionImage => '图像';

  @override
  String get mangaSettingsSectionLookup => '查词';

  @override
  String get mangaViewModeTitle => '浏览模式';

  @override
  String get readerAnimationsTitle => '动画效果';

  @override
  String get readerAnimationsSubtitle => '电子墨水屏建议关闭';

  @override
  String get settingsReadingTitle => '阅读器设置';

  @override
  String get settingsSectionReading => '阅读';

  @override
  String get settingsReadingSubtitle => '字号、颜色、页边距及漫画默认设置';

  @override
  String get settingsReadingSectionShared => '所有书籍';

  @override
  String get settingsReadingSectionEpub => 'EPUB';

  @override
  String get settingsReadingSectionManga => '漫画';

  @override
  String get settingsReadingEpubSubtitle => '文字、页面、振假名和操作';

  @override
  String get settingsReadingMangaSubtitle => '浏览模式、背景和翻页';

  @override
  String get settingsReadingLookupTitle => '词典面板';

  @override
  String get settingsReadingLookupSubtitle => '字号和透明度';

  @override
  String get settingsReadingBothTitle => 'EPUB 和漫画通用';

  @override
  String get settingsReadingBothSubtitle => '屏幕、动画效果和音量键';

  @override
  String get settingsReadingBothSubtitleIos => '屏幕和动画效果';

  @override
  String get settingsReadingHeaderText => '文字';

  @override
  String get settingsReadingHeaderPage => '页面';

  @override
  String get settingsReadingHeaderControls => '操作';

  @override
  String get settingsReadingHeaderDefaults => '默认设置';

  @override
  String get settingsReadingMangaDefaultsHint => '阅读某部漫画时更改后，该漫画会保留自己的设置。';

  @override
  String get readerVerticalTextTitle => '竖排文本';

  @override
  String get readerSplitVerticalTextTitle => '分栏竖排';

  @override
  String get readerSplitVerticalTextSubtitle => '每页显示上下两栏文本';

  @override
  String get readerTwoPageTitle => '宽屏双页显示';

  @override
  String get readerScrollViewTitle => '滚动视图';

  @override
  String get readerScrollViewSubtitle => '滑动浏览每一章，而不是翻页';

  @override
  String get readerThisBook => '本书';

  @override
  String get readerReadingDirectionTitle => '阅读方向';

  @override
  String get readerReadingDirectionRtl => '从右到左';

  @override
  String get readerReadingDirectionLtr => '从左到右';

  @override
  String get readerDisableLinksTitle => '禁用链接';

  @override
  String get readerDisableLinksSubtitle => '点击已链接的文本以查词，而不是跳转';

  @override
  String get readerHighlightSelectionTooltip => '高亮所选内容';

  @override
  String get commonCopy => '复制';

  @override
  String get commonContinue => '继续';

  @override
  String get commonNotSelected => '未选择';

  @override
  String get commonUnknown => '未知';

  @override
  String get commonRename => '重命名';

  @override
  String get commonTitleLabel => '标题';

  @override
  String get libraryBookmarksTitle => '书签';

  @override
  String get libraryChangeCoverAction => '更换封面';

  @override
  String get libraryExportFuriganaTitle => '导出为 EPUB';

  @override
  String get libraryExportFuriganaDialogTitle => '导出图书中的振假名';

  @override
  String get libraryExportFuriganaMatchBook => '与原书一致';

  @override
  String get libraryExportFuriganaAboveLevel => '高于 JLPT 等级的汉字';

  @override
  String get libraryExportFuriganaNone => '不添加（并移除原有）';

  @override
  String get libraryExportFuriganaAction => '导出';

  @override
  String get libraryExportFuriganaProgress => '正在准备 EPUB…';

  @override
  String get libraryExportFuriganaDone => '已导出 EPUB';

  @override
  String get libraryExportFuriganaUnavailable => '振假名引擎不可用，请稍后再试';

  @override
  String get libraryConvertToMangaTitle => '转换为漫画';

  @override
  String get libraryConvertToMangaSubtitle => '适用于每页都是一张图片的漫画 EPUB';

  @override
  String get libraryConvertToMangaConfirmTitle => '转换为漫画？';

  @override
  String get libraryConvertToMangaConfirmBody =>
      '转换后书籍会在漫画阅读器中打开，但在页面获得 OCR 数据之前，点按查词无法使用——可使用 Mekuru Pro 的自托管服务器从书籍菜单运行 OCR，或将书籍导出为 CBZ 并用 mokuro 处理。应用中存储的 EPUB 副本会被删除，阅读位置会重置。如需撤销，请重新导入原始文件。';

  @override
  String get libraryConvertToMangaAction => '转换';

  @override
  String get libraryConvertToMangaProgress => '正在转换…';

  @override
  String get libraryConvertToMangaDone => '已转换为漫画';

  @override
  String get libraryConvertToMangaNotEligible => '这个 EPUB 看起来不是漫画——它的页面不是单张图片';

  @override
  String get libraryExportCbzTitle => '导出为 CBZ';

  @override
  String get libraryExportCbzSubtitle => '将页面图片分享为漫画压缩包';

  @override
  String get libraryExportCbzProgress => '正在准备 CBZ…';

  @override
  String get libraryExportCbzDone => 'CBZ 已导出';

  @override
  String get libraryExportCbzEmpty => '没有可导出的页面';

  @override
  String get libraryExportCbzSafUnsupported => '这本书的图片存储在应用之外，因此无法导出';

  @override
  String get libraryFolderEmpty => '这里还没有图书。长按书库中的图书，然后选择“添加到收藏集”。';

  @override
  String get librarySelectTooltip => '选择';

  @override
  String librarySelectedCount({required int count}) {
    return '已选 $count 本';
  }

  @override
  String get librarySelectAllTooltip => '全选';

  @override
  String get libraryDeselectAllTooltip => '取消全选';

  @override
  String get libraryRemoveFromFolderAction => '从此收藏集中移除';

  @override
  String get commonAdd => '添加';

  @override
  String get libraryAddToCollectionAction => '添加到收藏集';

  @override
  String get libraryAddToFavorites => '设为星标';

  @override
  String get libraryRemoveFromFavorites => '取消星标';

  @override
  String get libraryFavoriteBadge => '星标';

  @override
  String get libraryNewCollectionAction => '新建收藏集';

  @override
  String get libraryCollectionNameLabel => '名称';

  @override
  String get libraryRenameCollectionTitle => '重命名收藏集';

  @override
  String get libraryDeleteCollectionConfirmTitle => '删除收藏集？';

  @override
  String libraryDeleteCollectionConfirmBody({required String name}) {
    return '将删除“$name”。图书仍会保留在书库中。';
  }

  @override
  String libraryRemoveFromFolderConfirmTitle({required int count}) {
    return '从此收藏集中移除 $count 本书？';
  }

  @override
  String get libraryRemoveFromFolderConfirmBody => '图书仍会保留在书库中。';

  @override
  String get commonRemove => '移除';

  @override
  String get libraryRenameBookTitle => '重命名图书';

  @override
  String get libraryDeleteBookTitle => '删除图书';

  @override
  String libraryDeleteBookBody({required String title}) {
    return '从您的书库中删除“$title”？';
  }

  @override
  String get dictionaryManagerTitle => '词典管理';

  @override
  String get dictionaryManagerImportTooltip => '导入词典';

  @override
  String get dictionaryManagerEmptySubtitle =>
      '点击 + 导入一个 Yomitan 词典（.zip）\n或词典集合（.json）';

  @override
  String get dictionaryManagerBrowseDownloads => '浏览下载';

  @override
  String get dictionaryManagerBrowseDownloadsCaption => '下载词典和其他资源';

  @override
  String dictionaryManagerImportedOn({required String date}) {
    return '已导入 $date';
  }

  @override
  String get dictionaryManagerSupportedFormatsTitle => '支持的格式';

  @override
  String get dictionaryManagerSupportedFormatsYomitan =>
      'Yomitan 词典（.zip）\n支持可导入到 Yomitan 的所有词典。这些是包含词库 JSON 文件的 .zip 文件。';

  @override
  String get dictionaryManagerSupportedFormatsCollection =>
      'Yomitan 集合（.json）\n包含多个词典的 Dexie 数据库导出文件。你可以在 Yomitan 的设置中通过“备份”导出此文件。';

  @override
  String get dictionaryManagerOrderTitle => '词典顺序';

  @override
  String get dictionaryManagerOrderBody =>
      '使用左侧的拖动柄拖动词典进行排序。这里的顺序决定你阅读时点击单词时词典释义的显示顺序。';

  @override
  String get dictionaryManagerPendingBackupTitle => '备份的词典设置已就绪';

  @override
  String get dictionaryManagerPendingBackupBody =>
      '应用已恢复备份中保存的词典排序和启用状态。缺失的词典将被跳过。';

  @override
  String dictionaryManagerPendingBackupMatching({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已安装 $count 个匹配的词典',
      one: '已安装 1 个匹配的词典',
      zero: '已安装 0 个匹配的词典',
    );
    return '$_temp0';
  }

  @override
  String dictionaryManagerPendingBackupMissing({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '缺失 $count 个词典，将被跳过',
      one: '缺失 1 个词典，将被跳过',
      zero: '缺失 0 个词典',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryManagerPendingBackupNoMatches =>
      '请至少安装一个匹配的词典，才能应用这些备份设置。';

  @override
  String get dictionaryManagerPendingBackupApplyButton => '应用备份设置';

  @override
  String get dictionaryManagerPendingBackupWarningTitle => '覆盖当前的词典设置？';

  @override
  String get dictionaryManagerPendingBackupWarningBody =>
      '这将覆盖匹配词典当前的排序及启用或禁用状态。缺失的词典将被跳过。';

  @override
  String dictionaryManagerPendingBackupApplied({
    required int applied,
    required int missing,
  }) {
    return '已将备份设置应用到 $applied 个词典，跳过 $missing 个缺失的词典。';
  }

  @override
  String get dictionaryManagerEnablingTitle => '启用与禁用';

  @override
  String get dictionaryManagerEnablingBody => '使用开关按钮启用或禁用词典。禁用的词典不会在查词时被检索。';

  @override
  String get dictionaryManagerFindingTitle => '查找词典';

  @override
  String get dictionaryManagerFindingPrefix => '在此处浏览兼容词典 ';

  @override
  String get dictionaryManagerDeleteTitle => '删除词典';

  @override
  String dictionaryManagerDeleteBody({required String name}) {
    return '删除“$name”及其所有词条？\n此操作不可撤销。';
  }

  @override
  String get ankidroidDataSourceExpression => '表达式';

  @override
  String get ankidroidDataSourceReading => '读音';

  @override
  String get ankidroidDataSourceFurigana => '振假名（Anki 格式）';

  @override
  String get ankidroidDataSourceGlossary => '释义/含义';

  @override
  String get ankidroidDataSourceSentenceContext => '例句上下文';

  @override
  String get ankidroidDataSourceFrequency => '频率排名';

  @override
  String get ankidroidDataSourceDictionaryName => '词典名称';

  @override
  String get ankidroidDataSourcePitchAccent => '音调';

  @override
  String get ankidroidDataSourceEmpty => '（空）';

  @override
  String get ankidroidPermissionNotGrantedLong =>
      '未授予 AnkiDroid 权限。请确保已安装 AnkiDroid 后重试。';

  @override
  String get ankidroidCouldNotConnectLong =>
      '无法连接到 AnkiDroid。请确保已安装并正在运行 AnkiDroid。';

  @override
  String get ankidroidPermissionNotGrantedShort => '未授予 AnkiDroid 权限。';

  @override
  String ankidroidCouldNotConnectShort({required String app}) {
    return '无法连接到 $app。';
  }

  @override
  String ankidroidFailedToAddNote({required String app}) {
    return '添加笔记失败。请确认 $app 正在运行，所选笔记类型和牌组仍然存在。';
  }

  @override
  String get ankidroidSettingsNoteTypeSection => '笔记类型';

  @override
  String get ankidroidSettingsNoteTypeTitle => 'Anki 笔记类型';

  @override
  String get ankidroidSettingsDefaultDeckSection => '默认牌组';

  @override
  String get ankidroidSettingsTargetDeckTitle => '目标牌组';

  @override
  String get ankidroidSettingsFieldMappingSection => '字段映射';

  @override
  String get ankidroidSettingsFieldMappingHelp =>
      '这些是你的 Anki 笔记类型中的字段。点按一个字段，选择 Mekuru 要填入的内容。';

  @override
  String get ankidroidSettingsDefaultTagsSection => '默认标签';

  @override
  String get ankidroidSettingsDefaultTagsHelp => '每条导出笔记都会添加以逗号分隔的标签。';

  @override
  String get ankidroidTagsHint => 'mekuru, japanese';

  @override
  String get ankidroidSettingsSelectNoteType => '选择笔记类型';

  @override
  String get ankidroidSettingsSelectDeck => '选择牌组';

  @override
  String ankidroidSettingsMapFieldTo({required String ankiFieldName}) {
    return '将“$ankiFieldName”映射为：';
  }

  @override
  String ankidroidSettingsMapPreviewLookedUp({required String word}) {
    return '预览使用你查询的词“$word”。';
  }

  @override
  String ankidroidSettingsMapPreviewExample({required String word}) {
    return '预览使用示例词“$word”。';
  }

  @override
  String ankidroidCardSettingsTooltip({required String app}) {
    return 'Mekuru 的 $app 设置';
  }

  @override
  String get ankidroidCardDeckTitle => '牌组';

  @override
  String get ankidroidCardTagsTitle => '标签';

  @override
  String get ankidroidCardAddToAnki => '添加到 Anki';

  @override
  String ankidroidNoteTypeMissing({required String app}) {
    return '配置的笔记类型在 Anki 中已不存在。请在 Mekuru 的 $app 设置中重新选择。';
  }

  @override
  String ankidroidStaleMappingBanner({required String fields}) {
    return '部分已映射的字段在 Anki 中已不存在：$fields。点按以修复字段映射。';
  }

  @override
  String ankidroidMissingInAnki({required String name}) {
    return '$name — 在 Anki 中已不存在';
  }

  @override
  String ankidroidStaleFieldSubtitle({required String source}) {
    return '在 Anki 中已不存在 — 映射到 $source';
  }

  @override
  String ankidroidReassignFieldTo({required String source}) {
    return '将“$source”移至：';
  }

  @override
  String get mangaReaderSettingsTitle => '阅读器设置';

  @override
  String get mangaViewModeSingle => '单页';

  @override
  String get mangaViewModeSpread => '双页';

  @override
  String get mangaViewModeScroll => '滚动';

  @override
  String get mangaAutoCropSubtitle => '移除空白边距';

  @override
  String get mangaAutoCropInfo =>
      '去掉每页四周的白色边距，让画面占据更多屏幕。你的图片文件不会被修改。\n\n如果裁得太多或太少，请在“设置 › 阅读器设置 › 漫画”中调整“白色阈值”，然后点按“重新执行自动裁边”。';

  @override
  String get mangaAutoCropRerunTitle => '重新执行自动裁边';

  @override
  String get mangaAutoCropRerunSubtitle => '重新扫描本书的每一页图片';

  @override
  String get mangaTransparentLookupTitle => '透明查词';

  @override
  String get mangaTransparentLookupSubtitle => '半透明字典面板';

  @override
  String get mangaPageTurnEdgeZoneTitle => '翻页边缘区域';

  @override
  String get mangaPageTurnEdgeZoneSubtitle => '控制设备两侧边缘各有多少区域用于翻页。';

  @override
  String get mangaDebugWordOverlayTitle => '调试词语覆盖层';

  @override
  String get mangaDebugWordOverlaySubtitle => '显示单词边框';

  @override
  String get mangaAutoCropComputeTitle => '计算自动裁边？';

  @override
  String get mangaAutoCropComputeBody => '自动裁边需要先扫描本书的所有页面图片，才能启用。可能需要几分钟。';

  @override
  String get mangaAutoCropRerunDialogTitle => '重新执行自动裁边？';

  @override
  String get mangaAutoCropRerunDialogBody =>
      '自动裁边将重新扫描本书的每一页图片，并替换已保存的裁切范围。可能需要几分钟。';

  @override
  String get mangaAutoCropComputingProgress => '正在计算自动裁边范围，可能需要几分钟。';

  @override
  String get mangaAutoCropRecomputingProgress => '正在重新计算自动裁边范围，可能需要几分钟。';

  @override
  String get mangaAutoCropBoundsRefreshed => '自动裁边范围已刷新。';

  @override
  String get mangaAutoCropSetupFailed => '无法设置自动裁边。请重试。';

  @override
  String get ocrRunActionTitle => '运行 OCR';

  @override
  String get ocrRemoveActionTitle => '删除 OCR';

  @override
  String get ocrRemoveBody => '要删除这本漫画中的全部 OCR 文本和词语遮罩吗？您以后可以再次运行 OCR。';

  @override
  String get ocrRemoveSubtitle => '删除这本书中的全部 OCR 文本';

  @override
  String get ocrRemovedFromBook => '已从本书删除 OCR';

  @override
  String get ocrRestoreOriginalMokuroBody =>
      '要删除当前 OCR，并恢复从 Mokuro/HTML 文件导入的原始 OCR 吗？';

  @override
  String get ocrRestoreOriginalMokuroSubtitle =>
      '删除当前 OCR 并恢复原始 Mokuro/HTML OCR';

  @override
  String get ocrRemovePdfSubtitle => '删除添加到这个 PDF 的 OCR 文本；PDF 自带的文本会保留';

  @override
  String get ocrRemovePdfBody => '要删除添加到这个 PDF 的 OCR 文本吗？PDF 自带的文本会保留。';

  @override
  String get ocrOriginalMokuroRestored => '已恢复原始 Mokuro/HTML OCR';

  @override
  String get readerEditNoteTitle => '编辑笔记';

  @override
  String get readerAddNoteHint => '添加笔记...';

  @override
  String get readerCopiedToClipboard => '已复制到剪贴板';

  @override
  String get aboutPrivacyPolicyTitle => '隐私政策';

  @override
  String get aboutPrivacyPolicySubtitle => '查看 Mekuru 如何处理本地与 OCR 数据';

  @override
  String get aboutOpenSourceLicensesTitle => '开源许可证';

  @override
  String get aboutOpenSourceLicensesSubtitle => '查看依赖项的许可证';

  @override
  String get aboutTagline => '“翻页”';

  @override
  String get aboutEpubJsLicenseTitle => 'epub.js 许可证';

  @override
  String get downloadsKanjidicTitle => 'KANJIDIC';

  @override
  String get readerBookmarksTitle => '书签';

  @override
  String get readerNoBookmarksYet => '还没有书签。\n阅读时点击书签图标即可添加。';

  @override
  String get readerNoHighlightsYet => '还没有高亮。\n阅读时选择文字即可添加。';

  @override
  String readerBookmarkProgressDate({
    required String progress,
    required String date,
  }) {
    return '$progress - $date';
  }

  @override
  String aboutVersion({required String version}) {
    return '版本 $version';
  }

  @override
  String get aboutDescription => '一款以日语为主的EPUB阅读器，支持竖排、离线词典和词汇管理。';

  @override
  String get attributionsTitle => '致谢';

  @override
  String get aboutAttributionsTitle => '致谢';

  @override
  String get aboutAttributionsSubtitle => '数据来源、许可证与致谢';

  @override
  String get attributionUniDicTitle => 'UniDic';

  @override
  String get attributionUniDicDescription =>
      '增强振假名形态素分析由 UniDic 提供，该语料库词典由日本国立国语研究所（NINJAL）维护。';

  @override
  String get attributionUniDicLicense => '依 BSD/GPL/LGPL 三重许可证分发。';

  @override
  String get aboutKanjiVgTitle => 'KanjiVG';

  @override
  String get aboutKanjiVgDescription => '汉字笔顺数据由Ulrich Apel创建的KanjiVG项目提供。';

  @override
  String get aboutLicensedUnderPrefix => '授权协议：';

  @override
  String get aboutLicenseSuffix => ' 协议。';

  @override
  String get aboutProjectLabel => '项目：';

  @override
  String get aboutSourceLabel => '来源：';

  @override
  String get aboutJpdbTitle => 'JPDB 词频词典';

  @override
  String get aboutJpdbDescription =>
      '词频数据由JPDB词频词典提供，通过Kuuuube的yomitan-dictionaries分发。';

  @override
  String get aboutDataSourceLabel => '数据来源：';

  @override
  String get aboutDictionaryLabel => '词典：';

  @override
  String get aboutJmdictKanjidicTitle => 'JMdict, JMnedict & KANJIDIC';

  @override
  String get aboutJmdictKanjidicDescriptionPrefix =>
      '日语多语种词典数据由JMdict/EDICT项目提供，汉字词典数据由KANJIDIC项目提供，二者均由Jim Breen和';

  @override
  String get aboutJmdictLabel => 'JMdict：';

  @override
  String get aboutKanjidicLabel => 'KANJIDIC：';

  @override
  String get aboutEpubJsTitle => 'epub.js';

  @override
  String get aboutEpubJsDescription =>
      'EPUB渲染由epub.js驱动，这是一款开源的JavaScript EPUB阅读库。';

  @override
  String get dictionaryPartOfSpeechNoun => '名词';

  @override
  String get dictionaryPartOfSpeechPronoun => '代词';

  @override
  String get dictionaryPartOfSpeechPrefix => '前缀';

  @override
  String get dictionaryPartOfSpeechSuffix => '后缀';

  @override
  String get dictionaryPartOfSpeechCounter => '量词';

  @override
  String get dictionaryPartOfSpeechNumeric => '数词';

  @override
  String get dictionaryPartOfSpeechExpression => '惯用语';

  @override
  String get dictionaryPartOfSpeechInterjection => '感叹词';

  @override
  String get dictionaryPartOfSpeechConjunction => '连词';

  @override
  String get dictionaryPartOfSpeechParticle => '助词';

  @override
  String get dictionaryPartOfSpeechCopula => '系词';

  @override
  String get dictionaryPartOfSpeechAuxiliary => '辅助词';

  @override
  String get dictionaryPartOfSpeechAuxiliaryVerb => '助动词';

  @override
  String get dictionaryPartOfSpeechAuxiliaryAdjective => '补助形容词';

  @override
  String get dictionaryPartOfSpeechIAdjective => 'い形容词';

  @override
  String get dictionaryPartOfSpeechNaAdjective => 'な形容词';

  @override
  String get dictionaryPartOfSpeechNoAdjective => 'の形容词';

  @override
  String get dictionaryPartOfSpeechPreNounAdjectival => '连体词';

  @override
  String get dictionaryPartOfSpeechAdverb => '副词';

  @override
  String get dictionaryPartOfSpeechToAdverb => 'と副词';

  @override
  String get dictionaryPartOfSpeechAdverbialNoun => '副词性名词';

  @override
  String get dictionaryPartOfSpeechSuruVerb => 'サ变动词';

  @override
  String get dictionaryPartOfSpeechKuruVerb => 'カ变动词';

  @override
  String get dictionaryPartOfSpeechIchidanVerb => '一段动词';

  @override
  String get dictionaryPartOfSpeechGodanVerb => '五段动词';

  @override
  String get dictionaryPartOfSpeechZuruVerb => 'ザ变动词';

  @override
  String get dictionaryPartOfSpeechIntransitiveVerb => '自动词';

  @override
  String get dictionaryPartOfSpeechTransitiveVerb => '他动词';

  @override
  String get statsHeroReadingTime => '阅读时长';

  @override
  String get statsHeroCharactersRead => '阅读字数';

  @override
  String get statsHeroWordsAdded => '新增单词';

  @override
  String get statsFormatAll => '全部';

  @override
  String get statsFormatEpub => 'EPUB';

  @override
  String get statsFormatManga => '漫画';

  @override
  String get statsPeriodWeek => '周';

  @override
  String get statsPeriodMonth => '月';

  @override
  String get statsPeriodYear => '年';

  @override
  String get statsPeriodAll => '全部';

  @override
  String get statsUnavailable => '阅读统计目前不可用。';

  @override
  String get statsHeatmapTitle => '阅读活动';

  @override
  String get statsHeatmapLegendLess => '少';

  @override
  String get statsHeatmapLegendMore => '多';

  @override
  String get statsHeatmapLookups => '查词次数';

  @override
  String get statsBestDayMarker => '最佳日';

  @override
  String statsVolumePageCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 页',
      one: '$count 页',
    );
    return '$_temp0';
  }

  @override
  String get statsLookupRateTitle => '查词频率';

  @override
  String get statsLookupRateSubtitle => '每 1000 字的查词次数';

  @override
  String get statsVocabGrowthTitle => '词汇增长';

  @override
  String statsVocabWordCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个单词',
      one: '$count 个单词',
    );
    return '$_temp0';
  }

  @override
  String statsDurationHoursMinutes({required int hours, required int minutes}) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String statsDurationMinutes({required int minutes}) {
    return '$minutes 分钟';
  }

  @override
  String get mangaReaderFailedToLoad => '无法加载漫画';

  @override
  String get mangaReaderNoPages => '未找到页面';

  @override
  String get serverSettingsSyncNow => '立即同步';

  @override
  String serverSettingsConnectionSubtitle({
    required String serverType,
    required String baseUrl,
  }) {
    return '$serverType · $baseUrl';
  }

  @override
  String get serverSettingsDisabled => '已禁用';

  @override
  String get serverSettingsLinkExisting => '关联已有图书';

  @override
  String get serverSettingsEdit => '编辑';

  @override
  String get serverSettingsEmptyHint =>
      '连接自托管的 Komga 或 Kavita 服务器，即可浏览并下载其中的图书，并保持阅读进度同步。';

  @override
  String get serverSettingsAddServer => '添加服务器';

  @override
  String get serverSettingsMatching => '正在匹配你的书库…';

  @override
  String get serverSettingsNoMatches => '未找到新的匹配项；也可以在服务器浏览器中关联图书';

  @override
  String serverSettingsLinkedCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已关联 $count 本书并同步了阅读进度',
      one: '已关联 $count 本书并同步了阅读进度',
    );
    return '$_temp0';
  }

  @override
  String serverSettingsLinkFailed({required String reason}) {
    return '关联失败：$reason';
  }

  @override
  String get serverSettingsSyncing => '正在同步…';

  @override
  String serverSettingsSyncedWithFailures({
    required int pushed,
    required int failed,
  }) {
    return '已同步 $pushed 本书，$failed 本失败';
  }

  @override
  String serverSettingsSynced({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已同步 $count 本书',
      one: '已同步 $count 本书',
    );
    return '$_temp0';
  }

  @override
  String get serverSettingsAlreadyInSync => '所有内容均已同步';

  @override
  String get serverDialogEditTitle => '编辑服务器';

  @override
  String get serverDialogNameLabel => '名称';

  @override
  String get serverDialogNameHint => '我的服务器';

  @override
  String get serverDialogUrlLabel => '服务器 URL';

  @override
  String get serverDialogUrlHint => 'https://server:port';

  @override
  String get serverDialogSecretLabel => 'API 密钥';

  @override
  String get serverDialogSecretLabelKomga => 'API 密钥（或 用户名:密码）';

  @override
  String get serverDialogSecretKeepHint => '留空则保留当前密钥';

  @override
  String get serverDialogEnabled => '已启用';

  @override
  String get serverDialogAllowSelfSigned => '接受自签名证书';

  @override
  String get serverDialogAllowSelfSignedSubtitle =>
      '适用于使用自有证书的 https:// 服务器。Mekuru 将接受该服务器出示的任何证书。';

  @override
  String get serverDialogConnectionOk => '连接正常';

  @override
  String serverDialogConnectionFailed({required String reason}) {
    return '失败：$reason';
  }

  @override
  String get serverDialogTest => '测试';

  @override
  String get serverDialogRemoveTitle => '移除服务器？';

  @override
  String get serverDialogRemoveBody => '已下载的图书和阅读进度会保留在此设备上，只会移除与服务器的关联。';

  @override
  String get serverBrowseNoLibraries => '此服务器上没有书库';

  @override
  String get serverBrowseSearchHint => '搜索此服务器';

  @override
  String get serverBrowseNoSeries => '未找到系列';

  @override
  String serverBrowseBookCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 本书',
      one: '$count 本书',
    );
    return '$_temp0';
  }

  @override
  String get serverBrowseAlreadyInLibraryTitle => '此设备上已有这本书';

  @override
  String serverBrowseAlreadyInLibraryBody({required String title}) {
    return '关联“$title”以便与服务器同步阅读进度，或另外下载一份副本。';
  }

  @override
  String get serverBrowseDownloadAnyway => '仍然下载';

  @override
  String get serverBrowseLinkExistingCopy => '关联已有副本';

  @override
  String serverBrowseLinked({required String title}) {
    return '已关联“$title”';
  }

  @override
  String serverBrowseAddedToLibrary({required String title}) {
    return '“$title”已添加到书库！';
  }

  @override
  String serverBrowseDownloadFailed({required String reason}) {
    return '下载失败：$reason';
  }

  @override
  String get serverBrowseDownloadStopped => '下载已停止';

  @override
  String get serverCertificateUntrusted =>
      '服务器证书不受信任。如果它使用自有（自签名）证书，请打开“接受自签名证书”。';

  @override
  String get serverErrorSignInRejected => '服务器拒绝了 API 密钥或密码。';

  @override
  String get serverErrorUnreachable => '无法连接服务器。请检查 URL 和网络连接。';

  @override
  String serverErrorStatus({required int status}) {
    return '服务器返回错误 $status。';
  }

  @override
  String backgroundWorkDownloading({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在下载 $count 本书',
    );
    return '$_temp0';
  }

  @override
  String backgroundWorkScanning({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在识别 $count 本书的文字',
    );
    return '$_temp0';
  }

  @override
  String backgroundWorkPercent({required int percent}) {
    return '已完成 $percent%';
  }

  @override
  String get serverBrowseBookGone => '这本书已不在此设备上';

  @override
  String serverLinkDropped({required String title}) {
    return '“$title”已不在服务器上，因此已停止同步。请在服务器的图书列表中重新关联。';
  }

  @override
  String get serverBrowseNoBooks => '此系列中没有图书';

  @override
  String serverBrowsePageCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 页',
      one: '$count 页',
    );
    return '$_temp0';
  }

  @override
  String get backupReadingDataBadge => '.mekuru';

  @override
  String get backupFullBadge => '.zip';

  @override
  String get backupWrongKindFullBackup =>
      '这是一个 .zip 文件，不是阅读数据备份。如果它是 Mekuru 的完整备份，请改用“恢复完整备份”。';

  @override
  String get backupWrongKindReadingData =>
      '这是阅读数据备份（.mekuru），不是完整备份。请改用“导入阅读数据”。';

  @override
  String get backupFullSectionTitle => '完整备份';

  @override
  String get backupFullScopeBody =>
      '所有内容都在一个较大的 .zip 文件中：书籍、漫画、词典、字体、设置和阅读数据。恢复时会替换此设备上 Mekuru 中的所有内容；其他应用和文件不受影响。仅支持手动操作。';

  @override
  String get backupFullNotIncluded =>
      '不包含：已下载的 KanjiVG 笔顺数据、OCR 模型和翻译模型（可在设置中重新下载），以及阅读数据备份历史。';

  @override
  String get backupFullNotIncludedIos =>
      '不包含：已下载的 KanjiVG 笔顺数据和 OCR 模型（可在设置中重新下载），以及阅读数据备份历史。';

  @override
  String get backupFullExportTitle => '导出完整备份（.zip）…';

  @override
  String get backupFullExportSubtitle =>
      '选择一个文件夹。文件可能有数 GB 大小；备份会在后台持续运行，并在通知中显示进度。';

  @override
  String get backupFullRestoreTitle => '恢复完整备份（.zip）…';

  @override
  String get backupFullRestoreSubtitle =>
      '用完整备份的内容替换此设备上 Mekuru 中的所有内容。在后台运行；文件复制完成后 Mekuru 会关闭。';

  @override
  String get backupFullReplacesChip => '替换 Mekuru 的数据';

  @override
  String get backupFullProgressPreparing => '正在准备…';

  @override
  String backupFullProgressBytes({
    required String done,
    required String total,
  }) {
    return '$done / $total';
  }

  @override
  String backupFullExported({required String size}) {
    return '完整备份已保存（$size）';
  }

  @override
  String backupFullExportedWithSkipped({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '完整备份已保存；$count 个文件无法读取，已跳过',
      one: '完整备份已保存；$count 个文件无法读取，已跳过',
    );
    return '$_temp0';
  }

  @override
  String get backupFullCancelled => '已取消。未做任何更改。';

  @override
  String get backupFullBusy => '书籍导入仍在进行中。请等待其完成后再试。';

  @override
  String backupFullNotEnoughSpace({required String size}) {
    return '此设备上的可用空间不足。还需要约 $size。';
  }

  @override
  String backupFullTooNew({required String version}) {
    return '此完整备份由 Mekuru $version 创建。请更新 Mekuru 后再试。';
  }

  @override
  String get backupFullInvalid => '此文件不是 Mekuru 的完整备份。';

  @override
  String get backupFullPendingRestore => '上一次完整恢复仍在等待完成。请先完全关闭 Mekuru 并重新打开。';

  @override
  String get backupFullFailed => '完整备份在完成前停止了。';

  @override
  String get backupFullRestoreFailed => '完整恢复在完成前停止了。';

  @override
  String get backupFullFailedFolder => 'Mekuru 无法再写入你选择的文件夹。请重新开始备份并选择一个文件夹。';

  @override
  String get backupFullFailedFileMoved =>
      '未完成的备份文件被移动或删除了。请重新开始备份，并在完成前不要移动该文件。';

  @override
  String get backupFullFailedStorage => 'Mekuru 无法在此设备上读写文件。请确认有足够的可用空间，然后重试。';

  @override
  String get backupFullFailedSource =>
      'Mekuru 无法再打开备份文件。请确认它仍在你选择它的位置，然后重新开始恢复。';

  @override
  String get backupFullFailedStuck => '它多次停止且没有任何进展，因此 Mekuru 已将其结束。请重试。';

  @override
  String get backupFullFailedStaging => '为恢复而复制的部分文件丢失了。请重新恢复备份。';

  @override
  String get backupFullReviewTitle => '查看完整备份';

  @override
  String get backupFullReviewInFile => '此文件中';

  @override
  String backupFullReviewCreated({
    required String date,
    required String version,
  }) {
    return '由 Mekuru $version 创建于 $date';
  }

  @override
  String backupFullCountBooks({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 本书',
      one: '$count 本书',
    );
    return '$_temp0';
  }

  @override
  String backupFullCountDictionaries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部词典',
      one: '$count 部词典',
    );
    return '$_temp0';
  }

  @override
  String backupFullReviewExternalManga({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 部漫画关联自 Mekuru 之外的文件夹。其页面已包含在此备份中，将保存到 Mekuru 内。',
      one: '$count 部漫画关联自 Mekuru 之外的文件夹。其页面已包含在此备份中，将保存到 Mekuru 内。',
    );
    return '$_temp0';
  }

  @override
  String get backupFullReviewOnDevice => '此设备上 Mekuru 中现有';

  @override
  String get backupFullReviewContinue => '继续';

  @override
  String get backupFullReplaceTitle => '删除 Mekuru 的数据并替换？';

  @override
  String backupFullReplaceBody({
    required String books,
    required String dictionaries,
  }) {
    return '此设备上 Mekuru 中现有的所有内容都将被删除：$books、$dictionaries，以及 Mekuru 的全部设置和阅读数据。Mekuru 之外的内容不受影响。此操作无法撤销。Mekuru 将会关闭；请重新打开以完成恢复。';
  }

  @override
  String get backupFullReplaceAcknowledge => '我了解此设备上 Mekuru 的数据将被删除';

  @override
  String get backupFullReplaceConfirm => '删除 Mekuru 数据并替换';

  @override
  String get backupFullRestartTitle => 'Mekuru 即将关闭';

  @override
  String get backupFullRestartBody =>
      '完整备份已就绪。Mekuru 将关闭以完成恢复；再次打开即可继续使用已恢复的书库。';

  @override
  String get backupFullRestartButton => '关闭 Mekuru';

  @override
  String get backupFullExportSubtitleIos =>
      '文件可能有数 GB 大小。写入期间请保持 Mekuru 打开；完成后由你选择保存位置。';

  @override
  String get backupFullRestoreSubtitleIos =>
      '用完整备份的内容替换此设备上 Mekuru 中的所有内容。复制文件期间请保持 Mekuru 打开；完成后会重新加载。';

  @override
  String backupFullReplaceBodyIos({
    required String books,
    required String dictionaries,
  }) {
    return '此设备上 Mekuru 中现有的所有内容都将被删除：$books、$dictionaries，以及 Mekuru 的全部设置和阅读数据。Mekuru 之外的内容不受影响。此操作无法撤销。Mekuru 会在最后重新加载以完成恢复。';
  }

  @override
  String get backupFullReloadTitle => 'Mekuru 即将重新加载';

  @override
  String get backupFullReloadBody => '完整备份已就绪。Mekuru 将重新加载以完成恢复，然后打开已恢复的书库。';

  @override
  String get backupFullReloadButton => '重新加载 Mekuru';

  @override
  String get backupFullRestoreComplete => '完整恢复已完成';

  @override
  String backupFullRestoreBootFailed({required String reason}) {
    return '$reason已保留你之前的数据。';
  }

  @override
  String get backupFullJobExportTitle => '正在备份';

  @override
  String get backupFullJobRestoreTitle => '正在恢复';

  @override
  String get backupFullJobPhaseWriting => '正在写入备份…';

  @override
  String get backupFullJobPhaseChecking => '正在检查已复制的文件…';

  @override
  String get backupFullJobPhaseExtracting => '正在复制文件…';

  @override
  String get backupFullJobPhaseFinishing => '正在完成…';

  @override
  String get backupFullJobPhaseResuming => '正在继续…';

  @override
  String backupFullJobPaused({required String reason}) {
    return '$reason重新打开 Mekuru 时会再次尝试。';
  }

  @override
  String get backupFullJobBackgroundHint => '即使离开 Mekuru，此操作也会继续运行。进度也会显示在通知中。';

  @override
  String get backupFullJobBackgroundHintIos =>
      '在此操作完成前，请保持 Mekuru 在屏幕上打开。运行期间屏幕会保持常亮。';

  @override
  String get backupFullJobCancelConfirmExport => '停止备份？目前已写入的内容将被删除。';

  @override
  String get backupFullJobCancelConfirmRestore =>
      '停止恢复？Mekuru 中尚未有任何更改；已复制的文件将被删除。';

  @override
  String get backupFullJobKeepGoing => '继续';

  @override
  String get backupFullJobStop => '停止';

  @override
  String get backupFullJobDone => '完成';

  @override
  String get backupFullSaveButton => '保存备份…';

  @override
  String get backupFullJobClose => '关闭';

  @override
  String get backupFullJobRenameFailed =>
      '文件已用以 .partial 结尾的临时名称保存。请先将其重命名为以 .zip 结尾，再从中恢复。';

  @override
  String get backupFullIncomplete => '此文件不完整或已损坏。请从其保存位置重新复制。';

  @override
  String get readerFuriganaWanikani => 'WaniKani';

  @override
  String get readerFuriganaWanikaniStageTitle => '隐藏振假名的起始阶段';

  @override
  String get wanikaniStageApprentice => 'Apprentice 及以上';

  @override
  String get wanikaniStageGuru => 'Guru 及以上';

  @override
  String get wanikaniStageMaster => 'Master 及以上';

  @override
  String get wanikaniStageEnlightened => 'Enlightened 及以上';

  @override
  String get wanikaniStageBurned => 'Burned';

  @override
  String get readerFuriganaWanikaniLinkPrompt => '关联你的 WaniKani 账号';

  @override
  String get settingsWanikaniSubtitle => '隐藏你已学会的汉字的振假名';

  @override
  String settingsWanikaniLinkedAs({required String username}) {
    return '已关联为 $username';
  }

  @override
  String get wanikaniSettingsIntro =>
      '粘贴 WaniKani API 令牌（只读令牌即可）。Mekuru 会下载每个汉字的 SRS 阶段，并隐藏仅由你已掌握的汉字组成的词语的振假名。';

  @override
  String get wanikaniSettingsTokenLabel => 'API 令牌';

  @override
  String get wanikaniSettingsGetToken => '获取 API 令牌';

  @override
  String get wanikaniSettingsLink => '关联账号';

  @override
  String get wanikaniSettingsUnlink => '取消关联';

  @override
  String get wanikaniSettingsUnlinkConfirm =>
      '取消关联 WaniKani？Mekuru 将忘记令牌和汉字列表。';

  @override
  String get wanikaniSettingsSyncNow => '立即同步';

  @override
  String wanikaniSettingsStatus({required int level, required int count}) {
    return '等级 $level · 已同步 $count 个汉字';
  }

  @override
  String wanikaniSettingsLastSynced({required String time}) {
    return '上次同步：$time';
  }

  @override
  String get wanikaniSettingsRestoredNoToken => '汉字列表已从备份恢复。重新关联以保持更新。';

  @override
  String get wanikaniSettingsThresholdCaption =>
      '在阅读器设置的“振假名”中选择 WaniKani，以决定隐藏哪些汉字的振假名。';

  @override
  String wanikaniSettingsSyncDone({required int count}) {
    return '已同步 $count 个汉字';
  }

  @override
  String get wanikaniErrorTokenInvalid => 'WaniKani 拒绝了此令牌。请新建一个后重试。';

  @override
  String get wanikaniErrorNetwork => '无法连接 WaniKani。请检查网络连接。';

  @override
  String get wanikaniErrorRateLimited => 'WaniKani 正在限制请求频率。请一分钟后重试。';

  @override
  String get wanikaniErrorGeneric => 'WaniKani 同步失败。请稍后重试。';

  @override
  String get libraryExportFuriganaWanikani => 'WaniKani 上尚未掌握的汉字';

  @override
  String get readerFuriganaWanikaniStagePickerTitle => '隐藏此阶段及以上汉字的振假名';

  @override
  String get localOcrRecognize => '识别文字';

  @override
  String get localOcrRecognizeQuick => '识别本页。长按查看更多选项';

  @override
  String localOcrQuickStartedOnDevice({
    required int count,
    required String pages,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在设备端识别第 $pages 页',
      one: '正在设备端识别第 $pages 页',
    );
    return '$_temp0';
  }

  @override
  String localOcrQuickStartedRemote({
    required int count,
    required String pages,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在你的 OCR 服务器上识别第 $pages 页',
      one: '正在你的 OCR 服务器上识别第 $pages 页',
    );
    return '$_temp0';
  }

  @override
  String get localOcrOptions => '选项';

  @override
  String get localOcrAlreadyDone => '本页已有 OCR';

  @override
  String get localOcrOnDevice => '设备端';

  @override
  String get localOcrOnDeviceSubtitle => '下载模型后可离线使用';

  @override
  String get localOcrOnDeviceSubtitleIos =>
      '离线使用 Apple 文字识别。即使离开 Mekuru，扫描也会继续；如果被 iOS 停止，扫描会暂停。';

  @override
  String get localOcrRemote => '远程';

  @override
  String get localOcrRemoteSubtitle => '使用你的 OCR 服务器及其现有的访问要求';

  @override
  String get localOcrEntireManga => '整部漫画';

  @override
  String localOcrThisPage({required int page}) {
    return '第 $page 页';
  }

  @override
  String localOcrCoverage({required int done, required int total}) {
    return '$total 页中已有 $done 页完成 OCR';
  }

  @override
  String get localOcrMissingOnly => '仅限没有 OCR 的页面';

  @override
  String get localOcrReplace => '替换现有 OCR';

  @override
  String get localOcrReplaceDescription => '在每次替换成功之前，现有结果会保留。取消时已完成的替换会保留。';

  @override
  String get localOcrChargingOnly => '仅在充电时';

  @override
  String localOcrStartPages({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '识别 $count 页',
      one: '识别 $count 页',
    );
    return '$_temp0';
  }

  @override
  String get localOcrNothingToDo => '所选页面已有 OCR。选择“替换现有 OCR”可重新扫描。';

  @override
  String get localOcrModelTitle => '日语漫画 OCR — manga-ocr';

  @override
  String get localOcrModelDescription =>
      '离线识别日语漫画。页面图片不会离开你的设备。使用需要 Mekuru Pro，但任何人都可以先下载模型来测试自己的设备。';

  @override
  String get localOcrModelDescriptionIos =>
      '可选。没有它时由 Apple 文字识别查找并读取漫画文字；安装后由 manga-ocr 更准确地读取文字。页面图像不会离开你的设备。';

  @override
  String localOcrDownloadSize({required String done, required String total}) {
    return '已下载 $done / $total';
  }

  @override
  String get localOcrDownloadRequired => '请在“设置 → 下载”中下载 OCR 模型，然后回到这里开始。';

  @override
  String get localOcrModelsMissingBody =>
      '设备端 OCR 需要先下载模型。请打开“下载”获取模型，然后回到这里再次点按 OCR。';

  @override
  String get localOcrModelReady => '模型已安装 · 可离线使用';

  @override
  String get localOcrModelVerifying => '正在验证模型文件…';

  @override
  String get localOcrUnsupported =>
      '设备端 OCR 需要受支持的 64 位 ARM Android 设备。远程 OCR 仍然可用。';

  @override
  String get localOcrPause => '暂停';

  @override
  String get localOcrResume => '继续';

  @override
  String get localOcrCancelJob => '取消扫描';

  @override
  String get localOcrCancelDescription => '停止此次扫描并放弃剩余工作？已完成的 OCR 会保留。';

  @override
  String get localOcrPaused => '已暂停';

  @override
  String get localOcrQueued => '排队中';

  @override
  String get localOcrPreparing => '正在准备模型…';

  @override
  String get localOcrDetecting => '正在查找文字…';

  @override
  String get localOcrRecognizing => '正在识别文字…';

  @override
  String get localOcrPausing => '正在暂停…';

  @override
  String get localOcrCancelling => '正在取消…';

  @override
  String get localOcrCancelled => '扫描已取消 · 已完成的 OCR 已保留';

  @override
  String get localOcrCompleted => 'OCR 完成';

  @override
  String get localOcrCompletedErrors => '已完成，但部分页面出错';

  @override
  String get localOcrFailed => '页面反复出错，OCR 已停止';

  @override
  String localOcrProgress({required int processed, required int total}) {
    return '已处理 $processed / $total 页';
  }

  @override
  String localOcrOutcomeCounts({
    required int succeeded,
    required int skipped,
    required int failed,
  }) {
    return '$succeeded 页已保存 · $skipped 页已跳过 · $failed 页失败';
  }

  @override
  String get localOcrRetryFailed => '重试失败的页面';

  @override
  String get localOcrDismiss => '关闭';

  @override
  String get localOcrInterrupted => '扫描已中断。点击“继续”可从已保存的进度接着进行。';

  @override
  String get localOcrLowMemory => '设备内存不足，已暂停。请关闭其他应用后再继续。';

  @override
  String get localOcrTooHot => '设备温度过高，已暂停。请等待设备冷却后再继续。';

  @override
  String get localOcrLowBattery => '电量低于 15%，已暂停。请为设备充电后再继续。';

  @override
  String get localOcrChargingRequired => '请连接充电器后再继续此次扫描。';

  @override
  String get localOcrBackgroundLimit => 'Android 已停止后台处理。请打开 Mekuru 并继续扫描。';

  @override
  String get localOcrRuntimeError => 'OCR 运行时无法在此设备上继续。进度已保存。';

  @override
  String get localOcrAccessLost => '无法读取某张漫画图片。请恢复文件夹访问权限后再重试。';

  @override
  String get localOcrStorageFull => '可用存储空间不足，无法继续。';

  @override
  String get localOcrBusy => '这部漫画已有一个 OCR 任务。请先暂停或取消，再开始新的任务。';

  @override
  String get localOcrModelBusy => '请先停止正在进行的 OCR 和下载，再更改已安装的模型。';

  @override
  String get localOcrLicenseTitle => '漫画 OCR 模型与运行时';

  @override
  String get localOcrLicenseRecognizer =>
      'manga-ocr，作者 kha-white。用于文字识别。Apache-2.0。';

  @override
  String get localOcrLicenseDetector =>
      'Comic Text Detector，作者 dmMaze 及贡献者。用于漫画文字检测。GPL-3.0 项目；请参阅构件来源和源代码声明。';

  @override
  String get localOcrLicenseRuntime =>
      'ONNX Runtime，由 Microsoft 及贡献者开发；OpenCV，由 OpenCV 贡献者开发。用于本地推理和图像处理。';

  @override
  String get localOcrLicenseOpen => '查看许可证和源代码声明';

  @override
  String get localOcrPageErrors => '页面错误';

  @override
  String localOcrPageError({required int page, required String reason}) {
    return '第 $page 页：$reason';
  }

  @override
  String get localOcrModelCorrupt => '模型文件未通过验证。请移除并重新下载 OCR 模型。';

  @override
  String get localOcrMobileDownloadTitle => '使用移动数据下载？';

  @override
  String localOcrMobileDownloadBody({required String size}) {
    return 'OCR 模型大小为 $size。你正在使用移动数据或热点，下载可能会消耗你的流量。已保存的下载进度会被复用。';
  }

  @override
  String get localOcrWifiLostIos => 'Wi-Fi 已断开，下载已停止。已完成的文件会保留。点按“下载”继续。';

  @override
  String get localOcrWaitingWifi => '正在等待 Wi-Fi。取消后再继续即可使用移动数据。';

  @override
  String get localOcrDownloadQueued => '等待下载…';

  @override
  String get mobileDataVpnTitle => '通过 VPN 下载？';

  @override
  String mobileDataVpnBody({required String size}) {
    return '你正通过 VPN 连接，因此 Mekuru 无法判断这次下载（$size）是否会使用移动数据。';
  }

  @override
  String get localOcrEstimating => '正在估算剩余时间…';

  @override
  String localOcrReadingRegions({required int done, required int total}) {
    return '已读取 $done / $total 个文字区域';
  }

  @override
  String localOcrCurrentPage({required int page}) {
    return '正在识别第 $page 页';
  }

  @override
  String get localOcrCopyDiagnostics => '复制 OCR 诊断信息';

  @override
  String get localOcrDiagnosticsCopied => '已复制 OCR 诊断信息';

  @override
  String get localOcrSpeedTest => '测试设备速度';

  @override
  String get localOcrSpeedTestRunning => '正在测试设备端 OCR 速度…';

  @override
  String localOcrSpeedTestResult({
    required String pageSeconds,
    required int minutes,
  }) {
    return '每页约 $pageSeconds 秒 · 200 页的一卷约需 $minutes 分钟';
  }

  @override
  String get localOcrSpeedTestCancelled => '已取消速度测试';

  @override
  String get ankiConnectAddressLabel => 'AnkiConnect 地址';

  @override
  String get ankiConnectSetupHelp =>
      '在电脑上的 Anki 中安装 AnkiConnect 插件（代码 2055492159），在插件配置中设置 \"webBindAddress\": \"0.0.0.0\"，然后重启 Anki。请让本设备与电脑处于同一网络，并在提示时允许访问本地网络。然后输入电脑的地址，例如 http://192.168.1.20:8765。';

  @override
  String get ankiConnectInvalidAddress => '请输入类似 http://192.168.1.20:8765 的地址';

  @override
  String get ankiConnectConnect => '连接';

  @override
  String get ankiConnectCouldNotConnect =>
      '无法连接到 Anki。请检查地址，并确认电脑上的 Anki 正在运行。';

  @override
  String get ankiBackendLabel => '卡片发送到';

  @override
  String get ankiBackendAnkiMobile => 'AnkiMobile（本设备）';

  @override
  String get ankiBackendAnkiConnect => '电脑上的 Anki（AnkiConnect）';

  @override
  String get ankiMobileSetupHelp =>
      'AnkiMobile 无法向其他应用提供笔记类型、牌组和字段，请在此手动输入。名称必须与 AnkiMobile 中的完全一致。';

  @override
  String get ankiMobileNoteTypeLabel => '笔记类型';

  @override
  String get ankiMobileDeckLabel => '牌组';

  @override
  String get ankiMobileFieldNamesLabel => '字段名称，用逗号分隔';

  @override
  String get ankiMobileNamesRequired => '请输入笔记类型、牌组和至少一个字段名称。';

  @override
  String get ankiMobileCouldNotOpen => '无法打开 AnkiMobile。请确认本设备已安装该应用。';

  @override
  String get catalogTitle => '更多词典';

  @override
  String get catalogEntrySubtitle => '专有名词、日日词典、其他语言等';

  @override
  String get catalogSectionJapaneseEnglish => '日英词典';

  @override
  String get catalogSectionJapaneseJapanese => '日日词典';

  @override
  String get catalogSectionNames => '专有名词';

  @override
  String get catalogSectionOtherLanguages => '其他语言';

  @override
  String get catalogJitendexDescription => '基于 JMdict 的现代日英词典，附有例句，排版更清晰。';

  @override
  String get catalogWiktionaryEnglishDescription =>
      '来自英文 Wiktionary 的日语词汇，附有词源、语法说明和例句。';

  @override
  String get catalogWiktionaryJapaneseDescription =>
      '来自日文 Wiktionary 的日日词典。释义为日语。';

  @override
  String get catalogWiktionaryChineseDescription =>
      '来自中文 Wiktionary 的日语词汇，释义为中文。';

  @override
  String get catalogJmnedictDescription => '日语专有名词的读音：人名、地名、公司名等。';

  @override
  String get catalogJmdictLanguageDescription => '释义为该语言的 JMdict。';

  @override
  String get catalogKanjidicLanguageDescription => '该语言的汉字释义，附音读和训读。';

  @override
  String catalogSizes({required String download, required String installed}) {
    return '下载 $download · 设备上约占 $installed';
  }

  @override
  String catalogMobileDataBody({required String size}) {
    return '该词典大小约为 $size。你正在使用移动数据或热点，下载可能会消耗你的流量。';
  }

  @override
  String get dictionaryDownloadWifiLost => 'Wi-Fi 已断开，下载已停止。点按“下载”重试。';

  @override
  String get downloadWifiLostShort => 'Wi-Fi 已断开，下载已停止。';

  @override
  String get downloadStoppedInBackground => 'Mekuru 在后台时下载已停止。点按“下载”以继续。';

  @override
  String get catalogFindMoreTitle => '查找更多词典';

  @override
  String get catalogFindMoreBody =>
      '这些网站列出了更多 Yomitan 词典，包括 Mekuru 无法为你下载的词典。下载词典的 .zip 文件，然后在词典管理中点击 + 按钮导入。';

  @override
  String get dictionaryManagerMoreDictionariesTooltip => '更多词典';

  @override
  String get aboutCatalogDictionariesTitle => 'Jitendex & Wiktionary';

  @override
  String get aboutCatalogDictionariesDescription =>
      'Jitendex 由 Stephen Kraus 制作，基于 JMdict 以及 Tatoeba 项目的例句（CC BY 2.0 FR）。Wiktionary 词典由 wiktextract、Kaikki.org 和 Wiktionary to Yomitan 项目根据 Wiktionary 构建。';

  @override
  String get aboutJmnedictLabel => 'JMnedict：';

  @override
  String dictionaryManagerImportedOnVersion({
    required String date,
    required String version,
  }) {
    return '已导入 $date · 版本 $version';
  }

  @override
  String get dictionaryImportParsingCollection => '正在解析词典集合…';

  @override
  String dictionaryImportImportingCollection({
    required String name,
    required int current,
    required int total,
  }) {
    return '正在导入 $name…（$current/$total 个词典）';
  }

  @override
  String dictionaryImportImportingEntries({
    required int processed,
    required int total,
  }) {
    return '正在导入… $processed/$total';
  }

  @override
  String get dictionaryImportFinishing => '即将完成…可能需要一分钟';

  @override
  String dictionaryImportEntriesProgress({
    required int processed,
    required int total,
  }) {
    return '$processed/$total 个词条';
  }

  @override
  String dictionaryImportedEntries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '成功导入 $count 个词条！',
      one: '成功导入 1 个词条！',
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
      other: '已导入 $dictionaries 个词典（$entries 个词条）',
      one: '已导入 1 个词典（$entries 个词条）',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryImportNoneInCollection => '词典集合中未找到词典';

  @override
  String backgroundWorkDictionaries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在下载 $count 个词典',
      one: '正在下载 1 个词典',
    );
    return '$_temp0';
  }

  @override
  String get catalogJmdictInstalledTitle => '你已安装 JMdict';

  @override
  String get catalogJmdictInstalledBody =>
      'Jitendex 基于 JMdict，因此同时安装两者时，大多数释义会显示两次。Jitendex 排版更清晰，并附有例句。\n\n选择“替换 JMdict”后，JMdict 会在 Jitendex 安装完成时删除。你可以随时从“更多词典”重新下载 JMdict。';

  @override
  String get catalogReplaceJmdict => '替换 JMdict';

  @override
  String youFreeBooksSubtitle({required int classics, required int readers}) {
    final intl.NumberFormat classicsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String classicsString = classicsNumberFormat.format(classics);

    return '$classicsString+ 部经典名著和 $readers 本分级读物';
  }

  @override
  String youStatsSubtitle({required String duration}) {
    return '本周 $duration';
  }

  @override
  String get youSettingsSubtitle => '阅读器、词典、备份等';

  @override
  String get statsScreenTitle => '阅读统计';

  @override
  String get libraryFreeBooksTipInApp => '提示：在应用内即可获取免费日文书籍，从分级读物到经典名著应有尽有。';

  @override
  String get freeBooksTitle => '免费书籍';

  @override
  String get freeBooksSearchHint => '搜索书名或作者';

  @override
  String get freeBooksNoResults => '没有符合条件的书。试试清除一些筛选条件。';

  @override
  String get freeBooksCatalogFailed => '无法加载书单。';

  @override
  String get freeBooksSortPopular => '最受欢迎';

  @override
  String get freeBooksSortEasiest => '最简单的在前';

  @override
  String get freeBooksSortHardest => '最难的在前';

  @override
  String get freeBooksSortShortest => '最短的在前';

  @override
  String get freeBooksSortLongest => '最长的在前';

  @override
  String get freeBooksSortByTitle => '书名（假名顺序）';

  @override
  String get freeBooksSortByAuthor => '作者（假名顺序）';

  @override
  String get freeBooksLevel => '等级';

  @override
  String freeBooksLevelEstimate({required int level}) {
    return '~N$level';
  }

  @override
  String get freeBooksLevelBeyondN1 => '高于 N1';

  @override
  String get freeBooksLevelEstimateNote => '等级是根据每本书的汉字和句子长度估算的，并非 JLPT 官方评级。';

  @override
  String get freeBooksEstimatedLevel => '估计等级';

  @override
  String get freeBooksLength => '篇幅';

  @override
  String get freeBooksLengthNote => '阅读时间按一般学习者的速度计算。';

  @override
  String get freeBooksLengthUnder10Minutes => '10 分钟以内';

  @override
  String get freeBooksLengthUnder30Minutes => '10–30 分钟';

  @override
  String get freeBooksLengthUnder1Hour => '30–60 分钟';

  @override
  String get freeBooksLengthUnder3Hours => '1–3 小时';

  @override
  String get freeBooksLengthLonger => '3 小时以上';

  @override
  String freeBooksLengthAtLearnerPace({
    required String time,
    required int characters,
  }) {
    final intl.NumberFormat charactersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String charactersString = charactersNumberFormat.format(characters);

    return '按一般学习者的速度约 $time · $charactersString 字';
  }

  @override
  String get freeBooksGenre => '类型';

  @override
  String get freeBooksGenreFiction => '小说';

  @override
  String get freeBooksGenreChildren => '儿童故事';

  @override
  String get freeBooksGenrePoetry => '诗歌';

  @override
  String get freeBooksGenrePlays => '戏剧';

  @override
  String get freeBooksGenreEssays => '随笔';

  @override
  String get freeBooksGenreDiaries => '日记与游记';

  @override
  String get freeBooksGenreHistory => '历史与传记';

  @override
  String get freeBooksGenrePhilosophy => '哲学与宗教';

  @override
  String get freeBooksGenreNonfiction => '其他非虚构';

  @override
  String get freeBooksGenreOther => '其他';

  @override
  String get freeBooksSpelling => '用字';

  @override
  String get freeBooksSpellingNote => '战前用字使用旧假名或旧字体汉字，对学习者来说难得多。';

  @override
  String get freeBooksSpellingModern => '现代';

  @override
  String get freeBooksSpellingOldKana => '战前假名';

  @override
  String get freeBooksSpellingOldKanji => '战前汉字与假名';

  @override
  String get freeBooksSpellingOther => '其他';

  @override
  String get freeBooksHideInLibrary => '隐藏书库中已有的书';

  @override
  String freeBooksResultCount({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 本书',
      one: '$countString 本书',
    );
    return '$_temp0';
  }

  @override
  String get freeBooksClearFilters => '清除筛选';

  @override
  String get freeBooksEasyPicks => '简单精选';

  @override
  String get freeBooksInLibrary => '已在书库中';

  @override
  String get freeBooksViewOnAozora => '在青空文库查看';

  @override
  String get freeBooksDownloading => '正在下载…';

  @override
  String get freeBooksRead => '阅读';

  @override
  String get freeBooksDownloadFailed => '无法下载这本书。网站可能繁忙，或连接已中断；请重试。';

  @override
  String get freeBooksImportFailed => 'Mekuru 无法将这本书添加到书库。';

  @override
  String get freeBooksAozoraAttribution =>
      '来自青空文库，一个由志愿者录入日文书籍的免费图书馆。每本书的最后一页都保留了他们的署名。';

  @override
  String get freeBooksTabGradedReaders => '分级读物';

  @override
  String get freeBooksTabAozora => '青空文库';

  @override
  String get freeBooksTadokuSearchHint => '搜索分级读物';

  @override
  String get freeBooksTadokuLevelStart => '起步';

  @override
  String get freeBooksTadokuPagesOnly => '仅页面';

  @override
  String get freeBooksTadokuPagesOnlyNote =>
      '这本书的 PDF 是页面图片，所以无法点击其中的词语。使用 OCR（Pro 功能）后即可点击。';

  @override
  String get freeBooksTadokuAudio => '可在 tadoku.org 播放它的音频。';

  @override
  String get freeBooksViewOnTadoku => '在 tadoku.org 查看';

  @override
  String get freeBooksTadokuLicense => '许可：CC BY-NC-ND 4.0';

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

    return '$charactersString 字';
  }

  @override
  String freeBooksTadokuAttribution({required String publisher}) {
    return '分级读物由 NPO Tadoku Supporters（$publisher）出版，依据 CC BY-NC-ND 4.0 免费提供。Mekuru 从 tadoku.org 原样下载。';
  }

  @override
  String get attributionFreeBooksTitle => '免费书籍';

  @override
  String get attributionFreeBooksDescription =>
      '经典名著来自青空文库，其目录依据 CC BY 4.0 共享。它们的阅读等级和篇幅使用 aozorabunko-clean 数据集（CC BY 4.0）估算。分级读物由 NPO Tadoku Supporters 出版，依据 CC BY-NC-ND 4.0 共享，并从 tadoku.org 原样下载。';

  @override
  String readingProgressPercent({required int percent}) {
    return '已读 $percent%';
  }

  @override
  String get libraryBookOptions => '书籍选项';

  @override
  String get highlightColorYellow => '黄色';

  @override
  String get readerSelectSentence => '选择整句';

  @override
  String readerPageOf({required int page, required int total}) {
    return '第 $page 页，共 $total 页';
  }

  @override
  String get readerNextPage => '下一页';

  @override
  String get readerPreviousPage => '上一页';

  @override
  String get readerShowHideControls => '显示或隐藏控件';

  @override
  String get readerSeekBarLabel => '阅读位置';

  @override
  String get readerVolumeKeysTitle => '音量键翻页';

  @override
  String get readerVolumeKeysDownNext => '下键：下一页';

  @override
  String get readerVolumeKeysUpNext => '上键：下一页';

  @override
  String get ndlTextModelTitle => '扫描书籍识别 — NDLOCR-Lite';

  @override
  String get ndlTextModelDescription =>
      '设备端 OCR 会用它识别从 PDF 导入的书籍，它能更准确地读取较长的文字行。“免费书籍”中的扫描版分级读物需要它。页面图像不会离开你的设备。';

  @override
  String get ndlTextModelPromptTitle => '需要扫描书籍识别';

  @override
  String ndlTextModelPromptBody({required String size}) {
    return '这本免费书籍由扫描的文字页面组成。设备端 OCR 需要用扫描书籍识别来读取它们，大小为 $size，可在“下载”中获取。';
  }

  @override
  String get localOcrLicenseNdl =>
      'NDLOCR-Lite 文字识别模型 © 日本国立国会图书馆（国立国会図書館）。未经修改，用于读取扫描书籍。CC BY 4.0。';

  @override
  String get lookupTabDictionary => '词典';

  @override
  String get lookupTabSentence => '句子';

  @override
  String get sentenceTranslationTapToShow => '点按以显示译文';

  @override
  String sentenceTranslationDownload({required String size}) {
    return '下载日语翻译（$size），即可离线翻译句子。';
  }

  @override
  String get sentenceTranslationDownloadIos => '翻译需要 Apple 的日语语言包。';

  @override
  String get sentenceTranslationUnsupported => '此设备不支持句子翻译。';

  @override
  String get sentenceTranslationFailed => '无法翻译这个句子。';

  @override
  String get sentenceTranslationEngine => '机器翻译';

  @override
  String get sentenceTranslationEngineIos => '由 Apple 翻译';

  @override
  String get sentenceTranslationEdit => '编辑句子';

  @override
  String get sentenceTranslateElsewhere => '在其他应用中翻译';

  @override
  String get sentenceTranslateElsewhereIos => '分享';

  @override
  String get sentenceTranslateElsewhereChooser => '选择翻译应用';

  @override
  String get sentenceTranslateElsewhereNone => '此设备上没有可以翻译文本的应用';

  @override
  String get settingsSentenceTranslationTitle => '句子翻译';

  @override
  String get settingsSentenceTranslationShown => '显示译文';

  @override
  String get settingsSentenceTranslationHidden => '点按后显示';

  @override
  String get settingsSentenceTranslationOff => '关闭';

  @override
  String get downloadsSentenceTranslationTitle => '日语翻译';

  @override
  String get downloadsSentenceTranslationSubtitle => '离线翻译所查词语所在的句子。';

  @override
  String get ankidroidDataSourceSentenceTranslation => '句子译文';

  @override
  String get attributionFirefoxTranslationsTitle => 'Firefox Translations';

  @override
  String get attributionFirefoxTranslationsDescription =>
      '在 Android 上，句子翻译使用 Mozilla 的 Firefox Translations 引擎和模型，在你的设备上运行。';

  @override
  String get sentenceTranslationLowMemoryTitle => '此手机可能运行吃力';

  @override
  String get sentenceTranslationLowMemoryBody =>
      '句子翻译需要约 250 MB 内存。在此手机上可能会很慢，或导致 Mekuru 关闭。如果出现这种情况，请在“设置 › 句子翻译”中将其关闭。';

  @override
  String get sentenceTranslationTurnOff => '关闭';

  @override
  String get settingsTranslationModelTitle => '翻译模型';

  @override
  String get translationModelStandard => '标准';

  @override
  String get translationModelHigh => '高质量';

  @override
  String translationModelStandardOption({required String size}) {
    return '标准（$size）';
  }

  @override
  String translationModelHighOption({required String size}) {
    return '高质量（$size）';
  }

  @override
  String translationHighQualityDownloading({required String percent}) {
    return '高质量：正在下载 $percent%';
  }

  @override
  String translationModelHighDownloadFirst({required String size}) {
    return '尚未下载。点按下载（$size）。';
  }

  @override
  String get translationHighQualityNotReady => '高质量模型尚未就绪，正在使用标准模型。';

  @override
  String get translationHighQualityCouldNotLoad => '高质量模型无法加载，正在使用标准模型。';

  @override
  String get translationHighQualityTooSlow => '高质量模型耗时过长，暂时使用标准模型。';

  @override
  String get translationHighQualityStarting => '正在启动高质量模型，首次翻译可能需要一点时间。';

  @override
  String get translationHighQualityDownloadFailedTitle => '高质量模型下载失败';

  @override
  String get translationHighQualityDownloadFailedBody => '请在 Mekuru 的“下载”中重试。';

  @override
  String get translationHighQualityNeedsStandard => '高质量模型无法加载。下载标准模型即可翻译这句话。';

  @override
  String get translationHighQualityLowMemoryBody =>
      '高质量模型需要约 2 GB 内存。在此手机上可能会很慢，或导致 Mekuru 关闭。如果出现这种情况，请在“设置 › 翻译模型”中切换回标准。';

  @override
  String get translationHighQualityUseStandard => '使用标准';

  @override
  String get downloadsHighQualityTitle => '高质量翻译（Gemma 4）';

  @override
  String get downloadsHighQualitySubtitle => '更大的模型，句子翻译效果更好，适合内存充足的手机。';

  @override
  String get attributionGemmaTitle => 'Gemma 4';

  @override
  String get attributionGemmaDescription =>
      '在 Android 上，高质量翻译模型是 Google 的 Gemma 4，通过 LiteRT-LM 在你的设备上运行。';

  @override
  String translationMobileDataBody({required String size}) {
    return '翻译模型大小约为 $size。你正在使用移动数据或热点，下载可能会消耗你的流量。';
  }

  @override
  String get serverBrowseDownloadInterrupted => '下载已中断。请重新下载这本书。';

  @override
  String get serverErrorConnectionGone => '服务器连接已被删除或停用。';

  @override
  String get ocrErrorCertificateUntrusted =>
      'OCR 服务器的证书不受信任。如果它使用自有（自签名）证书，请在自定义 OCR 服务器设置中打开“接受自签名证书”。';

  @override
  String get ocrErrorAuthFailed => '身份验证失败。请在自定义 OCR 服务器设置中检查共享密钥。';

  @override
  String get ocrErrorJobForbidden => '此 OCR 任务属于其他账户。请重新开始 OCR。';

  @override
  String get ocrErrorNoCredits => 'OCR 点数不足。';

  @override
  String get ocrErrorJobNotFound => '找不到 OCR 任务。请重新开始 OCR。';

  @override
  String get ocrErrorJobInactive => 'OCR 任务已失效。请重新开始 OCR。';

  @override
  String ocrErrorRejected({required String details}) {
    return 'OCR 服务器拒绝了请求：$details';
  }

  @override
  String ocrErrorServer({required int status}) {
    return 'OCR 服务器错误（$status）。服务器可能已停止运行或配置有误。';
  }

  @override
  String get ocrErrorConnectFailed => '无法连接 OCR 服务器。请检查服务器 URL，并确认服务器正在运行。';

  @override
  String get ocrErrorTimedOut => 'OCR 服务器没有响应（已超时）。';

  @override
  String get ocrErrorHostNotFound => '找不到 OCR 服务器的地址。请检查服务器 URL。';

  @override
  String ocrErrorStatus({required int status, required String details}) {
    return 'OCR 服务器返回错误 $status：$details';
  }

  @override
  String get ocrErrorMalformedResponse =>
      'OCR 服务器返回了 Mekuru 无法读取的响应。请确认服务器 URL 指向兼容的 OCR 服务器。';

  @override
  String get ocrErrorServerUrlInvalid =>
      'OCR 服务器 URL 无效。请使用以 http:// 或 https:// 开头的完整 URL。';

  @override
  String get ocrErrorSignInFailed => '无法登录 OCR 服务。';

  @override
  String ocrErrorPageImageMissing({required String path}) {
    return '无法读取漫画图片“$path”。请确认漫画的图片文件夹仍然存在。';
  }

  @override
  String ocrErrorPageImageAccessLost({required String path}) {
    return '无法从你选择的文件夹读取漫画图片“$path”。如果文件夹的访问权限有变，请重新导入漫画。';
  }

  @override
  String get ocrErrorRecognitionFailed => '文字识别失败。';

  @override
  String get localOcrImageUnsupported => '此页图片的格式或尺寸无法用于 OCR。';

  @override
  String get localOcrTooManyFailures => '连续多页识别失败，扫描已停止。进度已保存。';

  @override
  String get localOcrBookChanged => '漫画已更改或文件缺失。请重新开始扫描。';

  @override
  String get localOcrStillRunning => 'OCR 仍在运行或正在停止。请稍后再试。';

  @override
  String get localOcrJobEnded => '此扫描已停止或已完成。';

  @override
  String get localOcrDownloadNetwork => '下载无法连接。请检查网络连接后重试。';

  @override
  String get localOcrDownloadDamaged => '下载的文件已损坏。请重新下载。';

  @override
  String get localOcrModelInstallFailed => '无法安装下载的模型。请重试。';

  @override
  String get proErrorLoadAccess => '无法检查你的 Pro 权限。请稍后再试。';

  @override
  String get proErrorOffline => '没有网络连接。请检查网络连接后重试。';

  @override
  String get proErrorSignInRequired => '使用 OCR 付费功能前，请先使用 Google 登录。';

  @override
  String get proErrorAppCheck => 'Mekuru 无法向服务器完成验证。请等待几分钟后重试。';

  @override
  String proErrorStore({required String store}) {
    return '无法连接 $store。请稍后再试。';
  }

  @override
  String get proErrorPurchasesUnavailable => '此设备不支持购买。';

  @override
  String get proErrorPurchaseNotStarted => '购买未能开始。请重试。';

  @override
  String proErrorPurchaseTimeout({required String store}) {
    return '$store 未能及时完成购买。如果已扣款，请点按“恢复购买”。';
  }

  @override
  String get proPurchasePending => '你的付款正在处理中。确认后将自动解锁 Pro。';

  @override
  String get proErrorPaymentDeclined => '无法处理你的付款。请尝试其他付款方式。';

  @override
  String get proErrorPurchaseCancelled => '购买已取消。';

  @override
  String get proErrorPurchaseNotConfirmed => '无法确认这笔购买。请点按“恢复购买”重试。';

  @override
  String get proRestoreNothingFound =>
      '在 Google Play 当前登录的 Google 账号下未找到 Pro 购买记录。';

  @override
  String get proRestoreNothingFoundIos =>
      '在 App Store 当前登录的 Apple 账户下未找到 Pro 购买记录。';

  @override
  String get proErrorSignInCancelled => 'Google 登录已取消。';

  @override
  String get proErrorTooManySignIns => '最近的登录尝试过多。请等待几分钟后再试。';

  @override
  String settingsCustomOcrServerUnhealthy({required String status}) {
    return '已连接，但 /health 返回的状态是“$status”，而不是“ok”。';
  }

  @override
  String get downloadInterrupted => '下载已中断。请点按“下载”重试。';

  @override
  String get downloadsDownloadComplete => '下载完成。';

  @override
  String get downloadsDeleted => '已删除。';

  @override
  String get downloadsDeleteFailed => '无法删除文件。请重试。';

  @override
  String get downloadsEnhancedFuriganaInstalledRestart => '增强词典已安装。请重启应用以启用。';

  @override
  String get downloadsEnhancedFuriganaInstalledLowRam =>
      '增强词典已安装。请关闭低内存模式并重启应用以启用。';

  @override
  String get downloadsEnhancedFuriganaRemoved => '增强词典已移除。请重启应用以切换回内置词典。';

  @override
  String get downloadNotFinished => '下载未完成。请重试。';

  @override
  String get commonNoSaveDialog => '此设备没有文件选择器，因此 Mekuru 无法在此将文件保存到存储中。';

  @override
  String get downloadWaitingConnection => '正在等待网络连接。';

  @override
  String get downloadRetrying => '下载已中断。即将重试…';

  @override
  String get downloadsWordFrequencySwitchedOff =>
      '已安装，但已关闭。请在“管理词典”中启用它，用于搜索排名。';

  @override
  String get localOcrCouldNotContinue => 'OCR 无法继续。请重试。';

  @override
  String get serverErrorUnreadable =>
      '服务器返回了 Mekuru 无法读取的响应。请确认 URL 指向您的 Komga 或 Kavita 服务器。';

  @override
  String get serverErrorUnknown => '无法完成请求。请重试。';

  @override
  String get serverErrorSecureConnection =>
      '无法与服务器建立安全连接。如果服务器未使用 https，请让地址以 http:// 开头。';

  @override
  String get dictionaryImportUnreadable =>
      '无法将此文件读取为词典。请导入 Yomitan 词典（.zip）或词典集合（.json）。';

  @override
  String get dictionaryImportFailed => '无法导入词典。请重试。';

  @override
  String get settingsLowRamModeTitle => '低内存模式';

  @override
  String get settingsLowRamModeSubtitle => '适用于电子墨水屏阅读器和内存不超过 4 GB 的设备';

  @override
  String get lowRamModeHintTitle => '开启低内存模式？';

  @override
  String get lowRamModeHintBody =>
      '此设备的内存不超过 4 GB。低内存模式会让 Mekuru 占用更少内存，这样你切换应用时，Android 不太会将它关闭。此模式会关闭句子翻译、设备端 OCR、增强振假名词典和动画。你可以在“设置 › 低内存模式”中更改。';

  @override
  String get lowRamModeHintDontShowAgain => '不再显示';

  @override
  String get lowRamModeTurnOn => '开启';

  @override
  String get lowRamModeNotNow => '暂不';

  @override
  String get lowRamModeCloseBody =>
      '增强振假名词典在 Mekuru 关闭前会一直占用约 250 MB 内存。现在关闭 Mekuru 即可释放，然后再重新打开。';

  @override
  String get lowRamModeCloseNow => '立即关闭 Mekuru';

  @override
  String get lowRamModeOffHere => '低内存模式下已关闭';

  @override
  String get readerSearchTooltip => '在书中搜索';

  @override
  String get readerSearchHint => '搜索本书';

  @override
  String get readerSearchNoResults => '本书中没有匹配项';

  @override
  String readerSearchResultCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个匹配项',
      one: '1 个匹配项',
    );
    return '$_temp0';
  }

  @override
  String readerSearchResultsCapped({required int count}) {
    return '仅显示前 $count 个匹配项';
  }

  @override
  String get mangaDetectSpreadsTitle => '检测跨页';

  @override
  String get mangaDetectSpreadsSubtitle => '在双页模式中单独显示宽页面';

  @override
  String get mangaShiftSpreadsTitle => '配对后移一页';

  @override
  String get mangaShiftSpreadsSubtitle => '适用于页面配对错误的书';

  @override
  String get mangaBackgroundTitle => '背景';

  @override
  String get mangaBackgroundBlack => '黑色';

  @override
  String get mangaBackgroundGray => '灰色';

  @override
  String get mangaBackgroundWhite => '白色';

  @override
  String get mangaBackgroundAuto => '自动';

  @override
  String get mangaBackgroundBlur => '模糊';

  @override
  String get readerAddNote => '添加笔记';

  @override
  String get libraryDeleteBookFailed => '无法删除这本书。它仍在你的书库中。请重试。';

  @override
  String get readerBookmarkDeleteFailed => '无法删除书签。请重试。';

  @override
  String get readerHighlightDeleteFailed => '无法删除高亮。请重试。';

  @override
  String get readerNoteSaveFailed => '无法保存笔记。请重试。';

  @override
  String get commonLoadFailed => '无法加载。请关闭 Mekuru 后重新打开。';

  @override
  String get commonSearchFailed => '搜索失败。请重试。';

  @override
  String commonExportFailed({required String format}) {
    return '无法导出 $format。请重试。';
  }

  @override
  String get ocrDeleteFailed => '无法删除 OCR 文本。请重试。';

  @override
  String get libraryConvertToMangaFailed => '无法转换这本书。请重试。';

  @override
  String get libraryCoverChangeFailed => '无法更换封面。请重试。';

  @override
  String get libraryReadFolderFailed => '无法读取文件夹。请重新选择。';

  @override
  String get backupFullJobExportDoneTitle => '备份完成';

  @override
  String get backupFullNotSavedTitle => '备份尚未保存';

  @override
  String backupFullNotSaved({required String size}) {
    return '完整备份（$size）已就绪，但尚未保存。请选择保存位置。';
  }

  @override
  String get backupFullDiscardButton => '不保存并关闭';

  @override
  String get backupFullDiscardConfirm => '删除此备份？它尚未保存到任何位置。';

  @override
  String get backupFullJobRestoreDoneTitle => '恢复已就绪';

  @override
  String get backupNotCreated => '无法创建备份。请重试。';

  @override
  String get backupExportNotFinished => '无法导出备份。请重试。';

  @override
  String get backupFileNotOpened => '无法打开文件。请重试。';

  @override
  String get backupRestoreNotFinished => '无法恢复备份。请重试。';

  @override
  String get backupTooNew => '此备份由较新版本的 Mekuru 创建。请更新 Mekuru 后再试。';

  @override
  String get backupFileUnreadable => '无法读取此备份文件。请选择其他文件。';

  @override
  String get backupApplyNotFinished => '无法从备份更新书籍。请重试。';

  @override
  String get backupFullNotStarted => '无法开始完整备份。请重试。';

  @override
  String get backupFullRestoreNotStarted => '无法开始完整恢复。请重试。';

  @override
  String get dictionaryManagerPendingBackupFailed => '无法应用备份设置。请重试。';

  @override
  String get libraryFavoriteChangeFailed => '无法更改星标。请重试。';

  @override
  String get libraryRenameBookFailed => '无法重命名图书。请重试。';

  @override
  String get libraryRenameCollectionFailed => '无法重命名收藏集。请重试。';

  @override
  String get libraryDeleteCollectionFailed => '无法删除收藏集。请重试。';

  @override
  String get libraryCreateCollectionFailed => '无法创建收藏集。请重试。';

  @override
  String get libraryCollectionChangeFailed => '无法保存对收藏集的更改。请重试。';

  @override
  String get mangaPageImageLoadFailed => '无法加载此页的图片。';

  @override
  String get mangaReaderPagesMissing => '此漫画的页面数据丢失。请重新导入漫画。';

  @override
  String get readerStoppedWhileOpening => '阅读器在打开图书时停止运行。点击重试。';

  @override
  String get readerBookFileUnreadable => '此书的文件丢失或无法读取。请重新导入此书。';

  @override
  String get readerCouldNotOpen => '无法打开此书。点击重试。';

  @override
  String get userDictionaryName => '我的释义';

  @override
  String get userDictionarySubtitle => '您添加的释义';

  @override
  String get userDictionaryDeleteBody => '删除“我的释义”？\n您自己编写的所有释义都将丢失。此操作无法撤销。';

  @override
  String get userDefinitionAdd => '添加我的释义';

  @override
  String get userDefinitionEdit => '编辑我的释义';

  @override
  String get userDefinitionTermLabel => '单词';

  @override
  String get userDefinitionReadingLabel => '读音（可选）';

  @override
  String get userDefinitionDefinitionLabel => '释义';

  @override
  String userDefinitionDeleteTitle({required String term}) {
    return '删除您对“$term”的释义？';
  }

  @override
  String get wordAudioPlayTooltip => '播放单词音频';

  @override
  String get wordAudioFailed => '无法播放这个单词的音频。';

  @override
  String wordAudioMobileBody({required String size}) {
    return '单词音频需要大小为 $size 的单词列表。你正在使用移动数据或热点，下载可能会消耗你的流量。';
  }

  @override
  String get wordAudioTitle => '单词音频';

  @override
  String get wordAudioDescription =>
      '由 AI 语音朗读词典中的单词。这个单词列表只需下载一次；之后点按扬声器时才下载对应单词的音频。音调为东京方言，较少见的单词可能不准确。';

  @override
  String get wordAudioReady => '单词列表已安装。查词时点按扬声器即可。';

  @override
  String get aboutWordAudioTitle => '单词音频';

  @override
  String get aboutWordAudioDescription =>
      '单词音频由 AI 使用 Google Cloud Text-to-Speech 生成，并非真人录音。音调为东京方言，较少见的单词可能不准确。';

  @override
  String get aboutWordAudioVoiceLabel => '声音：';

  @override
  String get aboutWordAudioAccentsLabel => '音调：';

  @override
  String get aboutWordAudioOtherAccentsLabel => '其他单词的音调：';

  @override
  String get aboutWordAudioWordsLabel => '单词列表：';

  @override
  String get ankidroidDataSourceWordAudio => '单词音频';

  @override
  String get ankidroidWordAudioPreview => '这个单词的音频';

  @override
  String ankidroidPitchGraphPreview({required String readings}) {
    return '$readings 的音调图';
  }

  @override
  String get wordAudioAnkiFailed => '无法添加单词音频，卡片已在没有音频的情况下发送。';

  @override
  String get wordAudioPackTitle => '单词音频离线包';

  @override
  String get wordAudioPackDescription => '将所有单词的音频保存到此设备，扬声器和 Anki 卡片无需联网即可使用。';

  @override
  String get wordAudioPackReady => '已安装。单词音频可离线使用。';

  @override
  String wordAudioPackWarning({required String size}) {
    return '此下载大小为 $size，会保存在你的设备上。没有它也能使用单词音频：点按扬声器时才下载对应单词的音频。';
  }

  @override
  String wordAudioPackMobileBody({required String size}) {
    return '离线包大小为 $size。你正在使用移动数据或热点，下载可能会消耗你的流量。';
  }

  @override
  String get wordAudioPackFailedTitle => '单词音频下载失败';

  @override
  String get backgroundWorkWordAudio => '正在下载单词音频';

  @override
  String get dictionarySearchByRadical => '按部首搜索';

  @override
  String get radicalPickerHint => '点按汉字中能看到的部件';

  @override
  String radicalPickerMatches({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 个汉字符合',
      one: '$countString 个汉字符合',
    );
    return '$_temp0';
  }

  @override
  String get aboutRadkfileLabel => '部首搜索（RADKFILE/KRADFILE）：';

  @override
  String get dictionarySearchByHandwriting => '手写汉字';

  @override
  String get handwritingHint => '写一个汉字，尽量按笔顺书写';

  @override
  String get handwritingUndoStroke => '撤销一笔';

  @override
  String handwritingMobileDataBody({required String size}) {
    return '手写模型约 $size。你正在使用移动数据或热点，下载可能会消耗你的流量。';
  }

  @override
  String get downloadsHandwritingTitle => '手写识别';

  @override
  String downloadsHandwritingDescription({required String size}) {
    return '手写汉字来查词。Google 的 ML Kit 模型，约 $size';
  }

  @override
  String get downloadsHandwritingDownloaded => '可在词典搜索和查词中手写汉字';

  @override
  String get downloadsDeleteHandwritingTooltip => '删除手写模型';

  @override
  String get downloadsDeleteHandwritingTitle => '删除手写模型';

  @override
  String get downloadsDeleteHandwritingBody => '删除手写识别模型？你之后可以重新下载。';

  @override
  String get downloadsHandwritingAttributionPrefix => '手写识别：';
}
