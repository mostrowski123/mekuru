import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('id'),
    Locale('ja'),
    Locale('ru'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  ];

  /// Application title.
  ///
  /// In en, this message translates to:
  /// **'Mekuru'**
  String get appTitle;

  /// Bottom navigation label for the library tab.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// Bottom navigation label for the dictionary tab.
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get navDictionary;

  /// Bottom navigation label for the vocabulary tab.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get navVocabulary;

  /// Bottom navigation label and title of the You tab: a hub with cards for Free books, Reading stats and Settings.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get navYou;

  /// Bottom navigation label for the optional Recently read tab. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get navRecent;

  /// Bottom navigation label for the optional Reading stats tab. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// Bottom navigation label for the optional Free books tab. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Free books'**
  String get navFreeBooks;

  /// Title of the Recently read tab: every book the user has opened, most recent first.
  ///
  /// In en, this message translates to:
  /// **'Recently read'**
  String get recentlyReadTitle;

  /// Shown on the Recently read tab before any book has been opened.
  ///
  /// In en, this message translates to:
  /// **'Books you open will appear here.'**
  String get recentlyReadEmpty;

  /// When a book on the Recently read tab was last opened, in whole days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Today} =1{Yesterday} other{{count} days ago}}'**
  String recentlyReadDaysAgo({required int count});

  /// Settings row that opens the screen for choosing and ordering the bottom navigation tabs.
  ///
  /// In en, this message translates to:
  /// **'Navigation bar'**
  String get settingsNavBarTitle;

  /// Hint at the top of the navigation bar settings screen.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder. Up to 5 tabs. Library is always shown. Hidden tabs open from Settings.'**
  String get navBarEditorHint;

  /// Note under the Library tab in the navigation bar settings: it cannot be hidden.
  ///
  /// In en, this message translates to:
  /// **'Always shown'**
  String get navBarLibraryNote;

  /// Note under the You tab's switch in the navigation bar settings: hiding both the You and Settings tabs puts a Settings button in the library's app bar.
  ///
  /// In en, this message translates to:
  /// **'With You and Settings both hidden, Settings is in Library\'s top bar.'**
  String get navBarYouNote;

  /// Settings section header above links to the pages whose bottom-bar tab is hidden (e.g. Vocabulary, Reading stats).
  ///
  /// In en, this message translates to:
  /// **'Hidden tabs'**
  String get settingsSectionHiddenTabs;

  /// Tooltip or button label for help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get commonHelp;

  /// Generic import label.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get commonImport;

  /// Action label to open imported content immediately.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get commonOpenNow;

  /// Generic cancel action.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Generic close action.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// Generic save action.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Generic delete action.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// Generic download action.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get commonDownload;

  /// Button label to open the dictionary screen.
  ///
  /// In en, this message translates to:
  /// **'Open Dictionary'**
  String get commonOpenDictionary;

  /// Action label to manage installed dictionaries.
  ///
  /// In en, this message translates to:
  /// **'Manage Dictionaries'**
  String get commonManageDictionaries;

  /// Action label to clear a list.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get commonClearAll;

  /// Action label to clear the search query.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get commonClearSearch;

  /// Generic back action.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// Generic retry action.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// Generic confirmation action.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// Generic label for finishing a flow.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// Generic undo action.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// Generic unlock action.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get commonUnlock;

  /// Action label to open the settings screen.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get commonOpenSettings;

  /// Action label to open the downloads screen.
  ///
  /// In en, this message translates to:
  /// **'Open Downloads'**
  String get commonOpenDownloads;

  /// Acknowledgement action label.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get commonGotIt;

  /// Tooltip of the info button beside a setting, which opens an explanation of what the setting does
  ///
  /// In en, this message translates to:
  /// **'What does this do?'**
  String get settingsInfoTooltip;

  /// Shown when the user tries to import a book, dictionary or font from a file on an Android device that has no system file picker (some e-readers).
  ///
  /// In en, this message translates to:
  /// **'This device has no file picker, so Mekuru can\'t open files from storage here.'**
  String get commonNoFilePicker;

  /// Shown when the user picks a file to import but the system file picker could not hand Mekuru a readable copy of it (seen with an e-reader's own picker).
  ///
  /// In en, this message translates to:
  /// **'Mekuru couldn\'t read the file you picked. Try picking it again, or from a different app or folder.'**
  String get commonPickedFileUnreadable;

  /// Warning banner when a note with the same first field already exists in the selected deck.
  ///
  /// In en, this message translates to:
  /// **'Already in “{deck}”'**
  String ankidroidAlreadyInDeck({required String deck});

  /// Progress label shown while importing multiple files at once.
  ///
  /// In en, this message translates to:
  /// **'Importing {current} of {total}…'**
  String libraryBatchImportProgress({required int current, required int total});

  /// Banner shown after several files were all imported at once.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {Imported {count} book} other {Imported {count} books}}'**
  String libraryImportedBooks({required int count});

  /// First line of the import error banner when some files of a batch failed. The failed files follow, one libraryImportFailedFile line each.
  ///
  /// In en, this message translates to:
  /// **'Imported {succeeded} of {total}.'**
  String libraryImportPartial({required int succeeded, required int total});

  /// Import error banner line for one file that failed: its file name, then why (one of the libraryImportReason strings).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t import {file}: {reason}'**
  String libraryImportFailedFile({
    required String file,
    required String reason,
  });

  /// Why an import failed: the PDF or archive needs a password.
  ///
  /// In en, this message translates to:
  /// **'This file is password-protected.'**
  String get libraryImportReasonPasswordProtected;

  /// Why an import failed: a solid RAR archive from RAR 4 or older, which the app cannot read.
  ///
  /// In en, this message translates to:
  /// **'This RAR file uses solid compression from an older version of RAR, which Mekuru can\'t open. Re-pack the pages as a CBZ (ZIP) file and import that.'**
  String get libraryImportReasonSolidRar;

  /// Why an import failed: the file is broken, or is not really an EPUB, manga archive (CBZ, CBR, ZIP, RAR), PDF or Mokuro file.
  ///
  /// In en, this message translates to:
  /// **'The file is damaged or not in the expected format.'**
  String get libraryImportReasonDamaged;

  /// Why an import failed: a manga file contained no page images.
  ///
  /// In en, this message translates to:
  /// **'No pages or images were found.'**
  String get libraryImportReasonNoPages;

  /// Why an import failed: the folder a Mokuro .html file loads its page images from is missing. It must sit beside the file and have the given name.
  ///
  /// In en, this message translates to:
  /// **'The page images weren\'t found. Put them in a folder named \"{folder}\" next to this file.'**
  String libraryImportReasonImagesMissing({required String folder});

  /// Why an import failed, on iOS only: files in the picked folder are still in iCloud and the system couldn't download them (no connection, say). 'Files' is Apple's Files app and 'Download Now' is the item its menu shows when you touch and hold a folder: use the names iOS shows in this language.
  ///
  /// In en, this message translates to:
  /// **'Some of its files are still in iCloud and couldn\'t be downloaded. In the Files app, touch and hold the folder and tap Download Now, then import again.'**
  String get libraryImportReasonInICloud;

  /// Why an import failed: Mekuru cannot import this type of file.
  ///
  /// In en, this message translates to:
  /// **'This file type isn\'t supported.'**
  String get libraryImportReasonUnsupported;

  /// Import failure reason for a Yomitan dictionary opened from another app; "Dictionary Manager" is dictionaryManagerTitle
  ///
  /// In en, this message translates to:
  /// **'This is a dictionary, not a book. Import it in the Dictionary Manager.'**
  String get libraryImportReasonDictionary;

  /// Import failure reason for a full backup opened from another app; "Backup & Restore" is settingsBackupRestoreTitle
  ///
  /// In en, this message translates to:
  /// **'This is a Mekuru backup, not a book. Restore it from Backup & Restore in Settings.'**
  String get libraryImportReasonBackup;

  /// Why an import failed: the file could not be opened or read.
  ///
  /// In en, this message translates to:
  /// **'The file couldn\'t be read.'**
  String get libraryImportReasonUnreadable;

  /// Why an import failed, when the cause is not one of the known ones.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get libraryImportReasonUnknown;

  /// Tooltip for the library sort button.
  ///
  /// In en, this message translates to:
  /// **'Sort: {label}'**
  String librarySortTooltip({required String label});

  /// Title shown when the library has no books.
  ///
  /// In en, this message translates to:
  /// **'Your library is ready for its first book'**
  String get libraryEmptyTitle;

  /// Description shown when the library has no books.
  ///
  /// In en, this message translates to:
  /// **'Import something to read, install a dictionary, and you will be ready to save words in a few minutes.'**
  String get libraryEmptySubtitle;

  /// Link button under the free-books tip that opens a website of free Japanese EPUBs.
  ///
  /// In en, this message translates to:
  /// **'Browse free books'**
  String get libraryFreeBooksLink;

  /// Button label to import an EPUB file.
  ///
  /// In en, this message translates to:
  /// **'Import EPUB'**
  String get libraryImportEpub;

  /// Button label to import manga content.
  ///
  /// In en, this message translates to:
  /// **'Import Manga'**
  String get libraryImportManga;

  /// Button label to open downloadable dictionaries.
  ///
  /// In en, this message translates to:
  /// **'Get Dictionaries'**
  String get libraryGetDictionaries;

  /// Label on the card that reopens the most recently read book.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get libraryContinueReading;

  /// Button label to restore a backup.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get libraryRestoreBackup;

  /// Title for the supported media help dialog.
  ///
  /// In en, this message translates to:
  /// **'Supported Media'**
  String get librarySupportedMediaTitle;

  /// Heading for EPUB help information.
  ///
  /// In en, this message translates to:
  /// **'EPUB Books'**
  String get libraryEpubBooksTitle;

  /// Description of supported EPUB imports.
  ///
  /// In en, this message translates to:
  /// **'Standard .epub files are supported. Tap the + button and select \"Import EPUB\" to add one from your device.'**
  String get libraryEpubBooksDescription;

  /// Heading for Mokuro import help.
  ///
  /// In en, this message translates to:
  /// **'Mokuro Manga'**
  String get libraryMokuroTitle;

  /// Description of Mokuro manga imports.
  ///
  /// In en, this message translates to:
  /// **'Import manga by selecting a folder, then choosing a .mokuro or .html file. The page images are loaded from a sibling folder with the same name.'**
  String get libraryMokuroDescription;

  /// Description of the Mokuro format.
  ///
  /// In en, this message translates to:
  /// **'The .mokuro file is generated by the mokuro tool, which runs OCR on manga pages to extract Japanese text.'**
  String get libraryMokuroFormatDescription;

  /// Button label to learn about Mokuro file creation.
  ///
  /// In en, this message translates to:
  /// **'Learn how to create .mokuro files'**
  String get libraryLearnHowToCreateMokuroFiles;

  /// Title for the library sort picker.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get librarySortBy;

  /// Sort label for imported date.
  ///
  /// In en, this message translates to:
  /// **'Date imported'**
  String get librarySortDateImported;

  /// Sort label for recently read books.
  ///
  /// In en, this message translates to:
  /// **'Recently read'**
  String get librarySortRecentlyRead;

  /// Sort label for alphabetical ordering.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get librarySortAlphabetical;

  /// Title for the import picker.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get libraryImportTitle;

  /// Subtitle describing EPUB import.
  ///
  /// In en, this message translates to:
  /// **'Import an EPUB file'**
  String get libraryImportEpubSubtitle;

  /// Dialog title warning that an EPUB selected for import is very large for this device's memory.
  ///
  /// In en, this message translates to:
  /// **'Large Book'**
  String get libraryLargeImportWarnTitle;

  /// Dialog body warning that a large EPUB may fail to open on a low-memory device.
  ///
  /// In en, this message translates to:
  /// **'The largest selected book is {sizeMb} MB. This device has limited memory, so very large books may fail to open in the reader. Import anyway?'**
  String libraryLargeImportWarnBody({required int sizeMb});

  /// Dialog button confirming import of a large EPUB despite the low-memory warning.
  ///
  /// In en, this message translates to:
  /// **'Import Anyway'**
  String get libraryLargeImportWarnAction;

  /// Snackbar when the system file picker cannot copy a picked book because its file name is too long.
  ///
  /// In en, this message translates to:
  /// **'A file name is too long to open. Rename the file to something shorter and try again.'**
  String get libraryFileNameTooLong;

  /// Subtitle describing manga import.
  ///
  /// In en, this message translates to:
  /// **'Choose a manga archive or Mokuro folder'**
  String get libraryImportMangaSubtitle;

  /// Import menu row that imports PDF files.
  ///
  /// In en, this message translates to:
  /// **'Import PDF'**
  String get libraryImportPdf;

  /// Subtitle of the PDF import row.
  ///
  /// In en, this message translates to:
  /// **'Import a PDF file'**
  String get libraryImportPdfSubtitle;

  /// Title of the dialog shown after importing a PDF with no readable Japanese text on most pages (pictures of pages, or a broken text layer).
  ///
  /// In en, this message translates to:
  /// **'This PDF looks like a scan'**
  String get pdfScannedTitle;

  /// Body of the scanned-PDF dialog. Explains the difference between text PDFs and scanned PDFs to users who may not know it. Buttons: OK and Run OCR.
  ///
  /// In en, this message translates to:
  /// **'Mekuru can\'t find text to read in \"{title}\": its pages are pictures, as in a scan, so its words can\'t be tapped yet. You can still read it page by page.\n\nPDFs made from text, like most ebooks, work right away. For scans, OCR (a Pro feature) can recognize the text and make words tappable.'**
  String pdfScannedBody({required String title});

  /// Import sheet row that opens a configured Komga/Kavita server for browsing and downloading.
  ///
  /// In en, this message translates to:
  /// **'Download from {serverName}'**
  String libraryImportFromServer({required String serverName});

  /// Title for the manga import type picker.
  ///
  /// In en, this message translates to:
  /// **'Import Manga'**
  String get libraryImportMangaTitle;

  /// Description for the manga import type picker.
  ///
  /// In en, this message translates to:
  /// **'Choose whether you want to import a manga archive (CBZ, CBR, ZIP or RAR) or a Mokuro-exported folder.'**
  String get libraryImportMangaDescription;

  /// Title for the Mokuro folder import option.
  ///
  /// In en, this message translates to:
  /// **'Mokuro folder'**
  String get libraryImportMokuroFolder;

  /// Subtitle for the Mokuro folder import option.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder with .mokuro or .html files and their images folders or archives. Subfolders are searched too.'**
  String get libraryImportMokuroFolderSubtitle;

  /// Button label to learn what Mokuro is.
  ///
  /// In en, this message translates to:
  /// **'What is Mokuro?'**
  String get libraryWhatIsMokuro;

  /// Title for the manga archive (CBZ, CBR, ZIP, RAR) import option.
  ///
  /// In en, this message translates to:
  /// **'Manga archive'**
  String get libraryImportCbzArchive;

  /// Subtitle for the manga archive import option.
  ///
  /// In en, this message translates to:
  /// **'Import a .cbz, .cbr, .zip or .rar file of manga pages'**
  String get libraryImportCbzArchiveSubtitle;

  /// Snackbar shown after importing manga without OCR data.
  ///
  /// In en, this message translates to:
  /// **'Imported without OCR. To get text overlays, import external OCR output (e.g. .mokuro).'**
  String get libraryImportedWithoutOcrMessage;

  /// Snackbar shown when the Mokuro project link cannot be opened.
  ///
  /// In en, this message translates to:
  /// **'Could not open the Mokuro project page.'**
  String get libraryCouldNotOpenMokuroProjectPage;

  /// Error shown when no supported manga manifest file is found.
  ///
  /// In en, this message translates to:
  /// **'No .mokuro or .html files found in the selected folder or its subfolders.'**
  String get libraryNoMangaManifestFound;

  /// Fallback label for a selected folder.
  ///
  /// In en, this message translates to:
  /// **'Selected folder'**
  String get librarySelectedFolder;

  /// Subtitle showing how many manga manifest files were found.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} manga file found} other {{count} manga files found}}'**
  String libraryMangaFilesFound({required int count});

  /// Placeholder text for the dictionary search field.
  ///
  /// In en, this message translates to:
  /// **'Search in kanji, kana, or romaji...'**
  String get dictionarySearchHint;

  /// Title shown when no dictionaries have been imported.
  ///
  /// In en, this message translates to:
  /// **'No dictionaries imported'**
  String get dictionaryNoDictionariesTitle;

  /// Description shown when no dictionaries have been imported.
  ///
  /// In en, this message translates to:
  /// **'Install the starter pack or import your own Yomitan dictionaries to start searching.'**
  String get dictionaryNoDictionariesSubtitle;

  /// Button label for the recommended dictionary starter pack.
  ///
  /// In en, this message translates to:
  /// **'Recommended starter pack'**
  String get dictionaryRecommendedStarterPack;

  /// Title shown when all dictionaries are disabled.
  ///
  /// In en, this message translates to:
  /// **'Your dictionaries are turned off'**
  String get dictionaryNoEnabledTitle;

  /// Description shown when all dictionaries are disabled.
  ///
  /// In en, this message translates to:
  /// **'Enable at least one dictionary to make lookups work, or install the recommended starter pack.'**
  String get dictionaryNoEnabledSubtitle;

  /// Button label to enable dictionaries.
  ///
  /// In en, this message translates to:
  /// **'Enable dictionaries'**
  String get dictionaryEnableDictionaries;

  /// Button label for the starter pack.
  ///
  /// In en, this message translates to:
  /// **'Starter pack'**
  String get dictionaryStarterPack;

  /// Message shown when a dictionary search returns no matches.
  ///
  /// In en, this message translates to:
  /// **'No results found.'**
  String get dictionaryNoResultsFound;

  /// Title shown in the empty dictionary search state.
  ///
  /// In en, this message translates to:
  /// **'Search for a word'**
  String get dictionarySearchForAWord;

  /// Description shown in the empty dictionary search state.
  ///
  /// In en, this message translates to:
  /// **'Type in kanji, hiragana, katakana, or romaji'**
  String get dictionarySearchForAWordSubtitle;

  /// Heading for recent dictionary searches.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get dictionaryRecent;

  /// Snackbar shown after saving a word to vocabulary.
  ///
  /// In en, this message translates to:
  /// **'Saved \"{expression}\"'**
  String dictionarySavedWord({required String expression});

  /// Snackbar shown when a word is already saved in vocabulary.
  ///
  /// In en, this message translates to:
  /// **'Word already exists in vocab list'**
  String get dictionaryWordAlreadyExistsInVocab;

  /// Snackbar shown after copying a word.
  ///
  /// In en, this message translates to:
  /// **'Copied \"{expression}\"'**
  String dictionaryCopiedWord({required String expression});

  /// Snackbar shown when a word already exists in Anki.
  ///
  /// In en, this message translates to:
  /// **'Word already exists in default deck'**
  String get dictionaryWordAlreadyExistsInAnki;

  /// Snackbar shown after adding a word to Anki.
  ///
  /// In en, this message translates to:
  /// **'Added \"{expression}\" to Anki'**
  String dictionaryAddedToAnki({required String expression});

  /// Snackbar shown on iOS after a word was handed to the AnkiMobile app. AnkiMobile does not report whether it added the card (it can refuse it, e.g. a duplicate), so this says sent, not added.
  ///
  /// In en, this message translates to:
  /// **'Sent \"{expression}\" to AnkiMobile'**
  String dictionarySentToAnkiMobile({required String expression});

  /// Tooltip for copying a dictionary expression.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get dictionaryCopyTooltip;

  /// Tooltip shown when the word already exists in Anki.
  ///
  /// In en, this message translates to:
  /// **'Already in default Anki deck. Long press to add anyway'**
  String get dictionaryAlreadyInAnkiTooltip;

  /// Tooltip shown while checking for an existing Anki note.
  ///
  /// In en, this message translates to:
  /// **'Checking default Anki deck'**
  String get dictionaryCheckingAnkiTooltip;

  /// Tooltip for sending a word to AnkiDroid.
  ///
  /// In en, this message translates to:
  /// **'Send to {app}'**
  String dictionarySendToAnkiTooltip({required String app});

  /// Tooltip shown when a word is already saved to vocabulary.
  ///
  /// In en, this message translates to:
  /// **'Already in vocab list'**
  String get dictionaryAlreadyInVocabTooltip;

  /// Tooltip for saving a word to vocabulary.
  ///
  /// In en, this message translates to:
  /// **'Save to Vocabulary'**
  String get dictionarySaveToVocabularyTooltip;

  /// Badge label for very common words.
  ///
  /// In en, this message translates to:
  /// **'Very Common'**
  String get dictionaryVeryCommon;

  /// Badge label for common words (frequency rank 5,001 to 15,000).
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get dictionaryCommon;

  /// Badge label for uncommon words (frequency rank 15,001 to 30,000).
  ///
  /// In en, this message translates to:
  /// **'Uncommon'**
  String get dictionaryUncommon;

  /// Badge label for rare words (frequency rank above 30,000). Not shown for words with no frequency data.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get dictionaryRare;

  /// Label for onyomi readings.
  ///
  /// In en, this message translates to:
  /// **'Onyomi: '**
  String get dictionaryOnyomiLabel;

  /// Label for kunyomi readings.
  ///
  /// In en, this message translates to:
  /// **'Kunyomi: '**
  String get dictionaryKunyomiLabel;

  /// Label showing how many strokes are in the current kanji stroke order diagram.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} stroke} other {{count} strokes}}'**
  String dictionaryKanjiStrokeCount({required int count});

  /// Tooltip for replaying the kanji stroke order animation.
  ///
  /// In en, this message translates to:
  /// **'Animate stroke order'**
  String get dictionaryAnimateStrokeOrderTooltip;

  /// Placeholder text for searching saved vocabulary.
  ///
  /// In en, this message translates to:
  /// **'Search saved words'**
  String get vocabularySearchSavedWordsHint;

  /// Tooltip for exporting vocabulary as CSV.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get vocabularyExportCsvTooltip;

  /// Title shown when there are no saved vocabulary entries.
  ///
  /// In en, this message translates to:
  /// **'No saved words yet'**
  String get vocabularyEmptyTitle;

  /// Description shown when there are no saved vocabulary entries.
  ///
  /// In en, this message translates to:
  /// **'Save words from dictionary searches or while reading, and they will show up here with context.'**
  String get vocabularyEmptySubtitle;

  /// Title shown when no saved vocabulary matches the search query.
  ///
  /// In en, this message translates to:
  /// **'No matches for \"{query}\"'**
  String vocabularyNoMatches({required String query});

  /// Description shown when no vocabulary items match the search query.
  ///
  /// In en, this message translates to:
  /// **'Try the expression, reading, or part of a definition.'**
  String get vocabularyNoMatchesSubtitle;

  /// App bar title showing how many vocabulary items are selected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String vocabularySelectedCount({required int count});

  /// Tooltip for deselecting all vocabulary items.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get vocabularyDeselectAllTooltip;

  /// Tooltip for selecting all vocabulary items.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get vocabularySelectAllTooltip;

  /// Tooltip for exporting selected vocabulary items.
  ///
  /// In en, this message translates to:
  /// **'Export selected'**
  String get vocabularyExportSelectedTooltip;

  /// Snackbar shown after the selected vocabulary words were saved as a CSV file.
  ///
  /// In en, this message translates to:
  /// **'CSV exported'**
  String get vocabularyCsvExported;

  /// Fallback text when a saved word has no definition.
  ///
  /// In en, this message translates to:
  /// **'No definition'**
  String get vocabularyNoDefinition;

  /// Label for the saved sentence context.
  ///
  /// In en, this message translates to:
  /// **'Context:'**
  String get vocabularyContextLabel;

  /// Date label shown for a saved vocabulary entry.
  ///
  /// In en, this message translates to:
  /// **'Added: {date}'**
  String vocabularyAddedOn({required String date});

  /// Vocabulary tab: the list of words the user saved
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get vocabularyTabSaved;

  /// Vocabulary tab: the list of words the user looked up while reading
  ///
  /// In en, this message translates to:
  /// **'Looked up'**
  String get vocabularyTabLookedUp;

  /// Hint of the search field above the looked-up words
  ///
  /// In en, this message translates to:
  /// **'Search looked-up words'**
  String get vocabularySearchLookedUpHint;

  /// Under a looked-up word: how often it was looked up, before a middle dot and the date
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {Looked up once} other {Looked up {count} times}}'**
  String vocabularyLookedUpTimes({required int count});

  /// Sort option of the looked-up words, next to Recent
  ///
  /// In en, this message translates to:
  /// **'Most looked up'**
  String get vocabularySortMostLookedUp;

  /// Title of the empty list of looked-up words
  ///
  /// In en, this message translates to:
  /// **'No lookups yet'**
  String get vocabularyHistoryEmptyTitle;

  /// Under vocabularyHistoryEmptyTitle
  ///
  /// In en, this message translates to:
  /// **'Words you tap while reading are listed here, so you can find them again and save the ones you want to learn.'**
  String get vocabularyHistoryEmptySubtitle;

  /// Button and dialog title: remove every looked-up word from the list
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get vocabularyClearHistory;

  /// Dialog text for vocabularyClearHistory
  ///
  /// In en, this message translates to:
  /// **'This removes every looked-up word from the list. Your saved words stay.'**
  String get vocabularyClearHistoryBody;

  /// Snackbar shown after deleting a vocabulary entry.
  ///
  /// In en, this message translates to:
  /// **'Deleted \"{expression}\"'**
  String vocabularyDeletedWord({required String expression});

  /// Progress label for OCR pages completed.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total} pages'**
  String ocrPagesProgress({required int completed, required int total});

  /// ETA label for OCR progress under one minute.
  ///
  /// In en, this message translates to:
  /// **'~{seconds}s remaining'**
  String ocrEtaSecondsRemaining({required int seconds});

  /// ETA label for OCR progress in minutes.
  ///
  /// In en, this message translates to:
  /// **'~{minutes} min remaining'**
  String ocrEtaMinutesRemaining({required int minutes});

  /// ETA label for OCR progress in hours and minutes.
  ///
  /// In en, this message translates to:
  /// **'~{hours}h {minutes}m remaining'**
  String ocrEtaHoursMinutesRemaining({
    required int hours,
    required int minutes,
  });

  /// Title shown when OCR work is paused.
  ///
  /// In en, this message translates to:
  /// **'OCR Paused'**
  String get ocrPaused;

  /// Title shown when OCR work is complete.
  ///
  /// In en, this message translates to:
  /// **'OCR Complete'**
  String get ocrComplete;

  /// Title shown when OCR work fails.
  ///
  /// In en, this message translates to:
  /// **'OCR Failed'**
  String get ocrFailed;

  /// Prompt shown when OCR errors have details.
  ///
  /// In en, this message translates to:
  /// **'Tap for details'**
  String get ocrTapForDetails;

  /// Dialog title shown when OCR requires a custom server.
  ///
  /// In en, this message translates to:
  /// **'Custom OCR Server Required'**
  String get ocrCustomServerRequiredTitle;

  /// Dialog body shown when OCR requires a custom server.
  ///
  /// In en, this message translates to:
  /// **'Remote manga OCR now uses your own server. Open Settings and add a custom OCR server URL plus the matching shared key.'**
  String get ocrCustomServerRequiredBody;

  /// Dialog title shown when a custom OCR server key is missing.
  ///
  /// In en, this message translates to:
  /// **'Custom Server Setup Required'**
  String get ocrCustomServerKeyRequiredTitle;

  /// Dialog body shown when a custom OCR server key is missing.
  ///
  /// In en, this message translates to:
  /// **'Custom OCR servers require a shared key. Open Custom OCR Server settings and enter the same AUTH_API_KEY value configured on your server.'**
  String get ocrCustomServerKeyRequiredBody;

  /// Title for the Pro upgrade screen.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get proTitle;

  /// Snackbar shown after a purchase confirmation is received.
  ///
  /// In en, this message translates to:
  /// **'Your purchase has been confirmed!'**
  String get proPurchaseConfirmed;

  /// Heading for the Pro purchase card.
  ///
  /// In en, this message translates to:
  /// **'Unlock Pro once'**
  String get proUnlockOnceTitle;

  /// Chip label when Pro is unlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get proStatusUnlocked;

  /// Chip label when Pro is locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get proStatusLocked;

  /// Description of the Pro purchase.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase for reader power features.'**
  String get proUnlockDescription;

  /// Button label to restore a Pro purchase.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchase'**
  String get proRestorePurchase;

  /// Title of the auto-crop Pro feature.
  ///
  /// In en, this message translates to:
  /// **'Auto-Crop'**
  String get proFeatureAutoCropTitle;

  /// Description of the auto-crop Pro feature.
  ///
  /// In en, this message translates to:
  /// **'Trim empty manga page margins after a one-time setup per book.'**
  String get proFeatureAutoCropDescription;

  /// Title of the book highlights Pro feature.
  ///
  /// In en, this message translates to:
  /// **'Book Highlights'**
  String get proFeatureHighlightsTitle;

  /// Description of the book highlights Pro feature.
  ///
  /// In en, this message translates to:
  /// **'Save and review highlighted passages while reading EPUB books.'**
  String get proFeatureHighlightsDescription;

  /// Title of the on-device manga OCR Pro feature.
  ///
  /// In en, this message translates to:
  /// **'On-device OCR'**
  String get proFeatureLocalOcrTitle;

  /// Description of the on-device manga OCR Pro feature; warns that recognition is CPU-heavy and points at the speed test.
  ///
  /// In en, this message translates to:
  /// **'Recognize manga text offline, on your phone, with kha-white\'s manga-ocr model and Comic Text Detector. This is heavy work: speed varies a lot from phone to phone, and it drains the battery. Test your device before you buy.'**
  String get proFeatureLocalOcrDescription;

  /// Pro feature card for on-device OCR on iOS (Apple Vision)
  ///
  /// In en, this message translates to:
  /// **'Recognize manga text offline, on your device, with Apple\'s text recognition. Scans keep going after you leave Mekuru and pause if iOS stops them.'**
  String get proFeatureLocalOcrDescriptionIos;

  /// Title of the custom OCR server Pro feature.
  ///
  /// In en, this message translates to:
  /// **'Custom OCR Server'**
  String get proFeatureCustomOcrTitle;

  /// Description of the custom OCR server Pro feature.
  ///
  /// In en, this message translates to:
  /// **'Run remote manga OCR with your own server and shared key.'**
  String get proFeatureCustomOcrDescription;

  /// Button label linking to the OCR server repository.
  ///
  /// In en, this message translates to:
  /// **'Server Repo'**
  String get proServerRepo;

  /// Headline of the banner shown when Pro is already owned.
  ///
  /// In en, this message translates to:
  /// **'You have Mekuru Pro'**
  String get proActiveTitle;

  /// Supporting line of the banner shown when Pro is already owned.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is active on this device. All Pro features are unlocked.'**
  String get proActiveSubtitle;

  /// Button label to unlock Pro.
  ///
  /// In en, this message translates to:
  /// **'Unlock Pro'**
  String get proUnlock;

  /// Button label to unlock Pro with the price included.
  ///
  /// In en, this message translates to:
  /// **'Unlock Pro {price}'**
  String proUnlockWithPrice({required String price});

  /// Title for the downloads screen.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloadsTitle;

  /// Heading for the recommended dictionary starter pack.
  ///
  /// In en, this message translates to:
  /// **'Recommended starter pack'**
  String get downloadsRecommendedStarterPackTitle;

  /// Description for the recommended starter pack.
  ///
  /// In en, this message translates to:
  /// **'Install Jitendex and word frequency data together for the fastest setup.'**
  String get downloadsRecommendedStarterPackSubtitle;

  /// Starter pack row label for JMdict English, shown instead of Jitendex when JMdict English is the installed dictionary.
  ///
  /// In en, this message translates to:
  /// **'JMdict English'**
  String get downloadsStarterPackJmdict;

  /// Starter pack row label for word frequency data.
  ///
  /// In en, this message translates to:
  /// **'Word Frequency'**
  String get downloadsStarterPackWordFrequency;

  /// Body of the mobile-data prompt before the dictionary starter pack downloads.
  ///
  /// In en, this message translates to:
  /// **'The dictionaries are about {size}. You\'re on mobile data or a hotspot, so downloading them may use your data plan.'**
  String downloadsStarterPackMobileDataBody({required String size});

  /// Button label to install the starter pack.
  ///
  /// In en, this message translates to:
  /// **'Install Starter Pack'**
  String get downloadsInstallStarterPack;

  /// Section header for downloadable dictionaries.
  ///
  /// In en, this message translates to:
  /// **'Dictionaries'**
  String get downloadsSectionDictionaries;

  /// Section header for downloadable assets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get downloadsSectionAssets;

  /// Progress message shown while downloading data.
  ///
  /// In en, this message translates to:
  /// **'Downloading... {percent}%'**
  String downloadsDownloadingPercent({required int percent});

  /// Progress message shown while importing downloaded data.
  ///
  /// In en, this message translates to:
  /// **'Importing...'**
  String get downloadsImporting;

  /// Progress message shown while extracting downloaded files.
  ///
  /// In en, this message translates to:
  /// **'Extracting files...'**
  String get downloadsExtractingFiles;

  /// Attribution text for JPDB frequency data.
  ///
  /// In en, this message translates to:
  /// **'Word frequency data from JPDB (jpdb.io), distributed by Kuuuube.'**
  String get downloadsJpdbAttribution;

  /// Joins the items of a short inline list, such as tab names. Keep the trailing space where the language uses one.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get commonListSeparator;

  /// Follows the linked name KANJIDIC or JMdict in the download attribution.
  ///
  /// In en, this message translates to:
  /// **' by the Electronic Dictionary Research and Development Group (EDRDG), licensed under CC BY-SA 4.0.'**
  String get downloadsEdrdgAttributionSuffix;

  /// Precedes the linked name KanjiVG in the download attribution.
  ///
  /// In en, this message translates to:
  /// **'Kanji stroke order data by '**
  String get downloadsKanjiVgAttributionPrefix;

  /// Follows the linked name KanjiVG in the download attribution.
  ///
  /// In en, this message translates to:
  /// **' (Ulrich Apel), licensed under CC BY-SA 3.0.'**
  String get downloadsKanjiVgAttributionSuffix;

  /// Precedes the linked name UniDic in the enhanced furigana attribution.
  ///
  /// In en, this message translates to:
  /// **'Powered by '**
  String get downloadsUniDicAttributionPrefix;

  /// Follows the linked name UniDic in the enhanced furigana attribution.
  ///
  /// In en, this message translates to:
  /// **' (NINJAL), distributed under the BSD/GPL/LGPL triple license.'**
  String get downloadsUniDicAttributionSuffix;

  /// Title for the KanjiVG download tile.
  ///
  /// In en, this message translates to:
  /// **'Kanji Stroke Order'**
  String get downloadsKanjiStrokeOrderTitle;

  /// Subtitle shown when KanjiVG data has been downloaded.
  ///
  /// In en, this message translates to:
  /// **'{count} stroke order files downloaded'**
  String downloadsKanjiStrokeOrderDownloaded({required int count});

  /// Subtitle shown before KanjiVG data is downloaded.
  ///
  /// In en, this message translates to:
  /// **'Download kanji stroke order data from KanjiVG'**
  String get downloadsKanjiStrokeOrderDescription;

  /// Body of the dialog asking before the KanjiVG stroke order data downloads over mobile data. size looks like '22 MB'.
  ///
  /// In en, this message translates to:
  /// **'The stroke order data is about {size}. You\'re on mobile data or a hotspot, so downloading it may use your data plan.'**
  String downloadsKanjiStrokeOrderMobileDataBody({required String size});

  /// Tooltip for deleting KanjiVG data.
  ///
  /// In en, this message translates to:
  /// **'Delete kanji data'**
  String get downloadsDeleteKanjiDataTooltip;

  /// Dialog title for deleting KanjiVG data.
  ///
  /// In en, this message translates to:
  /// **'Delete Kanji Data'**
  String get downloadsDeleteKanjiDataTitle;

  /// Dialog body for deleting KanjiVG data.
  ///
  /// In en, this message translates to:
  /// **'Delete all downloaded kanji stroke order files? You can re-download them later.'**
  String get downloadsDeleteKanjiDataBody;

  /// Subtitle shown when word frequency data has been downloaded.
  ///
  /// In en, this message translates to:
  /// **'Frequency data downloaded'**
  String get downloadsWordFrequencyDownloaded;

  /// Subtitle shown before word frequency data is downloaded.
  ///
  /// In en, this message translates to:
  /// **'Download word frequency data for search ranking'**
  String get downloadsWordFrequencyDescription;

  /// Tooltip for deleting word frequency data.
  ///
  /// In en, this message translates to:
  /// **'Delete frequency data'**
  String get downloadsDeleteFrequencyDataTooltip;

  /// Dialog title for deleting word frequency data.
  ///
  /// In en, this message translates to:
  /// **'Delete Frequency Data'**
  String get downloadsDeleteFrequencyDataTitle;

  /// Dialog body for deleting word frequency data.
  ///
  /// In en, this message translates to:
  /// **'Delete word frequency data? Search results will no longer be ranked by frequency. You can re-download it later.'**
  String get downloadsDeleteFrequencyDataBody;

  /// Subtitle shown when JMdict has been downloaded.
  ///
  /// In en, this message translates to:
  /// **'Japanese-English dictionary downloaded'**
  String get downloadsJmdictDownloaded;

  /// Subtitle shown before JMdict has been downloaded.
  ///
  /// In en, this message translates to:
  /// **'Download Japanese-English dictionary'**
  String get downloadsJmdictDescription;

  /// Tooltip for deleting JMdict data.
  ///
  /// In en, this message translates to:
  /// **'Delete JMdict'**
  String get downloadsDeleteJmdictTooltip;

  /// Title for the JMdict variant picker.
  ///
  /// In en, this message translates to:
  /// **'Choose JMdict variant'**
  String get downloadsChooseJmdictVariant;

  /// Subtitle for the standard JMdict variant.
  ///
  /// In en, this message translates to:
  /// **'Standard dictionary (~15 MB)'**
  String get downloadsJmdictStandardSubtitle;

  /// Title for the JMdict variant with example sentences.
  ///
  /// In en, this message translates to:
  /// **'JMdict English with Examples'**
  String get downloadsJmdictExamplesTitle;

  /// Subtitle for the JMdict variant with example sentences.
  ///
  /// In en, this message translates to:
  /// **'Includes example sentences (~18 MB)'**
  String get downloadsJmdictExamplesSubtitle;

  /// Dialog title for deleting JMdict data.
  ///
  /// In en, this message translates to:
  /// **'Delete JMdict'**
  String get downloadsDeleteJmdictTitle;

  /// Dialog body for deleting JMdict data.
  ///
  /// In en, this message translates to:
  /// **'Delete JMdict and all its entries? You can re-download it later.'**
  String get downloadsDeleteJmdictBody;

  /// Subtitle shown when KANJIDIC has been downloaded.
  ///
  /// In en, this message translates to:
  /// **'Kanji dictionary downloaded'**
  String get downloadsKanjidicDownloaded;

  /// Subtitle shown before KANJIDIC has been downloaded.
  ///
  /// In en, this message translates to:
  /// **'Download kanji dictionary'**
  String get downloadsKanjidicDescription;

  /// Tooltip for deleting KANJIDIC data.
  ///
  /// In en, this message translates to:
  /// **'Delete KANJIDIC'**
  String get downloadsDeleteKanjidicTooltip;

  /// Dialog title for deleting KANJIDIC data.
  ///
  /// In en, this message translates to:
  /// **'Delete KANJIDIC'**
  String get downloadsDeleteKanjidicTitle;

  /// Dialog body for deleting KANJIDIC data.
  ///
  /// In en, this message translates to:
  /// **'Delete KANJIDIC and all its entries? You can re-download it later.'**
  String get downloadsDeleteKanjidicBody;

  /// Title for the optional UniDic-lite enhanced furigana dictionary download tile.
  ///
  /// In en, this message translates to:
  /// **'Enhanced Furigana Dictionary'**
  String get downloadsEnhancedFuriganaTitle;

  /// Subtitle shown when the enhanced furigana dictionary is installed.
  ///
  /// In en, this message translates to:
  /// **'Active. Restart the app if changes do not appear.'**
  String get downloadsEnhancedFuriganaInstalled;

  /// Title of the toggle that enables or disables the installed enhanced furigana dictionary.
  ///
  /// In en, this message translates to:
  /// **'Use enhanced dictionary'**
  String get downloadsEnhancedFuriganaUseTitle;

  /// Help text under the enhanced furigana dictionary enable/disable toggle.
  ///
  /// In en, this message translates to:
  /// **'This only affects reading accuracy — it does not show or hide furigana. Turn it off if tapping words stops working; the download is kept and you can re-enable it anytime. Restart the app to apply.'**
  String get downloadsEnhancedFuriganaUseSubtitle;

  /// Subtitle shown before the enhanced furigana dictionary is downloaded.
  ///
  /// In en, this message translates to:
  /// **'Improves reading accuracy for generated furigana and word lookups (~10,000 additional words). It does not turn furigana on or off. 45 MB download, 250 MB on disk.'**
  String get downloadsEnhancedFuriganaDescription;

  /// Tooltip for removing the enhanced furigana dictionary.
  ///
  /// In en, this message translates to:
  /// **'Remove enhanced dictionary'**
  String get downloadsEnhancedFuriganaRemoveTooltip;

  /// Progress message while downloading the enhanced furigana dictionary.
  ///
  /// In en, this message translates to:
  /// **'Downloading enhanced dictionary... {percent}%'**
  String downloadsEnhancedFuriganaDownloadingPercent({required int percent});

  /// Progress message shown while extracting the enhanced furigana dictionary.
  ///
  /// In en, this message translates to:
  /// **'Extracting...'**
  String get downloadsEnhancedFuriganaExtracting;

  /// Dialog title confirming removal of the enhanced furigana dictionary.
  ///
  /// In en, this message translates to:
  /// **'Remove enhanced dictionary?'**
  String get downloadsEnhancedFuriganaConfirmRemoveTitle;

  /// Dialog body confirming removal of the enhanced furigana dictionary.
  ///
  /// In en, this message translates to:
  /// **'This frees ~250 MB of storage. On next launch the app will fall back to the bundled dictionary. You can re-download later from this screen.'**
  String get downloadsEnhancedFuriganaConfirmRemoveBody;

  /// Generic clear action.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// Screen-reader label of the eye button that reveals a hidden API key or token.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get commonShow;

  /// Screen-reader label of the eye button that hides a revealed API key or token again.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get commonHide;

  /// Generic submit action.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get commonSubmit;

  /// Generic loading label.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// Generic error label.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get commonError;

  /// Generic restore action.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get commonRestore;

  /// Title for the settings screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings section header for general preferences.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsSectionGeneral;

  /// Title for the app language setting.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get settingsAppLanguageTitle;

  /// Subtitle shown when the app language follows the system language.
  ///
  /// In en, this message translates to:
  /// **'System default ({language})'**
  String settingsAppLanguageSystemValue({required String language});

  /// Language option label for English.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsAppLanguageEnglish;

  /// Language option label for Spanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get settingsAppLanguageSpanish;

  /// Language option label for Indonesian.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get settingsAppLanguageIndonesian;

  /// Language option label for Japanese.
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get settingsAppLanguageJapanese;

  /// Language option label for Russian.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get settingsAppLanguageRussian;

  /// Language option label for Simplified Chinese.
  ///
  /// In en, this message translates to:
  /// **'简体中文'**
  String get settingsAppLanguageSimplifiedChinese;

  /// Settings section header for appearance preferences.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsSectionAppearance;

  /// Settings section header for dictionary settings.
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get settingsSectionDictionary;

  /// Settings section header for vocabulary export settings.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary & Export'**
  String get settingsSectionVocabularyExport;

  /// Settings section header for self-hosted server sync.
  ///
  /// In en, this message translates to:
  /// **'Server sync'**
  String get settingsSectionServerSync;

  /// Settings entry for managing Komga/Kavita server connections.
  ///
  /// In en, this message translates to:
  /// **'Book servers'**
  String get settingsServerSyncTitle;

  /// Subtitle for the book servers settings entry.
  ///
  /// In en, this message translates to:
  /// **'Browse and sync with Komga or Kavita'**
  String get settingsServerSyncSubtitle;

  /// Settings section header for Pro settings.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get settingsSectionPro;

  /// Settings section header for downloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get settingsSectionDownloads;

  /// Settings section header for backup settings.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get settingsSectionBackupRestore;

  /// Settings section header for about and feedback links.
  ///
  /// In en, this message translates to:
  /// **'About & Feedback'**
  String get settingsSectionAboutFeedback;

  /// Title for the startup screen setting.
  ///
  /// In en, this message translates to:
  /// **'Startup Screen'**
  String get settingsStartupScreenTitle;

  /// Label for the last-read-book startup screen option.
  ///
  /// In en, this message translates to:
  /// **'Last Read Book'**
  String get settingsStartupScreenLastRead;

  /// Title for the app theme setting.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeTitle;

  /// Label for the light theme option.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// Label for the dark theme option.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// Label for the system theme option.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsThemeSystemDefault;

  /// Title for the color theme setting.
  ///
  /// In en, this message translates to:
  /// **'Color Theme'**
  String get settingsColorThemeTitle;

  /// Settings › Appearance: title of the switch that makes dark backgrounds pure black (#000000) for AMOLED screens.
  ///
  /// In en, this message translates to:
  /// **'Pure black dark theme'**
  String get settingsPureBlackTitle;

  /// Subtitle of the pure black switch (settingsPureBlackTitle): who it is for and what turns black. "The reader's dark pages" is the EPUB reader's Dark color mode.
  ///
  /// In en, this message translates to:
  /// **'For AMOLED screens: black backgrounds in dark mode and on the reader\'s dark pages'**
  String get settingsPureBlackSubtitle;

  /// Settings › Appearance: title of the option that sets how many columns of book covers the Library grid shows. The choices are Auto and the numbers 2 to 6.
  ///
  /// In en, this message translates to:
  /// **'Library columns'**
  String get settingsLibraryColumnsTitle;

  /// Choice for the Library columns setting (settingsLibraryColumnsTitle): Mekuru picks the number of columns from the screen width.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get settingsLibraryColumnsAuto;

  /// Color theme label for Mekuru Red.
  ///
  /// In en, this message translates to:
  /// **'Mekuru Red'**
  String get settingsColorThemeMekuruRed;

  /// Color theme label for Indigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get settingsColorThemeIndigo;

  /// Color theme label for Teal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get settingsColorThemeTeal;

  /// Color theme label for Deep Purple.
  ///
  /// In en, this message translates to:
  /// **'Deep Purple'**
  String get settingsColorThemeDeepPurple;

  /// Color theme label for Blue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get settingsColorThemeBlue;

  /// Color theme label for Green.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get settingsColorThemeGreen;

  /// Color theme label for Orange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get settingsColorThemeOrange;

  /// Color theme label for Pink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get settingsColorThemePink;

  /// Color theme label for Blue Grey.
  ///
  /// In en, this message translates to:
  /// **'Blue Grey'**
  String get settingsColorThemeBlueGrey;

  /// Title for the reader font size setting.
  ///
  /// In en, this message translates to:
  /// **'Font Size'**
  String get settingsFontSizeTitle;

  /// Value label showing a size in points.
  ///
  /// In en, this message translates to:
  /// **'{points} pt'**
  String settingsPointsValue({required int points});

  /// Title for the reader color mode setting.
  ///
  /// In en, this message translates to:
  /// **'Color Mode'**
  String get settingsColorModeTitle;

  /// Label for the normal reader color mode.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get settingsColorModeNormal;

  /// Label for the sepia reader color mode.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get settingsColorModeSepia;

  /// Label for the dark reader color mode.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsColorModeDark;

  /// Title for the EPUB reader font (typeface) setting.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get settingsFontFamilyTitle;

  /// Font option: keep the fonts the EPUB itself specifies.
  ///
  /// In en, this message translates to:
  /// **'Book default'**
  String get settingsFontFamilyBook;

  /// Font option: Japanese Mincho (serif) typeface.
  ///
  /// In en, this message translates to:
  /// **'Mincho'**
  String get settingsFontFamilyMincho;

  /// Font option: Japanese Gothic (sans-serif) typeface.
  ///
  /// In en, this message translates to:
  /// **'Gothic'**
  String get settingsFontFamilyGothic;

  /// Last row of the font picker: opens the file picker to add a font file.
  ///
  /// In en, this message translates to:
  /// **'Add font…'**
  String get settingsFontAdd;

  /// Snackbar when the picked file is not a TTF, OTF, WOFF or WOFF2 font.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t a font.'**
  String get settingsFontAddNotAFont;

  /// Snackbar when the picked file is a TrueType collection.
  ///
  /// In en, this message translates to:
  /// **'Font collections (.ttc) aren\'t supported. Pick a .ttf or .otf file.'**
  String get settingsFontAddCollection;

  /// Shown when the picked font file is over 29.99 MB (WebView engines refuse web fonts of 30 MB or more).
  ///
  /// In en, this message translates to:
  /// **'This font is too large (over 29.99 MB).'**
  String get settingsFontAddTooLarge;

  /// Snackbar when copying the picked font into Mekuru fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add this font.'**
  String get settingsFontAddFailed;

  /// Tooltip and screen-reader label of the remove button next to an added font.
  ///
  /// In en, this message translates to:
  /// **'Remove font'**
  String get settingsFontRemoveTooltip;

  /// Title of the dialog confirming removal of an added font.
  ///
  /// In en, this message translates to:
  /// **'Remove font?'**
  String get settingsFontRemoveTitle;

  /// Body of the dialog confirming removal of an added font.
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be removed from Mekuru. The file you added it from is not affected.'**
  String settingsFontRemoveBody({required String name});

  /// Label for the sepia intensity slider.
  ///
  /// In en, this message translates to:
  /// **'Sepia Intensity'**
  String get settingsSepiaIntensityTitle;

  /// Title for the keep-screen-on setting.
  ///
  /// In en, this message translates to:
  /// **'Keep Screen On'**
  String get settingsKeepScreenOnTitle;

  /// Subtitle for the keep-screen-on setting.
  ///
  /// In en, this message translates to:
  /// **'Prevent screen from sleeping while reading'**
  String get settingsKeepScreenOnSubtitle;

  /// Label showing the horizontal reader margin.
  ///
  /// In en, this message translates to:
  /// **'Horizontal Margin: {pixels}px'**
  String settingsHorizontalMarginValue({required int pixels});

  /// Label showing the vertical reader margin.
  ///
  /// In en, this message translates to:
  /// **'Vertical Margin: {pixels}px'**
  String settingsVerticalMarginValue({required int pixels});

  /// Title of the EPUB line spacing slider in Reader Settings.
  ///
  /// In en, this message translates to:
  /// **'Line Spacing'**
  String get settingsLineSpacingTitle;

  /// Title of the EPUB letter spacing slider in Reader Settings.
  ///
  /// In en, this message translates to:
  /// **'Letter Spacing'**
  String get settingsLetterSpacingTitle;

  /// Value of the line and letter spacing sliders at their lowest stop: the book's own spacing is kept.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get settingsSpacingBook;

  /// Value of the EPUB line spacing slider: a multiple of the font size, such as 1.8.
  ///
  /// In en, this message translates to:
  /// **'{value}'**
  String settingsLineSpacingValue({required double value});

  /// Value of the EPUB letter spacing slider: space added between characters, as a percentage of the font size, such as +10%.
  ///
  /// In en, this message translates to:
  /// **'+{percent}%'**
  String settingsLetterSpacingValue({required int percent});

  /// Title for the swipe sensitivity setting.
  ///
  /// In en, this message translates to:
  /// **'Swipe Sensitivity'**
  String get settingsSwipeSensitivityTitle;

  /// Value label showing a percentage.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String settingsPercentValue({required int percent});

  /// Help text for the swipe sensitivity setting.
  ///
  /// In en, this message translates to:
  /// **'Lower = less finger movement needed to swipe'**
  String get settingsSwipeSensitivityHint;

  /// Subtitle for managing dictionaries.
  ///
  /// In en, this message translates to:
  /// **'Import, reorder, enable/disable'**
  String get settingsManageDictionariesSubtitle;

  /// Title for the lookup font size setting.
  ///
  /// In en, this message translates to:
  /// **'Lookup Font Size'**
  String get settingsLookupFontSizeTitle;

  /// Title for the roman-letter dictionary filter setting.
  ///
  /// In en, this message translates to:
  /// **'Hide English Headwords'**
  String get settingsFilterRomanLetterEntriesTitle;

  /// Subtitle for the roman-letter dictionary filter setting.
  ///
  /// In en, this message translates to:
  /// **'Search for \"dog\" and see 犬, not the English word \"dog\"'**
  String get settingsFilterRomanLetterEntriesSubtitle;

  /// Title for the auto-focus dictionary search setting.
  ///
  /// In en, this message translates to:
  /// **'Auto-Focus Search'**
  String get settingsAutoFocusSearchTitle;

  /// Subtitle for the auto-focus dictionary search setting.
  ///
  /// In en, this message translates to:
  /// **'Open keyboard when dictionary tab is selected'**
  String get settingsAutoFocusSearchSubtitle;

  /// Title for the AnkiDroid settings entry.
  ///
  /// In en, this message translates to:
  /// **'{app} Integration'**
  String settingsAnkiDroidIntegrationTitle({required String app});

  /// Subtitle for the AnkiDroid settings entry.
  ///
  /// In en, this message translates to:
  /// **'Configure note type, deck, and field mapping'**
  String get settingsAnkiDroidIntegrationSubtitle;

  /// Subtitle shown when Pro services are unavailable.
  ///
  /// In en, this message translates to:
  /// **'Pro services are temporarily unavailable.'**
  String get settingsProUnavailableSubtitle;

  /// Subtitle describing the Pro upgrade.
  ///
  /// In en, this message translates to:
  /// **'Unlock auto-crop, book highlights, and manga OCR'**
  String get settingsProSubtitle;

  /// Title for the manga auto-crop white threshold setting.
  ///
  /// In en, this message translates to:
  /// **'White Threshold'**
  String get settingsWhiteThresholdTitle;

  /// Subtitle for the manga auto-crop white threshold setting.
  ///
  /// In en, this message translates to:
  /// **'{threshold} (lower values ignore more near-white artifacts)'**
  String settingsWhiteThresholdSubtitle({required int threshold});

  /// Title for the custom OCR server setting and dialog.
  ///
  /// In en, this message translates to:
  /// **'Custom OCR Server'**
  String get settingsCustomOcrServerTitle;

  /// Subtitle shown when a custom OCR server has not been configured.
  ///
  /// In en, this message translates to:
  /// **'Not configured. Add your own server URL and shared key.'**
  String get settingsCustomOcrServerNotConfigured;

  /// Subtitle shown when a custom OCR server has been configured.
  ///
  /// In en, this message translates to:
  /// **'{url}\nUse the same shared key configured on your server.'**
  String settingsCustomOcrServerConfigured({required String url});

  /// Label for the custom OCR server URL field.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get settingsCustomOcrServerUrlLabel;

  /// Hint for the custom OCR server URL field.
  ///
  /// In en, this message translates to:
  /// **'http://192.168.1.100:8000'**
  String get settingsCustomOcrServerUrlHint;

  /// Button label linking to custom OCR server setup instructions.
  ///
  /// In en, this message translates to:
  /// **'Learn how to run your own server'**
  String get settingsCustomOcrServerLearnHow;

  /// Button label to test the custom OCR server health endpoint.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get settingsCustomOcrServerTestAction;

  /// Status text shown while testing the custom OCR server connection.
  ///
  /// In en, this message translates to:
  /// **'Testing connection...'**
  String get settingsCustomOcrServerTesting;

  /// Status text shown when the custom OCR server health check succeeds.
  ///
  /// In en, this message translates to:
  /// **'Connected. /health returned status: {status}.'**
  String settingsCustomOcrServerHealthy({required String status});

  /// Label for the custom OCR shared key field.
  ///
  /// In en, this message translates to:
  /// **'Custom shared key'**
  String get settingsCustomOcrServerKeyLabel;

  /// Hint for the custom OCR shared key field.
  ///
  /// In en, this message translates to:
  /// **'Required AUTH_API_KEY'**
  String get settingsCustomOcrServerKeyHint;

  /// Description shown in the custom OCR server dialog.
  ///
  /// In en, this message translates to:
  /// **'Enter the same shared AUTH_API_KEY used by your OCR server. Mekuru sends it as Authorization: Bearer <key> for remote manga OCR requests.'**
  String get settingsCustomOcrServerDescription;

  /// Validation error shown when the custom OCR server URL is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your server URL.'**
  String get settingsCustomOcrServerUrlRequired;

  /// Validation error shown when the custom OCR server URL is invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a full http:// or https:// server URL.'**
  String get settingsCustomOcrServerUrlInvalid;

  /// Validation error shown when a server URL's address contains spaces or symbols such as < > that a host name cannot hold.
  ///
  /// In en, this message translates to:
  /// **'Remove spaces and symbols like < > from the server address.'**
  String get settingsCustomOcrServerUrlSpacesOrSymbols;

  /// Label of the switch in the custom OCR server dialog that makes Mekuru accept the server's self-signed (untrusted) TLS certificate.
  ///
  /// In en, this message translates to:
  /// **'Accept self-signed certificate'**
  String get settingsCustomOcrServerAllowSelfSigned;

  /// Explanation under the self-signed certificate switch in the custom OCR server dialog.
  ///
  /// In en, this message translates to:
  /// **'For an https:// server that uses its own certificate. Mekuru then accepts any certificate this server presents.'**
  String get settingsCustomOcrServerAllowSelfSignedSubtitle;

  /// Validation error shown when the custom OCR server key is empty.
  ///
  /// In en, this message translates to:
  /// **'A shared key is required for custom servers.'**
  String get settingsCustomOcrServerKeyRequired;

  /// Subtitle for the downloads settings entry.
  ///
  /// In en, this message translates to:
  /// **'Dictionaries, kanji data, and more'**
  String get settingsDownloadsSubtitle;

  /// Title for the backup settings entry.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get settingsBackupRestoreTitle;

  /// Subtitle for the backup settings entry.
  ///
  /// In en, this message translates to:
  /// **'Back up and restore your data'**
  String get settingsBackupRestoreSubtitle;

  /// Subtitle for the feedback settings entry.
  ///
  /// In en, this message translates to:
  /// **'Report a bug or suggest a feature'**
  String get settingsSendFeedbackSubtitle;

  /// Snackbar shown after feedback is submitted successfully.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your feedback!'**
  String get settingsFeedbackThanks;

  /// Snackbar shown when feedback submission fails.
  ///
  /// In en, this message translates to:
  /// **'Failed to send feedback. Please try again.'**
  String get settingsFeedbackFailed;

  /// Title for the settings entry that opens the app store listing to rate Mekuru.
  ///
  /// In en, this message translates to:
  /// **'Rate Mekuru'**
  String get settingsRateMekuruTitle;

  /// Subtitle for the rate Mekuru settings entry.
  ///
  /// In en, this message translates to:
  /// **'Enjoying Mekuru? Leave a review'**
  String get settingsRateMekuruSubtitle;

  /// Title for the documentation settings entry.
  ///
  /// In en, this message translates to:
  /// **'Documentation'**
  String get settingsDocumentationTitle;

  /// Subtitle for the documentation settings entry.
  ///
  /// In en, this message translates to:
  /// **'Guides and how-to articles'**
  String get settingsDocumentationSubtitle;

  /// Title for the about screen settings entry.
  ///
  /// In en, this message translates to:
  /// **'About Mekuru'**
  String get settingsAboutMekuruTitle;

  /// Subtitle for the about screen settings entry.
  ///
  /// In en, this message translates to:
  /// **'Version, licenses, and more'**
  String get settingsAboutMekuruSubtitle;

  /// Title for the feedback screen.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get feedbackTitle;

  /// Label for the feedback name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get feedbackNameLabel;

  /// Hint for the feedback name field.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get feedbackNameHint;

  /// Label for the feedback email field.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get feedbackEmailLabel;

  /// Hint for the feedback email field.
  ///
  /// In en, this message translates to:
  /// **'your@email.com'**
  String get feedbackEmailHint;

  /// Label for the feedback message field.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get feedbackMessageLabel;

  /// Label shown next to a required field.
  ///
  /// In en, this message translates to:
  /// **'(required)'**
  String get feedbackRequired;

  /// Hint for the feedback message field.
  ///
  /// In en, this message translates to:
  /// **'Describe your bug or feature request...'**
  String get feedbackMessageHint;

  /// Validation error shown when the feedback message is empty.
  ///
  /// In en, this message translates to:
  /// **'Please enter a message'**
  String get feedbackMessageRequiredError;

  /// Title for the backup screen.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupTitle;

  /// Section header for backup actions.
  ///
  /// In en, this message translates to:
  /// **'Reading data backup'**
  String get backupSectionBackup;

  /// Title for the create-backup action.
  ///
  /// In en, this message translates to:
  /// **'Create reading data backup'**
  String get backupCreateNowTitle;

  /// Subtitle for the create-backup action.
  ///
  /// In en, this message translates to:
  /// **'Saves your settings, reading progress, bookmarks, highlights, vocabulary and stats to a small .mekuru file. Books, manga and dictionaries are not included.'**
  String get backupCreateNowSubtitle;

  /// Title for the export-backup action.
  ///
  /// In en, this message translates to:
  /// **'Export reading data backup (.mekuru)'**
  String get backupExportTitle;

  /// Subtitle for the export-backup action.
  ///
  /// In en, this message translates to:
  /// **'Save the latest reading data backup to a file of your choice.'**
  String get backupExportSubtitle;

  /// Title for the informational note explaining backup scope.
  ///
  /// In en, this message translates to:
  /// **'Two kinds of backup'**
  String get backupScopeNoteTitle;

  /// Body text for the informational note explaining backup scope.
  ///
  /// In en, this message translates to:
  /// **'Reading data backup (.mekuru): a small file with your settings, dictionary order, bookmarks, highlights, vocabulary and reading stats. Importing it merges into what is already in Mekuru. Full backup (.zip): everything, including your books, manga and dictionaries. Restoring it replaces everything in Mekuru on this device.'**
  String get backupScopeNoteBody;

  /// Follow-up text for the informational note explaining how restored history is reapplied.
  ///
  /// In en, this message translates to:
  /// **'After importing reading data, re-import the same EPUB or manga content and its history comes back. Reading-time history is only restored if this device has none yet; vocabulary stats are merged in. Matching dictionary settings can be applied later from Dictionary Manager.'**
  String get backupScopeNoteRestore;

  /// Title for the auto-backup interval setting.
  ///
  /// In en, this message translates to:
  /// **'Auto-backup interval'**
  String get backupAutoBackupIntervalTitle;

  /// Label for turning auto-backup off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get backupIntervalOff;

  /// Label for daily auto-backups.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get backupIntervalDaily;

  /// Label for weekly auto-backups.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get backupIntervalWeekly;

  /// Title for the import-backup action.
  ///
  /// In en, this message translates to:
  /// **'Import reading data (.mekuru)'**
  String get backupImportFileTitle;

  /// Subtitle for the import-backup action.
  ///
  /// In en, this message translates to:
  /// **'Merges settings, progress, bookmarks, highlights and vocabulary from a .mekuru file into Mekuru. Re-import the same EPUB or manga content to bring back its history.'**
  String get backupImportFileSubtitle;

  /// Section header for the backup history list.
  ///
  /// In en, this message translates to:
  /// **'Reading data backup history'**
  String get backupSectionHistory;

  /// Message shown when there are no backups.
  ///
  /// In en, this message translates to:
  /// **'No reading data backups yet'**
  String get backupNoBackupsYet;

  /// Snackbar shown after a backup is created.
  ///
  /// In en, this message translates to:
  /// **'Reading data backup created'**
  String get backupCreatedSuccess;

  /// Snackbar shown when there are no backups to export.
  ///
  /// In en, this message translates to:
  /// **'No reading data backups to export. Create one first.'**
  String get backupNoBackupsToExport;

  /// Snackbar shown after exporting a backup.
  ///
  /// In en, this message translates to:
  /// **'Reading data backup exported'**
  String get backupExportedSuccess;

  /// Snackbar shown when the selected restore file has the wrong extension.
  ///
  /// In en, this message translates to:
  /// **'Please select a .mekuru reading data backup file.'**
  String get backupInvalidFile;

  /// Snackbar shown after applying conflict selections during restore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} book updated from backup} other {{count} books updated from backup}}'**
  String backupBooksUpdatedFromBackup({required int count});

  /// Title for the restore dialog that lists books with conflicting reading data.
  ///
  /// In en, this message translates to:
  /// **'Conflicting Books'**
  String get backupConflictDialogTitle;

  /// Body text for the restore dialog that lists books with conflicting reading data.
  ///
  /// In en, this message translates to:
  /// **'The following books already have reading data. Select which to overwrite with backup data:'**
  String get backupConflictDialogBody;

  /// Under a book in the Conflicting Books dialog: how far the book was read in the backup. progress is a percentage and, when known, a date: 50% · Dec 1, 2026.
  ///
  /// In en, this message translates to:
  /// **'In backup: {progress}'**
  String backupConflictInBackup({required String progress});

  /// Under backupConflictInBackup: how far the same book was read on this device. progress has the same form.
  ///
  /// In en, this message translates to:
  /// **'On this device: {progress}'**
  String backupConflictOnDevice({required String progress});

  /// Button label to skip applying all conflicting backup entries.
  ///
  /// In en, this message translates to:
  /// **'Skip All'**
  String get backupConflictSkipAll;

  /// Button label to overwrite the selected conflicting backup entries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {Overwrite {count}} other {Overwrite {count}}}'**
  String backupConflictOverwriteSelected({required int count});

  /// Book type label for EPUB items in backup conflict UI.
  ///
  /// In en, this message translates to:
  /// **'EPUB'**
  String get backupBookTypeEpub;

  /// Book type label for manga items in backup conflict UI.
  ///
  /// In en, this message translates to:
  /// **'Manga'**
  String get backupBookTypeManga;

  /// Part of the restore summary message when settings are restored.
  ///
  /// In en, this message translates to:
  /// **'Settings restored'**
  String get backupRestoreSummarySettingsRestored;

  /// Part of the restore summary message when some settings could not be restored.
  ///
  /// In en, this message translates to:
  /// **'Some settings could not be restored'**
  String get backupRestoreSummarySettingsPartial;

  /// Part of the restore summary message for restored words.
  ///
  /// In en, this message translates to:
  /// **'{added} words added, {skipped} skipped'**
  String backupRestoreSummaryWords({required int added, required int skipped});

  /// Part of the restore summary message for restored books.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} book restored} other {{count} books restored}}'**
  String backupRestoreSummaryBooksRestored({required int count});

  /// Part of the restore summary message for pending book data.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} book is waiting for the same EPUB or manga content to be re-imported} other {{count} books are waiting for the same EPUB or manga content to be re-imported}}'**
  String backupRestoreSummaryBooksPending({required int count});

  /// Fallback restore summary when there is nothing else to report.
  ///
  /// In en, this message translates to:
  /// **'Restore complete'**
  String get backupRestoreComplete;

  /// Title for the restore backup confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Import reading data?'**
  String get backupRestoreDialogTitle;

  /// Body for the restore backup confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'This merges settings and reading data from {fileName} into Mekuru: bookmarks, highlights, vocabulary lists and progress. It does not restore books, manga or dictionary files. After importing, re-import the same EPUB or manga content to bring back its history. Reading-time history is only restored if this device has none yet; vocabulary stats are merged in. Your current settings will be overwritten.'**
  String backupRestoreDialogBody({required String fileName});

  /// Checkbox label for queueing dictionary order and enabled states from a restored backup.
  ///
  /// In en, this message translates to:
  /// **'Queue dictionary settings from this backup'**
  String get backupQueueDictionaryPreferencesTitle;

  /// Checkbox helper text for queueing dictionary preferences during restore.
  ///
  /// In en, this message translates to:
  /// **'You can apply matching dictionary order and enabled states later from Dictionary Manager.'**
  String get backupQueueDictionaryPreferencesBody;

  /// Restore summary for queued dictionary preferences.
  ///
  /// In en, this message translates to:
  /// **'Dictionary settings queued: {matching} ready to apply, {missing} missing and will be skipped'**
  String backupRestoreSummaryDictionaryPreferencesQueued({
    required int matching,
    required int missing,
  });

  /// Restore summary when dictionary preferences are skipped during restore.
  ///
  /// In en, this message translates to:
  /// **'Dictionary settings were not queued'**
  String get backupRestoreSummaryDictionaryPreferencesSkipped;

  /// Title for the delete backup confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete Backup?'**
  String get backupDeleteDialogTitle;

  /// Body for the delete backup confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete {fileName}? This cannot be undone.'**
  String backupDeleteDialogBody({required String fileName});

  /// Label for an automatic backup in backup history.
  ///
  /// In en, this message translates to:
  /// **'Auto backup'**
  String get backupHistoryTypeAuto;

  /// Label for a manual backup in backup history.
  ///
  /// In en, this message translates to:
  /// **'Manual backup'**
  String get backupHistoryTypeManual;

  /// Barrier label for dismissing reader overlays.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get readerDismiss;

  /// Shown when the reader's load watchdog trips before the EPUB finishes opening.
  ///
  /// In en, this message translates to:
  /// **'Reader took too long to load. Tap retry to try again.'**
  String get readerLoadTimeout;

  /// Snackbar in the reader, shown once per book opened, when the device is out of storage so the reading position cannot be saved. Saving resumes on its own once there is room.
  ///
  /// In en, this message translates to:
  /// **'This device is out of storage, so Mekuru can\'t save your place in this book until you free up some space.'**
  String get readerStorageFullPlaceNotSaved;

  /// Snackbar in the reader when the font the user added cannot be read by the reader; the text falls back to the book's fonts.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this font; showing the book\'s own font.'**
  String get readerUserFontFailed;

  /// Warning shown when vertical text is forced for a non-vertical book.
  ///
  /// In en, this message translates to:
  /// **'This book was not originally formatted for vertical text. Some display issues may occur.'**
  String get readerVerticalTextNonNativeWarning;

  /// Warning shown when horizontal text is forced for a vertical book.
  ///
  /// In en, this message translates to:
  /// **'This book was originally formatted for vertical text. Some display issues may occur in horizontal mode.'**
  String get readerHorizontalTextNonNativeWarning;

  /// Snackbar shown after removing a bookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark removed'**
  String get readerBookmarkRemoved;

  /// Snackbar shown when a word is tapped before MeCab has finished initializing.
  ///
  /// In en, this message translates to:
  /// **'Dictionary is still loading — try again in a moment.'**
  String get readerDictionaryLoading;

  /// Snackbar shown when a word is tapped but MeCab failed to initialize.
  ///
  /// In en, this message translates to:
  /// **'Dictionary failed to load. Restart the app to try again.'**
  String get readerDictionaryUnavailable;

  /// Snackbar shown after bookmarking the current page.
  ///
  /// In en, this message translates to:
  /// **'Page bookmarked'**
  String get readerPageBookmarked;

  /// Title or tooltip for the reader table of contents.
  ///
  /// In en, this message translates to:
  /// **'Table of Contents'**
  String get readerTableOfContents;

  /// Tooltip for removing the current page bookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove Bookmark'**
  String get readerRemoveBookmarkTooltip;

  /// Tooltip for bookmarking the current page.
  ///
  /// In en, this message translates to:
  /// **'Bookmark Page'**
  String get readerBookmarkPageTooltip;

  /// Tooltip for opening the bookmarks sheet.
  ///
  /// In en, this message translates to:
  /// **'View Bookmarks'**
  String get readerViewBookmarksTooltip;

  /// Tooltip for opening the highlights sheet.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get readerHighlightsTooltip;

  /// Title for the reader quick settings sheet.
  ///
  /// In en, this message translates to:
  /// **'Quick Settings'**
  String get readerQuickSettings;

  /// Tooltip for the button that clears the manual brightness override so the reader follows the device's system brightness again.
  ///
  /// In en, this message translates to:
  /// **'Follow system brightness'**
  String get readerBrightnessFollowSystem;

  /// Label for the screen brightness slider in the reader quick settings sheets.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get readerBrightnessTitle;

  /// Section header in the reader quick settings sheets for visual settings (font size, brightness, colors).
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get readerSettingsSectionDisplay;

  /// Section header in the EPUB quick settings sheet for behavioral settings (text splitting, links).
  ///
  /// In en, this message translates to:
  /// **'Behavior'**
  String get readerSettingsSectionBehavior;

  /// Label for the furigana display mode control in the EPUB quick settings sheet.
  ///
  /// In en, this message translates to:
  /// **'Furigana'**
  String get readerFuriganaTitle;

  /// Furigana mode option that hides all furigana, including furigana included in the book.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get readerFuriganaOff;

  /// Furigana mode option that shows only the furigana included in the book, without generating any.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get readerFuriganaBook;

  /// Furigana mode option that shows furigana above every kanji.
  ///
  /// In en, this message translates to:
  /// **'All kanji'**
  String get readerFuriganaAllKanji;

  /// Furigana mode segment: annotate only words with kanji above the chosen JLPT level.
  ///
  /// In en, this message translates to:
  /// **'JLPT'**
  String get readerFuriganaAboveLevel;

  /// Label for the JLPT level picker shown when the JLPT furigana mode is active.
  ///
  /// In en, this message translates to:
  /// **'Furigana for kanji above'**
  String get readerFuriganaJlptLevelTitle;

  /// EPUB reader setting: show a book's own furigana with small kana (っ, ゃ, ゅ, ょ) where the book wrote them full size
  ///
  /// In en, this message translates to:
  /// **'Small kana in furigana'**
  String get readerSmallKanaFuriganaTitle;

  /// Subtitle of the small kana furigana setting, with an example of what it changes
  ///
  /// In en, this message translates to:
  /// **'Show いっしょ, not いつしよ'**
  String get readerSmallKanaFuriganaSubtitle;

  /// Explanation shown by the info button of the small kana furigana setting. Uses the same example word as the subtitle. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Some older books print furigana in full-size kana, so 一緒 reads いつしよ. With this on, Mekuru shows いっしょ when its own reading of the word agrees. The book file isn\'t changed.'**
  String get readerSmallKanaFuriganaInfo;

  /// Tooltip for the button in the reader quick settings sheets that opens the full reading settings screen.
  ///
  /// In en, this message translates to:
  /// **'All settings'**
  String get readerAllSettingsTooltip;

  /// Section header in the manga quick settings sheet for reading behavior (direction, page-turn zones).
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get mangaSettingsSectionReading;

  /// Section header in the manga quick settings sheet for image processing settings (auto-crop).
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get mangaSettingsSectionImage;

  /// Section header in the manga quick settings sheet for dictionary lookup settings.
  ///
  /// In en, this message translates to:
  /// **'Lookup'**
  String get mangaSettingsSectionLookup;

  /// Label for the manga page layout control (single page, spread, or scroll).
  ///
  /// In en, this message translates to:
  /// **'View Mode'**
  String get mangaViewModeTitle;

  /// Toggle for reader transitions: manga page turns and the dictionary lookup sheet in both readers.
  ///
  /// In en, this message translates to:
  /// **'Animations'**
  String get readerAnimationsTitle;

  /// Explains that disabling reader animations suits e-ink e-reader screens.
  ///
  /// In en, this message translates to:
  /// **'Turn off for e-reader displays'**
  String get readerAnimationsSubtitle;

  /// Title of the reader settings subpage and its entry tile on the main settings screen.
  ///
  /// In en, this message translates to:
  /// **'Reader Settings'**
  String get settingsReadingTitle;

  /// Section header on the main settings screen above the reader settings entry tile.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get settingsSectionReading;

  /// Subtitle of the reading settings tile on the main settings screen.
  ///
  /// In en, this message translates to:
  /// **'Text size, colors, margins, and manga defaults'**
  String get settingsReadingSubtitle;

  /// Section header on the reading settings screen for settings shared by both EPUB and manga readers.
  ///
  /// In en, this message translates to:
  /// **'All books'**
  String get settingsReadingSectionShared;

  /// Section header on the reading settings screen for EPUB-only settings.
  ///
  /// In en, this message translates to:
  /// **'EPUB'**
  String get settingsReadingSectionEpub;

  /// Section header on the reading settings screen for manga-only settings.
  ///
  /// In en, this message translates to:
  /// **'Manga'**
  String get settingsReadingSectionManga;

  /// Subtitle of the EPUB row in Reader Settings: names the groups on that page (settingsReadingHeaderText, settingsReadingHeaderPage, readerFuriganaTitle, settingsReadingHeaderControls).
  ///
  /// In en, this message translates to:
  /// **'Text, page, furigana and controls'**
  String get settingsReadingEpubSubtitle;

  /// Subtitle of the Manga row in Reader Settings.
  ///
  /// In en, this message translates to:
  /// **'View mode, background and page turns'**
  String get settingsReadingMangaSubtitle;

  /// Row in Reader Settings and title of its page: the sheet that opens when a word is tapped in a book.
  ///
  /// In en, this message translates to:
  /// **'Dictionary Popup'**
  String get settingsReadingLookupTitle;

  /// Subtitle of the Dictionary Popup row in Reader Settings.
  ///
  /// In en, this message translates to:
  /// **'Text size and transparency'**
  String get settingsReadingLookupSubtitle;

  /// Row in Reader Settings and title of its page: settings shared by the EPUB reader and the manga reader.
  ///
  /// In en, this message translates to:
  /// **'Both Readers'**
  String get settingsReadingBothTitle;

  /// Subtitle of the Both Readers row in Reader Settings on Android.
  ///
  /// In en, this message translates to:
  /// **'Screen, animations and volume buttons'**
  String get settingsReadingBothSubtitle;

  /// Subtitle of the Both Readers row in Reader Settings on iOS, which has no volume button setting.
  ///
  /// In en, this message translates to:
  /// **'Screen and animations'**
  String get settingsReadingBothSubtitleIos;

  /// Section header on the EPUB settings page: font size, font and spacing.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get settingsReadingHeaderText;

  /// Section header on the EPUB and Manga settings pages: how the page looks.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get settingsReadingHeaderPage;

  /// Section header on the EPUB and Manga settings pages: swipes, taps and links.
  ///
  /// In en, this message translates to:
  /// **'Controls'**
  String get settingsReadingHeaderControls;

  /// Section header on the Manga settings page: the view mode and reading direction of manga without their own.
  ///
  /// In en, this message translates to:
  /// **'Defaults'**
  String get settingsReadingHeaderDefaults;

  /// Text under the Defaults header of the Manga settings page. View mode and reading direction picked in the reader are saved for that manga only.
  ///
  /// In en, this message translates to:
  /// **'A manga keeps its own choice once you pick one while reading it.'**
  String get settingsReadingMangaDefaultsHint;

  /// Title for the per-book vertical text setting.
  ///
  /// In en, this message translates to:
  /// **'Vertical Text'**
  String get readerVerticalTextTitle;

  /// Title for the setting that splits vertical text into two stacked blocks per page.
  ///
  /// In en, this message translates to:
  /// **'Split Vertical Text'**
  String get readerSplitVerticalTextTitle;

  /// Subtitle for the split vertical text setting.
  ///
  /// In en, this message translates to:
  /// **'Show two stacked text blocks per page'**
  String get readerSplitVerticalTextSubtitle;

  /// Switch in the EPUB reader settings: show two pages side by side where the screen is wide enough (tablets, unfolded foldables, phones held sideways).
  ///
  /// In en, this message translates to:
  /// **'Two pages on wide screens'**
  String get readerTwoPageTitle;

  /// Title for the EPUB setting that shows each chapter as one strip the reader slides through (sideways for vertical text, up and down for horizontal text) instead of pages.
  ///
  /// In en, this message translates to:
  /// **'Scroll View'**
  String get readerScrollViewTitle;

  /// Subtitle for the scroll view setting.
  ///
  /// In en, this message translates to:
  /// **'Slide through each chapter instead of turning pages'**
  String get readerScrollViewSubtitle;

  /// Label indicating a reader setting applies to the current book.
  ///
  /// In en, this message translates to:
  /// **'This book'**
  String get readerThisBook;

  /// Title for the per-book reading direction setting.
  ///
  /// In en, this message translates to:
  /// **'Reading Direction'**
  String get readerReadingDirectionTitle;

  /// Label for right-to-left reading direction.
  ///
  /// In en, this message translates to:
  /// **'Right to Left'**
  String get readerReadingDirectionRtl;

  /// Label for left-to-right reading direction.
  ///
  /// In en, this message translates to:
  /// **'Left to Right'**
  String get readerReadingDirectionLtr;

  /// Title for the disable-links reader setting.
  ///
  /// In en, this message translates to:
  /// **'Disable Links'**
  String get readerDisableLinksTitle;

  /// Subtitle for the disable-links reader setting.
  ///
  /// In en, this message translates to:
  /// **'Tap linked text to look up words instead of navigating'**
  String get readerDisableLinksSubtitle;

  /// Tooltip for the highlight-selection action.
  ///
  /// In en, this message translates to:
  /// **'Highlight selection'**
  String get readerHighlightSelectionTooltip;

  /// Generic copy action.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// Generic continue action.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// Fallback label when no option has been selected.
  ///
  /// In en, this message translates to:
  /// **'Not selected'**
  String get commonNotSelected;

  /// Fallback label when a value is unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get commonUnknown;

  /// Generic rename action.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get commonRename;

  /// Generic title field label.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get commonTitleLabel;

  /// Title for the book bookmarks action in library options.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get libraryBookmarksTitle;

  /// Action label to change a book cover image.
  ///
  /// In en, this message translates to:
  /// **'Change Cover'**
  String get libraryChangeCoverAction;

  /// Book menu action that exports the book as an EPUB file with configurable furigana.
  ///
  /// In en, this message translates to:
  /// **'Export as EPUB'**
  String get libraryExportFuriganaTitle;

  /// Title of the dialog choosing how much furigana the exported EPUB gets.
  ///
  /// In en, this message translates to:
  /// **'Furigana in exported book'**
  String get libraryExportFuriganaDialogTitle;

  /// Export option: keep the book exactly as published, adding no furigana.
  ///
  /// In en, this message translates to:
  /// **'As published'**
  String get libraryExportFuriganaMatchBook;

  /// Export option: furigana only for words containing kanji above the selected JLPT level.
  ///
  /// In en, this message translates to:
  /// **'Kanji above JLPT level'**
  String get libraryExportFuriganaAboveLevel;

  /// Export option: strip all furigana, including furigana included by the publisher.
  ///
  /// In en, this message translates to:
  /// **'None (remove existing)'**
  String get libraryExportFuriganaNone;

  /// Confirm button of the furigana export dialog.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get libraryExportFuriganaAction;

  /// Progress dialog text while the exported EPUB is being generated.
  ///
  /// In en, this message translates to:
  /// **'Preparing EPUB…'**
  String get libraryExportFuriganaProgress;

  /// Snackbar shown after the exported EPUB was saved.
  ///
  /// In en, this message translates to:
  /// **'EPUB exported'**
  String get libraryExportFuriganaDone;

  /// Snackbar shown when the export cannot generate furigana because the Japanese analyzer failed to start.
  ///
  /// In en, this message translates to:
  /// **'Furigana engine is unavailable — try again in a moment'**
  String get libraryExportFuriganaUnavailable;

  /// Book menu action that converts an image-only EPUB into a manga book.
  ///
  /// In en, this message translates to:
  /// **'Convert to manga'**
  String get libraryConvertToMangaTitle;

  /// Subtitle under the convert-to-manga book menu action.
  ///
  /// In en, this message translates to:
  /// **'For manga EPUBs where every page is an image'**
  String get libraryConvertToMangaSubtitle;

  /// Title of the dialog confirming the EPUB-to-manga conversion.
  ///
  /// In en, this message translates to:
  /// **'Convert to manga?'**
  String get libraryConvertToMangaConfirmTitle;

  /// Body of the dialog confirming the EPUB-to-manga conversion.
  ///
  /// In en, this message translates to:
  /// **'The book opens in the manga reader afterwards, but tap lookup won\'t work until its pages have OCR — run OCR from the book menu with Mekuru Pro\'s self-hosted server, or export the book as CBZ and process it with mokuro. The EPUB copy stored in the app is removed and the reading position is reset. To undo, re-import the original file.'**
  String get libraryConvertToMangaConfirmBody;

  /// Confirm button of the convert-to-manga dialog.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get libraryConvertToMangaAction;

  /// Progress dialog text while the EPUB is converted to a manga book.
  ///
  /// In en, this message translates to:
  /// **'Converting…'**
  String get libraryConvertToMangaProgress;

  /// Snackbar shown after a successful EPUB-to-manga conversion.
  ///
  /// In en, this message translates to:
  /// **'Converted to manga'**
  String get libraryConvertToMangaDone;

  /// Snackbar shown when the EPUB has text pages and cannot be converted to a manga book.
  ///
  /// In en, this message translates to:
  /// **'This EPUB doesn\'t look like a manga — its pages aren\'t single images'**
  String get libraryConvertToMangaNotEligible;

  /// Book menu action that exports a manga book's pages as a CBZ archive.
  ///
  /// In en, this message translates to:
  /// **'Export as CBZ'**
  String get libraryExportCbzTitle;

  /// Subtitle under the export-as-CBZ book menu action.
  ///
  /// In en, this message translates to:
  /// **'Share the page images as a comic archive'**
  String get libraryExportCbzSubtitle;

  /// Progress dialog text while the CBZ archive is being generated.
  ///
  /// In en, this message translates to:
  /// **'Preparing CBZ…'**
  String get libraryExportCbzProgress;

  /// Snackbar shown after the CBZ was shared successfully.
  ///
  /// In en, this message translates to:
  /// **'CBZ exported'**
  String get libraryExportCbzDone;

  /// Snackbar shown when a manga book has no page images on disk to export.
  ///
  /// In en, this message translates to:
  /// **'No pages to export'**
  String get libraryExportCbzEmpty;

  /// Snackbar shown when a manga book's images live in a SAF folder and cannot be exported.
  ///
  /// In en, this message translates to:
  /// **'This book\'s images are stored outside the app, so it can\'t be exported'**
  String get libraryExportCbzSafUnsupported;

  /// Placeholder shown inside an empty collection folder.
  ///
  /// In en, this message translates to:
  /// **'No books here yet. Long-press a book in your library and choose \"Add to collection\".'**
  String get libraryFolderEmpty;

  /// Tooltip for the app bar action that enters multi-select mode on the library and folder screens.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get librarySelectTooltip;

  /// App bar title showing how many books are selected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String librarySelectedCount({required int count});

  /// Tooltip for selecting every book in the current grid.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get librarySelectAllTooltip;

  /// Tooltip for clearing the current book selection.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get libraryDeselectAllTooltip;

  /// Action removing the selected books from the open collection; the books stay in the library.
  ///
  /// In en, this message translates to:
  /// **'Remove from this folder'**
  String get libraryRemoveFromFolderAction;

  /// Confirm button that commits an additive choice.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// Book menu action that opens the collection assignment sheet.
  ///
  /// In en, this message translates to:
  /// **'Add to collection'**
  String get libraryAddToCollectionAction;

  /// Action in the long-press menu of a book or a folder on the Library page: marks it as a favorite, so it comes first on the page.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get libraryAddToFavorites;

  /// Action in the long-press menu of a favorite book or folder on the Library page: it stops being a favorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get libraryRemoveFromFavorites;

  /// Screen-reader label of the star shown on the cover of a favorite book or folder in the Library.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get libraryFavoriteBadge;

  /// Action that creates a new collection, also used as the creation dialog title.
  ///
  /// In en, this message translates to:
  /// **'New collection'**
  String get libraryNewCollectionAction;

  /// Text field label for a collection's name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get libraryCollectionNameLabel;

  /// Dialog title for renaming a collection.
  ///
  /// In en, this message translates to:
  /// **'Rename collection'**
  String get libraryRenameCollectionTitle;

  /// Confirmation dialog title before deleting a collection.
  ///
  /// In en, this message translates to:
  /// **'Delete collection?'**
  String get libraryDeleteCollectionConfirmTitle;

  /// Confirmation dialog body before deleting a collection.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be deleted. Books stay in your library.'**
  String libraryDeleteCollectionConfirmBody({required String name});

  /// Confirmation dialog title before removing the selected books from a collection; only shown when two or more are selected.
  ///
  /// In en, this message translates to:
  /// **'Remove {count} books from this folder?'**
  String libraryRemoveFromFolderConfirmTitle({required int count});

  /// Confirmation dialog body before removing the selected books from a collection; reassures nothing is deleted.
  ///
  /// In en, this message translates to:
  /// **'The books stay in your library.'**
  String get libraryRemoveFromFolderConfirmBody;

  /// Generic remove action; the item leaves a container but is not deleted.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// Title for the rename book dialog.
  ///
  /// In en, this message translates to:
  /// **'Rename Book'**
  String get libraryRenameBookTitle;

  /// Title for deleting a book from the library.
  ///
  /// In en, this message translates to:
  /// **'Delete Book'**
  String get libraryDeleteBookTitle;

  /// Confirmation body for deleting a book from the library.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\" from your library?'**
  String libraryDeleteBookBody({required String title});

  /// Title for the dictionary manager screen and help dialog.
  ///
  /// In en, this message translates to:
  /// **'Dictionary Manager'**
  String get dictionaryManagerTitle;

  /// Tooltip for importing a dictionary from the manager screen.
  ///
  /// In en, this message translates to:
  /// **'Import Dictionary'**
  String get dictionaryManagerImportTooltip;

  /// Subtitle shown when no dictionaries are installed in the manager screen.
  ///
  /// In en, this message translates to:
  /// **'Tap + to import a Yomitan dictionary (.zip)\nor collection (.json)'**
  String get dictionaryManagerEmptySubtitle;

  /// Button label that opens the downloads screen from the dictionary manager.
  ///
  /// In en, this message translates to:
  /// **'Browse Downloads'**
  String get dictionaryManagerBrowseDownloads;

  /// Caption under the browse downloads button in the dictionary manager empty state.
  ///
  /// In en, this message translates to:
  /// **'Download dictionaries and other assets'**
  String get dictionaryManagerBrowseDownloadsCaption;

  /// Subtitle showing when a dictionary was imported.
  ///
  /// In en, this message translates to:
  /// **'Imported {date}'**
  String dictionaryManagerImportedOn({required String date});

  /// Heading for supported dictionary formats in the dictionary manager help dialog.
  ///
  /// In en, this message translates to:
  /// **'Supported Formats'**
  String get dictionaryManagerSupportedFormatsTitle;

  /// Help text describing supported Yomitan zip dictionaries.
  ///
  /// In en, this message translates to:
  /// **'Yomitan dictionary (.zip)\nAny dictionary that can be imported into Yomitan is supported. These are .zip files containing term bank JSON files.'**
  String get dictionaryManagerSupportedFormatsYomitan;

  /// Help text describing supported Yomitan collection backups.
  ///
  /// In en, this message translates to:
  /// **'Yomitan collection (.json)\nA Dexie database export containing multiple dictionaries in a single file. You can export this from Yomitan\'s settings under Backup.'**
  String get dictionaryManagerSupportedFormatsCollection;

  /// Heading for dictionary ordering help.
  ///
  /// In en, this message translates to:
  /// **'Dictionary Order'**
  String get dictionaryManagerOrderTitle;

  /// Help text explaining dictionary ordering.
  ///
  /// In en, this message translates to:
  /// **'Drag dictionaries using the handle on the left to reorder them. The order here controls the order that definitions appear when you tap a word while reading.'**
  String get dictionaryManagerOrderBody;

  /// Title for the pending backup dictionary settings card in Dictionary Manager.
  ///
  /// In en, this message translates to:
  /// **'Backup dictionary settings ready'**
  String get dictionaryManagerPendingBackupTitle;

  /// Body for the pending backup dictionary settings card in Dictionary Manager.
  ///
  /// In en, this message translates to:
  /// **'Apply the dictionary order and enabled states saved in your restored backup. Missing dictionaries will be skipped.'**
  String get dictionaryManagerPendingBackupBody;

  /// Count of installed dictionaries that can be updated from the pending backup snapshot.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0 {0 matching dictionaries installed} =1 {1 matching dictionary installed} other {{count} matching dictionaries installed}}'**
  String dictionaryManagerPendingBackupMatching({required int count});

  /// Count of missing backup dictionaries that will be skipped on apply.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0 {0 dictionaries missing} =1 {1 dictionary missing and will be skipped} other {{count} dictionaries missing and will be skipped}}'**
  String dictionaryManagerPendingBackupMissing({required int count});

  /// Message shown when no matching installed dictionaries exist for a pending backup snapshot.
  ///
  /// In en, this message translates to:
  /// **'Install at least one matching dictionary to apply these backup settings.'**
  String get dictionaryManagerPendingBackupNoMatches;

  /// Button label for applying pending backup dictionary settings.
  ///
  /// In en, this message translates to:
  /// **'Apply Backup Settings'**
  String get dictionaryManagerPendingBackupApplyButton;

  /// Title for the warning dialog shown before applying pending backup dictionary settings.
  ///
  /// In en, this message translates to:
  /// **'Overwrite current dictionary settings?'**
  String get dictionaryManagerPendingBackupWarningTitle;

  /// Body for the warning dialog shown before applying pending backup dictionary settings.
  ///
  /// In en, this message translates to:
  /// **'This will overwrite the current order and enabled or disabled state for matching dictionaries. Missing dictionaries will be skipped.'**
  String get dictionaryManagerPendingBackupWarningBody;

  /// Snackbar text after applying pending backup dictionary settings.
  ///
  /// In en, this message translates to:
  /// **'Applied backup settings to {applied} dictionaries. Skipped {missing} missing dictionaries.'**
  String dictionaryManagerPendingBackupApplied({
    required int applied,
    required int missing,
  });

  /// Heading for dictionary enable and disable help.
  ///
  /// In en, this message translates to:
  /// **'Enabling & Disabling'**
  String get dictionaryManagerEnablingTitle;

  /// Help text explaining dictionary enable and disable behavior.
  ///
  /// In en, this message translates to:
  /// **'Use the toggle switch to enable or disable a dictionary. Disabled dictionaries are not searched when looking up words.'**
  String get dictionaryManagerEnablingBody;

  /// Heading for dictionary discovery help.
  ///
  /// In en, this message translates to:
  /// **'Finding Dictionaries'**
  String get dictionaryManagerFindingTitle;

  /// Lead-in text before the dictionary website link in the help dialog.
  ///
  /// In en, this message translates to:
  /// **'Browse compatible dictionaries at '**
  String get dictionaryManagerFindingPrefix;

  /// Title for deleting a dictionary.
  ///
  /// In en, this message translates to:
  /// **'Delete Dictionary'**
  String get dictionaryManagerDeleteTitle;

  /// Confirmation body for deleting a dictionary and its entries.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\" and all its entries?\nThis cannot be undone.'**
  String dictionaryManagerDeleteBody({required String name});

  /// Anki mapping source label for the expression field.
  ///
  /// In en, this message translates to:
  /// **'Expression'**
  String get ankidroidDataSourceExpression;

  /// Anki mapping source label for the reading field.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get ankidroidDataSourceReading;

  /// Anki mapping source label for furigana-formatted text.
  ///
  /// In en, this message translates to:
  /// **'Furigana (Anki format)'**
  String get ankidroidDataSourceFurigana;

  /// Anki mapping source label for glossary content.
  ///
  /// In en, this message translates to:
  /// **'Glossary / Meaning'**
  String get ankidroidDataSourceGlossary;

  /// Anki mapping source label for sentence context.
  ///
  /// In en, this message translates to:
  /// **'Sentence Context'**
  String get ankidroidDataSourceSentenceContext;

  /// Anki mapping source label for frequency rank.
  ///
  /// In en, this message translates to:
  /// **'Frequency Rank'**
  String get ankidroidDataSourceFrequency;

  /// Anki mapping source label for the source dictionary name.
  ///
  /// In en, this message translates to:
  /// **'Dictionary Name'**
  String get ankidroidDataSourceDictionaryName;

  /// Anki mapping source label for pitch accent information.
  ///
  /// In en, this message translates to:
  /// **'Pitch Accent'**
  String get ankidroidDataSourcePitchAccent;

  /// Anki mapping source label for an empty field.
  ///
  /// In en, this message translates to:
  /// **'(Empty)'**
  String get ankidroidDataSourceEmpty;

  /// Detailed error shown when AnkiDroid permission is not granted in settings.
  ///
  /// In en, this message translates to:
  /// **'AnkiDroid permission not granted. Make sure AnkiDroid is installed and try again.'**
  String get ankidroidPermissionNotGrantedLong;

  /// Detailed error shown when the app cannot connect to AnkiDroid in settings.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to AnkiDroid. Make sure AnkiDroid is installed and running.'**
  String get ankidroidCouldNotConnectLong;

  /// Short error shown when AnkiDroid permission is not granted in the create-card flow.
  ///
  /// In en, this message translates to:
  /// **'AnkiDroid permission not granted.'**
  String get ankidroidPermissionNotGrantedShort;

  /// Short error shown when the app cannot connect to AnkiDroid in the create-card flow.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to {app}.'**
  String ankidroidCouldNotConnectShort({required String app});

  /// Error shown when sending a note to AnkiDroid fails.
  ///
  /// In en, this message translates to:
  /// **'Failed to add note. Make sure {app} is running and the selected note type and deck still exist.'**
  String ankidroidFailedToAddNote({required String app});

  /// Section heading for Anki note type settings.
  ///
  /// In en, this message translates to:
  /// **'Note Type'**
  String get ankidroidSettingsNoteTypeSection;

  /// Title for the selected Anki note type row.
  ///
  /// In en, this message translates to:
  /// **'Anki Note Type'**
  String get ankidroidSettingsNoteTypeTitle;

  /// Section heading for the default Anki deck.
  ///
  /// In en, this message translates to:
  /// **'Default Deck'**
  String get ankidroidSettingsDefaultDeckSection;

  /// Title for the selected Anki target deck row.
  ///
  /// In en, this message translates to:
  /// **'Target Deck'**
  String get ankidroidSettingsTargetDeckTitle;

  /// Section heading for Anki field mapping.
  ///
  /// In en, this message translates to:
  /// **'Field Mapping'**
  String get ankidroidSettingsFieldMappingSection;

  /// Help text describing how Anki field mapping works.
  ///
  /// In en, this message translates to:
  /// **'These are the fields of your Anki note type. Tap one to choose what Mekuru fills it with.'**
  String get ankidroidSettingsFieldMappingHelp;

  /// Section heading for default Anki tags.
  ///
  /// In en, this message translates to:
  /// **'Default Tags'**
  String get ankidroidSettingsDefaultTagsSection;

  /// Help text describing default Anki tags.
  ///
  /// In en, this message translates to:
  /// **'Comma-separated tags applied to every exported note.'**
  String get ankidroidSettingsDefaultTagsHelp;

  /// Hint text for comma-separated Anki tags.
  ///
  /// In en, this message translates to:
  /// **'mekuru, japanese'**
  String get ankidroidTagsHint;

  /// Title for the Anki note type picker sheet.
  ///
  /// In en, this message translates to:
  /// **'Select Note Type'**
  String get ankidroidSettingsSelectNoteType;

  /// Title for the Anki deck picker sheet.
  ///
  /// In en, this message translates to:
  /// **'Select Deck'**
  String get ankidroidSettingsSelectDeck;

  /// Title for the field mapping picker sheet.
  ///
  /// In en, this message translates to:
  /// **'Map \"{ankiFieldName}\" to:'**
  String ankidroidSettingsMapFieldTo({required String ankiFieldName});

  /// Caption under the field mapping sheet title when the previews show the word the user came from.
  ///
  /// In en, this message translates to:
  /// **'Previews use \"{word}\", the word you looked up.'**
  String ankidroidSettingsMapPreviewLookedUp({required String word});

  /// Caption under the field mapping sheet title when the previews show an example word.
  ///
  /// In en, this message translates to:
  /// **'Previews use the example word \"{word}\".'**
  String ankidroidSettingsMapPreviewExample({required String word});

  /// Tooltip for opening AnkiDroid settings from the create-card flow.
  ///
  /// In en, this message translates to:
  /// **'Mekuru\'s {app} Settings'**
  String ankidroidCardSettingsTooltip({required String app});

  /// Label for the selected Anki deck in the create-card flow.
  ///
  /// In en, this message translates to:
  /// **'Deck'**
  String get ankidroidCardDeckTitle;

  /// Label for the tags field in the create-card flow.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get ankidroidCardTagsTitle;

  /// Button label to submit a note to AnkiDroid.
  ///
  /// In en, this message translates to:
  /// **'Add to Anki'**
  String get ankidroidCardAddToAnki;

  /// Error shown in the create-card flow when the configured Anki note type has been deleted in AnkiDroid.
  ///
  /// In en, this message translates to:
  /// **'The configured note type no longer exists in Anki. Choose a new one in Mekuru\'s {app} settings.'**
  String ankidroidNoteTypeMissing({required String app});

  /// Warning banner in the create-card flow listing mapped fields that were renamed or deleted in AnkiDroid.
  ///
  /// In en, this message translates to:
  /// **'Some mapped fields no longer exist in Anki: {fields}. Tap to fix the field mapping.'**
  String ankidroidStaleMappingBanner({required String fields});

  /// Subtitle for a configured note type or deck that has been deleted in AnkiDroid.
  ///
  /// In en, this message translates to:
  /// **'{name} — no longer exists in Anki'**
  String ankidroidMissingInAnki({required String name});

  /// Subtitle for a mapped field that has been renamed or deleted in AnkiDroid.
  ///
  /// In en, this message translates to:
  /// **'No longer exists in Anki — mapped to {source}'**
  String ankidroidStaleFieldSubtitle({required String source});

  /// Title of the picker that moves an orphaned data source to an existing Anki field.
  ///
  /// In en, this message translates to:
  /// **'Move \"{source}\" to:'**
  String ankidroidReassignFieldTo({required String source});

  /// Title for the manga reader settings sheet.
  ///
  /// In en, this message translates to:
  /// **'Reader Settings'**
  String get mangaReaderSettingsTitle;

  /// Label for the single-page manga view mode.
  ///
  /// In en, this message translates to:
  /// **'Single'**
  String get mangaViewModeSingle;

  /// Label for the two-page spread manga view mode.
  ///
  /// In en, this message translates to:
  /// **'Spread'**
  String get mangaViewModeSpread;

  /// Label for the scrolling manga view mode.
  ///
  /// In en, this message translates to:
  /// **'Scroll'**
  String get mangaViewModeScroll;

  /// Subtitle for the manga auto-crop setting.
  ///
  /// In en, this message translates to:
  /// **'Remove empty margins'**
  String get mangaAutoCropSubtitle;

  /// Explanation shown by the info button of the manga Auto-Crop setting. Names the White Threshold row (Settings › Reader Settings › Manga) and the Re-run Auto-Crop row with their own labels: keep them matching settingsTitle, settingsReadingTitle, settingsReadingSectionManga, settingsWhiteThresholdTitle and mangaAutoCropRerunTitle. Keep it short.
  ///
  /// In en, this message translates to:
  /// **'Trims the white margins around each page so the art fills more of the screen. Your image files aren\'t changed.\n\nIf it cuts too much or too little, adjust White Threshold in Settings › Reader Settings › Manga, then tap Re-run Auto-Crop.'**
  String get mangaAutoCropInfo;

  /// Title for re-running manga auto-crop.
  ///
  /// In en, this message translates to:
  /// **'Re-run Auto-Crop'**
  String get mangaAutoCropRerunTitle;

  /// Subtitle for re-running manga auto-crop.
  ///
  /// In en, this message translates to:
  /// **'Re-scan every page image for this book'**
  String get mangaAutoCropRerunSubtitle;

  /// Title for the transparent lookup setting in the manga reader.
  ///
  /// In en, this message translates to:
  /// **'Transparent Lookup'**
  String get mangaTransparentLookupTitle;

  /// Subtitle for the transparent lookup setting in the manga reader.
  ///
  /// In en, this message translates to:
  /// **'See-through dictionary sheet'**
  String get mangaTransparentLookupSubtitle;

  /// Title for the page-turn edge zone width setting in the manga reader.
  ///
  /// In en, this message translates to:
  /// **'Page Turn Edge Zone'**
  String get mangaPageTurnEdgeZoneTitle;

  /// Subtitle for the page-turn edge zone width setting in the manga reader.
  ///
  /// In en, this message translates to:
  /// **'How much of each device edge is reserved for page turns.'**
  String get mangaPageTurnEdgeZoneSubtitle;

  /// Title for the debug word overlay setting in the manga reader.
  ///
  /// In en, this message translates to:
  /// **'Debug Word Overlay'**
  String get mangaDebugWordOverlayTitle;

  /// Subtitle for the debug word overlay setting in the manga reader.
  ///
  /// In en, this message translates to:
  /// **'Show word bounding boxes'**
  String get mangaDebugWordOverlaySubtitle;

  /// Dialog title shown before computing auto-crop for the first time.
  ///
  /// In en, this message translates to:
  /// **'Compute Auto-Crop?'**
  String get mangaAutoCropComputeTitle;

  /// Dialog body shown before computing auto-crop for the first time.
  ///
  /// In en, this message translates to:
  /// **'Auto-crop needs to scan every page image for this book before it can be enabled. This may take a minute.'**
  String get mangaAutoCropComputeBody;

  /// Dialog title shown before recomputing auto-crop.
  ///
  /// In en, this message translates to:
  /// **'Re-run Auto-Crop?'**
  String get mangaAutoCropRerunDialogTitle;

  /// Dialog body shown before recomputing auto-crop.
  ///
  /// In en, this message translates to:
  /// **'Auto-crop will re-scan every page image for this book and replace the saved crop bounds. This may take a minute.'**
  String get mangaAutoCropRerunDialogBody;

  /// Progress message shown while computing auto-crop bounds.
  ///
  /// In en, this message translates to:
  /// **'Computing auto-crop bounds. This may take a minute.'**
  String get mangaAutoCropComputingProgress;

  /// Progress message shown while recomputing auto-crop bounds.
  ///
  /// In en, this message translates to:
  /// **'Recomputing auto-crop bounds. This may take a minute.'**
  String get mangaAutoCropRecomputingProgress;

  /// Snackbar shown after auto-crop bounds are refreshed.
  ///
  /// In en, this message translates to:
  /// **'Auto-crop bounds refreshed.'**
  String get mangaAutoCropBoundsRefreshed;

  /// Snackbar shown when auto-crop setup fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t set up auto-crop. Try again.'**
  String get mangaAutoCropSetupFailed;

  /// Action title for starting OCR.
  ///
  /// In en, this message translates to:
  /// **'Run OCR'**
  String get ocrRunActionTitle;

  /// Action title for removing OCR.
  ///
  /// In en, this message translates to:
  /// **'Delete OCR'**
  String get ocrRemoveActionTitle;

  /// Confirmation dialog body for removing OCR from a manga book.
  ///
  /// In en, this message translates to:
  /// **'Delete all OCR text and word overlays from this manga? You can run OCR again later.'**
  String get ocrRemoveBody;

  /// Subtitle for removing OCR from all manga pages.
  ///
  /// In en, this message translates to:
  /// **'Delete all OCR text from this book'**
  String get ocrRemoveSubtitle;

  /// Snackbar shown after OCR has been removed from a book.
  ///
  /// In en, this message translates to:
  /// **'OCR deleted from this book'**
  String get ocrRemovedFromBook;

  /// Confirmation dialog body for deleting custom OCR and restoring the original Mokuro or HTML OCR.
  ///
  /// In en, this message translates to:
  /// **'Delete the current OCR and restore the original OCR imported from the Mokuro/HTML file?'**
  String get ocrRestoreOriginalMokuroBody;

  /// Subtitle shown when deleting OCR will restore the original Mokuro or HTML OCR.
  ///
  /// In en, this message translates to:
  /// **'Delete the current OCR and restore the original Mokuro/HTML OCR'**
  String get ocrRestoreOriginalMokuroSubtitle;

  /// Subtitle of Delete OCR for a PDF book after an OCR run: deleting restores the text the PDF came with.
  ///
  /// In en, this message translates to:
  /// **'Delete the OCR text added to this PDF; its own text stays'**
  String get ocrRemovePdfSubtitle;

  /// Confirmation dialog body for deleting OCR from a PDF book; the text the PDF came with is restored.
  ///
  /// In en, this message translates to:
  /// **'Delete the OCR text added to this PDF? Text that came with the PDF stays.'**
  String get ocrRemovePdfBody;

  /// Snackbar shown after the original Mokuro or HTML OCR has been restored.
  ///
  /// In en, this message translates to:
  /// **'Original Mokuro/HTML OCR restored'**
  String get ocrOriginalMokuroRestored;

  /// Title for editing a highlight note.
  ///
  /// In en, this message translates to:
  /// **'Edit Note'**
  String get readerEditNoteTitle;

  /// Hint text for adding or editing a highlight note.
  ///
  /// In en, this message translates to:
  /// **'Add a note...'**
  String get readerAddNoteHint;

  /// Snackbar shown after copying text from the reader.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get readerCopiedToClipboard;

  /// Title for the privacy policy link on the about screen.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get aboutPrivacyPolicyTitle;

  /// Subtitle for the privacy policy link on the about screen.
  ///
  /// In en, this message translates to:
  /// **'See how Mekuru handles local and OCR data'**
  String get aboutPrivacyPolicySubtitle;

  /// Title for the open source licenses row on the about screen.
  ///
  /// In en, this message translates to:
  /// **'Open Source Licenses'**
  String get aboutOpenSourceLicensesTitle;

  /// Subtitle for the open source licenses row on the about screen.
  ///
  /// In en, this message translates to:
  /// **'View licenses for dependencies'**
  String get aboutOpenSourceLicensesSubtitle;

  /// Tagline shown at the bottom of the about screen.
  ///
  /// In en, this message translates to:
  /// **'\"to turn pages\"'**
  String get aboutTagline;

  /// Title for the epub.js license dialog.
  ///
  /// In en, this message translates to:
  /// **'epub.js License'**
  String get aboutEpubJsLicenseTitle;

  /// Title for the KANJIDIC download tile.
  ///
  /// In en, this message translates to:
  /// **'KANJIDIC'**
  String get downloadsKanjidicTitle;

  /// Title for the bookmarks bottom sheet.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get readerBookmarksTitle;

  /// Empty state message shown when a book has no bookmarks.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet.\nTap the bookmark icon while reading to add one.'**
  String get readerNoBookmarksYet;

  /// Empty state message shown when a book has no highlights.
  ///
  /// In en, this message translates to:
  /// **'No highlights yet.\nSelect text while reading to add one.'**
  String get readerNoHighlightsYet;

  /// Title format for a bookmark row showing reading progress and added date.
  ///
  /// In en, this message translates to:
  /// **'{progress} - {date}'**
  String readerBookmarkProgressDate({
    required String progress,
    required String date,
  });

  /// Version label on the about screen.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion({required String version});

  /// Short description shown near the top of the about screen.
  ///
  /// In en, this message translates to:
  /// **'A Japanese-first EPUB reader with vertical text, offline dictionary, and vocabulary management.'**
  String get aboutDescription;

  /// App bar title for the Attributions screen.
  ///
  /// In en, this message translates to:
  /// **'Attributions'**
  String get attributionsTitle;

  /// Title for the ListTile on the About screen that opens the Attributions screen.
  ///
  /// In en, this message translates to:
  /// **'Attributions'**
  String get aboutAttributionsTitle;

  /// Subtitle for the ListTile on the About screen that opens the Attributions screen.
  ///
  /// In en, this message translates to:
  /// **'Data sources, licenses, and credits'**
  String get aboutAttributionsSubtitle;

  /// Title for the UniDic attribution card.
  ///
  /// In en, this message translates to:
  /// **'UniDic'**
  String get attributionUniDicTitle;

  /// Description text for the UniDic attribution card.
  ///
  /// In en, this message translates to:
  /// **'Enhanced furigana morphological analysis is powered by UniDic, a corpus dictionary maintained by the National Institute for Japanese Language and Linguistics (NINJAL).'**
  String get attributionUniDicDescription;

  /// License sentence shown in the UniDic attribution card.
  ///
  /// In en, this message translates to:
  /// **'Distributed under the BSD/GPL/LGPL triple license.'**
  String get attributionUniDicLicense;

  /// Title for the KanjiVG attribution card.
  ///
  /// In en, this message translates to:
  /// **'KanjiVG'**
  String get aboutKanjiVgTitle;

  /// Description text for the KanjiVG attribution card.
  ///
  /// In en, this message translates to:
  /// **'Kanji stroke order data is provided by the KanjiVG project, created by Ulrich Apel.'**
  String get aboutKanjiVgDescription;

  /// Prefix before a linked license name in attribution text.
  ///
  /// In en, this message translates to:
  /// **'Licensed under the '**
  String get aboutLicensedUnderPrefix;

  /// Suffix after a linked license name in attribution text.
  ///
  /// In en, this message translates to:
  /// **' license.'**
  String get aboutLicenseSuffix;

  /// Label before a linked project URL in attribution text.
  ///
  /// In en, this message translates to:
  /// **'Project: '**
  String get aboutProjectLabel;

  /// Label before a linked source URL in attribution text.
  ///
  /// In en, this message translates to:
  /// **'Source: '**
  String get aboutSourceLabel;

  /// Title for the JPDB attribution card.
  ///
  /// In en, this message translates to:
  /// **'JPDB Frequency Dictionary'**
  String get aboutJpdbTitle;

  /// Description text for the JPDB attribution card.
  ///
  /// In en, this message translates to:
  /// **'Word frequency data is provided by the JPDB frequency dictionary, distributed via yomitan-dictionaries by Kuuuube.'**
  String get aboutJpdbDescription;

  /// Label before a linked data source URL in attribution text.
  ///
  /// In en, this message translates to:
  /// **'Data source: '**
  String get aboutDataSourceLabel;

  /// Label before a linked dictionary URL in attribution text.
  ///
  /// In en, this message translates to:
  /// **'Dictionary: '**
  String get aboutDictionaryLabel;

  /// Title for the JMdict and KANJIDIC attribution card.
  ///
  /// In en, this message translates to:
  /// **'JMdict, JMnedict & KANJIDIC'**
  String get aboutJmdictKanjidicTitle;

  /// Prefix text before the linked EDRDG name in the JMdict and KANJIDIC attribution card.
  ///
  /// In en, this message translates to:
  /// **'Japanese-multilingual dictionary data is provided by the JMdict/EDICT project and kanji dictionary data by the KANJIDIC project, both created by Jim Breen and the '**
  String get aboutJmdictKanjidicDescriptionPrefix;

  /// Label before a linked JMdict project URL in attribution text.
  ///
  /// In en, this message translates to:
  /// **'JMdict: '**
  String get aboutJmdictLabel;

  /// Label before a linked KANJIDIC project URL in attribution text.
  ///
  /// In en, this message translates to:
  /// **'KANJIDIC: '**
  String get aboutKanjidicLabel;

  /// Title for the epub.js attribution card.
  ///
  /// In en, this message translates to:
  /// **'epub.js'**
  String get aboutEpubJsTitle;

  /// Description text for the epub.js attribution card.
  ///
  /// In en, this message translates to:
  /// **'EPUB rendering is powered by epub.js, an open source JavaScript EPUB reader library.'**
  String get aboutEpubJsDescription;

  /// Part of speech label for nouns.
  ///
  /// In en, this message translates to:
  /// **'Noun'**
  String get dictionaryPartOfSpeechNoun;

  /// Part of speech label for pronouns.
  ///
  /// In en, this message translates to:
  /// **'Pronoun'**
  String get dictionaryPartOfSpeechPronoun;

  /// Part of speech label for prefixes.
  ///
  /// In en, this message translates to:
  /// **'Prefix'**
  String get dictionaryPartOfSpeechPrefix;

  /// Part of speech label for suffixes.
  ///
  /// In en, this message translates to:
  /// **'Suffix'**
  String get dictionaryPartOfSpeechSuffix;

  /// Part of speech label for counters.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get dictionaryPartOfSpeechCounter;

  /// Part of speech label for numeric terms.
  ///
  /// In en, this message translates to:
  /// **'Numeric'**
  String get dictionaryPartOfSpeechNumeric;

  /// Part of speech label for expressions.
  ///
  /// In en, this message translates to:
  /// **'Expression'**
  String get dictionaryPartOfSpeechExpression;

  /// Part of speech label for interjections.
  ///
  /// In en, this message translates to:
  /// **'Interjection'**
  String get dictionaryPartOfSpeechInterjection;

  /// Part of speech label for conjunctions.
  ///
  /// In en, this message translates to:
  /// **'Conjunction'**
  String get dictionaryPartOfSpeechConjunction;

  /// Part of speech label for particles.
  ///
  /// In en, this message translates to:
  /// **'Particle'**
  String get dictionaryPartOfSpeechParticle;

  /// Part of speech label for copulas.
  ///
  /// In en, this message translates to:
  /// **'Copula'**
  String get dictionaryPartOfSpeechCopula;

  /// Part of speech label for auxiliaries.
  ///
  /// In en, this message translates to:
  /// **'Auxiliary'**
  String get dictionaryPartOfSpeechAuxiliary;

  /// Part of speech label for auxiliary verbs.
  ///
  /// In en, this message translates to:
  /// **'Auxiliary verb'**
  String get dictionaryPartOfSpeechAuxiliaryVerb;

  /// Part of speech label for auxiliary adjectives.
  ///
  /// In en, this message translates to:
  /// **'Auxiliary adjective'**
  String get dictionaryPartOfSpeechAuxiliaryAdjective;

  /// Part of speech label for i-adjectives.
  ///
  /// In en, this message translates to:
  /// **'I-adjective'**
  String get dictionaryPartOfSpeechIAdjective;

  /// Part of speech label for na-adjectives.
  ///
  /// In en, this message translates to:
  /// **'Na-adjective'**
  String get dictionaryPartOfSpeechNaAdjective;

  /// Part of speech label for no-adjectives.
  ///
  /// In en, this message translates to:
  /// **'No-adjective'**
  String get dictionaryPartOfSpeechNoAdjective;

  /// Part of speech label for pre-noun adjectival terms.
  ///
  /// In en, this message translates to:
  /// **'Pre-noun adjectival'**
  String get dictionaryPartOfSpeechPreNounAdjectival;

  /// Part of speech label for adverbs.
  ///
  /// In en, this message translates to:
  /// **'Adverb'**
  String get dictionaryPartOfSpeechAdverb;

  /// Part of speech label for to-adverbs.
  ///
  /// In en, this message translates to:
  /// **'To-adverb'**
  String get dictionaryPartOfSpeechToAdverb;

  /// Part of speech label for adverbial nouns.
  ///
  /// In en, this message translates to:
  /// **'Adverbial noun'**
  String get dictionaryPartOfSpeechAdverbialNoun;

  /// Part of speech label for suru verbs.
  ///
  /// In en, this message translates to:
  /// **'Suru verb'**
  String get dictionaryPartOfSpeechSuruVerb;

  /// Part of speech label for kuru verbs.
  ///
  /// In en, this message translates to:
  /// **'Kuru verb'**
  String get dictionaryPartOfSpeechKuruVerb;

  /// Part of speech label for ichidan verbs.
  ///
  /// In en, this message translates to:
  /// **'Ichidan verb'**
  String get dictionaryPartOfSpeechIchidanVerb;

  /// Part of speech label for godan verbs.
  ///
  /// In en, this message translates to:
  /// **'Godan verb'**
  String get dictionaryPartOfSpeechGodanVerb;

  /// Part of speech label for zuru verbs.
  ///
  /// In en, this message translates to:
  /// **'Zuru verb'**
  String get dictionaryPartOfSpeechZuruVerb;

  /// Part of speech label for intransitive verbs.
  ///
  /// In en, this message translates to:
  /// **'Intransitive verb'**
  String get dictionaryPartOfSpeechIntransitiveVerb;

  /// Part of speech label for transitive verbs.
  ///
  /// In en, this message translates to:
  /// **'Transitive verb'**
  String get dictionaryPartOfSpeechTransitiveVerb;

  /// Label for time spent reading. Used under the hero tile for the selected period, and again in the activity heatmap's day detail sheet.
  ///
  /// In en, this message translates to:
  /// **'Reading time'**
  String get statsHeroReadingTime;

  /// Label for the number of characters read. Used under the hero tile for the selected period, and again in the activity heatmap's day detail sheet.
  ///
  /// In en, this message translates to:
  /// **'Characters read'**
  String get statsHeroCharactersRead;

  /// Label under the hero tile showing distinct vocabulary words first saved in the selected period.
  ///
  /// In en, this message translates to:
  /// **'Words added'**
  String get statsHeroWordsAdded;

  /// Stats format filter option that includes both EPUB books and manga.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get statsFormatAll;

  /// Stats format filter option limiting the charts to EPUB books.
  ///
  /// In en, this message translates to:
  /// **'EPUB'**
  String get statsFormatEpub;

  /// Stats format filter option limiting the charts to manga.
  ///
  /// In en, this message translates to:
  /// **'Manga'**
  String get statsFormatManga;

  /// Stats period selector option covering the trailing seven days.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get statsPeriodWeek;

  /// Stats period selector option covering the trailing thirty days.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get statsPeriodMonth;

  /// Stats period selector option covering the trailing twelve months.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get statsPeriodYear;

  /// Stats period selector option covering all recorded history.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get statsPeriodAll;

  /// Shown on the stats screen when the stored stats could not be read.
  ///
  /// In en, this message translates to:
  /// **'Reading stats aren\'t available right now.'**
  String get statsUnavailable;

  /// Title of the stats card showing a grid of the last twelve months, one cell per day, shaded by how long that day was read for.
  ///
  /// In en, this message translates to:
  /// **'Reading activity'**
  String get statsHeatmapTitle;

  /// Label at the light end of the activity heatmap's color scale, meaning less time read.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get statsHeatmapLegendLess;

  /// Label at the dark end of the activity heatmap's color scale, meaning more time read.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get statsHeatmapLegendMore;

  /// Label for the number of dictionary lookups made on a single day, in the activity heatmap's day detail sheet.
  ///
  /// In en, this message translates to:
  /// **'Lookups'**
  String get statsHeatmapLookups;

  /// Annotation above the bar of the longest reading day ever recorded, on the reading time chart. Factual and backward-looking, not congratulatory.
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get statsBestDayMarker;

  /// Pages turned in the selected period, shown as a plain figure in the characters-read card's header rather than as a second chart axis.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} page} other {{count} pages}}'**
  String statsVolumePageCount({required int count});

  /// Title of the stats card charting how often the reader looked a word up while reading.
  ///
  /// In en, this message translates to:
  /// **'Lookup rate'**
  String get statsLookupRateTitle;

  /// Subtitle under the lookup rate card's title, naming the unit the chart is plotted in.
  ///
  /// In en, this message translates to:
  /// **'Lookups per 1,000 characters'**
  String get statsLookupRateSubtitle;

  /// Title of the stats card charting the running count of distinct expressions the reader has saved.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary growth'**
  String get statsVocabGrowthTitle;

  /// Running total of distinct saved expressions, shown in the vocabulary growth chart's tooltip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} word} other {{count} words}}'**
  String statsVocabWordCount({required int count});

  /// A reading duration of an hour or longer, shown on the stats hero tile, the heatmap's day detail sheet and the reading-time chart's tooltips. Hours are never rolled up into days, so an all-time total reads 30h 5m. Whole hours keep the minute part (2h 0m) so the string does not change shape mid count-up. Languages that write durations differently should reorder or replace the unit markers freely.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String statsDurationHoursMinutes({required int hours, required int minutes});

  /// A reading duration under an hour, shown on the stats hero tile, the heatmap's day detail sheet and the reading-time chart's tooltips. Also carries the nothing-read case, which reads 0m.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String statsDurationMinutes({required int minutes});

  /// Error state title shown when a manga book fails to load; the exception details are shown below it.
  ///
  /// In en, this message translates to:
  /// **'Failed to load manga'**
  String get mangaReaderFailedToLoad;

  /// Empty state message shown when a loaded manga book contains no pages.
  ///
  /// In en, this message translates to:
  /// **'No pages found'**
  String get mangaReaderNoPages;

  /// Tooltip of the app bar button on the Book servers screen that pushes unsynced reading progress to every server.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get serverSettingsSyncNow;

  /// Subtitle of a server row on the Book servers screen: the server type (Komga or Kavita) and its base URL.
  ///
  /// In en, this message translates to:
  /// **'{serverType} · {baseUrl}'**
  String serverSettingsConnectionSubtitle({
    required String serverType,
    required String baseUrl,
  });

  /// Appended to a server row subtitle when the connection is switched off.
  ///
  /// In en, this message translates to:
  /// **'disabled'**
  String get serverSettingsDisabled;

  /// Tooltip of the server row button that matches books already on the device against the server by title and links them.
  ///
  /// In en, this message translates to:
  /// **'Link existing books'**
  String get serverSettingsLinkExisting;

  /// Tooltip of the server row button that opens the edit dialog.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get serverSettingsEdit;

  /// Explanation shown on the Book servers screen when no server has been added yet.
  ///
  /// In en, this message translates to:
  /// **'Connect a self-hosted Komga or Kavita server to browse and download its books, and keep reading progress in sync.'**
  String get serverSettingsEmptyHint;

  /// Row that opens the add-server dialog, and that dialog's title.
  ///
  /// In en, this message translates to:
  /// **'Add server'**
  String get serverSettingsAddServer;

  /// Snackbar shown while existing books are being matched against the server.
  ///
  /// In en, this message translates to:
  /// **'Matching your library…'**
  String get serverSettingsMatching;

  /// Snackbar shown when matching existing books against the server linked nothing new.
  ///
  /// In en, this message translates to:
  /// **'No new matches found — books can also be linked from the server browser'**
  String get serverSettingsNoMatches;

  /// Snackbar shown after matching existing books against the server; count is the number of books linked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {Linked 1 book and synced its progress} other {Linked {count} books and synced their progress}}'**
  String serverSettingsLinkedCount({required int count});

  /// Snackbar shown when matching existing books against the server threw; error is the exception text.
  ///
  /// In en, this message translates to:
  /// **'Linking failed: {reason}'**
  String serverSettingsLinkFailed({required String reason});

  /// Snackbar shown while Sync now pushes reading progress to every server.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get serverSettingsSyncing;

  /// Sync now result when some pushes failed; pushed and failed are book counts.
  ///
  /// In en, this message translates to:
  /// **'Synced {pushed} books, {failed} failed'**
  String serverSettingsSyncedWithFailures({
    required int pushed,
    required int failed,
  });

  /// Sync now result when every push succeeded; count is the number of books pushed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {Synced 1 book} other {Synced {count} books}}'**
  String serverSettingsSynced({required int count});

  /// Sync now result when no book had unsynced reading progress.
  ///
  /// In en, this message translates to:
  /// **'Everything already in sync'**
  String get serverSettingsAlreadyInSync;

  /// Title of the server connection dialog when editing an existing server.
  ///
  /// In en, this message translates to:
  /// **'Edit server'**
  String get serverDialogEditTitle;

  /// Label of the server connection dialog's name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get serverDialogNameLabel;

  /// Placeholder of the server connection dialog's name field.
  ///
  /// In en, this message translates to:
  /// **'My server'**
  String get serverDialogNameHint;

  /// Label of the server connection dialog's URL field.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get serverDialogUrlLabel;

  /// Placeholder of the server connection dialog's URL field, showing the expected shape of the address.
  ///
  /// In en, this message translates to:
  /// **'https://server:port'**
  String get serverDialogUrlHint;

  /// Label of the server connection dialog's credential field for Kavita, which only accepts an API key.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get serverDialogSecretLabel;

  /// Label of the server connection dialog's credential field for Komga, which accepts an API key or a username and password separated by a colon.
  ///
  /// In en, this message translates to:
  /// **'API key (or user:password)'**
  String get serverDialogSecretLabelKomga;

  /// Placeholder of the credential field when editing an existing server: an empty field keeps the stored credential.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to keep current'**
  String get serverDialogSecretKeepHint;

  /// Label of the switch in the server connection dialog that turns the connection on or off.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get serverDialogEnabled;

  /// Label of the switch in the server connection dialog that makes Mekuru accept this server's self-signed (untrusted) TLS certificate.
  ///
  /// In en, this message translates to:
  /// **'Accept self-signed certificate'**
  String get serverDialogAllowSelfSigned;

  /// Explanation under the self-signed certificate switch in the server connection dialog (Android: downloads from such a server still run in the background).
  ///
  /// In en, this message translates to:
  /// **'For an https:// server that uses its own certificate. Mekuru then accepts any certificate this server presents.'**
  String get serverDialogAllowSelfSignedSubtitle;

  /// Result shown in the server connection dialog after a successful connection test.
  ///
  /// In en, this message translates to:
  /// **'Connection OK'**
  String get serverDialogConnectionOk;

  /// Result shown in the server connection dialog after a failed connection test; error is the exception text.
  ///
  /// In en, this message translates to:
  /// **'Failed: {reason}'**
  String serverDialogConnectionFailed({required String reason});

  /// Button in the server connection dialog that tests the connection with the entered URL and credential.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get serverDialogTest;

  /// Title of the confirmation dialog for removing a server connection.
  ///
  /// In en, this message translates to:
  /// **'Remove server?'**
  String get serverDialogRemoveTitle;

  /// Body of the confirmation dialog for removing a server connection, reassuring that local data is kept.
  ///
  /// In en, this message translates to:
  /// **'Downloaded books and reading progress stay on this device — only the server link is removed.'**
  String get serverDialogRemoveBody;

  /// Empty state when a server reports no libraries.
  ///
  /// In en, this message translates to:
  /// **'No libraries on this server'**
  String get serverBrowseNoLibraries;

  /// Placeholder of the series search field when browsing a server library.
  ///
  /// In en, this message translates to:
  /// **'Search this server'**
  String get serverBrowseSearchHint;

  /// Empty state when a server library (or a search in it) has no series.
  ///
  /// In en, this message translates to:
  /// **'No series found'**
  String get serverBrowseNoSeries;

  /// Subtitle of a series row when browsing a server: how many books the series holds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} book} other {{count} books}}'**
  String serverBrowseBookCount({required int count});

  /// Title of the dialog shown when a server book to download has the same title as an unlinked book on the device.
  ///
  /// In en, this message translates to:
  /// **'This book is already on your device'**
  String get serverBrowseAlreadyInLibraryTitle;

  /// Body of the same-title dialog, offering to link the local copy instead of downloading; title is the local book's title.
  ///
  /// In en, this message translates to:
  /// **'Link \"{title}\" to sync its reading progress with the server, or download a separate copy.'**
  String serverBrowseAlreadyInLibraryBody({required String title});

  /// Same-title dialog button that downloads a separate copy from the server.
  ///
  /// In en, this message translates to:
  /// **'Download anyway'**
  String get serverBrowseDownloadAnyway;

  /// Same-title dialog button that links the local book to the server book instead of downloading.
  ///
  /// In en, this message translates to:
  /// **'Link existing copy'**
  String get serverBrowseLinkExistingCopy;

  /// Snackbar shown after linking a local book to a server book; title is the book title.
  ///
  /// In en, this message translates to:
  /// **'Linked \"{title}\"'**
  String serverBrowseLinked({required String title});

  /// Snackbar shown after a book from a server or the Free books screen was downloaded and imported; title is the book title.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" added to library!'**
  String serverBrowseAddedToLibrary({required String title});

  /// Snackbar shown when downloading a server book threw; error is the exception text.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {reason}'**
  String serverBrowseDownloadFailed({required String reason});

  /// Snack bar after a server book download was stopped, by the user (e.g. from the system Live Activity) or by iOS.
  ///
  /// In en, this message translates to:
  /// **'Download stopped'**
  String get serverBrowseDownloadStopped;

  /// Error shown when a server's TLS certificate is rejected (e.g. self-signed with the switch off); names the switch that accepts it.
  ///
  /// In en, this message translates to:
  /// **'The server\'s certificate isn\'t trusted. If it uses its own (self-signed) certificate, turn on \"Accept self-signed certificate\".'**
  String get serverCertificateUntrusted;

  /// Why a Komga or Kavita request failed when the server rejected the credentials (HTTP 401 or 403). Shown on its own or as {error} in messages like 'Failed: {error}'.
  ///
  /// In en, this message translates to:
  /// **'The server rejected the API key or password.'**
  String get serverErrorSignInRejected;

  /// Why a Komga or Kavita request failed when it never reached the server (no connection, refused, timed out). Shown on its own or as {error} in messages like 'Failed: {error}'.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check the URL and your connection.'**
  String get serverErrorUnreachable;

  /// Why a Komga or Kavita request failed when the server answered with another HTTP error status, e.g. 404 or 500. Shown on its own or as {error} in messages like 'Failed: {error}'.
  ///
  /// In en, this message translates to:
  /// **'The server returned error {status}.'**
  String serverErrorStatus({required int status});

  /// iOS Live Activity text while server book downloads run in the background.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Downloading 1 book} other{Downloading {count} books}}'**
  String backgroundWorkDownloading({required int count});

  /// iOS Live Activity text while OCR scans run in the background.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Recognizing text in 1 book} other{Recognizing text in {count} books}}'**
  String backgroundWorkScanning({required int count});

  /// iOS Live Activity subtitle: how far the background work is.
  ///
  /// In en, this message translates to:
  /// **'{percent}% done'**
  String backgroundWorkPercent({required int percent});

  /// Snackbar shown when tapping a server book marked as downloaded whose local copy has since been deleted.
  ///
  /// In en, this message translates to:
  /// **'Book is no longer on this device'**
  String get serverBrowseBookGone;

  /// Snackbar shown after sync found that a linked book no longer exists on its server (rescanned or rebuilt server) and unlinked it; title is the local book's title.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is no longer on the server, so it stopped syncing. Link it again from the server\'s book list.'**
  String serverLinkDropped({required String title});

  /// Empty state when a server series has no books.
  ///
  /// In en, this message translates to:
  /// **'No books in this series'**
  String get serverBrowseNoBooks;

  /// Subtitle of an image-archive book row when browsing a server: its page count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} page} other {{count} pages}}'**
  String serverBrowsePageCount({required int count});

  /// File-type badge on the reading data backup card.
  ///
  /// In en, this message translates to:
  /// **'.mekuru'**
  String get backupReadingDataBadge;

  /// File-type badge on the full backup card.
  ///
  /// In en, this message translates to:
  /// **'.zip'**
  String get backupFullBadge;

  /// Shown when a zip is picked in the reading data importer.
  ///
  /// In en, this message translates to:
  /// **'This is a .zip file, not a reading data backup. If it is a Mekuru full backup, use Restore full backup instead.'**
  String get backupWrongKindFullBackup;

  /// Shown when a .mekuru file is picked in the full backup restore.
  ///
  /// In en, this message translates to:
  /// **'This is a reading data backup (.mekuru), not a full backup. Use Import reading data instead.'**
  String get backupWrongKindReadingData;

  /// Header of the full backup card.
  ///
  /// In en, this message translates to:
  /// **'Full backup'**
  String get backupFullSectionTitle;

  /// Summary text on the full backup card.
  ///
  /// In en, this message translates to:
  /// **'Everything in one large .zip file: books, manga, dictionaries, fonts, settings and reading data. Restoring it replaces everything in Mekuru on this device; other apps and files are untouched. Manual only.'**
  String get backupFullScopeBody;

  /// Limitations text on the full backup card (Android). The OCR models are the on-device manga-ocr pack and the NDL scanned-book model; the translation models are the offline translation downloads.
  ///
  /// In en, this message translates to:
  /// **'Not included: the downloaded KanjiVG stroke order data, OCR models and translation models (download them again from Settings) and the reading data backup history.'**
  String get backupFullNotIncluded;

  /// iOS: limitations text on the full backup card. Like backupFullNotIncluded without the translation models: iOS translates with Apple's language packs, which Mekuru does not download.
  ///
  /// In en, this message translates to:
  /// **'Not included: the downloaded KanjiVG stroke order data and OCR models (download them again from Settings) and the reading data backup history.'**
  String get backupFullNotIncludedIos;

  /// Title of the export full backup action.
  ///
  /// In en, this message translates to:
  /// **'Export full backup (.zip)…'**
  String get backupFullExportTitle;

  /// Subtitle of the export full backup action.
  ///
  /// In en, this message translates to:
  /// **'Choose a folder. The file can be several gigabytes; the backup keeps running in the background and shows its progress in a notification.'**
  String get backupFullExportSubtitle;

  /// Title of the restore full backup action.
  ///
  /// In en, this message translates to:
  /// **'Restore full backup (.zip)…'**
  String get backupFullRestoreTitle;

  /// Subtitle of the restore full backup action.
  ///
  /// In en, this message translates to:
  /// **'Replaces everything in Mekuru on this device with the contents of a full backup. Runs in the background; Mekuru closes once the files are copied.'**
  String get backupFullRestoreSubtitle;

  /// Warning chip on the restore full backup action.
  ///
  /// In en, this message translates to:
  /// **'Replaces Mekuru\'s data'**
  String get backupFullReplacesChip;

  /// Progress dialog title while clearing old staging data.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get backupFullProgressPreparing;

  /// Progress dialog byte counter; both values are preformatted sizes.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String backupFullProgressBytes({required String done, required String total});

  /// Snackbar after a successful export; size is preformatted.
  ///
  /// In en, this message translates to:
  /// **'Full backup saved ({size})'**
  String backupFullExported({required String size});

  /// Snackbar after an export that skipped unreadable files.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {Full backup saved; {count} file could not be read and was skipped} other {Full backup saved; {count} files could not be read and were skipped}}'**
  String backupFullExportedWithSkipped({required int count});

  /// Snackbar after the user cancels an export or restore.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. Nothing was changed.'**
  String get backupFullCancelled;

  /// Error when a full backup is started during an import.
  ///
  /// In en, this message translates to:
  /// **'A book import is still running. Wait for it to finish, then try again.'**
  String get backupFullBusy;

  /// Error when the device lacks space; size is preformatted.
  ///
  /// In en, this message translates to:
  /// **'Not enough free space on this device. About {size} more is needed.'**
  String backupFullNotEnoughSpace({required String size});

  /// Error when the archive comes from a newer app version.
  ///
  /// In en, this message translates to:
  /// **'This full backup was made with Mekuru {version}. Update Mekuru, then try again.'**
  String backupFullTooNew({required String version});

  /// Error when the picked zip has no Mekuru manifest.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Mekuru full backup.'**
  String get backupFullInvalid;

  /// Error when a staged restore already exists.
  ///
  /// In en, this message translates to:
  /// **'A previous full restore is still waiting to finish. Close Mekuru completely and reopen it first.'**
  String get backupFullPendingRestore;

  /// Full backup page: a backup that stopped, when there is nothing more specific to say. Shown on its own, or as the first sentence of backupFullJobPaused.
  ///
  /// In en, this message translates to:
  /// **'The full backup stopped before it finished.'**
  String get backupFullFailed;

  /// Full backup page: a restore that stopped, when there is nothing more specific to say. Shown on its own, or as the first sentence of backupFullJobPaused or backupFullRestoreBootFailed.
  ///
  /// In en, this message translates to:
  /// **'The full restore stopped before it finished.'**
  String get backupFullRestoreFailed;

  /// Full backup page: the backup stopped because Mekuru can no longer write to the folder the user picked for it (it was removed, or access to it was taken away).
  ///
  /// In en, this message translates to:
  /// **'Mekuru can no longer write to the folder you chose. Start the backup again and pick a folder.'**
  String get backupFullFailedFolder;

  /// Full backup page: the half-written backup file (its name ends in .partial) disappeared from the chosen folder before the backup finished.
  ///
  /// In en, this message translates to:
  /// **'The unfinished backup file was moved or deleted. Start the backup again and leave the file where it is until it finishes.'**
  String get backupFullFailedFileMoved;

  /// Full backup page: reading or writing a file on the device failed during a backup or restore, most often because storage is full.
  ///
  /// In en, this message translates to:
  /// **'Mekuru couldn\'t read or write a file on this device. Make sure there is enough free space, then try again.'**
  String get backupFullFailedStorage;

  /// Full backup page: the restore stopped because the backup .zip the user picked can no longer be opened (moved, deleted, or access to it taken away).
  ///
  /// In en, this message translates to:
  /// **'Mekuru can no longer open the backup file. Check that it is still where you picked it from, then start the restore again.'**
  String get backupFullFailedSource;

  /// Full backup page: the backup or restore was interrupted several times in a row without making progress (for example the system kept closing Mekuru), so Mekuru ended it. 'It' is the backup or the restore; the page title says which.
  ///
  /// In en, this message translates to:
  /// **'It kept stopping without getting any further, so Mekuru ended it. Try again.'**
  String get backupFullFailedStuck;

  /// First sentence of backupFullRestoreBootFailed: files a full restore had already copied were missing when Mekuru started to apply it.
  ///
  /// In en, this message translates to:
  /// **'Some of the files copied for the restore were missing. Restore the backup again.'**
  String get backupFullFailedStaging;

  /// Title of the first restore confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Review full backup'**
  String get backupFullReviewTitle;

  /// Label above the archive contents in the review dialog.
  ///
  /// In en, this message translates to:
  /// **'In this file'**
  String get backupFullReviewInFile;

  /// Archive provenance line in the review dialog.
  ///
  /// In en, this message translates to:
  /// **'Created {date} with Mekuru {version}'**
  String backupFullReviewCreated({
    required String date,
    required String version,
  });

  /// Book count fragment used in the restore dialogs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} book} other {{count} books}}'**
  String backupFullCountBooks({required int count});

  /// Dictionary count fragment used in the restore dialogs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} dictionary} other {{count} dictionaries}}'**
  String backupFullCountDictionaries({required int count});

  /// Note in the review dialog about manga whose pages were copied from a linked folder.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} manga was linked from a folder outside Mekuru. Its pages are in this backup and will be stored inside Mekuru.} other {{count} manga were linked from folders outside Mekuru. Their pages are in this backup and will be stored inside Mekuru.}}'**
  String backupFullReviewExternalManga({required int count});

  /// Label above the current device contents in the review dialog.
  ///
  /// In en, this message translates to:
  /// **'In Mekuru on this device now'**
  String get backupFullReviewOnDevice;

  /// Button that moves from the review dialog to the replace dialog.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get backupFullReviewContinue;

  /// Title of the second (destructive) restore confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete Mekuru\'s data and replace it?'**
  String get backupFullReplaceTitle;

  /// Body of the destructive confirmation; counts are preformatted fragments.
  ///
  /// In en, this message translates to:
  /// **'Everything currently in Mekuru on this device will be deleted: {books}, {dictionaries}, and all Mekuru settings and reading data. Nothing outside Mekuru is touched. This cannot be undone. Mekuru will close; reopen it to finish.'**
  String backupFullReplaceBody({
    required String books,
    required String dictionaries,
  });

  /// Checkbox that unlocks the destructive confirm button.
  ///
  /// In en, this message translates to:
  /// **'I understand that Mekuru\'s data on this device will be deleted'**
  String get backupFullReplaceAcknowledge;

  /// Destructive confirm button label.
  ///
  /// In en, this message translates to:
  /// **'Delete Mekuru data and replace'**
  String get backupFullReplaceConfirm;

  /// Title of the dialog shown once the restore is staged.
  ///
  /// In en, this message translates to:
  /// **'Mekuru will close now'**
  String get backupFullRestartTitle;

  /// Body of the dialog shown once the restore is staged.
  ///
  /// In en, this message translates to:
  /// **'The full backup is ready. Mekuru closes to finish restoring; open it again to continue with your restored library.'**
  String get backupFullRestartBody;

  /// Button that exits the app to finish the restore.
  ///
  /// In en, this message translates to:
  /// **'Close Mekuru'**
  String get backupFullRestartButton;

  /// iOS: subtitle of the full-backup export tile. The job runs inside the open app and the file is saved through the document picker at the end.
  ///
  /// In en, this message translates to:
  /// **'The file can be several gigabytes. Keep Mekuru open while it is written; you choose where to save it at the end.'**
  String get backupFullExportSubtitleIos;

  /// iOS: subtitle of the full-restore tile. The app reloads in place at the end.
  ///
  /// In en, this message translates to:
  /// **'Replaces everything in Mekuru on this device with the contents of a full backup. Keep Mekuru open while the files are copied; it reloads at the end.'**
  String get backupFullRestoreSubtitleIos;

  /// iOS: body of the destructive confirmation; counts are preformatted fragments.
  ///
  /// In en, this message translates to:
  /// **'Everything currently in Mekuru on this device will be deleted: {books}, {dictionaries}, and all Mekuru settings and reading data. Nothing outside Mekuru is touched. This cannot be undone. Mekuru reloads at the end to finish.'**
  String backupFullReplaceBodyIos({
    required String books,
    required String dictionaries,
  });

  /// iOS: title shown once the restore is staged. The app reloads in place instead of closing.
  ///
  /// In en, this message translates to:
  /// **'Mekuru will reload now'**
  String get backupFullReloadTitle;

  /// iOS: body shown once the restore is staged.
  ///
  /// In en, this message translates to:
  /// **'The full backup is ready. Mekuru reloads to finish restoring, then opens your restored library.'**
  String get backupFullReloadBody;

  /// iOS: button that reloads the app in place to finish the restore.
  ///
  /// In en, this message translates to:
  /// **'Reload Mekuru'**
  String get backupFullReloadButton;

  /// Snackbar on the first launch after a successful full restore.
  ///
  /// In en, this message translates to:
  /// **'Full restore complete'**
  String get backupFullRestoreComplete;

  /// Snackbar on the first launch after a full restore that could not be applied; everything from before the restore is still there. {reason} is a whole sentence with its own full stop saying what went wrong, such as backupFullFailedStaging or backupFullRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'{reason} Your previous data was kept.'**
  String backupFullRestoreBootFailed({required String reason});

  /// Title of the full-screen page shown while a full backup runs.
  ///
  /// In en, this message translates to:
  /// **'Backing up'**
  String get backupFullJobExportTitle;

  /// Title of the full-screen page shown while a full restore runs.
  ///
  /// In en, this message translates to:
  /// **'Restoring'**
  String get backupFullJobRestoreTitle;

  /// Phase line on the job page while the archive is written.
  ///
  /// In en, this message translates to:
  /// **'Writing backup…'**
  String get backupFullJobPhaseWriting;

  /// Phase line on the job page while a resumed restore re-reads what it already extracted.
  ///
  /// In en, this message translates to:
  /// **'Checking files already copied…'**
  String get backupFullJobPhaseChecking;

  /// Phase line on the job page while the archive is unpacked.
  ///
  /// In en, this message translates to:
  /// **'Copying files…'**
  String get backupFullJobPhaseExtracting;

  /// Phase line on the job page while the last records are written.
  ///
  /// In en, this message translates to:
  /// **'Finishing…'**
  String get backupFullJobPhaseFinishing;

  /// Phase line on the job page while a paused job is being restarted.
  ///
  /// In en, this message translates to:
  /// **'Resuming…'**
  String get backupFullJobPhaseResuming;

  /// Full backup page: the backup or restore stopped and starts again on the next launch. {reason} is a whole sentence with its own full stop saying what went wrong, such as backupFullFailed or backupFullFailedStorage.
  ///
  /// In en, this message translates to:
  /// **'{reason} Mekuru will try again when you reopen it.'**
  String backupFullJobPaused({required String reason});

  /// Explains on the job page that the job survives leaving the app.
  ///
  /// In en, this message translates to:
  /// **'This keeps running if you leave Mekuru. Progress also shows in your notifications.'**
  String get backupFullJobBackgroundHint;

  /// iOS: shown on the job page instead of backupFullJobBackgroundHint. The job runs inside the open app, which keeps the screen on; there is no notification.
  ///
  /// In en, this message translates to:
  /// **'Keep Mekuru open on screen until this finishes. The screen stays on while it runs.'**
  String get backupFullJobBackgroundHintIos;

  /// Inline confirmation before cancelling a running full backup.
  ///
  /// In en, this message translates to:
  /// **'Stop the backup? What has been written so far will be deleted.'**
  String get backupFullJobCancelConfirmExport;

  /// Inline confirmation before cancelling a running full restore.
  ///
  /// In en, this message translates to:
  /// **'Stop the restore? Nothing in Mekuru has changed yet; the copied files will be deleted.'**
  String get backupFullJobCancelConfirmRestore;

  /// Dismisses the cancel confirmation on the job page.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get backupFullJobKeepGoing;

  /// Confirms cancelling the job on the job page.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get backupFullJobStop;

  /// Acknowledges a finished full backup on the job page.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get backupFullJobDone;

  /// Full backup job page, iOS: opens the picker that moves the finished zip out of the app
  ///
  /// In en, this message translates to:
  /// **'Save backup…'**
  String get backupFullSaveButton;

  /// Acknowledges a cancelled or failed job on the job page.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get backupFullJobClose;

  /// Shown when the storage provider refused to give the finished archive its final name.
  ///
  /// In en, this message translates to:
  /// **'The file was saved with a temporary name ending in .partial. Rename it to end in .zip before restoring from it.'**
  String get backupFullJobRenameFailed;

  /// Shown when a picked zip has no end record (a truncated copy).
  ///
  /// In en, this message translates to:
  /// **'This file is incomplete or damaged. Copy it again from where it was saved.'**
  String get backupFullIncomplete;

  /// Furigana mode segment, export option and settings row title for the WaniKani-driven mode.
  ///
  /// In en, this message translates to:
  /// **'WaniKani'**
  String get readerFuriganaWanikani;

  /// Label of the WaniKani SRS-stage threshold row; the current stage name follows it.
  ///
  /// In en, this message translates to:
  /// **'Hide furigana at'**
  String get readerFuriganaWanikaniStageTitle;

  /// WaniKani SRS stage option: Apprentice and above (WaniKani's own English stage name).
  ///
  /// In en, this message translates to:
  /// **'Apprentice and up'**
  String get wanikaniStageApprentice;

  /// WaniKani SRS stage option: Guru and above (WaniKani's own English stage name).
  ///
  /// In en, this message translates to:
  /// **'Guru and up'**
  String get wanikaniStageGuru;

  /// WaniKani SRS stage option: Master and above (WaniKani's own English stage name).
  ///
  /// In en, this message translates to:
  /// **'Master and up'**
  String get wanikaniStageMaster;

  /// WaniKani SRS stage option: Enlightened and above (WaniKani's own English stage name).
  ///
  /// In en, this message translates to:
  /// **'Enlightened and up'**
  String get wanikaniStageEnlightened;

  /// WaniKani SRS stage option: Burned only (WaniKani's own English stage name).
  ///
  /// In en, this message translates to:
  /// **'Burned'**
  String get wanikaniStageBurned;

  /// Button under the furigana mode row when WaniKani is selected but no account is linked; opens the WaniKani settings screen.
  ///
  /// In en, this message translates to:
  /// **'Link your WaniKani account'**
  String get readerFuriganaWanikaniLinkPrompt;

  /// Subtitle of the WaniKani row on the settings screen while no account is linked.
  ///
  /// In en, this message translates to:
  /// **'Hide furigana for kanji you\'ve learned'**
  String get settingsWanikaniSubtitle;

  /// Status line naming the linked WaniKani account.
  ///
  /// In en, this message translates to:
  /// **'Linked as {username}'**
  String settingsWanikaniLinkedAs({required String username});

  /// Explanation at the top of the WaniKani settings screen.
  ///
  /// In en, this message translates to:
  /// **'Paste a WaniKani API token (a read-only token is enough). Mekuru downloads the SRS stage of every kanji and hides furigana for words made only of kanji you know.'**
  String get wanikaniSettingsIntro;

  /// Label of the WaniKani API token text field.
  ///
  /// In en, this message translates to:
  /// **'API token'**
  String get wanikaniSettingsTokenLabel;

  /// Button that opens the WaniKani personal access tokens page in the browser.
  ///
  /// In en, this message translates to:
  /// **'Get an API token'**
  String get wanikaniSettingsGetToken;

  /// Button that validates the pasted token and links the WaniKani account.
  ///
  /// In en, this message translates to:
  /// **'Link account'**
  String get wanikaniSettingsLink;

  /// Button (and confirmation title) that removes the WaniKani link.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get wanikaniSettingsUnlink;

  /// Body of the unlink confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Unlink WaniKani? Mekuru forgets the token and the kanji list.'**
  String get wanikaniSettingsUnlinkConfirm;

  /// Button that refreshes the kanji stages from WaniKani immediately.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get wanikaniSettingsSyncNow;

  /// Status line under the linked account: the WaniKani level and how many kanji have a synced SRS stage.
  ///
  /// In en, this message translates to:
  /// **'Level {level} · {count} kanji synced'**
  String wanikaniSettingsStatus({required int level, required int count});

  /// When the kanji stages were last refreshed; time is a localized date and time.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String wanikaniSettingsLastSynced({required String time});

  /// Shown when a backup restored the kanji list but the API token (never backed up) is missing.
  ///
  /// In en, this message translates to:
  /// **'Kanji list restored from a backup. Link again to keep it updated.'**
  String get wanikaniSettingsRestoredNoToken;

  /// Caption at the bottom of the WaniKani settings screen pointing to the reader's furigana setting.
  ///
  /// In en, this message translates to:
  /// **'Pick WaniKani under Furigana in the reader settings to choose which kanji are hidden.'**
  String get wanikaniSettingsThresholdCaption;

  /// Snackbar after a successful manual WaniKani sync.
  ///
  /// In en, this message translates to:
  /// **'Synced {count} kanji'**
  String wanikaniSettingsSyncDone({required int count});

  /// Error when WaniKani answers 401 for the pasted or stored token.
  ///
  /// In en, this message translates to:
  /// **'WaniKani rejected this token. Create a new one and try again.'**
  String get wanikaniErrorTokenInvalid;

  /// Error when the WaniKani API is unreachable or times out.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach WaniKani. Check your connection.'**
  String get wanikaniErrorNetwork;

  /// Error when WaniKani answers 429.
  ///
  /// In en, this message translates to:
  /// **'WaniKani is rate limiting requests. Try again in a minute.'**
  String get wanikaniErrorRateLimited;

  /// Error for any other WaniKani sync failure.
  ///
  /// In en, this message translates to:
  /// **'WaniKani sync failed. Try again later.'**
  String get wanikaniErrorGeneric;

  /// Furigana export coverage option: annotate only words containing kanji below the WaniKani threshold.
  ///
  /// In en, this message translates to:
  /// **'Kanji not yet known on WaniKani'**
  String get libraryExportFuriganaWanikani;

  /// Title of the bottom sheet that picks the WaniKani SRS-stage threshold.
  ///
  /// In en, this message translates to:
  /// **'Hide furigana for kanji at'**
  String get readerFuriganaWanikaniStagePickerTitle;

  /// On-device manga OCR: localOcrRecognize
  ///
  /// In en, this message translates to:
  /// **'Recognize text'**
  String get localOcrRecognize;

  /// Tooltip of the reader's OCR button: a tap scans the visible page, a long press opens the options sheet. Touch users rarely see it, so screen readers are its main audience.
  ///
  /// In en, this message translates to:
  /// **'Recognize this page. Long press for more options'**
  String get localOcrRecognizeQuick;

  /// Snack bar after a one-tap scan starts with the on-device engine. pages is a comma-separated list of page numbers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Recognizing page {pages} on device} other{Recognizing pages {pages} on device}}'**
  String localOcrQuickStartedOnDevice({
    required int count,
    required String pages,
  });

  /// Snack bar after a one-tap scan is sent to the user's own OCR server. pages is a comma-separated list of page numbers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Recognizing page {pages} on your OCR server} other{Recognizing pages {pages} on your OCR server}}'**
  String localOcrQuickStartedRemote({
    required int count,
    required String pages,
  });

  /// Snack bar action in the manga reader that opens the OCR options sheet (engine, page or entire manga, replace).
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get localOcrOptions;

  /// Snack bar after a one-tap scan when every visible page is already recognized; its action offers to replace.
  ///
  /// In en, this message translates to:
  /// **'This page already has OCR'**
  String get localOcrAlreadyDone;

  /// On-device manga OCR: localOcrOnDevice
  ///
  /// In en, this message translates to:
  /// **'On device'**
  String get localOcrOnDevice;

  /// On-device manga OCR: localOcrOnDeviceSubtitle
  ///
  /// In en, this message translates to:
  /// **'Offline after downloading the models'**
  String get localOcrOnDeviceSubtitle;

  /// On-device manga OCR on iOS (Apple Vision, no model download): subtitle
  ///
  /// In en, this message translates to:
  /// **'Offline, with Apple\'s text recognition. The scan keeps going after you leave Mekuru and pauses if iOS stops it.'**
  String get localOcrOnDeviceSubtitleIos;

  /// On-device manga OCR: localOcrRemote
  ///
  /// In en, this message translates to:
  /// **'Remote'**
  String get localOcrRemote;

  /// On-device manga OCR: localOcrRemoteSubtitle
  ///
  /// In en, this message translates to:
  /// **'Uses your OCR server and its existing access requirements'**
  String get localOcrRemoteSubtitle;

  /// On-device manga OCR: localOcrEntireManga
  ///
  /// In en, this message translates to:
  /// **'Entire manga'**
  String get localOcrEntireManga;

  /// On-device manga OCR: localOcrThisPage
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String localOcrThisPage({required int page});

  /// On-device manga OCR: localOcrCoverage
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} pages already have OCR'**
  String localOcrCoverage({required int done, required int total});

  /// On-device manga OCR: localOcrMissingOnly
  ///
  /// In en, this message translates to:
  /// **'Only pages without OCR'**
  String get localOcrMissingOnly;

  /// On-device manga OCR: localOcrReplace
  ///
  /// In en, this message translates to:
  /// **'Replace existing OCR'**
  String get localOcrReplace;

  /// On-device manga OCR: localOcrReplaceDescription
  ///
  /// In en, this message translates to:
  /// **'Existing results are kept until each replacement succeeds. Completed replacements are kept if you cancel.'**
  String get localOcrReplaceDescription;

  /// On-device manga OCR: localOcrChargingOnly
  ///
  /// In en, this message translates to:
  /// **'Only while charging'**
  String get localOcrChargingOnly;

  /// On-device manga OCR: localOcrStartPages
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Recognize 1 page} other{Recognize {count} pages}}'**
  String localOcrStartPages({required int count});

  /// On-device manga OCR: localOcrNothingToDo
  ///
  /// In en, this message translates to:
  /// **'The selected pages already have OCR. Choose Replace existing OCR to scan them again.'**
  String get localOcrNothingToDo;

  /// On-device manga OCR: localOcrModelTitle
  ///
  /// In en, this message translates to:
  /// **'Japanese manga OCR — manga-ocr'**
  String get localOcrModelTitle;

  /// On-device manga OCR: localOcrModelDescription
  ///
  /// In en, this message translates to:
  /// **'Recognize Japanese manga offline. Page images stay on your device. Using it needs Mekuru Pro, but anyone can download the models to test their device first.'**
  String get localOcrModelDescription;

  /// Downloads screen, iOS: the optional manga-ocr model pack
  ///
  /// In en, this message translates to:
  /// **'Optional. Apple\'s text recognition finds and reads manga text without it; with it, manga-ocr reads the text more accurately. Page images stay on your device.'**
  String get localOcrModelDescriptionIos;

  /// On-device manga OCR: localOcrDownloadSize
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} downloaded'**
  String localOcrDownloadSize({required String done, required String total});

  /// On-device manga OCR: localOcrDownloadRequired
  ///
  /// In en, this message translates to:
  /// **'Download the OCR models in Settings → Downloads, then return here to start.'**
  String get localOcrDownloadRequired;

  /// On-device manga OCR: dialog body shown from the reader when the models are not installed yet, before opening Downloads.
  ///
  /// In en, this message translates to:
  /// **'On-device OCR needs its models downloaded first. Open Downloads to get them, then come back and tap OCR again.'**
  String get localOcrModelsMissingBody;

  /// On-device manga OCR: localOcrModelReady
  ///
  /// In en, this message translates to:
  /// **'Models installed · works offline'**
  String get localOcrModelReady;

  /// On-device manga OCR: localOcrModelVerifying
  ///
  /// In en, this message translates to:
  /// **'Verifying model files…'**
  String get localOcrModelVerifying;

  /// On-device manga OCR: localOcrUnsupported
  ///
  /// In en, this message translates to:
  /// **'On-device OCR requires a supported 64-bit ARM Android device. Remote OCR remains available.'**
  String get localOcrUnsupported;

  /// On-device manga OCR: localOcrPause
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get localOcrPause;

  /// On-device manga OCR: localOcrResume
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get localOcrResume;

  /// On-device manga OCR: localOcrCancelJob
  ///
  /// In en, this message translates to:
  /// **'Cancel scan'**
  String get localOcrCancelJob;

  /// On-device manga OCR: localOcrCancelDescription
  ///
  /// In en, this message translates to:
  /// **'Stop this scan and remove its remaining work? Completed OCR will be kept.'**
  String get localOcrCancelDescription;

  /// On-device manga OCR: localOcrPaused
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get localOcrPaused;

  /// On-device manga OCR: localOcrQueued
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get localOcrQueued;

  /// On-device manga OCR: localOcrPreparing
  ///
  /// In en, this message translates to:
  /// **'Preparing models…'**
  String get localOcrPreparing;

  /// On-device manga OCR: localOcrDetecting
  ///
  /// In en, this message translates to:
  /// **'Finding text…'**
  String get localOcrDetecting;

  /// On-device manga OCR: localOcrRecognizing
  ///
  /// In en, this message translates to:
  /// **'Recognizing text…'**
  String get localOcrRecognizing;

  /// On-device manga OCR: localOcrPausing
  ///
  /// In en, this message translates to:
  /// **'Pausing…'**
  String get localOcrPausing;

  /// On-device manga OCR: localOcrCancelling
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get localOcrCancelling;

  /// On-device manga OCR: localOcrCancelled
  ///
  /// In en, this message translates to:
  /// **'Scan cancelled · completed OCR kept'**
  String get localOcrCancelled;

  /// On-device manga OCR: localOcrCompleted
  ///
  /// In en, this message translates to:
  /// **'OCR complete'**
  String get localOcrCompleted;

  /// On-device manga OCR: localOcrCompletedErrors
  ///
  /// In en, this message translates to:
  /// **'Finished with page errors'**
  String get localOcrCompletedErrors;

  /// On-device manga OCR: localOcrFailed
  ///
  /// In en, this message translates to:
  /// **'OCR stopped after repeated page errors'**
  String get localOcrFailed;

  /// On-device manga OCR: localOcrProgress
  ///
  /// In en, this message translates to:
  /// **'{processed} / {total} pages processed'**
  String localOcrProgress({required int processed, required int total});

  /// On-device manga OCR: localOcrOutcomeCounts
  ///
  /// In en, this message translates to:
  /// **'{succeeded} saved · {skipped} skipped · {failed} failed'**
  String localOcrOutcomeCounts({
    required int succeeded,
    required int skipped,
    required int failed,
  });

  /// On-device manga OCR: localOcrRetryFailed
  ///
  /// In en, this message translates to:
  /// **'Retry failed pages'**
  String get localOcrRetryFailed;

  /// On-device manga OCR: localOcrDismiss
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get localOcrDismiss;

  /// On-device manga OCR: localOcrInterrupted
  ///
  /// In en, this message translates to:
  /// **'The scan was interrupted. Resume to continue from saved progress.'**
  String get localOcrInterrupted;

  /// On-device manga OCR: localOcrLowMemory
  ///
  /// In en, this message translates to:
  /// **'Paused because the device is low on memory. Close other apps before resuming.'**
  String get localOcrLowMemory;

  /// On-device manga OCR: localOcrTooHot
  ///
  /// In en, this message translates to:
  /// **'Paused because the device is too hot. Let it cool before resuming.'**
  String get localOcrTooHot;

  /// On-device manga OCR: localOcrLowBattery
  ///
  /// In en, this message translates to:
  /// **'Paused because the battery is below 15%. Charge the device before resuming.'**
  String get localOcrLowBattery;

  /// On-device manga OCR: localOcrChargingRequired
  ///
  /// In en, this message translates to:
  /// **'Connect a charger before resuming this scan.'**
  String get localOcrChargingRequired;

  /// On-device manga OCR: localOcrBackgroundLimit
  ///
  /// In en, this message translates to:
  /// **'Android stopped background processing. Open Mekuru and resume the scan.'**
  String get localOcrBackgroundLimit;

  /// On-device manga OCR: localOcrRuntimeError
  ///
  /// In en, this message translates to:
  /// **'The OCR runtime could not continue on this device. Progress is saved.'**
  String get localOcrRuntimeError;

  /// On-device manga OCR: localOcrAccessLost
  ///
  /// In en, this message translates to:
  /// **'A manga image could not be read. Restore folder access before retrying.'**
  String get localOcrAccessLost;

  /// On-device manga OCR: localOcrStorageFull
  ///
  /// In en, this message translates to:
  /// **'There is not enough free storage to continue.'**
  String get localOcrStorageFull;

  /// On-device manga OCR: localOcrBusy
  ///
  /// In en, this message translates to:
  /// **'This manga already has an OCR job. Pause or cancel it before starting another.'**
  String get localOcrBusy;

  /// On-device manga OCR: localOcrModelBusy
  ///
  /// In en, this message translates to:
  /// **'Stop active OCR and downloads before changing the installed models.'**
  String get localOcrModelBusy;

  /// On-device manga OCR: localOcrLicenseTitle
  ///
  /// In en, this message translates to:
  /// **'Manga OCR models and runtime'**
  String get localOcrLicenseTitle;

  /// On-device manga OCR: attribution line for the text recognition model
  ///
  /// In en, this message translates to:
  /// **'manga-ocr by kha-white. Used for text recognition. Apache-2.0.'**
  String get localOcrLicenseRecognizer;

  /// On-device manga OCR: localOcrLicenseDetector
  ///
  /// In en, this message translates to:
  /// **'Comic Text Detector by dmMaze and contributors. Used for manga text detection. GPL-3.0 project; see artifact provenance and source notices.'**
  String get localOcrLicenseDetector;

  /// On-device manga OCR: localOcrLicenseRuntime
  ///
  /// In en, this message translates to:
  /// **'ONNX Runtime by Microsoft and contributors; OpenCV by the OpenCV contributors. Used for local inference and image processing.'**
  String get localOcrLicenseRuntime;

  /// On-device manga OCR: localOcrLicenseOpen
  ///
  /// In en, this message translates to:
  /// **'View license and source notices'**
  String get localOcrLicenseOpen;

  /// On-device manga OCR: localOcrPageErrors
  ///
  /// In en, this message translates to:
  /// **'Page errors'**
  String get localOcrPageErrors;

  /// On-device manga OCR: localOcrPageError
  ///
  /// In en, this message translates to:
  /// **'Page {page}: {reason}'**
  String localOcrPageError({required int page, required String reason});

  /// Recovery instructions for corrupted installed OCR model files.
  ///
  /// In en, this message translates to:
  /// **'The model files failed verification. Remove and download the OCR models again.'**
  String get localOcrModelCorrupt;

  /// On-device OCR model download network confirmation and status.
  ///
  /// In en, this message translates to:
  /// **'Download over mobile data?'**
  String get localOcrMobileDownloadTitle;

  /// No description provided for @localOcrMobileDownloadBody.
  ///
  /// In en, this message translates to:
  /// **'The OCR model is {size}. You\'re on mobile data or a hotspot, so downloading it may use your data plan. Any saved download progress will be reused.'**
  String localOcrMobileDownloadBody({required String size});

  /// Shown on a model tile the app downloads itself (the iOS manga-ocr pack; the NDL text-line model on both platforms) when a download that started on Wi-Fi stops because the phone left Wi-Fi (cellular, a hotspot or, on iOS, Low Data Mode). Download is the button label (commonDownload).
  ///
  /// In en, this message translates to:
  /// **'The download stopped because Wi-Fi disconnected. Finished files are kept. Tap Download to continue.'**
  String get localOcrWifiLostIos;

  /// On-device OCR model download network confirmation and status.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Wi-Fi. Cancel and resume to use mobile data.'**
  String get localOcrWaitingWifi;

  /// On-device OCR model download network confirmation and status.
  ///
  /// In en, this message translates to:
  /// **'Waiting to download…'**
  String get localOcrDownloadQueued;

  /// Title of the question before a large download when a VPN is on (Android counts most VPNs as metered, so Mekuru asks as it does on mobile data).
  ///
  /// In en, this message translates to:
  /// **'Download through your VPN?'**
  String get mobileDataVpnTitle;

  /// Body of the question before a large download when a VPN is on. {size} is the download size, e.g. 55 MB.
  ///
  /// In en, this message translates to:
  /// **'You\'re connected through a VPN, so Mekuru can\'t tell whether this download ({size}) would use mobile data.'**
  String mobileDataVpnBody({required String size});

  /// Progress displayed over the current manga page.
  ///
  /// In en, this message translates to:
  /// **'Estimating time remaining…'**
  String get localOcrEstimating;

  /// Progress displayed over the current manga page.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} text regions read'**
  String localOcrReadingRegions({required int done, required int total});

  /// Progress displayed over the current manga page.
  ///
  /// In en, this message translates to:
  /// **'Recognizing page {page}'**
  String localOcrCurrentPage({required int page});

  /// Troubleshooting action in debug builds, without book text or account data.
  ///
  /// In en, this message translates to:
  /// **'Copy OCR diagnostics'**
  String get localOcrCopyDiagnostics;

  /// Troubleshooting action in debug builds, without book text or account data.
  ///
  /// In en, this message translates to:
  /// **'OCR diagnostics copied'**
  String get localOcrDiagnosticsCopied;

  /// Button that times on-device OCR on a bundled sample page.
  ///
  /// In en, this message translates to:
  /// **'Test device speed'**
  String get localOcrSpeedTest;

  /// Title of the modal progress dialog while the speed test runs.
  ///
  /// In en, this message translates to:
  /// **'Testing on-device OCR speed…'**
  String get localOcrSpeedTestRunning;

  /// Speed test result shown under the button; pageSeconds is already formatted with one decimal.
  ///
  /// In en, this message translates to:
  /// **'About {pageSeconds} s per page · a 200-page volume takes about {minutes} min'**
  String localOcrSpeedTestResult({
    required String pageSeconds,
    required int minutes,
  });

  /// Snack bar after the user cancels the on-device OCR speed test; no result is kept.
  ///
  /// In en, this message translates to:
  /// **'Speed test cancelled'**
  String get localOcrSpeedTestCancelled;

  /// Section title and field label for the AnkiConnect address on iOS.
  ///
  /// In en, this message translates to:
  /// **'AnkiConnect address'**
  String get ankiConnectAddressLabel;

  /// Setup instructions for reaching Anki on a computer through the AnkiConnect add-on (iOS).
  ///
  /// In en, this message translates to:
  /// **'In Anki on your computer, install the AnkiConnect add-on (code 2055492159), set \"webBindAddress\": \"0.0.0.0\" in its config and restart Anki. Keep this device and the computer on the same network, and allow local network access when asked. Then enter the computer\'s address, e.g. http://192.168.1.20:8765.'**
  String get ankiConnectSetupHelp;

  /// Validation error for the AnkiConnect address field.
  ///
  /// In en, this message translates to:
  /// **'Enter an address like http://192.168.1.20:8765'**
  String get ankiConnectInvalidAddress;

  /// Tooltip for the button that connects to the entered AnkiConnect address.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get ankiConnectConnect;

  /// Error shown in Anki settings on iOS when AnkiConnect cannot be reached.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to Anki. Check the address and make sure Anki is running on your computer.'**
  String get ankiConnectCouldNotConnect;

  /// Section title and picker title for choosing which Anki the cards are sent to (iOS).
  ///
  /// In en, this message translates to:
  /// **'Send cards to'**
  String get ankiBackendLabel;

  /// Backend choice: the AnkiMobile app on this device (iOS). Also the title of its setup section.
  ///
  /// In en, this message translates to:
  /// **'AnkiMobile (this device)'**
  String get ankiBackendAnkiMobile;

  /// Backend choice: Anki on a computer, reached through the AnkiConnect add-on (iOS).
  ///
  /// In en, this message translates to:
  /// **'Anki on a computer (AnkiConnect)'**
  String get ankiBackendAnkiConnect;

  /// Help text above the AnkiMobile note type, deck and field name inputs (iOS).
  ///
  /// In en, this message translates to:
  /// **'AnkiMobile cannot tell other apps its note types, decks or fields, so type them here. The names must match AnkiMobile exactly.'**
  String get ankiMobileSetupHelp;

  /// Label of the AnkiMobile note type name input (iOS).
  ///
  /// In en, this message translates to:
  /// **'Note type'**
  String get ankiMobileNoteTypeLabel;

  /// Label of the AnkiMobile deck name input (iOS).
  ///
  /// In en, this message translates to:
  /// **'Deck'**
  String get ankiMobileDeckLabel;

  /// Label of the AnkiMobile field names input (iOS).
  ///
  /// In en, this message translates to:
  /// **'Field names, separated by commas'**
  String get ankiMobileFieldNamesLabel;

  /// Validation error when an AnkiMobile input is left empty (iOS).
  ///
  /// In en, this message translates to:
  /// **'Enter a note type, a deck and at least one field name.'**
  String get ankiMobileNamesRequired;

  /// Error shown in Anki settings on iOS when AnkiMobile is not installed.
  ///
  /// In en, this message translates to:
  /// **'Could not open AnkiMobile. Make sure it is installed on this device.'**
  String get ankiMobileCouldNotOpen;

  /// App bar title of the dictionary catalog screen, and the title of the tile that opens it on the Downloads screen.
  ///
  /// In en, this message translates to:
  /// **'More Dictionaries'**
  String get catalogTitle;

  /// Subtitle of the Downloads screen tile that opens the dictionary catalog.
  ///
  /// In en, this message translates to:
  /// **'Names, Japanese–Japanese, other languages and more'**
  String get catalogEntrySubtitle;

  /// Dictionary catalog section header: dictionaries with English definitions.
  ///
  /// In en, this message translates to:
  /// **'Japanese–English'**
  String get catalogSectionJapaneseEnglish;

  /// Dictionary catalog section header: monolingual dictionaries with Japanese definitions.
  ///
  /// In en, this message translates to:
  /// **'Japanese–Japanese'**
  String get catalogSectionJapaneseJapanese;

  /// Dictionary catalog section header: dictionaries of Japanese names.
  ///
  /// In en, this message translates to:
  /// **'Names'**
  String get catalogSectionNames;

  /// Dictionary catalog section header: dictionaries with definitions in languages other than English and Japanese.
  ///
  /// In en, this message translates to:
  /// **'Other Languages'**
  String get catalogSectionOtherLanguages;

  /// Description of the Jitendex dictionary in the dictionary catalog.
  ///
  /// In en, this message translates to:
  /// **'Modern Japanese–English dictionary built on JMdict, with example sentences and a clearer layout.'**
  String get catalogJitendexDescription;

  /// Description of the English Wiktionary dictionary in the dictionary catalog.
  ///
  /// In en, this message translates to:
  /// **'Japanese words from the English Wiktionary, with etymology, grammar notes and examples.'**
  String get catalogWiktionaryEnglishDescription;

  /// Description of the Japanese Wiktionary dictionary in the dictionary catalog.
  ///
  /// In en, this message translates to:
  /// **'Japanese–Japanese dictionary from the Japanese Wiktionary. Definitions are in Japanese.'**
  String get catalogWiktionaryJapaneseDescription;

  /// Description of the Chinese Wiktionary dictionary in the dictionary catalog.
  ///
  /// In en, this message translates to:
  /// **'Japanese words from the Chinese Wiktionary, with definitions in Chinese.'**
  String get catalogWiktionaryChineseDescription;

  /// Description of the JMnedict names dictionary in the dictionary catalog.
  ///
  /// In en, this message translates to:
  /// **'Readings of Japanese names: people, places, companies and more.'**
  String get catalogJmnedictDescription;

  /// Description of a JMdict edition in another language (its name shows the language, e.g. JMdict (Español)).
  ///
  /// In en, this message translates to:
  /// **'JMdict with definitions in this language.'**
  String get catalogJmdictLanguageDescription;

  /// Description of a KANJIDIC edition in another language (its name shows the language, e.g. KANJIDIC (Français)).
  ///
  /// In en, this message translates to:
  /// **'Kanji meanings in this language, with on and kun readings.'**
  String get catalogKanjidicLanguageDescription;

  /// Size line of a dictionary in the catalog: download size, then the storage it takes once installed. Values look like '39 MB'.
  ///
  /// In en, this message translates to:
  /// **'{download} download · about {installed} on device'**
  String catalogSizes({required String download, required String installed});

  /// Body of the dialog asking before a catalog dictionary downloads over mobile data. size looks like '39 MB'.
  ///
  /// In en, this message translates to:
  /// **'This dictionary is about {size}. You\'re on mobile data or a hotspot, so downloading it may use your data plan.'**
  String catalogMobileDataBody({required String size});

  /// Shown under a dictionary download that started on Wi-Fi and stopped because the phone left Wi-Fi (mobile data, a hotspot or Low Data Mode). Download is the button label (commonDownload).
  ///
  /// In en, this message translates to:
  /// **'The download stopped because Wi-Fi disconnected. Tap Download to try again.'**
  String get dictionaryDownloadWifiLost;

  /// Shown when a download that started on Wi-Fi stopped because the phone left Wi-Fi, where there is no Download button to tap again: the lookup's speaker, the Anki button and the Sentence tab. The first sentence of dictionaryDownloadWifiLost and localOcrWifiLostIos.
  ///
  /// In en, this message translates to:
  /// **'The download stopped because Wi-Fi disconnected.'**
  String get downloadWifiLostShort;

  /// Shown under a download (dictionary or translation model) that stopped because Android blocked Mekuru's network while it was in the background. Download is the button label (commonDownload).
  ///
  /// In en, this message translates to:
  /// **'The download stopped because Mekuru was in the background. Tap Download to resume.'**
  String get downloadStoppedInBackground;

  /// Dictionary catalog section header above links to community guides that list more dictionaries.
  ///
  /// In en, this message translates to:
  /// **'Find More Dictionaries'**
  String get catalogFindMoreTitle;

  /// Explanation above the links to community dictionary guides in the dictionary catalog.
  ///
  /// In en, this message translates to:
  /// **'These sites list many more Yomitan dictionaries, including ones Mekuru can\'t download for you. Download a dictionary\'s .zip file, then import it in the Dictionary Manager with the + button.'**
  String get catalogFindMoreBody;

  /// Tooltip of the Dictionary Manager app bar button that opens the dictionary catalog.
  ///
  /// In en, this message translates to:
  /// **'More dictionaries'**
  String get dictionaryManagerMoreDictionariesTooltip;

  /// Title of the attribution card for dictionaries downloaded from the dictionary catalog.
  ///
  /// In en, this message translates to:
  /// **'Jitendex & Wiktionary'**
  String get aboutCatalogDictionariesTitle;

  /// Description in the attribution card for Jitendex and the Wiktionary dictionaries.
  ///
  /// In en, this message translates to:
  /// **'Jitendex, by Stephen Kraus, is built on JMdict and on example sentences from the Tatoeba project (CC BY 2.0 FR). The Wiktionary dictionaries are built from Wiktionary by the wiktextract, Kaikki.org and Wiktionary to Yomitan projects.'**
  String get aboutCatalogDictionariesDescription;

  /// Label before a linked JMnedict project URL in attribution text.
  ///
  /// In en, this message translates to:
  /// **'JMnedict: '**
  String get aboutJmnedictLabel;

  /// Subtitle of a dictionary in the Dictionary Manager: when it was imported and which version it is. version looks like 2026-10-03.
  ///
  /// In en, this message translates to:
  /// **'Imported {date} · version {version}'**
  String dictionaryManagerImportedOnVersion({
    required String date,
    required String version,
  });

  /// Dictionary Manager banner while a Yomitan collection backup file is read, before its dictionaries import.
  ///
  /// In en, this message translates to:
  /// **'Parsing collection…'**
  String get dictionaryImportParsingCollection;

  /// Dictionary Manager banner while a collection imports: the dictionary being imported, then how far through the collection.
  ///
  /// In en, this message translates to:
  /// **'Importing {name}… ({current}/{total} dictionaries)'**
  String dictionaryImportImportingCollection({
    required String name,
    required int current,
    required int total,
  });

  /// Dictionary Manager banner while a dictionary file imports: entries done out of all entries.
  ///
  /// In en, this message translates to:
  /// **'Importing… {processed}/{total}'**
  String dictionaryImportImportingEntries({
    required int processed,
    required int total,
  });

  /// Shown under a dictionary's progress bar once its entries are stored, while the import finishes; a big dictionary stays here a while without progress.
  ///
  /// In en, this message translates to:
  /// **'Finishing up… this may take a minute'**
  String get dictionaryImportFinishing;

  /// Small line under the Dictionary Manager import progress bar.
  ///
  /// In en, this message translates to:
  /// **'{processed}/{total} entries'**
  String dictionaryImportEntriesProgress({
    required int processed,
    required int total,
  });

  /// Dictionary Manager message after a dictionary file imported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 entry successfully!} other{Imported {count} entries successfully!}}'**
  String dictionaryImportedEntries({required int count});

  /// Dictionary Manager message after a collection backup imported.
  ///
  /// In en, this message translates to:
  /// **'{dictionaries, plural, =1{Imported 1 dictionary ({entries} entries)} other{Imported {dictionaries} dictionaries ({entries} entries)}}'**
  String dictionaryImportedCollection({
    required int dictionaries,
    required int entries,
  });

  /// Dictionary Manager message when a collection backup held no dictionaries.
  ///
  /// In en, this message translates to:
  /// **'No dictionaries found in collection'**
  String get dictionaryImportNoneInCollection;

  /// iOS Live Activity title while dictionary downloads keep going after the user leaves the app.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Downloading 1 dictionary} other{Downloading {count} dictionaries}}'**
  String backgroundWorkDictionaries({required int count});

  /// Title of the dialog shown when the user downloads Jitendex while JMdict English is installed.
  ///
  /// In en, this message translates to:
  /// **'You already have JMdict'**
  String get catalogJmdictInstalledTitle;

  /// Body of the dialog shown when the user downloads Jitendex while JMdict English is installed. "Replace JMdict" is the button label (catalogReplaceJmdict); More Dictionaries is the catalog screen (catalogTitle).
  ///
  /// In en, this message translates to:
  /// **'Jitendex is built on JMdict, so with both installed you\'ll see most definitions twice. Jitendex has a clearer layout and example sentences.\n\nReplace JMdict deletes JMdict once Jitendex has finished installing. You can download JMdict again anytime from More Dictionaries.'**
  String get catalogJmdictInstalledBody;

  /// Button in the Jitendex/JMdict dialog: download Jitendex, then delete JMdict once Jitendex is installed.
  ///
  /// In en, this message translates to:
  /// **'Replace JMdict'**
  String get catalogReplaceJmdict;

  /// Subtitle of the You tab's Free books card: how many free Aozora Bunko classics (rounded down to a thousand: 17,000+) and Tadoku graded readers (140) the browser offers.
  ///
  /// In en, this message translates to:
  /// **'{classics}+ classics and {readers} graded readers'**
  String youFreeBooksSubtitle({required int classics, required int readers});

  /// Subtitle of the You tab's Reading stats card. duration is a reading time like 3h 20m (statsDurationHoursMinutes) read over the last 7 days.
  ///
  /// In en, this message translates to:
  /// **'{duration} this week'**
  String youStatsSubtitle({required String duration});

  /// Subtitle of the You tab's Settings card.
  ///
  /// In en, this message translates to:
  /// **'Reader, dictionaries, backup and more'**
  String get youSettingsSubtitle;

  /// Title of the reading stats screen and of its card on the You tab.
  ///
  /// In en, this message translates to:
  /// **'Reading stats'**
  String get statsScreenTitle;

  /// Tip under the empty library's buttons; the link under it (libraryFreeBooksLink) opens the in-app Free books screen.
  ///
  /// In en, this message translates to:
  /// **'Tip: Get free Japanese books, from graded readers to classics, right here in the app.'**
  String get libraryFreeBooksTipInApp;

  /// Title of the Free books screen (free books to download: graded readers and Aozora Bunko classics), and of its card on the You tab.
  ///
  /// In en, this message translates to:
  /// **'Free books'**
  String get freeBooksTitle;

  /// Hint in the Free books search field. Japanese, kana readings and romaji all work.
  ///
  /// In en, this message translates to:
  /// **'Search titles or authors'**
  String get freeBooksSearchHint;

  /// Shown in the Free books list when the search and filters leave nothing.
  ///
  /// In en, this message translates to:
  /// **'No books match. Try clearing some filters.'**
  String get freeBooksNoResults;

  /// Shown when the bundled book catalog fails to load.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the book list.'**
  String get freeBooksCatalogFailed;

  /// Sort option: most-read books on Aozora Bunko first.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get freeBooksSortPopular;

  /// Sort option: easiest estimated level first.
  ///
  /// In en, this message translates to:
  /// **'Easiest first'**
  String get freeBooksSortEasiest;

  /// Sort option: hardest estimated level first.
  ///
  /// In en, this message translates to:
  /// **'Hardest first'**
  String get freeBooksSortHardest;

  /// Sort option: shortest books first.
  ///
  /// In en, this message translates to:
  /// **'Shortest first'**
  String get freeBooksSortShortest;

  /// Sort option: longest books first.
  ///
  /// In en, this message translates to:
  /// **'Longest first'**
  String get freeBooksSortLongest;

  /// Sort option: by title, in Japanese kana order.
  ///
  /// In en, this message translates to:
  /// **'Title (kana order)'**
  String get freeBooksSortByTitle;

  /// Sort option: by author, in Japanese kana order.
  ///
  /// In en, this message translates to:
  /// **'Author (kana order)'**
  String get freeBooksSortByAuthor;

  /// Filter chip and sheet title: filter books by estimated JLPT level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get freeBooksLevel;

  /// An estimated JLPT level, e.g. ~N3. The tilde marks it as an estimate; keep it.
  ///
  /// In en, this message translates to:
  /// **'~N{level}'**
  String freeBooksLevelEstimate({required int level});

  /// Estimated level for books harder than JLPT N1.
  ///
  /// In en, this message translates to:
  /// **'Beyond N1'**
  String get freeBooksLevelBeyondN1;

  /// Explains the estimated levels, in the level filter sheet and the book details.
  ///
  /// In en, this message translates to:
  /// **'Levels are estimates based on each book\'s kanji and sentence length, not official JLPT ratings.'**
  String get freeBooksLevelEstimateNote;

  /// Label in the book details sheet.
  ///
  /// In en, this message translates to:
  /// **'Estimated level'**
  String get freeBooksEstimatedLevel;

  /// Filter chip, sheet title and details label: how long a book takes to read.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get freeBooksLength;

  /// Note in the length filter sheet: reading times assume a typical learner's speed.
  ///
  /// In en, this message translates to:
  /// **'Reading times use a typical learner\'s speed.'**
  String get freeBooksLengthNote;

  /// Length filter option.
  ///
  /// In en, this message translates to:
  /// **'Under 10 min'**
  String get freeBooksLengthUnder10Minutes;

  /// Length filter option.
  ///
  /// In en, this message translates to:
  /// **'10–30 min'**
  String get freeBooksLengthUnder30Minutes;

  /// Length filter option.
  ///
  /// In en, this message translates to:
  /// **'30–60 min'**
  String get freeBooksLengthUnder1Hour;

  /// Length filter option.
  ///
  /// In en, this message translates to:
  /// **'1–3 hours'**
  String get freeBooksLengthUnder3Hours;

  /// Length filter option.
  ///
  /// In en, this message translates to:
  /// **'Over 3 hours'**
  String get freeBooksLengthLonger;

  /// Book length in the details sheet, at a typical learner's speed. time is a duration like 25m or 3h 20m.
  ///
  /// In en, this message translates to:
  /// **'About {time} at a typical learner\'s pace · {characters} characters'**
  String freeBooksLengthAtLearnerPace({
    required String time,
    required int characters,
  });

  /// Filter chip, sheet title and details label for the book's genre.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get freeBooksGenre;

  /// Genre.
  ///
  /// In en, this message translates to:
  /// **'Fiction'**
  String get freeBooksGenreFiction;

  /// Genre.
  ///
  /// In en, this message translates to:
  /// **'Children\'s stories'**
  String get freeBooksGenreChildren;

  /// Genre.
  ///
  /// In en, this message translates to:
  /// **'Poetry'**
  String get freeBooksGenrePoetry;

  /// Genre.
  ///
  /// In en, this message translates to:
  /// **'Plays'**
  String get freeBooksGenrePlays;

  /// Genre.
  ///
  /// In en, this message translates to:
  /// **'Essays'**
  String get freeBooksGenreEssays;

  /// Genre: diaries, letters, travel writing and reportage.
  ///
  /// In en, this message translates to:
  /// **'Diaries and travel'**
  String get freeBooksGenreDiaries;

  /// Genre.
  ///
  /// In en, this message translates to:
  /// **'History and biography'**
  String get freeBooksGenreHistory;

  /// Genre.
  ///
  /// In en, this message translates to:
  /// **'Philosophy and religion'**
  String get freeBooksGenrePhilosophy;

  /// Genre: science, society, arts and other nonfiction.
  ///
  /// In en, this message translates to:
  /// **'Other nonfiction'**
  String get freeBooksGenreNonfiction;

  /// Genre: unclassified.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get freeBooksGenreOther;

  /// Filter chip, sheet title and details label: the spelling style of the edition.
  ///
  /// In en, this message translates to:
  /// **'Spelling'**
  String get freeBooksSpelling;

  /// Note in the spelling filter sheet.
  ///
  /// In en, this message translates to:
  /// **'Pre-war spelling uses old kana or old kanji forms, which is much harder for learners.'**
  String get freeBooksSpellingNote;

  /// Spelling style: modern kanji and kana.
  ///
  /// In en, this message translates to:
  /// **'Modern'**
  String get freeBooksSpellingModern;

  /// Spelling style: modern kanji with pre-war kana spelling.
  ///
  /// In en, this message translates to:
  /// **'Pre-war kana'**
  String get freeBooksSpellingOldKana;

  /// Spelling style: pre-war kanji forms.
  ///
  /// In en, this message translates to:
  /// **'Pre-war kanji and kana'**
  String get freeBooksSpellingOldKanji;

  /// Spelling style: anything else.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get freeBooksSpellingOther;

  /// Filter chip: hide books already in the library.
  ///
  /// In en, this message translates to:
  /// **'Hide books in my library'**
  String get freeBooksHideInLibrary;

  /// How many books the current search and filters show.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} book} other {{count} books}}'**
  String freeBooksResultCount({required int count});

  /// Button that removes every filter (keeps the search).
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get freeBooksClearFilters;

  /// Button that applies the easy picks filters (easiest estimated levels in modern spelling).
  ///
  /// In en, this message translates to:
  /// **'Easy picks'**
  String get freeBooksEasyPicks;

  /// Accessibility label of the check shown for books already in the library.
  ///
  /// In en, this message translates to:
  /// **'In your library'**
  String get freeBooksInLibrary;

  /// Button that opens the book's page on Aozora Bunko's website.
  ///
  /// In en, this message translates to:
  /// **'View on Aozora Bunko'**
  String get freeBooksViewOnAozora;

  /// Disabled download button while the book downloads.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get freeBooksDownloading;

  /// Button and snack bar action that opens the book in the reader.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get freeBooksRead;

  /// Snack bar when a free book could not be downloaded from Aozora Bunko or tadoku.org.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download the book. The site may be busy or your connection dropped; try again.'**
  String get freeBooksDownloadFailed;

  /// Snack bar when a downloaded free book could not be converted or imported.
  ///
  /// In en, this message translates to:
  /// **'Mekuru couldn\'t add this book to your library.'**
  String get freeBooksImportFailed;

  /// Credit line at the bottom of an Aozora book's details sheet.
  ///
  /// In en, this message translates to:
  /// **'From Aozora Bunko, a free library of Japanese books typed in by volunteers. Each book keeps their credits on its last page.'**
  String get freeBooksAozoraAttribution;

  /// Free books tab with NPO Tadoku Supporters' graded readers (short levelled books for learners).
  ///
  /// In en, this message translates to:
  /// **'Graded readers'**
  String get freeBooksTabGradedReaders;

  /// Free books tab with the Aozora Bunko classics (a proper name).
  ///
  /// In en, this message translates to:
  /// **'Aozora Bunko'**
  String get freeBooksTabAozora;

  /// Hint in the Graded readers search field. Japanese, kana readings and romaji all work.
  ///
  /// In en, this message translates to:
  /// **'Search graded readers'**
  String get freeBooksTadokuSearchHint;

  /// Tadoku graded-reader level before level 0, for absolute beginners. Shown on a level chip and a cover badge.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get freeBooksTadokuLevelStart;

  /// Badge on a graded reader whose PDF is pictures of pages, without text: its words can't be tapped without OCR.
  ///
  /// In en, this message translates to:
  /// **'Pages only'**
  String get freeBooksTadokuPagesOnly;

  /// Details sheet note on a Pages only graded reader.
  ///
  /// In en, this message translates to:
  /// **'This book\'s PDF is pictures of pages, so its words can\'t be tapped. OCR (a Pro feature) can make them tappable.'**
  String get freeBooksTadokuPagesOnlyNote;

  /// Details sheet note on a graded reader that has an audio recording on its tadoku.org page.
  ///
  /// In en, this message translates to:
  /// **'Its audio can be played on tadoku.org.'**
  String get freeBooksTadokuAudio;

  /// Button opening a graded reader's page on tadoku.org.
  ///
  /// In en, this message translates to:
  /// **'View on tadoku.org'**
  String get freeBooksViewOnTadoku;

  /// Link to the Creative Commons licence the graded readers are shared under.
  ///
  /// In en, this message translates to:
  /// **'License: CC BY-NC-ND 4.0'**
  String get freeBooksTadokuLicense;

  /// Tadoku graded-reader level 0 to 5, short form for chips and badges.
  ///
  /// In en, this message translates to:
  /// **'L{level}'**
  String freeBooksTadokuLevel({required int level});

  /// Tadoku level with the JLPT level tadoku.org itself states for it (jlpt is like N4 or N3–N2). Not an estimate.
  ///
  /// In en, this message translates to:
  /// **'L{level} · {jlpt}'**
  String freeBooksTadokuLevelJlpt({required int level, required String jlpt});

  /// Length of a graded reader in characters, when tadoku.org states it; shown after its page count.
  ///
  /// In en, this message translates to:
  /// **'{characters} characters'**
  String freeBooksTadokuCharacters({required int characters});

  /// Credit line on a graded reader's details sheet; publisher is the organization's Japanese name.
  ///
  /// In en, this message translates to:
  /// **'Graded reader by NPO Tadoku Supporters ({publisher}), free under CC BY-NC-ND 4.0. Mekuru downloads it from tadoku.org, unchanged.'**
  String freeBooksTadokuAttribution({required String publisher});

  /// Attributions card title for the Free books sources.
  ///
  /// In en, this message translates to:
  /// **'Free books'**
  String get attributionFreeBooksTitle;

  /// Attributions card text crediting the Free books sources and their licences.
  ///
  /// In en, this message translates to:
  /// **'The classics come from Aozora Bunko, whose catalog is shared under CC BY 4.0. Their reading levels and lengths are estimated with the aozorabunko-clean dataset (CC BY 4.0). The graded readers are by NPO Tadoku Supporters, shared under CC BY-NC-ND 4.0 and downloaded unchanged from tadoku.org.'**
  String get attributionFreeBooksDescription;

  /// Screen-reader value of a library book tile: how much of the book has been read.
  ///
  /// In en, this message translates to:
  /// **'{percent}% read'**
  String readingProgressPercent({required int percent});

  /// Screen-reader action on a library book tile that opens the sheet otherwise opened by a long press (rename, delete, export).
  ///
  /// In en, this message translates to:
  /// **'Book options'**
  String get libraryBookOptions;

  /// Name of the yellow highlight color button in the EPUB reader, read by screen readers and shown on long press. The other highlight colors reuse settingsColorThemeBlue/Green/Pink.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get highlightColorYellow;

  /// Name of the reader button that grows the current text selection to the whole sentence.
  ///
  /// In en, this message translates to:
  /// **'Select sentence'**
  String get readerSelectSentence;

  /// Screen-reader label of the manga reader's page and value of its page slider.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String readerPageOf({required int page, required int total});

  /// Screen-reader action on a reader's page that turns to the next page.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get readerNextPage;

  /// Screen-reader action on a reader's page that turns to the previous page.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get readerPreviousPage;

  /// TalkBack completes 'Double tap to …' with this on a reader's page. Lowercase because it continues that sentence.
  ///
  /// In en, this message translates to:
  /// **'show or hide controls'**
  String get readerShowHideControls;

  /// Screen-reader label of the slider at the bottom of the readers that jumps through the book.
  ///
  /// In en, this message translates to:
  /// **'Reading position'**
  String get readerSeekBarLabel;

  /// Reading settings (Android only): label above the choice of what the phone's volume buttons do in the EPUB and manga readers.
  ///
  /// In en, this message translates to:
  /// **'Volume buttons turn pages'**
  String get readerVolumeKeysTitle;

  /// Volume buttons option: volume down turns to the next page, volume up to the previous one. Keep short; it sits in a three-part segmented button.
  ///
  /// In en, this message translates to:
  /// **'Down: next'**
  String get readerVolumeKeysDownNext;

  /// Volume buttons option: volume up turns to the next page, volume down to the previous one. Keep short; it sits in a three-part segmented button.
  ///
  /// In en, this message translates to:
  /// **'Up: next'**
  String get readerVolumeKeysUpNext;

  /// Downloads screen: title of the optional NDL text-line OCR model tile (both platforms). A reader for scanned pages of prose text, as opposed to manga. NDLOCR-Lite is a product name; keep it.
  ///
  /// In en, this message translates to:
  /// **'Scanned-book reader — NDLOCR-Lite'**
  String get ndlTextModelTitle;

  /// Downloads screen: subtitle of the NDL text-line model tile before it is installed; the download size follows in parentheses. On-device scans of every book imported from a PDF use the model once it is installed; the scanned graded readers are only scanned with it. Free books is the app's free-book section (freeBooksTitle), graded readers its tab (freeBooksTabGradedReaders).
  ///
  /// In en, this message translates to:
  /// **'On-device OCR uses it for books imported from PDFs, whose long lines of text it reads much more accurately. The scanned graded readers from Free books need it. Page images stay on your device.'**
  String get ndlTextModelDescription;

  /// Dialog title when an on-device OCR scan of a scanned free book starts and the NDL text-line model (ndlTextModelTitle) is not installed.
  ///
  /// In en, this message translates to:
  /// **'Scanned-book reader needed'**
  String get ndlTextModelPromptTitle;

  /// Dialog body: a free book is only scanned with the NDL text-line model, which isn't installed yet. The buttons are Cancel (commonCancel) and Open Downloads (commonOpenDownloads).
  ///
  /// In en, this message translates to:
  /// **'This free book is scanned pages of text. On-device OCR reads them with the scanned-book reader, a {size} download in Downloads.'**
  String ndlTextModelPromptBody({required String size});

  /// OCR attributions card: credit for the NDL text-line model. Keep the names, the Japanese name of the library, and the licence name as they are.
  ///
  /// In en, this message translates to:
  /// **'NDLOCR-Lite text recognition model © National Diet Library, Japan (国立国会図書館). Used without modification to read scanned books. CC BY 4.0.'**
  String get localOcrLicenseNdl;

  /// Lookup sheet tab showing the dictionary entries for the tapped word. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get lookupTabDictionary;

  /// Lookup sheet tab showing the sentence around the tapped word and its translation. Keep short.
  ///
  /// In en, this message translates to:
  /// **'Sentence'**
  String get lookupTabSentence;

  /// Placeholder over a hidden sentence translation (setting: hide until tapped).
  ///
  /// In en, this message translates to:
  /// **'Tap to show translation'**
  String get sentenceTranslationTapToShow;

  /// Sentence tab (Android) before the translation model is downloaded. size is like "30 MB".
  ///
  /// In en, this message translates to:
  /// **'Download Japanese translation ({size}) to translate sentences offline.'**
  String sentenceTranslationDownload({required String size});

  /// Sentence tab (iOS) before Apple's Japanese translation language pack is installed. The button below opens Apple's download prompt.
  ///
  /// In en, this message translates to:
  /// **'Translating needs Apple\'s Japanese language pack.'**
  String get sentenceTranslationDownloadIos;

  /// Sentence tab when the device cannot translate Japanese.
  ///
  /// In en, this message translates to:
  /// **'Sentence translation isn\'t available on this device.'**
  String get sentenceTranslationUnsupported;

  /// Sentence tab when translating failed; a Retry button follows.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t translate this sentence.'**
  String get sentenceTranslationFailed;

  /// Small label under a sentence translated on the device (Android, Mozilla's Firefox Translations engine), so readers know it is machine-made.
  ///
  /// In en, this message translates to:
  /// **'Machine translation'**
  String get sentenceTranslationEngine;

  /// Small label under a sentence translated on the device by Apple's Translation framework (iOS).
  ///
  /// In en, this message translates to:
  /// **'Translated by Apple'**
  String get sentenceTranslationEngineIos;

  /// Tooltip of the button that lets the user correct the Japanese sentence (manga OCR mistakes) before translating.
  ///
  /// In en, this message translates to:
  /// **'Edit sentence'**
  String get sentenceTranslationEdit;

  /// Tooltip of the Sentence tab button (Android) that sends the sentence to a translation app such as Google Translate
  ///
  /// In en, this message translates to:
  /// **'Translate in another app'**
  String get sentenceTranslateElsewhere;

  /// Tooltip of the same Sentence tab button on iOS, where it opens the share sheet with the sentence
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get sentenceTranslateElsewhereIos;

  /// Title of Android's app chooser when several apps can translate the sentence
  ///
  /// In en, this message translates to:
  /// **'Translate with'**
  String get sentenceTranslateElsewhereChooser;

  /// Snackbar when no app on the Android device can take the sentence to translate
  ///
  /// In en, this message translates to:
  /// **'No app on this device can translate text'**
  String get sentenceTranslateElsewhereNone;

  /// Settings: title of the choice for the lookup sheet Sentence tab.
  ///
  /// In en, this message translates to:
  /// **'Sentence translation'**
  String get settingsSentenceTranslationTitle;

  /// Sentence translation setting option: the translation appears as soon as the Sentence tab opens.
  ///
  /// In en, this message translates to:
  /// **'Show translation'**
  String get settingsSentenceTranslationShown;

  /// Sentence translation setting option: the translation stays hidden until the user taps it.
  ///
  /// In en, this message translates to:
  /// **'Hide until tapped'**
  String get settingsSentenceTranslationHidden;

  /// Sentence translation setting option: no Sentence tab in the lookup sheet.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsSentenceTranslationOff;

  /// Downloads screen (Android): title of the row for the offline Japanese translation model.
  ///
  /// In en, this message translates to:
  /// **'Japanese translation'**
  String get downloadsSentenceTranslationTitle;

  /// Downloads screen (Android): description of the offline Japanese translation model.
  ///
  /// In en, this message translates to:
  /// **'Translate the sentence around a looked-up word, offline.'**
  String get downloadsSentenceTranslationSubtitle;

  /// Anki mapping source label for the machine translation of the sentence context.
  ///
  /// In en, this message translates to:
  /// **'Sentence Translation'**
  String get ankidroidDataSourceSentenceTranslation;

  /// Attributions screen: card title for Mozilla's translation engine and models. A product name; keep as is.
  ///
  /// In en, this message translates to:
  /// **'Firefox Translations'**
  String get attributionFirefoxTranslationsTitle;

  /// Attributions screen: what Mozilla's translation engine is used for in Mekuru.
  ///
  /// In en, this message translates to:
  /// **'On Android, sentence translation runs Mozilla\'s Firefox Translations engine and models on your device.'**
  String get attributionFirefoxTranslationsDescription;

  /// Dialog title (Android): before sentence translation is set up on a phone with little memory.
  ///
  /// In en, this message translates to:
  /// **'This phone may struggle'**
  String get sentenceTranslationLowMemoryTitle;

  /// Dialog body on a phone with little memory. "Settings › Sentence translation" names the screen and the setting where it can be turned off; keep them matching settingsTitle and settingsSentenceTranslationTitle.
  ///
  /// In en, this message translates to:
  /// **'Sentence translation needs about 250 MB of memory. On this phone it may be slow or close Mekuru. If that happens, turn it off in Settings › Sentence translation.'**
  String get sentenceTranslationLowMemoryBody;

  /// Dialog button: switches sentence translation off (the Sentence tab disappears).
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get sentenceTranslationTurnOff;

  /// Settings row (Android only) that picks the engine behind sentence translation: Standard or High quality.
  ///
  /// In en, this message translates to:
  /// **'Translation model'**
  String get settingsTranslationModelTitle;

  /// Translation model row subtitle: the standard (small, offline) sentence translation model is in use.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get translationModelStandard;

  /// Translation model row subtitle: the high-quality model (Gemma 4) is in use and downloaded.
  ///
  /// In en, this message translates to:
  /// **'High quality'**
  String get translationModelHigh;

  /// Translation model picker option. size is the standard model's download size, like '55 MB'.
  ///
  /// In en, this message translates to:
  /// **'Standard ({size})'**
  String translationModelStandardOption({required String size});

  /// Translation model picker option. size is the high-quality model's download size, like '2.6 GB'.
  ///
  /// In en, this message translates to:
  /// **'High quality ({size})'**
  String translationModelHighOption({required String size});

  /// Translation model row subtitle while the high-quality model downloads. percent is a whole number, like '42'.
  ///
  /// In en, this message translates to:
  /// **'High quality: downloading {percent}%'**
  String translationHighQualityDownloading({required String percent});

  /// Subtitle under the High quality option in the translation model picker when its model isn't downloaded; tapping the option downloads it, and High quality is chosen once the download is done. size looks like '2.6 GB'.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded yet. Tap to download ({size}).'**
  String translationModelHighDownloadFirst({required String size});

  /// Note under a sentence translation when High quality is chosen but its model isn't ready, so the standard model translated it.
  ///
  /// In en, this message translates to:
  /// **'High quality isn\'t ready yet; using Standard.'**
  String get translationHighQualityNotReady;

  /// Note under a sentence translation when the High quality model is installed but couldn't load or translate, so the standard model translated it.
  ///
  /// In en, this message translates to:
  /// **'High quality couldn\'t load; using Standard.'**
  String get translationHighQualityCouldNotLoad;

  /// Note under a sentence translation when High quality took over 45 seconds (usually its first load), so the standard model translated this sentence. High quality keeps loading for the next one.
  ///
  /// In en, this message translates to:
  /// **'High quality is taking too long; using Standard for now.'**
  String get translationHighQualityTooSlow;

  /// Note under the spinner on the Sentence tab while the High quality model loads into memory (its first translation, or the first after a while).
  ///
  /// In en, this message translates to:
  /// **'Starting High quality. The first translation can take a moment.'**
  String get translationHighQualityStarting;

  /// Android notification title when the High quality translation model's download gives up while Mekuru is out of sight.
  ///
  /// In en, this message translates to:
  /// **'High quality download failed'**
  String get translationHighQualityDownloadFailedTitle;

  /// Android notification text under translationHighQualityDownloadFailedTitle. "Downloads" names the screen; keep it matching downloadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Try again from Downloads in Mekuru.'**
  String get translationHighQualityDownloadFailedBody;

  /// Sentence tab text above the Download button when High quality couldn't translate and the standard model isn't downloaded yet.
  ///
  /// In en, this message translates to:
  /// **'High quality couldn\'t load. Download Standard to translate this sentence.'**
  String get translationHighQualityNeedsStandard;

  /// Dialog body before High quality is set up on a phone with under 8 GB of memory or under 3 GB free. "Settings › Translation model" names the screen and the setting; keep them matching settingsTitle and settingsTranslationModelTitle.
  ///
  /// In en, this message translates to:
  /// **'The high-quality model needs about 2 GB of memory. On this phone it may be slow or close Mekuru. If that happens, switch back in Settings › Translation model.'**
  String get translationHighQualityLowMemoryBody;

  /// Dialog button: keeps the standard translation model instead of setting up High quality.
  ///
  /// In en, this message translates to:
  /// **'Use Standard'**
  String get translationHighQualityUseStandard;

  /// Downloads screen row (Android only) for the optional high-quality translation model. Gemma 4 is a product name.
  ///
  /// In en, this message translates to:
  /// **'High-quality translation (Gemma 4)'**
  String get downloadsHighQualityTitle;

  /// Subtitle of the Downloads row for the high-quality translation model.
  ///
  /// In en, this message translates to:
  /// **'A larger model for better sentence translations, for phones with plenty of memory.'**
  String get downloadsHighQualitySubtitle;

  /// Attribution entry title for Google's Gemma 4 model. Product name.
  ///
  /// In en, this message translates to:
  /// **'Gemma 4'**
  String get attributionGemmaTitle;

  /// Attribution entry for Gemma 4 and LiteRT-LM. Gemma 4 and LiteRT-LM are product names.
  ///
  /// In en, this message translates to:
  /// **'On Android, the high-quality translation model is Google\'s Gemma 4, run on your device with LiteRT-LM.'**
  String get attributionGemmaDescription;

  /// Body of the dialog asking before a sentence translation model downloads over mobile data. size looks like '55 MB' or '2.6 GB'.
  ///
  /// In en, this message translates to:
  /// **'The translation model is about {size}. You\'re on mobile data or a hotspot, so downloading it may use your data plan.'**
  String translationMobileDataBody({required String size});

  /// Shown when a Komga or Kavita book download ended because the system dropped its background job (e.g. the app was force-stopped).
  ///
  /// In en, this message translates to:
  /// **'The download was interrupted. Download the book again.'**
  String get serverBrowseDownloadInterrupted;

  /// Why a Komga or Kavita download failed when its server connection was deleted or turned off before it could continue. Shown as {error} in 'Download failed: {error}'.
  ///
  /// In en, this message translates to:
  /// **'The server connection was removed or turned off.'**
  String get serverErrorConnectionGone;

  /// Remote manga OCR failed: the custom OCR server's TLS certificate was rejected.
  ///
  /// In en, this message translates to:
  /// **'The OCR server\'s certificate isn\'t trusted. If it uses its own (self-signed) certificate, turn on \"Accept self-signed certificate\" in the Custom OCR Server settings.'**
  String get ocrErrorCertificateUntrusted;

  /// Remote manga OCR failed: the OCR server rejected the shared key (HTTP 401 or 403).
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Check the shared key in the Custom OCR Server settings.'**
  String get ocrErrorAuthFailed;

  /// Remote manga OCR failed: the OCR job on the server belongs to another account.
  ///
  /// In en, this message translates to:
  /// **'This OCR job belongs to a different account. Start a new OCR run.'**
  String get ocrErrorJobForbidden;

  /// Remote manga OCR failed: the account has no OCR credits left (HTTP 402).
  ///
  /// In en, this message translates to:
  /// **'Not enough OCR credits.'**
  String get ocrErrorNoCredits;

  /// Remote manga OCR failed: the server no longer knows the OCR job (HTTP 404).
  ///
  /// In en, this message translates to:
  /// **'The OCR job was not found. Start a new OCR run.'**
  String get ocrErrorJobNotFound;

  /// Remote manga OCR failed: the OCR job expired or is no longer active (HTTP 409).
  ///
  /// In en, this message translates to:
  /// **'The OCR job is no longer active. Start a new OCR run.'**
  String get ocrErrorJobInactive;

  /// Remote manga OCR failed: the server rejected the request (HTTP 422). {details} is the server's own explanation, usually in English.
  ///
  /// In en, this message translates to:
  /// **'The OCR server rejected the request: {details}'**
  String ocrErrorRejected({required String details});

  /// Remote manga OCR failed with a server error, e.g. HTTP 500 or 503.
  ///
  /// In en, this message translates to:
  /// **'OCR server error ({status}). The server may be down or misconfigured.'**
  String ocrErrorServer({required int status});

  /// Remote manga OCR failed: the connection to the OCR server was refused or reset.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to the OCR server. Check the server URL and that the server is running.'**
  String get ocrErrorConnectFailed;

  /// Remote manga OCR failed: the OCR server did not answer in time.
  ///
  /// In en, this message translates to:
  /// **'The OCR server isn\'t responding (timed out).'**
  String get ocrErrorTimedOut;

  /// Remote manga OCR failed: the OCR server's host name could not be looked up.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find the OCR server\'s address. Check the server URL.'**
  String get ocrErrorHostNotFound;

  /// Remote manga OCR failed with another HTTP error status. {details} is the server's own explanation, usually in English.
  ///
  /// In en, this message translates to:
  /// **'The OCR server returned error {status}: {details}'**
  String ocrErrorStatus({required int status, required String details});

  /// Remote manga OCR failed: the server's answer was not what an OCR server sends.
  ///
  /// In en, this message translates to:
  /// **'The OCR server sent an answer Mekuru can\'t read. Make sure the server URL points to a compatible OCR server.'**
  String get ocrErrorMalformedResponse;

  /// Remote manga OCR could not start: the custom OCR server URL is not a valid http or https URL.
  ///
  /// In en, this message translates to:
  /// **'The OCR server URL is invalid. Use a full http:// or https:// URL.'**
  String get ocrErrorServerUrlInvalid;

  /// Cloud manga OCR could not start: signing in to Mekuru's OCR service failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in to the OCR service.'**
  String get ocrErrorSignInFailed;

  /// Manga OCR stopped: a page's image file is missing. {path} is the file's path.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the manga image \"{path}\". Check that the manga\'s image folder is still there.'**
  String ocrErrorPageImageMissing({required String path});

  /// Manga OCR stopped: a page's image could not be read through the folder access the user granted (Android). {path} is the image's path inside that folder.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the manga image \"{path}\" from the folder you chose. If the folder\'s access changed, import the manga again.'**
  String ocrErrorPageImageAccessLost({required String path});

  /// Manga OCR could not read the text of a page. Shown on its own or after 'Page {page}: '.
  ///
  /// In en, this message translates to:
  /// **'Text recognition failed.'**
  String get ocrErrorRecognitionFailed;

  /// On-device manga OCR: a page image's format or size can't be read. Shown on its own or after 'Page {page}: '.
  ///
  /// In en, this message translates to:
  /// **'The page image\'s format or size can\'t be read for OCR.'**
  String get localOcrImageUnsupported;

  /// On-device manga OCR: the scan stopped because several pages in a row failed.
  ///
  /// In en, this message translates to:
  /// **'Several pages in a row failed, so the scan stopped. Progress is saved.'**
  String get localOcrTooManyFailures;

  /// On-device manga OCR: the manga was changed or its OCR data file is missing, so the scan can't continue.
  ///
  /// In en, this message translates to:
  /// **'The manga changed or its files are missing. Start a new scan.'**
  String get localOcrBookChanged;

  /// On-device manga OCR: an action was refused because a scan is still running or stopping.
  ///
  /// In en, this message translates to:
  /// **'OCR is still running or stopping. Wait a moment and try again.'**
  String get localOcrStillRunning;

  /// On-device manga OCR: an action was refused because the scan had already stopped or finished.
  ///
  /// In en, this message translates to:
  /// **'This scan has already stopped or finished.'**
  String get localOcrJobEnded;

  /// OCR model download failed because of a network problem (no connection, server unreachable, connection dropped).
  ///
  /// In en, this message translates to:
  /// **'The download couldn\'t connect. Check your internet connection and try again.'**
  String get localOcrDownloadNetwork;

  /// OCR model download failed: the downloaded file was incomplete or did not match its checksum.
  ///
  /// In en, this message translates to:
  /// **'The downloaded file was damaged. Download it again.'**
  String get localOcrDownloadDamaged;

  /// OCR model download finished but the files could not be moved into place.
  ///
  /// In en, this message translates to:
  /// **'The downloaded models couldn\'t be installed. Try again.'**
  String get localOcrModelInstallFailed;

  /// Pro screen: whether the user owns Pro could not be checked, and there is no more specific reason to give.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check your Pro access. Try again later.'**
  String get proErrorLoadAccess;

  /// Pro purchase or check failed: the device has no internet connection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get proErrorOffline;

  /// Pro: a billing feature needs the user to sign in with Google first.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google before using OCR billing features.'**
  String get proErrorSignInRequired;

  /// Pro: the server could not verify that the request came from a genuine copy of the app (Firebase App Check), or is rate limiting it.
  ///
  /// In en, this message translates to:
  /// **'Mekuru couldn\'t verify itself with the server. Wait a few minutes and try again.'**
  String get proErrorAppCheck;

  /// Pro: the app store (Google Play or the App Store) did not answer as expected. {store} is 'Google Play' or 'App Store'.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach {store}. Try again later.'**
  String proErrorStore({required String store});

  /// Pro: in-app purchases are not available on this device or platform.
  ///
  /// In en, this message translates to:
  /// **'Purchases aren\'t available on this device.'**
  String get proErrorPurchasesUnavailable;

  /// Pro: the store's purchase sheet did not open.
  ///
  /// In en, this message translates to:
  /// **'The purchase didn\'t start. Try again.'**
  String get proErrorPurchaseNotStarted;

  /// Pro: the store did not report the purchase's result in time. {store} is 'Google Play' or 'App Store'. 'Restore Purchase' is the button on the same screen (proRestorePurchase).
  ///
  /// In en, this message translates to:
  /// **'{store} didn\'t finish the purchase in time. If you were charged, tap Restore Purchase.'**
  String proErrorPurchaseTimeout({required String store});

  /// Pro: the payment was accepted but is still being processed (e.g. a cash or bank payment).
  ///
  /// In en, this message translates to:
  /// **'Your payment is being processed. Pro unlocks automatically once it\'s confirmed.'**
  String get proPurchasePending;

  /// Pro: the store declined the payment.
  ///
  /// In en, this message translates to:
  /// **'Your payment couldn\'t be processed. Try a different payment method.'**
  String get proErrorPaymentDeclined;

  /// Pro: the user cancelled the purchase.
  ///
  /// In en, this message translates to:
  /// **'The purchase was cancelled.'**
  String get proErrorPurchaseCancelled;

  /// Pro: the store reported the purchase but the app could not confirm or record it. 'Restore Purchase' is the button on the same screen (proRestorePurchase).
  ///
  /// In en, this message translates to:
  /// **'The purchase couldn\'t be confirmed. Tap Restore Purchase to try again.'**
  String get proErrorPurchaseNotConfirmed;

  /// Pro, Android: shown after Restore Purchase when Google Play lists no Pro purchase.
  ///
  /// In en, this message translates to:
  /// **'No Pro purchase was found for the Google account signed in to Google Play.'**
  String get proRestoreNothingFound;

  /// Pro, iOS: shown after Restore Purchase when the App Store lists no Pro purchase. 'Apple Account' is Apple's own name for the account.
  ///
  /// In en, this message translates to:
  /// **'No Pro purchase was found for the Apple Account signed in to the App Store.'**
  String get proRestoreNothingFoundIos;

  /// Pro: the user closed the Google sign-in sheet.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in was cancelled.'**
  String get proErrorSignInCancelled;

  /// Pro: Google sign-in was refused because of too many recent attempts.
  ///
  /// In en, this message translates to:
  /// **'Too many recent sign-in attempts. Wait a few minutes, then try again.'**
  String get proErrorTooManySignIns;

  /// Custom OCR server connection test: the server answered but its /health endpoint reported a status other than 'ok'. {status} is the status it reported.
  ///
  /// In en, this message translates to:
  /// **'Connected, but /health reported status \"{status}\" instead of \"ok\".'**
  String settingsCustomOcrServerUnhealthy({required String status});

  /// A download (dictionary, translation model) ended because the system dropped its background job. 'Download' is the button that starts it.
  ///
  /// In en, this message translates to:
  /// **'The download was interrupted. Tap Download to try again.'**
  String get downloadInterrupted;

  /// Shown under a download on the Downloads screen (kanji stroke order, KANJIDIC, JMdict, word frequency) once it has downloaded and installed.
  ///
  /// In en, this message translates to:
  /// **'Download complete.'**
  String get downloadsDownloadComplete;

  /// Shown under a download on the Downloads screen (kanji stroke order, KANJIDIC, JMdict, word frequency) once its files were deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted.'**
  String get downloadsDeleted;

  /// Shown under a download on the Downloads screen when deleting its files failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the files. Try again.'**
  String get downloadsDeleteFailed;

  /// Shown under the enhanced furigana dictionary once its download has installed. The app loads it at the next start.
  ///
  /// In en, this message translates to:
  /// **'Enhanced dictionary installed. Restart the app to use it.'**
  String get downloadsEnhancedFuriganaInstalledRestart;

  /// As downloadsEnhancedFuriganaInstalledRestart, while Low RAM mode (settingsLowRamModeTitle) is on, which never loads the dictionary.
  ///
  /// In en, this message translates to:
  /// **'Enhanced dictionary installed. Turn off Low RAM mode and restart the app to use it.'**
  String get downloadsEnhancedFuriganaInstalledLowRam;

  /// Shown under the enhanced furigana dictionary once it was removed. The app goes back to its bundled dictionary at the next start.
  ///
  /// In en, this message translates to:
  /// **'Enhanced dictionary removed. Restart the app to switch back to the bundled dictionary.'**
  String get downloadsEnhancedFuriganaRemoved;

  /// Shown when a download (dictionary, model, word list or server book) failed for a reason that has no message of its own, such as its files not unpacking or importing.
  ///
  /// In en, this message translates to:
  /// **'The download didn\'t finish. Try again.'**
  String get downloadNotFinished;

  /// Shown when the user tries to save an export (a book, a backup or a vocabulary CSV) on an Android device that has no system file picker (some e-readers).
  ///
  /// In en, this message translates to:
  /// **'This device has no file picker, so Mekuru can\'t save files to storage here.'**
  String get commonNoSaveDialog;

  /// Downloads screen and Settings (Android): a background download (High quality translation model, offline word audio pack) that may use mobile data is waiting because the phone has no network at all. Shown instead of its percentage, which stands still meanwhile.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an internet connection.'**
  String get downloadWaitingConnection;

  /// Downloads screen and Settings (Android): a background download whose last attempt failed; it tries again by itself after a short wait. Shown instead of its percentage, which stands still meanwhile.
  ///
  /// In en, this message translates to:
  /// **'The download was interrupted. Trying again shortly…'**
  String get downloadRetrying;

  /// Downloads screen (word frequency row) and the starter pack card: the word frequency data is installed, but its switch in the dictionary list (Manage Dictionaries, commonManageDictionaries) is off, so search results are not ranked by it.
  ///
  /// In en, this message translates to:
  /// **'Installed, but turned off. Turn it on in Manage Dictionaries to rank search results.'**
  String get downloadsWordFrequencySwitchedOff;

  /// On-device manga OCR (Android) and starting any OCR scan: a failure with no message of its own. Shown on its own, as a scan's reason, or after a page number in localOcrPageError.
  ///
  /// In en, this message translates to:
  /// **'OCR couldn\'t continue. Try again.'**
  String get localOcrCouldNotContinue;

  /// Why a Komga or Kavita request failed when the server answered with something Mekuru can't read (a login page, another kind of server). Shown on its own or as {error} in serverSettingsLinkFailed and serverDialogConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'The server sent an answer Mekuru can\'t read. Make sure the URL points to your Komga or Kavita server.'**
  String get serverErrorUnreadable;

  /// Why a Komga or Kavita request (browsing, a connection test, linking books), or a custom OCR server connection test, failed when it has no message of its own. Shown on its own or as {error} in serverSettingsLinkFailed and serverDialogConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'The request couldn\'t be completed. Try again.'**
  String get serverErrorUnknown;

  /// Why a Komga or Kavita request failed when the secure (TLS) connection could not be set up and the certificate is not the problem: most often the address says https for a server that only speaks http. Shown on its own or as {error} in serverSettingsLinkFailed and serverDialogConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t make a secure connection to the server. If it doesn\'t use https, start its address with http://.'**
  String get serverErrorSecureConnection;

  /// Dictionary Manager banner when a file the user imported is not a dictionary Mekuru can read. Matches dictionaryManagerEmptySubtitle's names for the two formats.
  ///
  /// In en, this message translates to:
  /// **'This file couldn\'t be read as a dictionary. Import a Yomitan dictionary (.zip) or collection (.json).'**
  String get dictionaryImportUnreadable;

  /// Dictionary Manager banner when importing a dictionary file failed for a reason that has no message of its own.
  ///
  /// In en, this message translates to:
  /// **'The dictionary couldn\'t be imported. Try again.'**
  String get dictionaryImportFailed;

  /// Settings › General (Android): title of the switch that makes Mekuru use less memory.
  ///
  /// In en, this message translates to:
  /// **'Low RAM mode'**
  String get settingsLowRamModeTitle;

  /// Subtitle of the Low RAM mode switch (settingsLowRamModeTitle): who it is for.
  ///
  /// In en, this message translates to:
  /// **'For e-ink readers and devices with 4 GB of RAM or less'**
  String get settingsLowRamModeSubtitle;

  /// Title of the dialog that offers Low RAM mode on an Android device with 4 GB of RAM or less.
  ///
  /// In en, this message translates to:
  /// **'Turn on Low RAM mode?'**
  String get lowRamModeHintTitle;

  /// Body of the Low RAM mode offer. "Settings › Low RAM mode" names the screen and the switch; keep them matching settingsTitle and settingsLowRamModeTitle. "Enhanced Furigana Dictionary" matches downloadsEnhancedFuriganaTitle.
  ///
  /// In en, this message translates to:
  /// **'This device has 4 GB of RAM or less. Low RAM mode makes Mekuru use less memory, so Android is less likely to close it when you switch apps. It turns off sentence translation, on-device OCR, the Enhanced Furigana Dictionary and animations. You can change this in Settings › Low RAM mode.'**
  String get lowRamModeHintBody;

  /// Checkbox in the Low RAM mode offer. Ticked, the offer never comes back; otherwise it can come back a week after it was last shown.
  ///
  /// In en, this message translates to:
  /// **'Don\'t show this again'**
  String get lowRamModeHintDontShowAgain;

  /// Button in the Low RAM mode offer that turns the mode on.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get lowRamModeTurnOn;

  /// Button that closes a Low RAM mode dialog without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get lowRamModeNotNow;

  /// Shown after Low RAM mode is turned on while the Enhanced Furigana Dictionary (downloadsEnhancedFuriganaTitle) is loaded: only closing the app frees its memory.
  ///
  /// In en, this message translates to:
  /// **'The Enhanced Furigana Dictionary keeps about 250 MB of memory until Mekuru closes. Close Mekuru now to free it, then open it again.'**
  String get lowRamModeCloseBody;

  /// Button that closes the app to free the Enhanced Furigana Dictionary's memory.
  ///
  /// In en, this message translates to:
  /// **'Close Mekuru now'**
  String get lowRamModeCloseNow;

  /// Subtitle of a feature that Low RAM mode turns off.
  ///
  /// In en, this message translates to:
  /// **'Off in Low RAM mode'**
  String get lowRamModeOffHere;

  /// Tooltip of the reader's top-bar button that opens in-book search.
  ///
  /// In en, this message translates to:
  /// **'Search in book'**
  String get readerSearchTooltip;

  /// Hint in the in-book search field.
  ///
  /// In en, this message translates to:
  /// **'Search this book'**
  String get readerSearchHint;

  /// In-book search found nothing.
  ///
  /// In en, this message translates to:
  /// **'No matches in this book'**
  String get readerSearchNoResults;

  /// How many matches in-book search has found (so far, while it is still searching).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}}'**
  String readerSearchResultCount({required int count});

  /// In-book search stopped at its limit of {count} matches.
  ///
  /// In en, this message translates to:
  /// **'Showing the first {count} matches'**
  String readerSearchResultsCapped({required int count});

  /// Title of the manga setting that shows wide pages (two-page spreads) on their own in Spread view.
  ///
  /// In en, this message translates to:
  /// **'Detect two-page spreads'**
  String get mangaDetectSpreadsTitle;

  /// Subtitle of the manga setting that shows wide pages on their own in Spread view.
  ///
  /// In en, this message translates to:
  /// **'Show wide pages on their own in Spread view'**
  String get mangaDetectSpreadsSubtitle;

  /// Title of the per-book manga setting that moves every page pair in Spread view by one page.
  ///
  /// In en, this message translates to:
  /// **'Shift pairs by one page'**
  String get mangaShiftSpreadsTitle;

  /// Subtitle of the per-book setting that moves every page pair in Spread view by one page.
  ///
  /// In en, this message translates to:
  /// **'For books whose pages pair up wrongly'**
  String get mangaShiftSpreadsSubtitle;

  /// Label of the manga setting that chooses what is shown around the page.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get mangaBackgroundTitle;

  /// Manga background choice: plain black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get mangaBackgroundBlack;

  /// Manga background choice: plain dark gray.
  ///
  /// In en, this message translates to:
  /// **'Gray'**
  String get mangaBackgroundGray;

  /// Manga background choice: plain white.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get mangaBackgroundWhite;

  /// Manga background choice: the colour of the edge of the page on screen.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get mangaBackgroundAuto;

  /// Manga background choice: the page itself, enlarged and blurred.
  ///
  /// In en, this message translates to:
  /// **'Blur'**
  String get mangaBackgroundBlur;

  /// Button that adds a note to a highlight: in the highlight menu shown for selected text (it also highlights the selection), and in the sheet for a highlight held on the page.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get readerAddNote;

  /// Snack bar when deleting a book failed. The book is still in the library.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the book. It\'s still in your library. Try again.'**
  String get libraryDeleteBookFailed;

  /// Snack bar when a bookmark swiped away in the bookmarks list could not be deleted. The bookmark stays in the list.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the bookmark. Try again.'**
  String get readerBookmarkDeleteFailed;

  /// Snack bar when a highlight could not be deleted. The highlight stays.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the highlight. Try again.'**
  String get readerHighlightDeleteFailed;

  /// Snack bar when the note typed for a highlight could not be saved.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the note. Try again.'**
  String get readerNoteSaveFailed;

  /// Shown in place of a list or a text that could not be read from the device (bookmarks, highlights, dictionaries, servers, backups, saved words, a licence).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this. Close Mekuru and open it again.'**
  String get commonLoadFailed;

  /// Shown in the lookup sheet when looking up the tapped word failed.
  ///
  /// In en, this message translates to:
  /// **'The search didn\'t work. Try again.'**
  String get commonSearchFailed;

  /// Snack bar when exporting or sharing a file failed. {format} is a file type that stays untranslated: EPUB, CBZ or CSV.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export the {format}. Try again.'**
  String commonExportFailed({required String format});

  /// Snack bar when Delete OCR on a manga failed. The OCR text is still there.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the OCR text. Try again.'**
  String get ocrDeleteFailed;

  /// Snack bar when converting an EPUB to a manga failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t convert the book. Try again.'**
  String get libraryConvertToMangaFailed;

  /// Snack bar when the picked image could not be saved as the book's cover. The book keeps its old cover.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the cover. Try again.'**
  String get libraryCoverChangeFailed;

  /// Snack bar when the folder picked to import a manga from could not be read.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the folder. Pick it again.'**
  String get libraryReadFolderFailed;

  /// Title of the full backup page once the backup has been written.
  ///
  /// In en, this message translates to:
  /// **'Backup finished'**
  String get backupFullJobExportDoneTitle;

  /// iOS. Title of the full backup page while the finished backup is still inside the app.
  ///
  /// In en, this message translates to:
  /// **'Backup not saved yet'**
  String get backupFullNotSavedTitle;

  /// iOS. Text under backupFullNotSavedTitle, above the button backupFullSaveButton. size is a file size.
  ///
  /// In en, this message translates to:
  /// **'The full backup ({size}) is ready, but it is not saved yet. Choose where to keep it.'**
  String backupFullNotSaved({required String size});

  /// iOS. Button on the same page; asks backupFullDiscardConfirm first.
  ///
  /// In en, this message translates to:
  /// **'Close without saving'**
  String get backupFullDiscardButton;

  /// iOS. Question after backupFullDiscardButton, answered with Cancel or Delete.
  ///
  /// In en, this message translates to:
  /// **'Delete this backup? You have not saved it anywhere.'**
  String get backupFullDiscardConfirm;

  /// Title of the full restore page once the backup has been unpacked and Mekuru has to close or reload to use it.
  ///
  /// In en, this message translates to:
  /// **'Restore ready'**
  String get backupFullJobRestoreDoneTitle;

  /// Snack bar when creating a reading data backup failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the backup. Try again.'**
  String get backupNotCreated;

  /// Snack bar when exporting the latest reading data backup failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export the backup. Try again.'**
  String get backupExportNotFinished;

  /// Snack bar when the picked reading data backup file could not be opened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the file. Try again.'**
  String get backupFileNotOpened;

  /// Snack bar when restoring a reading data backup failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore the backup. Try again.'**
  String get backupRestoreNotFinished;

  /// Snack bar when a reading data backup was made by a newer version of Mekuru than the one installed.
  ///
  /// In en, this message translates to:
  /// **'This backup was made with a newer Mekuru. Update Mekuru, then try again.'**
  String get backupTooNew;

  /// Snack bar when the picked reading data backup file is damaged or is not a Mekuru backup.
  ///
  /// In en, this message translates to:
  /// **'This backup file can\'t be read. Pick another one.'**
  String get backupFileUnreadable;

  /// Snack bar when the books the user chose to overwrite from a backup could not be updated.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the books from the backup. Try again.'**
  String get backupApplyNotFinished;

  /// Snack bar when a full backup could not be started.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the full backup. Try again.'**
  String get backupFullNotStarted;

  /// Snack bar when a full restore could not be started.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the full restore. Try again.'**
  String get backupFullRestoreNotStarted;

  /// Snack bar when the dictionary order and enabled states from a restored backup could not be applied. Nothing changed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t apply the backup settings. Try again.'**
  String get dictionaryManagerPendingBackupFailed;

  /// Snack bar when adding a book or a collection to favorites, or removing it, could not be saved. The favorite stays as it was.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change your favorites. Try again.'**
  String get libraryFavoriteChangeFailed;

  /// Snack bar when a new book title could not be saved. The book keeps its old title.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t rename the book. Try again.'**
  String get libraryRenameBookFailed;

  /// Snack bar when a new collection name could not be saved. The collection keeps its old name.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t rename the collection. Try again.'**
  String get libraryRenameCollectionFailed;

  /// Snack bar when deleting a collection failed. The collection is still there.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the collection. Try again.'**
  String get libraryDeleteCollectionFailed;

  /// Snack bar when a new collection could not be created.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the collection. Try again.'**
  String get libraryCreateCollectionFailed;

  /// Snack bar when adding books to a collection, removing them from one, or reordering a collection's books could not be saved. Nothing changed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the change to your collections. Try again.'**
  String get libraryCollectionChangeFailed;

  /// Shown in the manga reader in place of a page whose image file couldn't be loaded.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this page\'s image.'**
  String get mangaPageImageLoadFailed;

  /// Manga reader error, under mangaReaderFailedToLoad: the manga's stored page data is missing, so it must be imported again.
  ///
  /// In en, this message translates to:
  /// **'This manga\'s page data is missing. Import the manga again.'**
  String get mangaReaderPagesMissing;

  /// EPUB reader error: the page that shows the book stopped (the system ended it, for example for memory) before the book appeared. A Retry button (commonRetry) follows.
  ///
  /// In en, this message translates to:
  /// **'The reader stopped while opening the book. Tap Retry to try again.'**
  String get readerStoppedWhileOpening;

  /// EPUB reader error: the book's file is gone from the device or could not be read, so the book has to be imported again. A Retry button (commonRetry) follows.
  ///
  /// In en, this message translates to:
  /// **'This book\'s file is missing or can\'t be read. Import the book again.'**
  String get readerBookFileUnreadable;

  /// EPUB reader error for a failure the user can only retry, for example the page reported an error while showing the book. A Retry button (commonRetry) follows.
  ///
  /// In en, this message translates to:
  /// **'The book couldn\'t be opened. Tap Retry to try again.'**
  String get readerCouldNotOpen;

  /// Name shown for the dictionary that holds the definitions the user wrote themselves.
  ///
  /// In en, this message translates to:
  /// **'My definitions'**
  String get userDictionaryName;

  /// Subtitle of the user's own dictionary in the dictionary manager.
  ///
  /// In en, this message translates to:
  /// **'Definitions you added'**
  String get userDictionarySubtitle;

  /// Confirmation body for deleting the dictionary that holds the user's own definitions.
  ///
  /// In en, this message translates to:
  /// **'Delete My definitions?\nEvery definition you wrote yourself will be lost. This cannot be undone.'**
  String get userDictionaryDeleteBody;

  /// Button at the end of lookup and dictionary search results, and when nothing is found, that opens a form to write a definition for the word.
  ///
  /// In en, this message translates to:
  /// **'Add my definition'**
  String get userDefinitionAdd;

  /// Title of the form, and tooltip of the button, for editing a definition the user wrote.
  ///
  /// In en, this message translates to:
  /// **'Edit my definition'**
  String get userDefinitionEdit;

  /// Label of the field for the word the user is defining.
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get userDefinitionTermLabel;

  /// Label of the optional field for the reading (kana) of the word the user is defining.
  ///
  /// In en, this message translates to:
  /// **'Reading (optional)'**
  String get userDefinitionReadingLabel;

  /// Label of the field for the definition the user writes.
  ///
  /// In en, this message translates to:
  /// **'Definition'**
  String get userDefinitionDefinitionLabel;

  /// Confirmation title for deleting a definition the user wrote.
  ///
  /// In en, this message translates to:
  /// **'Delete your definition of “{term}”?'**
  String userDefinitionDeleteTitle({required String term});

  /// Tooltip of the speaker button in a dictionary lookup
  ///
  /// In en, this message translates to:
  /// **'Play word audio'**
  String get wordAudioPlayTooltip;

  /// Snackbar when a word's audio can't be played
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play this word\'s audio.'**
  String get wordAudioFailed;

  /// Asked before downloading the word audio index off Wi-Fi
  ///
  /// In en, this message translates to:
  /// **'Word audio needs a word list of {size}. You\'re on mobile data or a hotspot, so downloading it may use your data plan.'**
  String wordAudioMobileBody({required String size});

  /// Downloads screen row
  ///
  /// In en, this message translates to:
  /// **'Word audio'**
  String get wordAudioTitle;

  /// Downloads screen row subtitle
  ///
  /// In en, this message translates to:
  /// **'An AI voice reads dictionary words aloud. This word list is needed once; each word\'s sound then downloads when you tap its speaker. Pitch accents are Tokyo dialect and may be off on rarer words.'**
  String get wordAudioDescription;

  /// Downloads screen row subtitle once installed
  ///
  /// In en, this message translates to:
  /// **'Word list installed. Tap the speaker in a lookup.'**
  String get wordAudioReady;

  /// Attributions card title
  ///
  /// In en, this message translates to:
  /// **'Word audio'**
  String get aboutWordAudioTitle;

  /// Attributions card description. Must say the voice is AI-generated.
  ///
  /// In en, this message translates to:
  /// **'Word audio is generated by AI with Google Cloud Text-to-Speech. It is not a recording of a person. Pitch accents are Tokyo dialect and may be off on rarer words.'**
  String get aboutWordAudioDescription;

  /// Attribution line prefix
  ///
  /// In en, this message translates to:
  /// **'Voice: '**
  String get aboutWordAudioVoiceLabel;

  /// Attribution line prefix, before the name of the pitch accent dictionary
  ///
  /// In en, this message translates to:
  /// **'Pitch accents: '**
  String get aboutWordAudioAccentsLabel;

  /// Attribution line prefix, before the tool that estimated accents for words the dictionary doesn't have
  ///
  /// In en, this message translates to:
  /// **'Accents for other words: '**
  String get aboutWordAudioOtherAccentsLabel;

  /// Attribution line prefix
  ///
  /// In en, this message translates to:
  /// **'Word list: '**
  String get aboutWordAudioWordsLabel;

  /// Anki field mapping source
  ///
  /// In en, this message translates to:
  /// **'Word Audio'**
  String get ankidroidDataSourceWordAudio;

  /// Preview under Word Audio in the Anki field mapping sheet, where other sources show the text they would fill in
  ///
  /// In en, this message translates to:
  /// **'Audio for this word'**
  String get ankidroidWordAudioPreview;

  /// Preview under Pitch Accent in the Anki field mapping sheet. The field holds a pitch accent graph (an image), so the preview names the readings it draws instead of showing it.
  ///
  /// In en, this message translates to:
  /// **'Pitch graph for {readings}'**
  String ankidroidPitchGraphPreview({required String readings});

  /// Shown after a card went to Anki without its word audio
  ///
  /// In en, this message translates to:
  /// **'The card was sent without audio, because the word\'s audio couldn\'t be added.'**
  String get wordAudioAnkiFailed;

  /// Downloads screen row
  ///
  /// In en, this message translates to:
  /// **'Word audio offline pack'**
  String get wordAudioPackTitle;

  /// Downloads screen row subtitle
  ///
  /// In en, this message translates to:
  /// **'Every word\'s audio on this device, so the speaker and Anki cards work without a connection.'**
  String get wordAudioPackDescription;

  /// Downloads screen row subtitle once installed
  ///
  /// In en, this message translates to:
  /// **'Installed. Word audio works offline.'**
  String get wordAudioPackReady;

  /// Asked before the offline pack starts downloading
  ///
  /// In en, this message translates to:
  /// **'This download is {size} and stays on your device. Word audio works without it: each word then downloads when you tap its speaker.'**
  String wordAudioPackWarning({required String size});

  /// Asked before the offline pack downloads off Wi-Fi
  ///
  /// In en, this message translates to:
  /// **'The offline pack is {size}. You\'re on mobile data or a hotspot, so downloading it may use your data plan.'**
  String wordAudioPackMobileBody({required String size});

  /// Android notification when the offline pack's download gives up
  ///
  /// In en, this message translates to:
  /// **'Word audio download failed'**
  String get wordAudioPackFailedTitle;

  /// iOS Live Activity text while the offline pack downloads
  ///
  /// In en, this message translates to:
  /// **'Downloading word audio'**
  String get backgroundWorkWordAudio;

  /// Tooltip of the button (showing 部) that opens the radical picker in dictionary search and the lookup sheet
  ///
  /// In en, this message translates to:
  /// **'Search by radical'**
  String get dictionarySearchByRadical;

  /// Radical picker header before any radical is picked
  ///
  /// In en, this message translates to:
  /// **'Tap the parts you can see in the kanji'**
  String get radicalPickerHint;

  /// Radical picker header: how many kanji contain every picked radical
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} matching kanji} other {{count} matching kanji}}'**
  String radicalPickerMatches({required int count});

  /// Attributions screen: label before the link to the radical decomposition files behind search by radical
  ///
  /// In en, this message translates to:
  /// **'Search by radical (RADKFILE/KRADFILE): '**
  String get aboutRadkfileLabel;

  /// Tooltip of the button that opens the handwriting pad in dictionary search and the lookup sheet
  ///
  /// In en, this message translates to:
  /// **'Draw a kanji'**
  String get dictionarySearchByHandwriting;

  /// Handwriting pad header, and the screen reader label of the drawing area. Recognition works best in stroke order
  ///
  /// In en, this message translates to:
  /// **'Write one kanji, in stroke order if you can'**
  String get handwritingHint;

  /// Tooltip of the handwriting pad button that removes the last stroke
  ///
  /// In en, this message translates to:
  /// **'Undo stroke'**
  String get handwritingUndoStroke;

  /// Asked before downloading the handwriting model over mobile data
  ///
  /// In en, this message translates to:
  /// **'The handwriting model is about {size}. You\'re on mobile data or a hotspot, so downloading it may use your data plan.'**
  String handwritingMobileDataBody({required String size});

  /// Downloads screen: title of the handwriting model row
  ///
  /// In en, this message translates to:
  /// **'Handwriting Recognition'**
  String get downloadsHandwritingTitle;

  /// Downloads screen: subtitle of the handwriting model row before it is downloaded
  ///
  /// In en, this message translates to:
  /// **'Draw kanji to look them up. Google\'s ML Kit model, about {size}'**
  String downloadsHandwritingDescription({required String size});

  /// Downloads screen: subtitle of the handwriting model row once downloaded
  ///
  /// In en, this message translates to:
  /// **'Draw kanji in dictionary search and lookups'**
  String get downloadsHandwritingDownloaded;

  /// Downloads screen: tooltip of the delete button on the handwriting row
  ///
  /// In en, this message translates to:
  /// **'Delete handwriting model'**
  String get downloadsDeleteHandwritingTooltip;

  /// Title of the dialog asking before the handwriting model is deleted
  ///
  /// In en, this message translates to:
  /// **'Delete Handwriting Model'**
  String get downloadsDeleteHandwritingTitle;

  /// Body of the dialog asking before the handwriting model is deleted
  ///
  /// In en, this message translates to:
  /// **'Delete the handwriting recognition model? You can download it again later.'**
  String get downloadsDeleteHandwritingBody;

  /// Downloads screen: text before the Google ML Kit link under the handwriting row
  ///
  /// In en, this message translates to:
  /// **'Handwriting recognition by '**
  String get downloadsHandwritingAttributionPrefix;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'en',
    'es',
    'id',
    'ja',
    'ru',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'id':
      return AppLocalizationsId();
    case 'ja':
      return AppLocalizationsJa();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
