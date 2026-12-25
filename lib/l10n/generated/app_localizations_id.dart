// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Mekuru';

  @override
  String get navLibrary => 'Pustaka';

  @override
  String get navDictionary => 'Kamus';

  @override
  String get navVocabulary => 'Kosakata';

  @override
  String get navYou => 'Anda';

  @override
  String get navRecent => 'Terbaru';

  @override
  String get navStats => 'Statistik';

  @override
  String get navFreeBooks => 'Buku gratis';

  @override
  String get recentlyReadTitle => 'Baru dibaca';

  @override
  String get recentlyReadEmpty => 'Buku yang Anda buka akan muncul di sini.';

  @override
  String recentlyReadDaysAgo({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari lalu',
      one: 'Kemarin',
      zero: 'Hari ini',
    );
    return '$_temp0';
  }

  @override
  String get settingsNavBarTitle => 'Bilah navigasi';

  @override
  String get navBarEditorHint =>
      'Seret untuk mengubah urutan. Maksimal 5 tab. Pustaka selalu ditampilkan. Tab yang disembunyikan dapat dibuka dari Pengaturan.';

  @override
  String get navBarLibraryNote => 'Selalu ditampilkan';

  @override
  String get navBarYouNote =>
      'Jika Anda dan Pengaturan sama-sama disembunyikan, Pengaturan ada di bilah atas Pustaka.';

  @override
  String get settingsSectionHiddenTabs => 'Tab tersembunyi';

  @override
  String get commonHelp => 'Bantuan';

  @override
  String get commonImport => 'Impor';

  @override
  String get commonOpenNow => 'Buka sekarang';

  @override
  String get commonCancel => 'Batal';

  @override
  String get commonClose => 'Tutup';

  @override
  String get commonSave => 'Simpan';

  @override
  String get commonDelete => 'Hapus';

  @override
  String get commonDownload => 'Unduh';

  @override
  String get commonOpenDictionary => 'Buka Kamus';

  @override
  String get commonManageDictionaries => 'Kelola Kamus';

  @override
  String get commonClearAll => 'Bersihkan semua';

  @override
  String get commonClearSearch => 'Hapus pencarian';

  @override
  String get commonBack => 'Kembali';

  @override
  String get commonRetry => 'Coba lagi';

  @override
  String get commonOk => 'OK';

  @override
  String get commonDone => 'Selesai';

  @override
  String get commonUndo => 'Batalkan';

  @override
  String get commonUnlock => 'Buka kunci';

  @override
  String get commonOpenSettings => 'Buka Pengaturan';

  @override
  String get commonOpenDownloads => 'Buka Unduhan';

  @override
  String get commonGotIt => 'Mengerti';

  @override
  String get settingsInfoTooltip => 'Apa fungsinya?';

  @override
  String get commonNoFilePicker =>
      'Perangkat ini tidak memiliki pemilih file, sehingga Mekuru tidak dapat membuka file dari penyimpanan di sini.';

  @override
  String get commonPickedFileUnreadable =>
      'Mekuru tidak dapat membaca file yang Anda pilih. Coba pilih lagi, atau pilih dari aplikasi atau folder lain.';

  @override
  String ankidroidAlreadyInDeck({required String deck}) {
    return 'Sudah ada di “$deck”';
  }

  @override
  String libraryBatchImportProgress({
    required int current,
    required int total,
  }) {
    return 'Mengimpor $current dari $total…';
  }

  @override
  String libraryImportedBooks({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buku diimpor',
      one: '$count buku diimpor',
    );
    return '$_temp0';
  }

  @override
  String libraryImportPartial({required int succeeded, required int total}) {
    return '$succeeded dari $total diimpor.';
  }

  @override
  String libraryImportFailedFile({
    required String file,
    required String reason,
  }) {
    return 'Tidak dapat mengimpor $file: $reason';
  }

  @override
  String get libraryImportReasonPasswordProtected =>
      'File ini dilindungi kata sandi.';

  @override
  String get libraryImportReasonSolidRar =>
      'File RAR ini memakai kompresi solid dari versi RAR lama, yang tidak dapat dibuka Mekuru. Kemas ulang halamannya sebagai file CBZ (ZIP), lalu impor file tersebut.';

  @override
  String get libraryImportReasonDamaged =>
      'File rusak atau formatnya tidak sesuai.';

  @override
  String get libraryImportReasonNoPages =>
      'Tidak ada halaman atau gambar yang ditemukan.';

  @override
  String libraryImportReasonImagesMissing({required String folder}) {
    return 'Gambar halaman tidak ditemukan. Letakkan di folder bernama “$folder” di samping file ini.';
  }

  @override
  String get libraryImportReasonInICloud =>
      'Beberapa filenya masih di iCloud dan tidak dapat diunduh. Di app File, sentuh dan tahan folder, ketuk Unduh Sekarang, lalu impor lagi.';

  @override
  String get libraryImportReasonUnsupported => 'Jenis file ini tidak didukung.';

  @override
  String get libraryImportReasonDictionary =>
      'Ini kamus, bukan buku. Impor di Pengelola Kamus.';

  @override
  String get libraryImportReasonBackup =>
      'Ini cadangan Mekuru, bukan buku. Pulihkan dari Cadangkan & Pulihkan di Pengaturan.';

  @override
  String get libraryImportReasonUnreadable => 'File tidak dapat dibaca.';

  @override
  String get libraryImportReasonUnknown => 'Terjadi kesalahan.';

  @override
  String librarySortTooltip({required String label}) {
    return 'Urutkan: $label';
  }

  @override
  String get libraryEmptyTitle => 'Perpustakaan Anda siap untuk buku pertama';

  @override
  String get libraryEmptySubtitle =>
      'Impor sesuatu untuk dibaca, pasang kamus, dan Anda akan siap menyimpan kata dalam beberapa menit.';

  @override
  String get libraryFreeBooksLink => 'Jelajahi buku gratis';

  @override
  String get libraryImportEpub => 'Impor EPUB';

  @override
  String get libraryImportManga => 'Impor Manga';

  @override
  String get libraryGetDictionaries => 'Dapatkan Kamus';

  @override
  String get libraryContinueReading => 'Lanjutkan membaca';

  @override
  String get libraryRestoreBackup => 'Pulihkan Cadangan';

  @override
  String get librarySupportedMediaTitle => 'Media yang Didukung';

  @override
  String get libraryEpubBooksTitle => 'Buku EPUB';

  @override
  String get libraryEpubBooksDescription =>
      'File .epub standar didukung. Ketuk tombol + lalu pilih \"Impor EPUB\" untuk menambahkannya dari perangkat Anda.';

  @override
  String get libraryMokuroTitle => 'Manga Mokuro';

  @override
  String get libraryMokuroDescription =>
      'Impor manga dengan memilih sebuah folder, lalu pilih file .mokuro atau .html. Gambar halaman akan dimuat dari folder saudara dengan nama yang sama.';

  @override
  String get libraryMokuroFormatDescription =>
      'File .mokuro dihasilkan oleh alat mokuro, yang menjalankan OCR pada halaman manga untuk mengekstrak teks Jepang.';

  @override
  String get libraryLearnHowToCreateMokuroFiles =>
      'Pelajari cara membuat file .mokuro';

  @override
  String get librarySortBy => 'Urutkan berdasarkan';

  @override
  String get librarySortDateImported => 'Tanggal diimpor';

  @override
  String get librarySortRecentlyRead => 'Baru saja dibaca';

  @override
  String get librarySortAlphabetical => 'Alfabetis';

  @override
  String get libraryImportTitle => 'Impor';

  @override
  String get libraryImportEpubSubtitle => 'Impor file EPUB';

  @override
  String get libraryLargeImportWarnTitle => 'Buku Besar';

  @override
  String libraryLargeImportWarnBody({required int sizeMb}) {
    return 'Buku terbesar yang dipilih berukuran $sizeMb MB. Perangkat ini memiliki memori terbatas, jadi buku yang sangat besar mungkin gagal dibuka di pembaca. Tetap impor?';
  }

  @override
  String get libraryLargeImportWarnAction => 'Tetap Impor';

  @override
  String get libraryFileNameTooLong =>
      'Nama file terlalu panjang untuk dibuka. Ganti nama file menjadi lebih pendek, lalu coba lagi.';

  @override
  String get libraryImportMangaSubtitle =>
      'Pilih arsip manga atau folder Mokuro';

  @override
  String get libraryImportPdf => 'Impor PDF';

  @override
  String get libraryImportPdfSubtitle => 'Impor file PDF';

  @override
  String get pdfScannedTitle => 'PDF ini tampaknya hasil pindaian';

  @override
  String pdfScannedBody({required String title}) {
    return 'Mekuru tidak menemukan teks yang bisa dibaca di \"$title\": halamannya berupa gambar, seperti hasil pindaian, jadi kata-katanya belum bisa diketuk. Anda tetap bisa membacanya halaman demi halaman.\n\nPDF yang dibuat dari teks, seperti kebanyakan ebook, langsung bisa dipakai. Untuk hasil pindaian, OCR (fitur Pro) dapat mengenali teksnya agar kata-katanya bisa diketuk.';
  }

  @override
  String libraryImportFromServer({required String serverName}) {
    return 'Unduh dari $serverName';
  }

  @override
  String get libraryImportMangaTitle => 'Impor Manga';

  @override
  String get libraryImportMangaDescription =>
      'Pilih apakah Anda ingin mengimpor arsip manga (CBZ, CBR, ZIP, atau RAR) atau folder hasil ekspor Mokuro.';

  @override
  String get libraryImportMokuroFolder => 'Folder Mokuro';

  @override
  String get libraryImportMokuroFolderSubtitle =>
      'Pilih folder berisi file .mokuro atau .html beserta folder gambar atau arsipnya. Subfolder ikut dicari.';

  @override
  String get libraryWhatIsMokuro => 'Apa itu Mokuro?';

  @override
  String get libraryImportCbzArchive => 'Arsip manga';

  @override
  String get libraryImportCbzArchiveSubtitle =>
      'Impor file .cbz, .cbr, .zip, atau .rar berisi halaman manga';

  @override
  String get libraryImportedWithoutOcrMessage =>
      'Diimpor tanpa OCR. Untuk mendapatkan overlay teks, impor hasil OCR eksternal (misal: .mokuro).';

  @override
  String get libraryCouldNotOpenMokuroProjectPage =>
      'Tidak dapat membuka halaman proyek Mokuro.';

  @override
  String get libraryNoMangaManifestFound =>
      'Tidak ditemukan file .mokuro atau .html di folder yang dipilih maupun subfoldernya.';

  @override
  String get librarySelectedFolder => 'Folder dipilih';

  @override
  String libraryMangaFilesFound({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file manga ditemukan',
      one: '$count file manga ditemukan',
    );
    return '$_temp0';
  }

  @override
  String get dictionarySearchHint => 'Cari dengan kanji, kana, atau romaji...';

  @override
  String get dictionaryNoDictionariesTitle => 'Belum ada kamus diimpor';

  @override
  String get dictionaryNoDictionariesSubtitle =>
      'Pasang starter pack atau impor kamus Yomitan Anda sendiri untuk mulai mencari.';

  @override
  String get dictionaryRecommendedStarterPack =>
      'Starter pack yang direkomendasikan';

  @override
  String get dictionaryNoEnabledTitle => 'Kamus Anda dinonaktifkan';

  @override
  String get dictionaryNoEnabledSubtitle =>
      'Aktifkan setidaknya satu kamus agar pencarian berfungsi, atau instal starter pack yang direkomendasikan.';

  @override
  String get dictionaryEnableDictionaries => 'Aktifkan kamus';

  @override
  String get dictionaryStarterPack => 'Paket pemula';

  @override
  String get dictionaryNoResultsFound => 'Tidak ada hasil.';

  @override
  String get dictionarySearchForAWord => 'Cari sebuah kata';

  @override
  String get dictionarySearchForAWordSubtitle =>
      'Ketik dalam kanji, hiragana, katakana, atau romaji';

  @override
  String get dictionaryRecent => 'Terbaru';

  @override
  String dictionarySavedWord({required String expression}) {
    return 'Disimpan \"$expression\"';
  }

  @override
  String get dictionaryWordAlreadyExistsInVocab =>
      'Kata sudah ada di daftar kosakata';

  @override
  String dictionaryCopiedWord({required String expression}) {
    return 'Disalin \"$expression\"';
  }

  @override
  String get dictionaryWordAlreadyExistsInAnki =>
      'Kata sudah ada di dek default';

  @override
  String dictionaryAddedToAnki({required String expression}) {
    return '\"$expression\" ditambahkan ke Anki';
  }

  @override
  String dictionarySentToAnkiMobile({required String expression}) {
    return '\"$expression\" dikirim ke AnkiMobile';
  }

  @override
  String get dictionaryCopyTooltip => 'Salin';

  @override
  String get dictionaryAlreadyInAnkiTooltip =>
      'Sudah ada di dek Anki default. Tekan lama untuk tetap menambahkannya';

  @override
  String get dictionaryCheckingAnkiTooltip => 'Memeriksa dek Anki default';

  @override
  String dictionarySendToAnkiTooltip({required String app}) {
    return 'Kirim ke $app';
  }

  @override
  String get dictionaryAlreadyInVocabTooltip => 'Sudah ada di daftar kosakata';

  @override
  String get dictionarySaveToVocabularyTooltip => 'Simpan ke Kosakata';

  @override
  String get dictionaryVeryCommon => 'Sangat Umum';

  @override
  String get dictionaryCommon => 'Umum';

  @override
  String get dictionaryUncommon => 'Tidak Umum';

  @override
  String get dictionaryRare => 'Jarang';

  @override
  String get dictionaryOnyomiLabel => 'Onyomi: ';

  @override
  String get dictionaryKunyomiLabel => 'Kunyomi: ';

  @override
  String dictionaryKanjiStrokeCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count guratan',
      one: '$count guratan',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryAnimateStrokeOrderTooltip => 'Animasi urutan guratan';

  @override
  String get vocabularySearchSavedWordsHint => 'Cari kata tersimpan';

  @override
  String get vocabularyExportCsvTooltip => 'Ekspor CSV';

  @override
  String get vocabularyEmptyTitle => 'Belum ada kata tersimpan';

  @override
  String get vocabularyEmptySubtitle =>
      'Simpan kata dari pencarian kamus atau saat membaca, dan akan muncul di sini beserta konteksnya.';

  @override
  String vocabularyNoMatches({required String query}) {
    return 'Tidak ada kecocokan untuk \"$query\"';
  }

  @override
  String get vocabularyNoMatchesSubtitle =>
      'Coba masukkan ekspresi, bacaan, atau sebagian definisi.';

  @override
  String vocabularySelectedCount({required int count}) {
    return '$count dipilih';
  }

  @override
  String get vocabularyDeselectAllTooltip => 'Batal pilih semua';

  @override
  String get vocabularySelectAllTooltip => 'Pilih semua';

  @override
  String get vocabularyExportSelectedTooltip => 'Ekspor yang dipilih';

  @override
  String get vocabularyCsvExported => 'CSV diekspor';

  @override
  String get vocabularyNoDefinition => 'Tidak ada definisi';

  @override
  String get vocabularyContextLabel => 'Konteks:';

  @override
  String vocabularyAddedOn({required String date}) {
    return 'Ditambahkan: $date';
  }

  @override
  String get vocabularyTabSaved => 'Tersimpan';

  @override
  String get vocabularyTabLookedUp => 'Dicari';

  @override
  String get vocabularySearchLookedUpHint => 'Cari kata yang pernah dicari';

  @override
  String vocabularyLookedUpTimes({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dicari $count kali',
      one: 'Dicari $count kali',
    );
    return '$_temp0';
  }

  @override
  String get vocabularySortMostLookedUp => 'Paling sering dicari';

  @override
  String get vocabularyHistoryEmptyTitle => 'Belum ada penelusuran';

  @override
  String get vocabularyHistoryEmptySubtitle =>
      'Kata yang Anda ketuk saat membaca tercantum di sini, sehingga mudah ditemukan lagi dan Anda dapat menyimpan yang ingin dipelajari.';

  @override
  String get vocabularyClearHistory => 'Hapus riwayat';

  @override
  String get vocabularyClearHistoryBody =>
      'Semua kata yang pernah dicari akan dihapus dari daftar. Kata yang Anda simpan tetap ada.';

  @override
  String vocabularyDeletedWord({required String expression}) {
    return 'Menghapus \"$expression\"';
  }

  @override
  String ocrPagesProgress({required int completed, required int total}) {
    return '$completed/$total halaman';
  }

  @override
  String ocrEtaSecondsRemaining({required int seconds}) {
    return '~$seconds detik tersisa';
  }

  @override
  String ocrEtaMinutesRemaining({required int minutes}) {
    return '~$minutes menit tersisa';
  }

  @override
  String ocrEtaHoursMinutesRemaining({
    required int hours,
    required int minutes,
  }) {
    return '~${hours}j ${minutes}m tersisa';
  }

  @override
  String get ocrPaused => 'OCR Dijeda';

  @override
  String get ocrComplete => 'OCR Selesai';

  @override
  String get ocrFailed => 'OCR Gagal';

  @override
  String get ocrTapForDetails => 'Ketuk untuk detail';

  @override
  String get ocrCustomServerRequiredTitle => 'Server OCR Kustom Diperlukan';

  @override
  String get ocrCustomServerRequiredBody =>
      'OCR manga jarak jauh sekarang menggunakan server milik Anda. Buka Pengaturan dan tambahkan URL server OCR kustom beserta shared key yang sesuai.';

  @override
  String get ocrCustomServerKeyRequiredTitle =>
      'Pengaturan Server Kustom Diperlukan';

  @override
  String get ocrCustomServerKeyRequiredBody =>
      'Server OCR kustom memerlukan shared key. Buka pengaturan Server OCR Kustom dan masukkan nilai AUTH_API_KEY yang sama seperti di server Anda.';

  @override
  String get proTitle => 'Pro';

  @override
  String get proPurchaseConfirmed => 'Pembelian Anda telah dikonfirmasi!';

  @override
  String get proUnlockOnceTitle => 'Buka Pro sekali';

  @override
  String get proStatusUnlocked => 'Terbuka';

  @override
  String get proStatusLocked => 'Terkunci';

  @override
  String get proUnlockDescription =>
      'Pembelian satu kali untuk fitur pembaca tingkat lanjut.';

  @override
  String get proRestorePurchase => 'Pulihkan Pembelian';

  @override
  String get proFeatureAutoCropTitle => 'Pangkas Otomatis';

  @override
  String get proFeatureAutoCropDescription =>
      'Pangkas margin kosong halaman manga setelah pengaturan satu kali per buku.';

  @override
  String get proFeatureHighlightsTitle => 'Sorotan Buku';

  @override
  String get proFeatureHighlightsDescription =>
      'Simpan dan tinjau kembali bagian-bagian yang disorot saat membaca buku EPUB.';

  @override
  String get proFeatureLocalOcrTitle => 'OCR di perangkat';

  @override
  String get proFeatureLocalOcrDescription =>
      'Kenali teks manga secara offline di ponsel Anda dengan model manga-ocr dari kha-white dan Comic Text Detector. Proses ini berat: kecepatannya sangat bervariasi antar ponsel, serta menguras baterai. Uji perangkat Anda sebelum membeli.';

  @override
  String get proFeatureLocalOcrDescriptionIos =>
      'Kenali teks manga secara offline di perangkat Anda dengan pengenalan teks Apple. Pemindaian tetap berjalan setelah Anda meninggalkan Mekuru, dan dijeda jika iOS menghentikannya.';

  @override
  String get proFeatureCustomOcrTitle => 'Server OCR Kustom';

  @override
  String get proFeatureCustomOcrDescription =>
      'Jalankan OCR manga jarak jauh dengan server dan kunci bersama milik Anda sendiri.';

  @override
  String get proServerRepo => 'Repositori Server';

  @override
  String get proActiveTitle => 'Anda memiliki Mekuru Pro';

  @override
  String get proActiveSubtitle =>
      'Pembelian Anda aktif di perangkat ini. Semua fitur Pro telah terbuka.';

  @override
  String get proUnlock => 'Buka Pro';

  @override
  String proUnlockWithPrice({required String price}) {
    return 'Buka Pro $price';
  }

  @override
  String get downloadsTitle => 'Unduhan';

  @override
  String get downloadsRecommendedStarterPackTitle =>
      'Paket awal yang direkomendasikan';

  @override
  String get downloadsRecommendedStarterPackSubtitle =>
      'Instal Jitendex dan data frekuensi kata secara bersamaan untuk penyiapan tercepat.';

  @override
  String get downloadsStarterPackJmdict => 'JMdict English';

  @override
  String get downloadsStarterPackWordFrequency => 'Frekuensi Kata';

  @override
  String downloadsStarterPackMobileDataBody({required String size}) {
    return 'Ukuran kamus-kamus ini sekitar $size. Anda sedang memakai data seluler atau hotspot, jadi mengunduhnya mungkin memakai kuota data Anda.';
  }

  @override
  String get downloadsInstallStarterPack => 'Instal Paket Awal';

  @override
  String get downloadsSectionDictionaries => 'Kamus';

  @override
  String get downloadsSectionAssets => 'Aset';

  @override
  String downloadsDownloadingPercent({required int percent}) {
    return 'Mengunduh... $percent%';
  }

  @override
  String get downloadsImporting => 'Mengimpor...';

  @override
  String get downloadsExtractingFiles => 'Mengekstrak file...';

  @override
  String get downloadsJpdbAttribution =>
      'Data frekuensi kata dari JPDB (jpdb.io), didistribusikan oleh Kuuuube.';

  @override
  String get commonListSeparator => ', ';

  @override
  String get downloadsEdrdgAttributionSuffix =>
      ' oleh Electronic Dictionary Research and Development Group (EDRDG), dilisensikan di bawah CC BY-SA 4.0.';

  @override
  String get downloadsKanjiVgAttributionPrefix =>
      'Data urutan guratan kanji dari ';

  @override
  String get downloadsKanjiVgAttributionSuffix =>
      ' (Ulrich Apel), dilisensikan di bawah CC BY-SA 3.0.';

  @override
  String get downloadsUniDicAttributionPrefix => 'Didukung oleh ';

  @override
  String get downloadsUniDicAttributionSuffix =>
      ' (NINJAL), didistribusikan di bawah lisensi tripel BSD/GPL/LGPL.';

  @override
  String get downloadsKanjiStrokeOrderTitle => 'Urutan Guratan Kanji';

  @override
  String downloadsKanjiStrokeOrderDownloaded({required int count}) {
    return '$count file urutan guratan telah diunduh';
  }

  @override
  String get downloadsKanjiStrokeOrderDescription =>
      'Unduh data urutan guratan kanji dari KanjiVG';

  @override
  String downloadsKanjiStrokeOrderMobileDataBody({required String size}) {
    return 'Ukuran data urutan guratan sekitar $size. Anda sedang memakai data seluler atau hotspot, jadi mengunduhnya mungkin memakai kuota data Anda.';
  }

  @override
  String get downloadsDeleteKanjiDataTooltip => 'Hapus data kanji';

  @override
  String get downloadsDeleteKanjiDataTitle => 'Hapus Data Kanji';

  @override
  String get downloadsDeleteKanjiDataBody =>
      'Hapus semua file urutan goresan kanji yang sudah diunduh? Anda dapat mengunduhnya lagi nanti.';

  @override
  String get downloadsWordFrequencyDownloaded =>
      'Data frekuensi kata berhasil diunduh';

  @override
  String get downloadsWordFrequencyDescription =>
      'Unduh data frekuensi kata untuk peringkat hasil pencarian';

  @override
  String get downloadsDeleteFrequencyDataTooltip => 'Hapus data frekuensi';

  @override
  String get downloadsDeleteFrequencyDataTitle => 'Hapus Data Frekuensi';

  @override
  String get downloadsDeleteFrequencyDataBody =>
      'Hapus data frekuensi kata? Hasil pencarian tidak lagi diurutkan berdasarkan frekuensi. Anda bisa mengunduhnya lagi nanti.';

  @override
  String get downloadsJmdictDownloaded =>
      'Kamus Jepang-Inggris berhasil diunduh';

  @override
  String get downloadsJmdictDescription => 'Unduh kamus Jepang-Inggris';

  @override
  String get downloadsDeleteJmdictTooltip => 'Hapus JMdict';

  @override
  String get downloadsChooseJmdictVariant => 'Pilih varian JMdict';

  @override
  String get downloadsJmdictStandardSubtitle => 'Kamus standar (~15 MB)';

  @override
  String get downloadsJmdictExamplesTitle =>
      'JMdict Inggris dengan Contoh Kalimat';

  @override
  String get downloadsJmdictExamplesSubtitle =>
      'Termasuk contoh kalimat (~18 MB)';

  @override
  String get downloadsDeleteJmdictTitle => 'Hapus JMdict';

  @override
  String get downloadsDeleteJmdictBody =>
      'Hapus JMdict beserta seluruh entri di dalamnya? Anda dapat mengunduhnya lagi nanti.';

  @override
  String get downloadsKanjidicDownloaded => 'Kamus kanji berhasil diunduh';

  @override
  String get downloadsKanjidicDescription => 'Unduh kamus kanji';

  @override
  String get downloadsDeleteKanjidicTooltip => 'Hapus KANJIDIC';

  @override
  String get downloadsDeleteKanjidicTitle => 'Hapus KANJIDIC';

  @override
  String get downloadsDeleteKanjidicBody =>
      'Hapus KANJIDIC dan semua entri di dalamnya? Anda bisa mengunduhnya lagi nanti.';

  @override
  String get downloadsEnhancedFuriganaTitle =>
      'Kamus Furigana yang Ditingkatkan';

  @override
  String get downloadsEnhancedFuriganaInstalled =>
      'Aktif. Mulai ulang aplikasi jika perubahan belum muncul.';

  @override
  String get downloadsEnhancedFuriganaUseTitle =>
      'Gunakan kamus yang ditingkatkan';

  @override
  String get downloadsEnhancedFuriganaUseSubtitle =>
      'Ini hanya memengaruhi akurasi cara baca — bukan menampilkan atau menyembunyikan furigana. Nonaktifkan jika ketukan pada kata berhenti bekerja; unduhan tetap disimpan dan Anda dapat mengaktifkannya lagi kapan saja. Mulai ulang aplikasi untuk menerapkan.';

  @override
  String get downloadsEnhancedFuriganaDescription =>
      'Meningkatkan akurasi pembacaan untuk furigana yang dihasilkan dan pencarian kata (sekitar 10.000 kata tambahan). Tidak mengaktifkan atau menonaktifkan furigana. Unduh 45 MB, 250 MB di penyimpanan.';

  @override
  String get downloadsEnhancedFuriganaRemoveTooltip =>
      'Hapus kamus yang ditingkatkan';

  @override
  String downloadsEnhancedFuriganaDownloadingPercent({required int percent}) {
    return 'Mengunduh kamus yang ditingkatkan... $percent%';
  }

  @override
  String get downloadsEnhancedFuriganaExtracting => 'Mengekstrak...';

  @override
  String get downloadsEnhancedFuriganaConfirmRemoveTitle =>
      'Hapus kamus yang ditingkatkan?';

  @override
  String get downloadsEnhancedFuriganaConfirmRemoveBody =>
      'Ini akan membebaskan sekitar 250 MB ruang penyimpanan. Pada peluncuran berikutnya, aplikasi akan kembali ke kamus bawaan. Anda bisa mengunduhnya lagi nanti dari layar ini.';

  @override
  String get commonClear => 'Bersihkan';

  @override
  String get commonShow => 'Tampilkan';

  @override
  String get commonHide => 'Sembunyikan';

  @override
  String get commonSubmit => 'Kirim';

  @override
  String get commonLoading => 'Memuat...';

  @override
  String get commonError => 'Kesalahan';

  @override
  String get commonRestore => 'Pulihkan';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get settingsSectionGeneral => 'Umum';

  @override
  String get settingsAppLanguageTitle => 'Bahasa Aplikasi';

  @override
  String settingsAppLanguageSystemValue({required String language}) {
    return 'Default sistem ($language)';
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
  String get settingsSectionAppearance => 'Tampilan';

  @override
  String get settingsSectionDictionary => 'Kamus';

  @override
  String get settingsSectionVocabularyExport => 'Kosakata & Ekspor';

  @override
  String get settingsSectionServerSync => 'Sinkronisasi Server';

  @override
  String get settingsServerSyncTitle => 'Server Buku';

  @override
  String get settingsServerSyncSubtitle =>
      'Jelajahi dan sinkronkan dengan Komga atau Kavita';

  @override
  String get settingsSectionPro => 'Pro';

  @override
  String get settingsSectionDownloads => 'Unduhan';

  @override
  String get settingsSectionBackupRestore => 'Cadangan & Pulihkan';

  @override
  String get settingsSectionAboutFeedback => 'Tentang & Masukan';

  @override
  String get settingsStartupScreenTitle => 'Layar Awal';

  @override
  String get settingsStartupScreenLastRead => 'Buku Terakhir Dibaca';

  @override
  String get settingsThemeTitle => 'Tema';

  @override
  String get settingsThemeLight => 'Terang';

  @override
  String get settingsThemeDark => 'Gelap';

  @override
  String get settingsThemeSystemDefault => 'Default sistem';

  @override
  String get settingsColorThemeTitle => 'Tema Warna';

  @override
  String get settingsPureBlackTitle => 'Tema gelap hitam pekat';

  @override
  String get settingsPureBlackSubtitle =>
      'Untuk layar AMOLED: latar hitam di mode gelap dan di halaman gelap pembaca';

  @override
  String get settingsLibraryColumnsTitle => 'Kolom perpustakaan';

  @override
  String get settingsLibraryColumnsAuto => 'Otomatis';

  @override
  String get settingsColorThemeMekuruRed => 'Mekuru Merah';

  @override
  String get settingsColorThemeIndigo => 'Nila';

  @override
  String get settingsColorThemeTeal => 'Toska';

  @override
  String get settingsColorThemeDeepPurple => 'Ungu Tua';

  @override
  String get settingsColorThemeBlue => 'Biru';

  @override
  String get settingsColorThemeGreen => 'Hijau';

  @override
  String get settingsColorThemeOrange => 'Oranye';

  @override
  String get settingsColorThemePink => 'Merah Muda';

  @override
  String get settingsColorThemeBlueGrey => 'Abu-abu Kebiruan';

  @override
  String get settingsFontSizeTitle => 'Ukuran Font';

  @override
  String settingsPointsValue({required int points}) {
    return '$points pt';
  }

  @override
  String get settingsColorModeTitle => 'Mode Warna';

  @override
  String get settingsColorModeNormal => 'Normal';

  @override
  String get settingsColorModeSepia => 'Sepia';

  @override
  String get settingsColorModeDark => 'Gelap';

  @override
  String get settingsFontFamilyTitle => 'Font';

  @override
  String get settingsFontFamilyBook => 'Bawaan buku';

  @override
  String get settingsFontFamilyMincho => 'Mincho';

  @override
  String get settingsFontFamilyGothic => 'Gothic';

  @override
  String get settingsFontAdd => 'Tambah font…';

  @override
  String get settingsFontAddNotAFont => 'File ini bukan font.';

  @override
  String get settingsFontAddCollection =>
      'Koleksi font (.ttc) tidak didukung. Pilih file .ttf atau .otf.';

  @override
  String get settingsFontAddTooLarge =>
      'Font ini terlalu besar (lebih dari 29,99 MB).';

  @override
  String get settingsFontAddFailed => 'Font ini tidak dapat ditambahkan.';

  @override
  String get settingsFontRemoveTooltip => 'Keluarkan font';

  @override
  String get settingsFontRemoveTitle => 'Keluarkan font?';

  @override
  String settingsFontRemoveBody({required String name}) {
    return '“$name” akan dikeluarkan dari Mekuru. File asal yang Anda tambahkan tidak terpengaruh.';
  }

  @override
  String get settingsSepiaIntensityTitle => 'Intensitas Sepia';

  @override
  String get settingsKeepScreenOnTitle => 'Layar Selalu Aktif';

  @override
  String get settingsKeepScreenOnSubtitle => 'Cegah layar mati saat membaca';

  @override
  String settingsHorizontalMarginValue({required int pixels}) {
    return 'Margin Horizontal: ${pixels}px';
  }

  @override
  String settingsVerticalMarginValue({required int pixels}) {
    return 'Margin Vertikal: ${pixels}px';
  }

  @override
  String get settingsLineSpacingTitle => 'Spasi Baris';

  @override
  String get settingsLetterSpacingTitle => 'Spasi Huruf';

  @override
  String get settingsSpacingBook => 'Bawaan buku';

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
  String get settingsSwipeSensitivityTitle => 'Sensitivitas Geser';

  @override
  String settingsPercentValue({required int percent}) {
    return '$percent%';
  }

  @override
  String get settingsSwipeSensitivityHint =>
      'Lebih rendah = butuh gerakan jari lebih sedikit untuk menggeser';

  @override
  String get settingsManageDictionariesSubtitle =>
      'Impor, urutkan ulang, aktif/nonaktifkan';

  @override
  String get settingsLookupFontSizeTitle => 'Ukuran Font Pencarian';

  @override
  String get settingsFilterRomanLetterEntriesTitle =>
      'Sembunyikan Entri Kata Bahasa Inggris';

  @override
  String get settingsFilterRomanLetterEntriesSubtitle =>
      'Cari \"dog\" dan lihat 犬, bukan kata bahasa Inggris \"dog\"';

  @override
  String get settingsAutoFocusSearchTitle => 'Pencarian Autofokus';

  @override
  String get settingsAutoFocusSearchSubtitle =>
      'Buka keyboard saat tab kamus dipilih';

  @override
  String settingsAnkiDroidIntegrationTitle({required String app}) {
    return 'Integrasi $app';
  }

  @override
  String get settingsAnkiDroidIntegrationSubtitle =>
      'Atur tipe catatan, dek, dan pemetaan kolom';

  @override
  String get settingsProUnavailableSubtitle =>
      'Layanan Pro sedang tidak tersedia sementara.';

  @override
  String get settingsProSubtitle =>
      'Buka fitur auto-crop, sorotan buku, dan OCR manga';

  @override
  String get settingsWhiteThresholdTitle => 'Ambang Putih';

  @override
  String settingsWhiteThresholdSubtitle({required int threshold}) {
    return '$threshold (nilai lebih rendah mengabaikan lebih banyak artefak mendekati putih)';
  }

  @override
  String get settingsCustomOcrServerTitle => 'Server OCR Kustom';

  @override
  String get settingsCustomOcrServerNotConfigured =>
      'Belum dikonfigurasi. Tambahkan URL server dan shared key milik Anda sendiri.';

  @override
  String settingsCustomOcrServerConfigured({required String url}) {
    return '$url\nGunakan shared key yang sama seperti di server Anda.';
  }

  @override
  String get settingsCustomOcrServerUrlLabel => 'URL Server';

  @override
  String get settingsCustomOcrServerUrlHint => 'http://192.168.1.100:8000';

  @override
  String get settingsCustomOcrServerLearnHow =>
      'Pelajari cara menjalankan server sendiri';

  @override
  String get settingsCustomOcrServerTestAction => 'Uji koneksi';

  @override
  String get settingsCustomOcrServerTesting => 'Menguji koneksi...';

  @override
  String settingsCustomOcrServerHealthy({required String status}) {
    return 'Terhubung. /health mengembalikan status: $status.';
  }

  @override
  String get settingsCustomOcrServerKeyLabel => 'Shared key kustom';

  @override
  String get settingsCustomOcrServerKeyHint => 'Diperlukan AUTH_API_KEY';

  @override
  String get settingsCustomOcrServerDescription =>
      'Masukkan AUTH_API_KEY bersama yang sama dengan server OCR Anda. Mekuru akan mengirim sebagai Authorization: Bearer <key> untuk permintaan OCR manga jarak jauh.';

  @override
  String get settingsCustomOcrServerUrlRequired => 'Masukkan URL server Anda.';

  @override
  String get settingsCustomOcrServerUrlInvalid =>
      'Masukkan URL server lengkap http:// atau https://.';

  @override
  String get settingsCustomOcrServerUrlSpacesOrSymbols =>
      'Hapus spasi dan simbol seperti < > dari alamat server.';

  @override
  String get settingsCustomOcrServerAllowSelfSigned =>
      'Terima sertifikat yang ditandatangani sendiri';

  @override
  String get settingsCustomOcrServerAllowSelfSignedSubtitle =>
      'Untuk server https:// yang memakai sertifikatnya sendiri. Mekuru akan menerima sertifikat apa pun dari server ini.';

  @override
  String get settingsCustomOcrServerKeyRequired =>
      'Shared key diperlukan untuk server kustom.';

  @override
  String get settingsDownloadsSubtitle => 'Kamus, data kanji, dan lainnya';

  @override
  String get settingsBackupRestoreTitle => 'Cadangkan & Pulihkan';

  @override
  String get settingsBackupRestoreSubtitle =>
      'Cadangkan dan pulihkan data Anda';

  @override
  String get settingsSendFeedbackSubtitle => 'Laporkan bug atau sarankan fitur';

  @override
  String get settingsFeedbackThanks => 'Terima kasih atas masukan Anda!';

  @override
  String get settingsFeedbackFailed =>
      'Gagal mengirim masukan. Silakan coba lagi.';

  @override
  String get settingsRateMekuruTitle => 'Beri nilai Mekuru';

  @override
  String get settingsRateMekuruSubtitle => 'Suka Mekuru? Tulis ulasan';

  @override
  String get settingsDocumentationTitle => 'Dokumentasi';

  @override
  String get settingsDocumentationSubtitle => 'Panduan dan artikel cara pakai';

  @override
  String get settingsAboutMekuruTitle => 'Tentang Mekuru';

  @override
  String get settingsAboutMekuruSubtitle => 'Versi, lisensi, dan lainnya';

  @override
  String get feedbackTitle => 'Kirim Masukan';

  @override
  String get feedbackNameLabel => 'Nama';

  @override
  String get feedbackNameHint => 'Nama Anda';

  @override
  String get feedbackEmailLabel => 'Email';

  @override
  String get feedbackEmailHint => 'your@email.com';

  @override
  String get feedbackMessageLabel => 'Pesan';

  @override
  String get feedbackRequired => '(wajib diisi)';

  @override
  String get feedbackMessageHint =>
      'Jelaskan bug atau permintaan fitur Anda...';

  @override
  String get feedbackMessageRequiredError => 'Silakan masukkan pesan';

  @override
  String get backupTitle => 'Cadangkan & Pulihkan';

  @override
  String get backupSectionBackup => 'Cadangan data bacaan';

  @override
  String get backupCreateNowTitle => 'Buat cadangan data bacaan';

  @override
  String get backupCreateNowSubtitle =>
      'Menyimpan pengaturan, kemajuan membaca, bookmark, sorotan, kosakata, dan statistik Anda ke file .mekuru berukuran kecil. Buku, manga, dan kamus tidak disertakan.';

  @override
  String get backupExportTitle => 'Ekspor cadangan data bacaan (.mekuru)';

  @override
  String get backupExportSubtitle =>
      'Simpan cadangan data bacaan terbaru ke file pilihan Anda.';

  @override
  String get backupScopeNoteTitle => 'Dua jenis cadangan';

  @override
  String get backupScopeNoteBody =>
      'Cadangan data bacaan (.mekuru): file kecil berisi pengaturan, urutan kamus, bookmark, sorotan, kosakata, dan statistik membaca Anda. Mengimpornya akan menggabungkannya dengan yang sudah ada di Mekuru. Cadangan lengkap (.zip): semuanya, termasuk buku, manga, dan kamus Anda. Memulihkannya akan mengganti semua yang ada di Mekuru pada perangkat ini.';

  @override
  String get backupScopeNoteRestore =>
      'Setelah mengimpor data bacaan, impor ulang konten EPUB atau manga yang sama dan riwayatnya akan kembali. Riwayat waktu baca hanya dipulihkan jika perangkat ini belum memilikinya; statistik kosakata digabungkan dengan yang sudah ada. Pengaturan kamus yang cocok dapat diterapkan nanti dari Pengelola Kamus.';

  @override
  String get backupAutoBackupIntervalTitle => 'Interval cadangan otomatis';

  @override
  String get backupIntervalOff => 'Mati';

  @override
  String get backupIntervalDaily => 'Harian';

  @override
  String get backupIntervalWeekly => 'Mingguan';

  @override
  String get backupImportFileTitle => 'Impor data bacaan (.mekuru)';

  @override
  String get backupImportFileSubtitle =>
      'Menggabungkan pengaturan, kemajuan, bookmark, sorotan, dan kosakata dari file .mekuru ke Mekuru. Impor ulang konten EPUB atau manga yang sama untuk mengembalikan riwayatnya.';

  @override
  String get backupSectionHistory => 'Riwayat cadangan data bacaan';

  @override
  String get backupNoBackupsYet => 'Belum ada cadangan data bacaan';

  @override
  String get backupCreatedSuccess => 'Cadangan data bacaan dibuat';

  @override
  String get backupNoBackupsToExport =>
      'Tidak ada cadangan data bacaan untuk diekspor. Buat satu terlebih dahulu.';

  @override
  String get backupExportedSuccess => 'Cadangan data bacaan diekspor';

  @override
  String get backupInvalidFile =>
      'Silakan pilih file cadangan data bacaan .mekuru.';

  @override
  String backupBooksUpdatedFromBackup({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buku diperbarui dari cadangan',
      one: '$count buku diperbarui dari cadangan',
    );
    return '$_temp0';
  }

  @override
  String get backupConflictDialogTitle => 'Buku Konflik';

  @override
  String get backupConflictDialogBody =>
      'Buku-buku berikut sudah memiliki data bacaan. Pilih yang ingin ditimpa dengan data cadangan:';

  @override
  String backupConflictInBackup({required String progress}) {
    return 'Di cadangan: $progress';
  }

  @override
  String backupConflictOnDevice({required String progress}) {
    return 'Di perangkat ini: $progress';
  }

  @override
  String get backupConflictSkipAll => 'Lewati Semua';

  @override
  String backupConflictOverwriteSelected({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Timpa $count',
      one: 'Timpa $count',
    );
    return '$_temp0';
  }

  @override
  String get backupBookTypeEpub => 'EPUB';

  @override
  String get backupBookTypeManga => 'Manga';

  @override
  String get backupRestoreSummarySettingsRestored =>
      'Pengaturan berhasil dipulihkan';

  @override
  String get backupRestoreSummarySettingsPartial =>
      'Sebagian pengaturan tidak dapat dipulihkan';

  @override
  String backupRestoreSummaryWords({required int added, required int skipped}) {
    return '$added kata ditambahkan, $skipped dilewati';
  }

  @override
  String backupRestoreSummaryBooksRestored({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buku berhasil dipulihkan',
      one: '$count buku berhasil dipulihkan',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreSummaryBooksPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count buku menunggu konten EPUB atau manga yang sama untuk diimpor ulang',
      one:
          '$count buku menunggu konten EPUB atau manga yang sama untuk diimpor ulang',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreComplete => 'Pemulihan selesai';

  @override
  String get backupRestoreDialogTitle => 'Impor data bacaan?';

  @override
  String backupRestoreDialogBody({required String fileName}) {
    return 'Ini akan menggabungkan pengaturan dan data bacaan dari $fileName ke Mekuru: bookmark, sorotan, daftar kosakata, dan kemajuan. Ini tidak memulihkan file buku, manga, atau kamus. Setelah mengimpor, impor ulang konten EPUB atau manga yang sama untuk mengembalikan riwayatnya. Riwayat waktu baca hanya dipulihkan jika perangkat ini belum memilikinya; statistik kosakata digabungkan dengan yang sudah ada. Pengaturan Anda saat ini akan ditimpa.';
  }

  @override
  String get backupQueueDictionaryPreferencesTitle =>
      'Antrekan pengaturan kamus dari cadangan ini';

  @override
  String get backupQueueDictionaryPreferencesBody =>
      'Anda dapat menerapkan urutan kamus dan status aktifnya nanti dari Pengelola Kamus.';

  @override
  String backupRestoreSummaryDictionaryPreferencesQueued({
    required int matching,
    required int missing,
  }) {
    return 'Pengaturan kamus diantrekan: $matching siap diterapkan, $missing tidak ditemukan dan akan dilewati';
  }

  @override
  String get backupRestoreSummaryDictionaryPreferencesSkipped =>
      'Pengaturan kamus tidak diantrekan';

  @override
  String get backupDeleteDialogTitle => 'Hapus Cadangan?';

  @override
  String backupDeleteDialogBody({required String fileName}) {
    return 'Hapus $fileName? Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String get backupHistoryTypeAuto => 'Cadangan otomatis';

  @override
  String get backupHistoryTypeManual => 'Cadangan manual';

  @override
  String get readerDismiss => 'Tutup';

  @override
  String get readerLoadTimeout =>
      'Pembaca terlalu lama memuat. Ketuk coba lagi untuk mengulang.';

  @override
  String get readerStorageFullPlaceNotSaved =>
      'Penyimpanan perangkat ini penuh, jadi Mekuru tidak dapat menyimpan posisi baca di buku ini sampai Anda mengosongkan sebagian ruang.';

  @override
  String get readerUserFontFailed =>
      'Font ini tidak dapat dimuat; menampilkan font bawaan buku.';

  @override
  String get readerVerticalTextNonNativeWarning =>
      'Buku ini awalnya tidak diformat untuk teks vertikal. Beberapa tampilan mungkin bermasalah.';

  @override
  String get readerHorizontalTextNonNativeWarning =>
      'Buku ini awalnya diformat untuk teks vertikal. Beberapa tampilan mungkin bermasalah dalam mode horizontal.';

  @override
  String get readerBookmarkRemoved => 'Bookmark dihapus';

  @override
  String get readerDictionaryLoading =>
      'Kamus masih dimuat — coba lagi sebentar.';

  @override
  String get readerDictionaryUnavailable =>
      'Kamus gagal dimuat. Mulai ulang aplikasi untuk mencoba lagi.';

  @override
  String get readerPageBookmarked => 'Halaman ditandai';

  @override
  String get readerTableOfContents => 'Daftar Isi';

  @override
  String get readerRemoveBookmarkTooltip => 'Hapus Bookmark';

  @override
  String get readerBookmarkPageTooltip => 'Tandai Halaman';

  @override
  String get readerViewBookmarksTooltip => 'Lihat Bookmark';

  @override
  String get readerHighlightsTooltip => 'Sorotan';

  @override
  String get readerQuickSettings => 'Pengaturan Cepat';

  @override
  String get readerBrightnessFollowSystem => 'Ikuti kecerahan sistem';

  @override
  String get readerBrightnessTitle => 'Kecerahan';

  @override
  String get readerSettingsSectionDisplay => 'Tampilan';

  @override
  String get readerSettingsSectionBehavior => 'Perilaku';

  @override
  String get readerFuriganaTitle => 'Furigana';

  @override
  String get readerFuriganaOff => 'Nonaktif';

  @override
  String get readerFuriganaBook => 'Buku';

  @override
  String get readerFuriganaAllKanji => 'Semua kanji';

  @override
  String get readerFuriganaAboveLevel => 'JLPT';

  @override
  String get readerFuriganaJlptLevelTitle => 'Furigana untuk kanji di atas';

  @override
  String get readerSmallKanaFuriganaTitle => 'Kana kecil di furigana';

  @override
  String get readerSmallKanaFuriganaSubtitle => 'Tampilkan いっしょ, bukan いつしよ';

  @override
  String get readerSmallKanaFuriganaInfo =>
      'Beberapa buku lama mencetak furigana dengan kana berukuran penuh, sehingga 一緒 terbaca いつしよ. Jika ini aktif, Mekuru menampilkan いっしょ bila bacaannya sendiri untuk kata itu cocok. File buku tidak diubah.';

  @override
  String get readerAllSettingsTooltip => 'Semua pengaturan';

  @override
  String get mangaSettingsSectionReading => 'Membaca';

  @override
  String get mangaSettingsSectionImage => 'Gambar';

  @override
  String get mangaSettingsSectionLookup => 'Pencarian';

  @override
  String get mangaViewModeTitle => 'Mode Tampilan';

  @override
  String get readerAnimationsTitle => 'Animasi';

  @override
  String get readerAnimationsSubtitle => 'Nonaktifkan untuk layar e-reader';

  @override
  String get settingsReadingTitle => 'Pengaturan Pembaca';

  @override
  String get settingsSectionReading => 'Membaca';

  @override
  String get settingsReadingSubtitle =>
      'Ukuran teks, warna, margin, dan pengaturan default manga';

  @override
  String get settingsReadingSectionShared => 'Semua buku';

  @override
  String get settingsReadingSectionEpub => 'EPUB';

  @override
  String get settingsReadingSectionManga => 'Manga';

  @override
  String get settingsReadingEpubSubtitle =>
      'Teks, halaman, furigana, dan kontrol';

  @override
  String get settingsReadingMangaSubtitle =>
      'Mode tampilan, latar belakang, dan balik halaman';

  @override
  String get settingsReadingLookupTitle => 'Lembar Kamus';

  @override
  String get settingsReadingLookupSubtitle => 'Ukuran teks dan transparansi';

  @override
  String get settingsReadingBothTitle => 'Kedua Pembaca';

  @override
  String get settingsReadingBothSubtitle => 'Layar, animasi, dan tombol volume';

  @override
  String get settingsReadingBothSubtitleIos => 'Layar dan animasi';

  @override
  String get settingsReadingHeaderText => 'Teks';

  @override
  String get settingsReadingHeaderPage => 'Halaman';

  @override
  String get settingsReadingHeaderControls => 'Kontrol';

  @override
  String get settingsReadingHeaderDefaults => 'Default';

  @override
  String get settingsReadingMangaDefaultsHint =>
      'Manga menyimpan pilihannya sendiri setelah Anda memilihnya saat membaca.';

  @override
  String get readerVerticalTextTitle => 'Teks Vertikal';

  @override
  String get readerSplitVerticalTextTitle => 'Pisahkan Teks Vertikal';

  @override
  String get readerSplitVerticalTextSubtitle =>
      'Tampilkan dua blok teks bertumpuk per halaman';

  @override
  String get readerTwoPageTitle => 'Dua halaman di layar lebar';

  @override
  String get readerScrollViewTitle => 'Tampilan Gulir';

  @override
  String get readerScrollViewSubtitle =>
      'Geser di sepanjang setiap bab, bukan membalik halaman';

  @override
  String get readerThisBook => 'Buku ini';

  @override
  String get readerReadingDirectionTitle => 'Arah Membaca';

  @override
  String get readerReadingDirectionRtl => 'Kanan ke Kiri';

  @override
  String get readerReadingDirectionLtr => 'Kiri ke Kanan';

  @override
  String get readerDisableLinksTitle => 'Nonaktifkan Tautan';

  @override
  String get readerDisableLinksSubtitle =>
      'Ketuk teks terhubung untuk mencari kata, bukan untuk navigasi';

  @override
  String get readerHighlightSelectionTooltip => 'Sorot pilihan';

  @override
  String get commonCopy => 'Salin';

  @override
  String get commonContinue => 'Lanjutkan';

  @override
  String get commonNotSelected => 'Belum dipilih';

  @override
  String get commonUnknown => 'Tidak diketahui';

  @override
  String get commonRename => 'Ganti nama';

  @override
  String get commonTitleLabel => 'Judul';

  @override
  String get libraryBookmarksTitle => 'Penanda Halaman';

  @override
  String get libraryChangeCoverAction => 'Ubah Sampul';

  @override
  String get libraryExportFuriganaTitle => 'Ekspor sebagai EPUB';

  @override
  String get libraryExportFuriganaDialogTitle =>
      'Furigana pada buku hasil ekspor';

  @override
  String get libraryExportFuriganaMatchBook => 'Sesuai buku asli';

  @override
  String get libraryExportFuriganaAboveLevel => 'Kanji di atas level JLPT';

  @override
  String get libraryExportFuriganaNone => 'Tidak ada (hapus yang sudah ada)';

  @override
  String get libraryExportFuriganaAction => 'Ekspor';

  @override
  String get libraryExportFuriganaProgress => 'Menyiapkan EPUB…';

  @override
  String get libraryExportFuriganaDone => 'EPUB diekspor';

  @override
  String get libraryExportFuriganaUnavailable =>
      'Mesin furigana tidak tersedia — coba lagi sebentar';

  @override
  String get libraryConvertToMangaTitle => 'Konversi ke manga';

  @override
  String get libraryConvertToMangaSubtitle =>
      'Untuk EPUB manga yang setiap halamannya berupa gambar';

  @override
  String get libraryConvertToMangaConfirmTitle => 'Konversi ke manga?';

  @override
  String get libraryConvertToMangaConfirmBody =>
      'Setelah itu buku terbuka di pembaca manga, tetapi penelusuran ketuk tidak akan berfungsi sampai halamannya memiliki OCR — jalankan OCR dari menu buku dengan server hosting mandiri Mekuru Pro, atau ekspor buku sebagai CBZ dan proses dengan mokuro. Salinan EPUB yang tersimpan di aplikasi akan dihapus dan posisi baca direset. Untuk membatalkan, impor ulang file aslinya.';

  @override
  String get libraryConvertToMangaAction => 'Konversi';

  @override
  String get libraryConvertToMangaProgress => 'Mengonversi…';

  @override
  String get libraryConvertToMangaDone => 'Dikonversi ke manga';

  @override
  String get libraryConvertToMangaNotEligible =>
      'EPUB ini sepertinya bukan manga — halamannya bukan gambar tunggal';

  @override
  String get libraryExportCbzTitle => 'Ekspor sebagai CBZ';

  @override
  String get libraryExportCbzSubtitle =>
      'Bagikan gambar halaman sebagai arsip komik';

  @override
  String get libraryExportCbzProgress => 'Menyiapkan CBZ…';

  @override
  String get libraryExportCbzDone => 'CBZ diekspor';

  @override
  String get libraryExportCbzEmpty => 'Tidak ada halaman untuk diekspor';

  @override
  String get libraryExportCbzSafUnsupported =>
      'Gambar buku ini tersimpan di luar aplikasi, jadi tidak bisa diekspor';

  @override
  String get libraryFolderEmpty =>
      'Belum ada buku di sini. Tekan lama sebuah buku di pustaka Anda lalu pilih \"Tambahkan ke koleksi\".';

  @override
  String get librarySelectTooltip => 'Pilih';

  @override
  String librarySelectedCount({required int count}) {
    return '$count dipilih';
  }

  @override
  String get librarySelectAllTooltip => 'Pilih semua';

  @override
  String get libraryDeselectAllTooltip => 'Batal pilih semua';

  @override
  String get libraryRemoveFromFolderAction => 'Keluarkan dari koleksi ini';

  @override
  String get commonAdd => 'Tambah';

  @override
  String get libraryAddToCollectionAction => 'Tambahkan ke koleksi';

  @override
  String get libraryAddToFavorites => 'Tambahkan ke favorit';

  @override
  String get libraryRemoveFromFavorites => 'Keluarkan dari favorit';

  @override
  String get libraryFavoriteBadge => 'Favorit';

  @override
  String get libraryNewCollectionAction => 'Koleksi baru';

  @override
  String get libraryCollectionNameLabel => 'Nama';

  @override
  String get libraryRenameCollectionTitle => 'Ganti nama koleksi';

  @override
  String get libraryDeleteCollectionConfirmTitle => 'Hapus koleksi?';

  @override
  String libraryDeleteCollectionConfirmBody({required String name}) {
    return '\"$name\" akan dihapus. Buku tetap ada di pustaka Anda.';
  }

  @override
  String libraryRemoveFromFolderConfirmTitle({required int count}) {
    return 'Keluarkan $count buku dari koleksi ini?';
  }

  @override
  String get libraryRemoveFromFolderConfirmBody =>
      'Buku tetap ada di pustaka Anda.';

  @override
  String get commonRemove => 'Keluarkan';

  @override
  String get libraryRenameBookTitle => 'Ganti Nama Buku';

  @override
  String get libraryDeleteBookTitle => 'Hapus Buku';

  @override
  String libraryDeleteBookBody({required String title}) {
    return 'Hapus \"$title\" dari perpustakaan Anda?';
  }

  @override
  String get dictionaryManagerTitle => 'Pengelola Kamus';

  @override
  String get dictionaryManagerImportTooltip => 'Impor Kamus';

  @override
  String get dictionaryManagerEmptySubtitle =>
      'Ketuk + untuk mengimpor kamus Yomitan (.zip)\natau koleksi (.json)';

  @override
  String get dictionaryManagerBrowseDownloads => 'Jelajahi Unduhan';

  @override
  String get dictionaryManagerBrowseDownloadsCaption =>
      'Unduh kamus dan aset lainnya';

  @override
  String dictionaryManagerImportedOn({required String date}) {
    return 'Diimpor pada $date';
  }

  @override
  String get dictionaryManagerSupportedFormatsTitle => 'Format yang Didukung';

  @override
  String get dictionaryManagerSupportedFormatsYomitan =>
      'Kamus Yomitan (.zip)\nSemua kamus yang dapat diimpor ke Yomitan didukung. Ini adalah file .zip yang berisi file JSON bank istilah.';

  @override
  String get dictionaryManagerSupportedFormatsCollection =>
      'Koleksi Yomitan (.json)\nEkspor basis data Dexie yang berisi beberapa kamus dalam satu file. Anda dapat mengekspor ini dari pengaturan Yomitan di bagian Cadangan.';

  @override
  String get dictionaryManagerOrderTitle => 'Urutan Kamus';

  @override
  String get dictionaryManagerOrderBody =>
      'Seret kamus menggunakan pegangan di kiri untuk mengatur ulang urutannya. Urutan di sini menentukan urutan definisi yang muncul saat Anda mengetuk kata ketika membaca.';

  @override
  String get dictionaryManagerPendingBackupTitle =>
      'Pengaturan kamus dari cadangan siap';

  @override
  String get dictionaryManagerPendingBackupBody =>
      'Terapkan urutan kamus dan status aktif yang tersimpan di cadangan yang Anda pulihkan. Kamus yang tidak ada akan dilewati.';

  @override
  String dictionaryManagerPendingBackupMatching({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kamus yang cocok terpasang',
      one: '1 kamus yang cocok terpasang',
      zero: '0 kamus yang cocok terpasang',
    );
    return '$_temp0';
  }

  @override
  String dictionaryManagerPendingBackupMissing({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kamus tidak ditemukan dan akan dilewati',
      one: '1 kamus tidak ditemukan dan akan dilewati',
      zero: '0 kamus tidak ditemukan',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryManagerPendingBackupNoMatches =>
      'Pasang setidaknya satu kamus yang cocok untuk menerapkan pengaturan cadangan ini.';

  @override
  String get dictionaryManagerPendingBackupApplyButton =>
      'Terapkan Pengaturan Cadangan';

  @override
  String get dictionaryManagerPendingBackupWarningTitle =>
      'Timpa pengaturan kamus saat ini?';

  @override
  String get dictionaryManagerPendingBackupWarningBody =>
      'Ini akan menimpa urutan saat ini serta status aktif atau nonaktif untuk kamus yang cocok. Kamus yang tidak ada akan dilewati.';

  @override
  String dictionaryManagerPendingBackupApplied({
    required int applied,
    required int missing,
  }) {
    return 'Menerapkan pengaturan cadangan ke $applied kamus. Melewati $missing kamus yang tidak ditemukan.';
  }

  @override
  String get dictionaryManagerEnablingTitle => 'Aktivasi & Nonaktifkan';

  @override
  String get dictionaryManagerEnablingBody =>
      'Gunakan tombol sakelar untuk mengaktifkan atau menonaktifkan kamus. Kamus yang dinonaktifkan tidak akan dicari saat melakukan penelusuran kata.';

  @override
  String get dictionaryManagerFindingTitle => 'Mencari Kamus';

  @override
  String get dictionaryManagerFindingPrefix =>
      'Jelajahi kamus yang kompatibel di ';

  @override
  String get dictionaryManagerDeleteTitle => 'Hapus Kamus';

  @override
  String dictionaryManagerDeleteBody({required String name}) {
    return 'Hapus \"$name\" beserta semua entri di dalamnya?\nTindakan ini tidak dapat dibatalkan.';
  }

  @override
  String get ankidroidDataSourceExpression => 'Ekspresi';

  @override
  String get ankidroidDataSourceReading => 'Pembacaan';

  @override
  String get ankidroidDataSourceFurigana => 'Furigana (format Anki)';

  @override
  String get ankidroidDataSourceGlossary => 'Glosarium / Makna';

  @override
  String get ankidroidDataSourceSentenceContext => 'Konteks Kalimat';

  @override
  String get ankidroidDataSourceFrequency => 'Peringkat Frekuensi';

  @override
  String get ankidroidDataSourceDictionaryName => 'Nama Kamus';

  @override
  String get ankidroidDataSourcePitchAccent => 'Aksen Nada';

  @override
  String get ankidroidDataSourceEmpty => '(Kosong)';

  @override
  String get ankidroidPermissionNotGrantedLong =>
      'Izin AnkiDroid belum diberikan. Pastikan AnkiDroid sudah terpasang dan coba lagi.';

  @override
  String get ankidroidCouldNotConnectLong =>
      'Tidak dapat terhubung ke AnkiDroid. Pastikan AnkiDroid sudah diinstal dan dijalankan.';

  @override
  String get ankidroidPermissionNotGrantedShort =>
      'Izin AnkiDroid tidak diberikan.';

  @override
  String ankidroidCouldNotConnectShort({required String app}) {
    return 'Tidak dapat terhubung ke $app.';
  }

  @override
  String ankidroidFailedToAddNote({required String app}) {
    return 'Gagal menambahkan catatan. Pastikan $app sedang berjalan dan tipe catatan serta dek yang dipilih masih ada.';
  }

  @override
  String get ankidroidSettingsNoteTypeSection => 'Tipe Catatan';

  @override
  String get ankidroidSettingsNoteTypeTitle => 'Tipe Catatan Anki';

  @override
  String get ankidroidSettingsDefaultDeckSection => 'Dek Default';

  @override
  String get ankidroidSettingsTargetDeckTitle => 'Dek Tujuan';

  @override
  String get ankidroidSettingsFieldMappingSection => 'Pemetaan Kolom';

  @override
  String get ankidroidSettingsFieldMappingHelp =>
      'Ini adalah kolom-kolom tipe catatan Anki Anda. Ketuk salah satu untuk memilih apa yang diisikan Mekuru ke dalamnya.';

  @override
  String get ankidroidSettingsDefaultTagsSection => 'Tag Default';

  @override
  String get ankidroidSettingsDefaultTagsHelp =>
      'Tag yang dipisahkan koma dan akan diterapkan pada setiap catatan yang diekspor.';

  @override
  String get ankidroidTagsHint => 'mekuru, japanese';

  @override
  String get ankidroidSettingsSelectNoteType => 'Pilih Tipe Catatan';

  @override
  String get ankidroidSettingsSelectDeck => 'Pilih Dek';

  @override
  String ankidroidSettingsMapFieldTo({required String ankiFieldName}) {
    return 'Petakan \"$ankiFieldName\" ke:';
  }

  @override
  String ankidroidSettingsMapPreviewLookedUp({required String word}) {
    return 'Pratinjau menggunakan \"$word\", kata yang Anda cari.';
  }

  @override
  String ankidroidSettingsMapPreviewExample({required String word}) {
    return 'Pratinjau menggunakan kata contoh \"$word\".';
  }

  @override
  String ankidroidCardSettingsTooltip({required String app}) {
    return 'Pengaturan $app di Mekuru';
  }

  @override
  String get ankidroidCardDeckTitle => 'Dek';

  @override
  String get ankidroidCardTagsTitle => 'Tag';

  @override
  String get ankidroidCardAddToAnki => 'Tambah ke Anki';

  @override
  String ankidroidNoteTypeMissing({required String app}) {
    return 'Tipe catatan yang dikonfigurasi sudah tidak ada di Anki. Pilih yang baru di pengaturan $app Mekuru.';
  }

  @override
  String ankidroidStaleMappingBanner({required String fields}) {
    return 'Beberapa kolom yang dipetakan sudah tidak ada di Anki: $fields. Ketuk untuk memperbaiki pemetaan kolom.';
  }

  @override
  String ankidroidMissingInAnki({required String name}) {
    return '$name — sudah tidak ada di Anki';
  }

  @override
  String ankidroidStaleFieldSubtitle({required String source}) {
    return 'Sudah tidak ada di Anki — dipetakan ke $source';
  }

  @override
  String ankidroidReassignFieldTo({required String source}) {
    return 'Pindahkan \"$source\" ke:';
  }

  @override
  String get mangaReaderSettingsTitle => 'Pengaturan Pembaca';

  @override
  String get mangaViewModeSingle => 'Tunggal';

  @override
  String get mangaViewModeSpread => 'Dua Halaman';

  @override
  String get mangaViewModeScroll => 'Gulir';

  @override
  String get mangaAutoCropSubtitle => 'Hapus margin kosong';

  @override
  String get mangaAutoCropInfo =>
      'Memangkas margin putih di sekitar setiap halaman sehingga gambar mengisi lebih banyak layar. File gambar Anda tidak diubah.\n\nJika terpotong terlalu banyak atau terlalu sedikit, sesuaikan Ambang Putih di Pengaturan › Pengaturan Pembaca › Manga, lalu ketuk Jalankan Ulang Pemotongan Otomatis.';

  @override
  String get mangaAutoCropRerunTitle => 'Jalankan Ulang Pemotongan Otomatis';

  @override
  String get mangaAutoCropRerunSubtitle =>
      'Pindai ulang setiap gambar halaman untuk buku ini';

  @override
  String get mangaTransparentLookupTitle => 'Pencarian Transparan';

  @override
  String get mangaTransparentLookupSubtitle => 'Lembar kamus tembus pandang';

  @override
  String get mangaPageTurnEdgeZoneTitle => 'Zona Tepi Balik Halaman';

  @override
  String get mangaPageTurnEdgeZoneSubtitle =>
      'Seberapa besar tiap tepi perangkat disisihkan untuk membalik halaman.';

  @override
  String get mangaDebugWordOverlayTitle => 'Debug Overlay Kata';

  @override
  String get mangaDebugWordOverlaySubtitle => 'Tampilkan kotak pembatas kata';

  @override
  String get mangaAutoCropComputeTitle => 'Hitung Pemotongan Otomatis?';

  @override
  String get mangaAutoCropComputeBody =>
      'Pemotongan otomatis harus memindai setiap gambar halaman pada buku ini sebelum dapat diaktifkan. Ini mungkin memerlukan waktu satu menit.';

  @override
  String get mangaAutoCropRerunDialogTitle =>
      'Jalankan Ulang Pemotongan Otomatis?';

  @override
  String get mangaAutoCropRerunDialogBody =>
      'Pemotongan otomatis akan memindai ulang setiap gambar halaman untuk buku ini dan menggantikan batas potongan yang tersimpan. Ini mungkin memerlukan waktu satu menit.';

  @override
  String get mangaAutoCropComputingProgress =>
      'Menghitung batas pemotongan otomatis. Ini mungkin memerlukan waktu satu menit.';

  @override
  String get mangaAutoCropRecomputingProgress =>
      'Menghitung ulang batas pemotongan otomatis. Ini mungkin memerlukan waktu satu menit.';

  @override
  String get mangaAutoCropBoundsRefreshed =>
      'Batas pemotongan otomatis telah diperbarui.';

  @override
  String get mangaAutoCropSetupFailed =>
      'Tidak dapat menyiapkan pemotongan otomatis. Coba lagi.';

  @override
  String get ocrRunActionTitle => 'Jalankan OCR';

  @override
  String get ocrRemoveActionTitle => 'Hapus OCR';

  @override
  String get ocrRemoveBody =>
      'Hapus semua teks OCR dan overlay kata dari manga ini? Anda dapat menjalankan OCR lagi nanti.';

  @override
  String get ocrRemoveSubtitle => 'Hapus semua teks OCR dari buku ini';

  @override
  String get ocrRemovedFromBook => 'OCR dihapus dari buku ini';

  @override
  String get ocrRestoreOriginalMokuroBody =>
      'Hapus OCR saat ini dan pulihkan OCR asli yang diimpor dari file Mokuro/HTML?';

  @override
  String get ocrRestoreOriginalMokuroSubtitle =>
      'Hapus OCR saat ini dan pulihkan OCR asli Mokuro/HTML';

  @override
  String get ocrRemovePdfSubtitle =>
      'Hapus teks OCR yang ditambahkan ke PDF ini; teks bawaannya tetap ada';

  @override
  String get ocrRemovePdfBody =>
      'Hapus teks OCR yang ditambahkan ke PDF ini? Teks bawaan PDF tetap ada.';

  @override
  String get ocrOriginalMokuroRestored => 'OCR asli Mokuro/HTML dipulihkan';

  @override
  String get readerEditNoteTitle => 'Edit Catatan';

  @override
  String get readerAddNoteHint => 'Tambah catatan...';

  @override
  String get readerCopiedToClipboard => 'Disalin ke clipboard';

  @override
  String get aboutPrivacyPolicyTitle => 'Kebijakan Privasi';

  @override
  String get aboutPrivacyPolicySubtitle =>
      'Lihat bagaimana Mekuru menangani data lokal dan OCR';

  @override
  String get aboutOpenSourceLicensesTitle => 'Lisensi Open Source';

  @override
  String get aboutOpenSourceLicensesSubtitle =>
      'Lihat lisensi untuk dependensi';

  @override
  String get aboutTagline => '\"untuk membalik halaman\"';

  @override
  String get aboutEpubJsLicenseTitle => 'Lisensi epub.js';

  @override
  String get downloadsKanjidicTitle => 'KANJIDIC';

  @override
  String get readerBookmarksTitle => 'Penanda Halaman';

  @override
  String get readerNoBookmarksYet =>
      'Belum ada penanda halaman.\nKetuk ikon penanda saat membaca untuk menambahkannya.';

  @override
  String get readerNoHighlightsYet =>
      'Belum ada sorotan.\nPilih teks saat membaca untuk menambahkannya.';

  @override
  String readerBookmarkProgressDate({
    required String progress,
    required String date,
  }) {
    return '$progress - $date';
  }

  @override
  String aboutVersion({required String version}) {
    return 'Versi $version';
  }

  @override
  String get aboutDescription =>
      'Pembaca EPUB berfokus pada bahasa Jepang dengan teks vertikal, kamus offline, dan manajemen kosakata.';

  @override
  String get attributionsTitle => 'Atribusi';

  @override
  String get aboutAttributionsTitle => 'Atribusi';

  @override
  String get aboutAttributionsSubtitle => 'Sumber data, lisensi, dan kredit';

  @override
  String get attributionUniDicTitle => 'UniDic';

  @override
  String get attributionUniDicDescription =>
      'Analisis morfologis furigana yang ditingkatkan didukung oleh UniDic, kamus korpus yang dikelola oleh National Institute for Japanese Language and Linguistics (NINJAL).';

  @override
  String get attributionUniDicLicense =>
      'Didistribusikan di bawah lisensi rangkap tiga BSD/GPL/LGPL.';

  @override
  String get aboutKanjiVgTitle => 'KanjiVG';

  @override
  String get aboutKanjiVgDescription =>
      'Data urutan goresan kanji disediakan oleh proyek KanjiVG, dibuat oleh Ulrich Apel.';

  @override
  String get aboutLicensedUnderPrefix => 'Dilindungi di bawah lisensi ';

  @override
  String get aboutLicenseSuffix => ' .';

  @override
  String get aboutProjectLabel => 'Proyek: ';

  @override
  String get aboutSourceLabel => 'Sumber: ';

  @override
  String get aboutJpdbTitle => 'Kamus Frekuensi JPDB';

  @override
  String get aboutJpdbDescription =>
      'Data frekuensi kata disediakan oleh kamus frekuensi JPDB, didistribusikan melalui yomitan-dictionaries oleh Kuuuube.';

  @override
  String get aboutDataSourceLabel => 'Sumber data: ';

  @override
  String get aboutDictionaryLabel => 'Kamus: ';

  @override
  String get aboutJmdictKanjidicTitle => 'JMdict, JMnedict & KANJIDIC';

  @override
  String get aboutJmdictKanjidicDescriptionPrefix =>
      'Data kamus multibahasa Jepang disediakan oleh proyek JMdict/EDICT dan data kamus kanji oleh proyek KANJIDIC, keduanya dibuat oleh Jim Breen dan ';

  @override
  String get aboutJmdictLabel => 'JMdict: ';

  @override
  String get aboutKanjidicLabel => 'KANJIDIC: ';

  @override
  String get aboutEpubJsTitle => 'epub.js';

  @override
  String get aboutEpubJsDescription =>
      'Rendering EPUB didukung oleh epub.js, pustaka pembaca EPUB JavaScript sumber terbuka.';

  @override
  String get dictionaryPartOfSpeechNoun => 'Kata benda';

  @override
  String get dictionaryPartOfSpeechPronoun => 'Kata ganti';

  @override
  String get dictionaryPartOfSpeechPrefix => 'Awalan';

  @override
  String get dictionaryPartOfSpeechSuffix => 'Akhiran';

  @override
  String get dictionaryPartOfSpeechCounter => 'Kata bantu bilangan';

  @override
  String get dictionaryPartOfSpeechNumeric => 'Kata bilangan';

  @override
  String get dictionaryPartOfSpeechExpression => 'Ungkapan';

  @override
  String get dictionaryPartOfSpeechInterjection => 'Kata seru';

  @override
  String get dictionaryPartOfSpeechConjunction => 'Kata hubung';

  @override
  String get dictionaryPartOfSpeechParticle => 'Partikel';

  @override
  String get dictionaryPartOfSpeechCopula => 'Kopula';

  @override
  String get dictionaryPartOfSpeechAuxiliary => 'Kata bantu';

  @override
  String get dictionaryPartOfSpeechAuxiliaryVerb => 'Kata kerja bantu';

  @override
  String get dictionaryPartOfSpeechAuxiliaryAdjective => 'Kata sifat bantu';

  @override
  String get dictionaryPartOfSpeechIAdjective => 'Kata sifat -i';

  @override
  String get dictionaryPartOfSpeechNaAdjective => 'Kata sifat -na';

  @override
  String get dictionaryPartOfSpeechNoAdjective => 'Kata sifat -no';

  @override
  String get dictionaryPartOfSpeechPreNounAdjectival => 'Prenomina';

  @override
  String get dictionaryPartOfSpeechAdverb => 'Kata keterangan';

  @override
  String get dictionaryPartOfSpeechToAdverb => 'Kata keterangan -to';

  @override
  String get dictionaryPartOfSpeechAdverbialNoun => 'Kata benda adverbial';

  @override
  String get dictionaryPartOfSpeechSuruVerb => 'Kata kerja suru';

  @override
  String get dictionaryPartOfSpeechKuruVerb => 'Kata kerja kuru';

  @override
  String get dictionaryPartOfSpeechIchidanVerb => 'Kata kerja ichidan';

  @override
  String get dictionaryPartOfSpeechGodanVerb => 'Kata kerja godan';

  @override
  String get dictionaryPartOfSpeechZuruVerb => 'Kata kerja zuru';

  @override
  String get dictionaryPartOfSpeechIntransitiveVerb => 'Kata kerja intransitif';

  @override
  String get dictionaryPartOfSpeechTransitiveVerb => 'Kata kerja transitif';

  @override
  String get statsHeroReadingTime => 'Waktu membaca';

  @override
  String get statsHeroCharactersRead => 'Karakter dibaca';

  @override
  String get statsHeroWordsAdded => 'Kata ditambahkan';

  @override
  String get statsFormatAll => 'Semua';

  @override
  String get statsFormatEpub => 'EPUB';

  @override
  String get statsFormatManga => 'Manga';

  @override
  String get statsPeriodWeek => 'Minggu';

  @override
  String get statsPeriodMonth => 'Bulan';

  @override
  String get statsPeriodYear => 'Tahun';

  @override
  String get statsPeriodAll => 'Semua';

  @override
  String get statsUnavailable => 'Statistik membaca tidak tersedia saat ini.';

  @override
  String get statsHeatmapTitle => 'Aktivitas membaca';

  @override
  String get statsHeatmapLegendLess => 'Lebih sedikit';

  @override
  String get statsHeatmapLegendMore => 'Lebih banyak';

  @override
  String get statsHeatmapLookups => 'Penelusuran';

  @override
  String get statsBestDayMarker => 'Hari terbaik';

  @override
  String statsVolumePageCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count halaman',
      one: '$count halaman',
    );
    return '$_temp0';
  }

  @override
  String get statsLookupRateTitle => 'Frekuensi penelusuran';

  @override
  String get statsLookupRateSubtitle => 'Penelusuran per 1.000 karakter';

  @override
  String get statsVocabGrowthTitle => 'Pertumbuhan kosakata';

  @override
  String statsVocabWordCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kata',
      one: '$count kata',
    );
    return '$_temp0';
  }

  @override
  String statsDurationHoursMinutes({required int hours, required int minutes}) {
    return '$hours jam $minutes mnt';
  }

  @override
  String statsDurationMinutes({required int minutes}) {
    return '$minutes mnt';
  }

  @override
  String get mangaReaderFailedToLoad => 'Gagal memuat manga';

  @override
  String get mangaReaderNoPages => 'Tidak ada halaman yang ditemukan';

  @override
  String get serverSettingsSyncNow => 'Sinkronkan sekarang';

  @override
  String serverSettingsConnectionSubtitle({
    required String serverType,
    required String baseUrl,
  }) {
    return '$serverType · $baseUrl';
  }

  @override
  String get serverSettingsDisabled => 'nonaktif';

  @override
  String get serverSettingsLinkExisting => 'Tautkan buku yang ada';

  @override
  String get serverSettingsEdit => 'Edit';

  @override
  String get serverSettingsEmptyHint =>
      'Hubungkan server Komga atau Kavita yang Anda host sendiri untuk menjelajahi dan mengunduh bukunya, serta menjaga kemajuan membaca tetap sinkron.';

  @override
  String get serverSettingsAddServer => 'Tambah server';

  @override
  String get serverSettingsMatching => 'Mencocokkan perpustakaan Anda…';

  @override
  String get serverSettingsNoMatches =>
      'Tidak ada kecocokan baru; buku juga dapat ditautkan dari penjelajah server';

  @override
  String serverSettingsLinkedCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Menautkan $count buku dan menyinkronkan kemajuannya',
      one: 'Menautkan $count buku dan menyinkronkan kemajuannya',
    );
    return '$_temp0';
  }

  @override
  String serverSettingsLinkFailed({required String reason}) {
    return 'Gagal menautkan: $reason';
  }

  @override
  String get serverSettingsSyncing => 'Menyinkronkan…';

  @override
  String serverSettingsSyncedWithFailures({
    required int pushed,
    required int failed,
  }) {
    return '$pushed buku disinkronkan, $failed gagal';
  }

  @override
  String serverSettingsSynced({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buku disinkronkan',
      one: '$count buku disinkronkan',
    );
    return '$_temp0';
  }

  @override
  String get serverSettingsAlreadyInSync => 'Semuanya sudah sinkron';

  @override
  String get serverDialogEditTitle => 'Edit server';

  @override
  String get serverDialogNameLabel => 'Nama';

  @override
  String get serverDialogNameHint => 'Server saya';

  @override
  String get serverDialogUrlLabel => 'URL Server';

  @override
  String get serverDialogUrlHint => 'https://server:port';

  @override
  String get serverDialogSecretLabel => 'Kunci API';

  @override
  String get serverDialogSecretLabelKomga =>
      'Kunci API (atau pengguna:kata sandi)';

  @override
  String get serverDialogSecretKeepHint =>
      'Kosongkan untuk mempertahankan yang sekarang';

  @override
  String get serverDialogEnabled => 'Aktif';

  @override
  String get serverDialogAllowSelfSigned =>
      'Terima sertifikat yang ditandatangani sendiri';

  @override
  String get serverDialogAllowSelfSignedSubtitle =>
      'Untuk server https:// yang memakai sertifikatnya sendiri. Mekuru akan menerima sertifikat apa pun dari server ini.';

  @override
  String get serverDialogConnectionOk => 'Koneksi berhasil';

  @override
  String serverDialogConnectionFailed({required String reason}) {
    return 'Gagal: $reason';
  }

  @override
  String get serverDialogTest => 'Uji';

  @override
  String get serverDialogRemoveTitle => 'Keluarkan server?';

  @override
  String get serverDialogRemoveBody =>
      'Buku yang diunduh dan kemajuan membaca tetap ada di perangkat ini; hanya tautan ke server yang dihapus.';

  @override
  String get serverBrowseNoLibraries => 'Tidak ada perpustakaan di server ini';

  @override
  String get serverBrowseSearchHint => 'Cari di server ini';

  @override
  String get serverBrowseNoSeries => 'Tidak ada seri yang ditemukan';

  @override
  String serverBrowseBookCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buku',
      one: '$count buku',
    );
    return '$_temp0';
  }

  @override
  String get serverBrowseAlreadyInLibraryTitle =>
      'Buku ini sudah ada di perangkat Anda';

  @override
  String serverBrowseAlreadyInLibraryBody({required String title}) {
    return 'Tautkan \"$title\" untuk menyinkronkan kemajuan membacanya dengan server, atau unduh salinan terpisah.';
  }

  @override
  String get serverBrowseDownloadAnyway => 'Tetap unduh';

  @override
  String get serverBrowseLinkExistingCopy => 'Tautkan salinan yang ada';

  @override
  String serverBrowseLinked({required String title}) {
    return '\"$title\" ditautkan';
  }

  @override
  String serverBrowseAddedToLibrary({required String title}) {
    return '\"$title\" ditambahkan ke perpustakaan!';
  }

  @override
  String serverBrowseDownloadFailed({required String reason}) {
    return 'Gagal mengunduh: $reason';
  }

  @override
  String get serverBrowseDownloadStopped => 'Unduhan dihentikan';

  @override
  String get serverCertificateUntrusted =>
      'Sertifikat server tidak dipercaya. Jika server memakai sertifikatnya sendiri (ditandatangani sendiri), aktifkan \"Terima sertifikat yang ditandatangani sendiri\".';

  @override
  String get serverErrorSignInRejected =>
      'Server menolak kunci API atau kata sandi.';

  @override
  String get serverErrorUnreachable =>
      'Tidak dapat menghubungi server. Periksa URL dan koneksi Anda.';

  @override
  String serverErrorStatus({required int status}) {
    return 'Server mengembalikan kesalahan $status.';
  }

  @override
  String backgroundWorkDownloading({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mengunduh $count buku',
    );
    return '$_temp0';
  }

  @override
  String backgroundWorkScanning({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mengenali teks di $count buku',
    );
    return '$_temp0';
  }

  @override
  String backgroundWorkPercent({required int percent}) {
    return '$percent% selesai';
  }

  @override
  String get serverBrowseBookGone =>
      'Buku ini sudah tidak ada di perangkat ini';

  @override
  String serverLinkDropped({required String title}) {
    return '\"$title\" sudah tidak ada di server, jadi tidak lagi disinkronkan. Tautkan lagi dari daftar buku server.';
  }

  @override
  String get serverBrowseNoBooks => 'Tidak ada buku dalam seri ini';

  @override
  String serverBrowsePageCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count halaman',
      one: '$count halaman',
    );
    return '$_temp0';
  }

  @override
  String get backupReadingDataBadge => '.mekuru';

  @override
  String get backupFullBadge => '.zip';

  @override
  String get backupWrongKindFullBackup =>
      'Ini adalah file .zip, bukan cadangan data bacaan. Jika ini cadangan lengkap Mekuru, gunakan Pulihkan cadangan lengkap.';

  @override
  String get backupWrongKindReadingData =>
      'Ini adalah cadangan data bacaan (.mekuru), bukan cadangan lengkap. Gunakan Impor data bacaan.';

  @override
  String get backupFullSectionTitle => 'Cadangan lengkap';

  @override
  String get backupFullScopeBody =>
      'Semuanya dalam satu file .zip berukuran besar: buku, manga, kamus, font, pengaturan, dan data bacaan. Memulihkannya akan mengganti semua yang ada di Mekuru pada perangkat ini; aplikasi dan file lain tidak tersentuh. Hanya manual.';

  @override
  String get backupFullNotIncluded =>
      'Tidak disertakan: data urutan goresan KanjiVG, model OCR, dan model terjemahan yang diunduh (unduh lagi dari Pengaturan), serta riwayat cadangan data bacaan.';

  @override
  String get backupFullNotIncludedIos =>
      'Tidak disertakan: data urutan goresan KanjiVG dan model OCR yang diunduh (unduh lagi dari Pengaturan), serta riwayat cadangan data bacaan.';

  @override
  String get backupFullExportTitle => 'Ekspor cadangan lengkap (.zip)…';

  @override
  String get backupFullExportSubtitle =>
      'Pilih folder. File bisa berukuran beberapa gigabita; pencadangan tetap berjalan di latar belakang dan menampilkan kemajuannya di notifikasi.';

  @override
  String get backupFullRestoreTitle => 'Pulihkan cadangan lengkap (.zip)…';

  @override
  String get backupFullRestoreSubtitle =>
      'Mengganti semua yang ada di Mekuru pada perangkat ini dengan isi cadangan lengkap. Berjalan di latar belakang; Mekuru akan menutup setelah file selesai disalin.';

  @override
  String get backupFullReplacesChip => 'Mengganti data Mekuru';

  @override
  String get backupFullProgressPreparing => 'Menyiapkan…';

  @override
  String backupFullProgressBytes({
    required String done,
    required String total,
  }) {
    return '$done dari $total';
  }

  @override
  String backupFullExported({required String size}) {
    return 'Cadangan lengkap disimpan ($size)';
  }

  @override
  String backupFullExportedWithSkipped({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Cadangan lengkap disimpan; $count file tidak dapat dibaca dan dilewati',
      one:
          'Cadangan lengkap disimpan; $count file tidak dapat dibaca dan dilewati',
    );
    return '$_temp0';
  }

  @override
  String get backupFullCancelled => 'Dibatalkan. Tidak ada yang berubah.';

  @override
  String get backupFullBusy =>
      'Impor buku masih berjalan. Tunggu hingga selesai, lalu coba lagi.';

  @override
  String backupFullNotEnoughSpace({required String size}) {
    return 'Ruang kosong di perangkat ini tidak cukup. Dibutuhkan sekitar $size lagi.';
  }

  @override
  String backupFullTooNew({required String version}) {
    return 'Cadangan lengkap ini dibuat dengan Mekuru $version. Perbarui Mekuru, lalu coba lagi.';
  }

  @override
  String get backupFullInvalid => 'File ini bukan cadangan lengkap Mekuru.';

  @override
  String get backupFullPendingRestore =>
      'Pemulihan lengkap sebelumnya masih menunggu untuk diselesaikan. Tutup Mekuru sepenuhnya dan buka kembali terlebih dahulu.';

  @override
  String get backupFullFailed => 'Cadangan lengkap berhenti sebelum selesai.';

  @override
  String get backupFullRestoreFailed =>
      'Pemulihan lengkap berhenti sebelum selesai.';

  @override
  String get backupFullFailedFolder =>
      'Mekuru tidak bisa lagi menulis ke folder yang Anda pilih. Mulai cadangan lagi dan pilih folder.';

  @override
  String get backupFullFailedFileMoved =>
      'File cadangan yang belum selesai dipindahkan atau dihapus. Mulai cadangan lagi dan biarkan file itu di tempatnya sampai selesai.';

  @override
  String get backupFullFailedStorage =>
      'Mekuru tidak dapat membaca atau menulis file di perangkat ini. Pastikan ruang kosongnya cukup, lalu coba lagi.';

  @override
  String get backupFullFailedSource =>
      'Mekuru tidak bisa lagi membuka file cadangan. Pastikan file masih ada di tempat Anda memilihnya, lalu mulai pemulihan lagi.';

  @override
  String get backupFullFailedStuck =>
      'Prosesnya terus berhenti tanpa ada kemajuan, jadi Mekuru menghentikannya. Coba lagi.';

  @override
  String get backupFullFailedStaging =>
      'Sebagian file yang disalin untuk pemulihan hilang. Pulihkan cadangan lagi.';

  @override
  String get backupFullReviewTitle => 'Tinjau cadangan lengkap';

  @override
  String get backupFullReviewInFile => 'Dalam file ini';

  @override
  String backupFullReviewCreated({
    required String date,
    required String version,
  }) {
    return 'Dibuat $date dengan Mekuru $version';
  }

  @override
  String backupFullCountBooks({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buku',
      one: '$count buku',
    );
    return '$_temp0';
  }

  @override
  String backupFullCountDictionaries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kamus',
      one: '$count kamus',
    );
    return '$_temp0';
  }

  @override
  String backupFullReviewExternalManga({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count manga ditautkan dari folder di luar Mekuru. Halamannya ada dalam cadangan ini dan akan disimpan di dalam Mekuru.',
      one:
          '$count manga ditautkan dari folder di luar Mekuru. Halamannya ada dalam cadangan ini dan akan disimpan di dalam Mekuru.',
    );
    return '$_temp0';
  }

  @override
  String get backupFullReviewOnDevice =>
      'Saat ini di Mekuru pada perangkat ini';

  @override
  String get backupFullReviewContinue => 'Lanjutkan';

  @override
  String get backupFullReplaceTitle => 'Hapus data Mekuru dan ganti?';

  @override
  String backupFullReplaceBody({
    required String books,
    required String dictionaries,
  }) {
    return 'Semua yang saat ini ada di Mekuru pada perangkat ini akan dihapus: $books, $dictionaries, serta semua pengaturan dan data bacaan Mekuru. Tidak ada yang tersentuh di luar Mekuru. Ini tidak dapat dibatalkan. Mekuru akan menutup; buka kembali untuk menyelesaikan.';
  }

  @override
  String get backupFullReplaceAcknowledge =>
      'Saya mengerti bahwa data Mekuru di perangkat ini akan dihapus';

  @override
  String get backupFullReplaceConfirm => 'Hapus data Mekuru dan ganti';

  @override
  String get backupFullRestartTitle => 'Mekuru akan menutup sekarang';

  @override
  String get backupFullRestartBody =>
      'Cadangan lengkap sudah siap. Mekuru menutup untuk menyelesaikan pemulihan; buka lagi untuk melanjutkan dengan perpustakaan Anda yang telah dipulihkan.';

  @override
  String get backupFullRestartButton => 'Tutup Mekuru';

  @override
  String get backupFullExportSubtitleIos =>
      'File bisa berukuran beberapa gigabita. Biarkan Mekuru tetap terbuka selama file ditulis; di akhir Anda memilih tempat menyimpannya.';

  @override
  String get backupFullRestoreSubtitleIos =>
      'Mengganti semua yang ada di Mekuru pada perangkat ini dengan isi cadangan lengkap. Biarkan Mekuru tetap terbuka selama file disalin; di akhir Mekuru dimuat ulang.';

  @override
  String backupFullReplaceBodyIos({
    required String books,
    required String dictionaries,
  }) {
    return 'Semua yang saat ini ada di Mekuru pada perangkat ini akan dihapus: $books, $dictionaries, serta semua pengaturan dan data bacaan Mekuru. Tidak ada yang tersentuh di luar Mekuru. Ini tidak dapat dibatalkan. Mekuru dimuat ulang di akhir untuk menyelesaikan.';
  }

  @override
  String get backupFullReloadTitle => 'Mekuru akan dimuat ulang sekarang';

  @override
  String get backupFullReloadBody =>
      'Cadangan lengkap sudah siap. Mekuru dimuat ulang untuk menyelesaikan pemulihan, lalu membuka perpustakaan Anda yang telah dipulihkan.';

  @override
  String get backupFullReloadButton => 'Muat ulang Mekuru';

  @override
  String get backupFullRestoreComplete => 'Pemulihan lengkap selesai';

  @override
  String backupFullRestoreBootFailed({required String reason}) {
    return '$reason Data Anda sebelumnya tetap dipertahankan.';
  }

  @override
  String get backupFullJobExportTitle => 'Mencadangkan';

  @override
  String get backupFullJobRestoreTitle => 'Memulihkan';

  @override
  String get backupFullJobPhaseWriting => 'Menulis cadangan…';

  @override
  String get backupFullJobPhaseChecking => 'Memeriksa file yang sudah disalin…';

  @override
  String get backupFullJobPhaseExtracting => 'Menyalin file…';

  @override
  String get backupFullJobPhaseFinishing => 'Menyelesaikan…';

  @override
  String get backupFullJobPhaseResuming => 'Melanjutkan…';

  @override
  String backupFullJobPaused({required String reason}) {
    return '$reason Mekuru akan mencoba lagi saat Anda membukanya kembali.';
  }

  @override
  String get backupFullJobBackgroundHint =>
      'Ini tetap berjalan jika Anda meninggalkan Mekuru. Kemajuannya juga ditampilkan di notifikasi Anda.';

  @override
  String get backupFullJobBackgroundHintIos =>
      'Biarkan Mekuru tetap terbuka di layar sampai proses ini selesai. Layar tetap menyala selama proses berjalan.';

  @override
  String get backupFullJobCancelConfirmExport =>
      'Hentikan pencadangan? Apa yang sudah ditulis sejauh ini akan dihapus.';

  @override
  String get backupFullJobCancelConfirmRestore =>
      'Hentikan pemulihan? Belum ada yang berubah di Mekuru; file yang sudah disalin akan dihapus.';

  @override
  String get backupFullJobKeepGoing => 'Lanjutkan';

  @override
  String get backupFullJobStop => 'Hentikan';

  @override
  String get backupFullJobDone => 'Selesai';

  @override
  String get backupFullSaveButton => 'Simpan cadangan…';

  @override
  String get backupFullJobClose => 'Tutup';

  @override
  String get backupFullJobRenameFailed =>
      'File disimpan dengan nama sementara yang berakhiran .partial. Ubah namanya agar berakhiran .zip sebelum memulihkan darinya.';

  @override
  String get backupFullIncomplete =>
      'File ini tidak lengkap atau rusak. Salin lagi dari tempat penyimpanannya.';

  @override
  String get readerFuriganaWanikani => 'WaniKani';

  @override
  String get readerFuriganaWanikaniStageTitle => 'Sembunyikan furigana mulai';

  @override
  String get wanikaniStageApprentice => 'Apprentice ke atas';

  @override
  String get wanikaniStageGuru => 'Guru ke atas';

  @override
  String get wanikaniStageMaster => 'Master ke atas';

  @override
  String get wanikaniStageEnlightened => 'Enlightened ke atas';

  @override
  String get wanikaniStageBurned => 'Burned';

  @override
  String get readerFuriganaWanikaniLinkPrompt => 'Tautkan akun WaniKani Anda';

  @override
  String get settingsWanikaniSubtitle =>
      'Sembunyikan furigana untuk kanji yang sudah Anda pelajari';

  @override
  String settingsWanikaniLinkedAs({required String username}) {
    return 'Tertaut sebagai $username';
  }

  @override
  String get wanikaniSettingsIntro =>
      'Tempel token API WaniKani (token hanya-baca sudah cukup). Mekuru mengunduh tahap SRS setiap kanji dan menyembunyikan furigana untuk kata yang hanya terdiri dari kanji yang Anda kenal.';

  @override
  String get wanikaniSettingsTokenLabel => 'Token API';

  @override
  String get wanikaniSettingsGetToken => 'Dapatkan token API';

  @override
  String get wanikaniSettingsLink => 'Tautkan akun';

  @override
  String get wanikaniSettingsUnlink => 'Putuskan tautan';

  @override
  String get wanikaniSettingsUnlinkConfirm =>
      'Putuskan tautan WaniKani? Mekuru akan melupakan token dan daftar kanji.';

  @override
  String get wanikaniSettingsSyncNow => 'Sinkronkan sekarang';

  @override
  String wanikaniSettingsStatus({required int level, required int count}) {
    return 'Level $level · $count kanji tersinkron';
  }

  @override
  String wanikaniSettingsLastSynced({required String time}) {
    return 'Terakhir disinkronkan $time';
  }

  @override
  String get wanikaniSettingsRestoredNoToken =>
      'Daftar kanji dipulihkan dari cadangan. Tautkan lagi agar tetap diperbarui.';

  @override
  String get wanikaniSettingsThresholdCaption =>
      'Pilih WaniKani di bagian Furigana pada pengaturan pembaca untuk menentukan kanji mana yang disembunyikan.';

  @override
  String wanikaniSettingsSyncDone({required int count}) {
    return '$count kanji tersinkron';
  }

  @override
  String get wanikaniErrorTokenInvalid =>
      'WaniKani menolak token ini. Buat token baru dan coba lagi.';

  @override
  String get wanikaniErrorNetwork =>
      'Tidak dapat menghubungi WaniKani. Periksa koneksi Anda.';

  @override
  String get wanikaniErrorRateLimited =>
      'WaniKani membatasi permintaan. Coba lagi dalam satu menit.';

  @override
  String get wanikaniErrorGeneric =>
      'Sinkronisasi WaniKani gagal. Coba lagi nanti.';

  @override
  String get libraryExportFuriganaWanikani =>
      'Kanji yang belum Anda kenal di WaniKani';

  @override
  String get readerFuriganaWanikaniStagePickerTitle =>
      'Sembunyikan furigana untuk kanji mulai';

  @override
  String get localOcrRecognize => 'Kenali teks';

  @override
  String get localOcrRecognizeQuick =>
      'Kenali halaman ini. Tahan untuk opsi lainnya';

  @override
  String localOcrQuickStartedOnDevice({
    required int count,
    required String pages,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mengenali halaman $pages di perangkat',
      one: 'Mengenali halaman $pages di perangkat',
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
      other: 'Mengenali halaman $pages di server OCR Anda',
      one: 'Mengenali halaman $pages di server OCR Anda',
    );
    return '$_temp0';
  }

  @override
  String get localOcrOptions => 'Opsi';

  @override
  String get localOcrAlreadyDone => 'Halaman ini sudah memiliki OCR';

  @override
  String get localOcrOnDevice => 'Di perangkat';

  @override
  String get localOcrOnDeviceSubtitle => 'Offline setelah model diunduh';

  @override
  String get localOcrOnDeviceSubtitleIos =>
      'Offline, dengan pengenalan teks Apple. Pemindaian tetap berjalan setelah Anda meninggalkan Mekuru, dan dijeda jika iOS menghentikannya.';

  @override
  String get localOcrRemote => 'Jarak jauh';

  @override
  String get localOcrRemoteSubtitle =>
      'Menggunakan server OCR Anda beserta persyaratan aksesnya';

  @override
  String get localOcrEntireManga => 'Seluruh manga';

  @override
  String localOcrThisPage({required int page}) {
    return 'Halaman $page';
  }

  @override
  String localOcrCoverage({required int done, required int total}) {
    return '$done dari $total halaman sudah memiliki OCR';
  }

  @override
  String get localOcrMissingOnly => 'Hanya halaman tanpa OCR';

  @override
  String get localOcrReplace => 'Ganti OCR yang ada';

  @override
  String get localOcrReplaceDescription =>
      'Hasil yang ada tetap disimpan sampai setiap penggantian berhasil. Penggantian yang sudah selesai tetap disimpan jika Anda membatalkan.';

  @override
  String get localOcrChargingOnly => 'Hanya saat mengisi daya';

  @override
  String localOcrStartPages({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kenali $count halaman',
      one: 'Kenali $count halaman',
    );
    return '$_temp0';
  }

  @override
  String get localOcrNothingToDo =>
      'Halaman yang dipilih sudah memiliki OCR. Pilih Ganti OCR yang ada untuk memindainya lagi.';

  @override
  String get localOcrModelTitle => 'OCR manga Jepang — manga-ocr';

  @override
  String get localOcrModelDescription =>
      'Kenali manga Jepang secara offline. Gambar halaman tetap berada di perangkat Anda. Untuk menggunakannya diperlukan Mekuru Pro, tetapi siapa pun dapat mengunduh model untuk menguji perangkatnya terlebih dahulu.';

  @override
  String get localOcrModelDescriptionIos =>
      'Opsional. Pengenalan teks Apple menemukan dan membaca teks manga tanpanya; dengan model ini, manga-ocr membaca teks lebih akurat. Gambar halaman tetap di perangkatmu.';

  @override
  String localOcrDownloadSize({required String done, required String total}) {
    return '$done / $total terunduh';
  }

  @override
  String get localOcrDownloadRequired =>
      'Unduh model OCR di Pengaturan → Unduhan, lalu kembali ke sini untuk memulai.';

  @override
  String get localOcrModelsMissingBody =>
      'OCR di perangkat perlu mengunduh modelnya terlebih dahulu. Buka Unduhan untuk mendapatkannya, lalu kembali dan ketuk OCR lagi.';

  @override
  String get localOcrModelReady => 'Model terpasang · berfungsi offline';

  @override
  String get localOcrModelVerifying => 'Memverifikasi berkas model…';

  @override
  String get localOcrUnsupported =>
      'OCR di perangkat memerlukan perangkat Android ARM 64-bit yang didukung. OCR jarak jauh tetap tersedia.';

  @override
  String get localOcrPause => 'Jeda';

  @override
  String get localOcrResume => 'Lanjutkan';

  @override
  String get localOcrCancelJob => 'Batalkan pemindaian';

  @override
  String get localOcrCancelDescription =>
      'Hentikan pemindaian ini dan buang sisa pekerjaannya? OCR yang sudah selesai akan tetap disimpan.';

  @override
  String get localOcrPaused => 'Dijeda';

  @override
  String get localOcrQueued => 'Dalam antrean';

  @override
  String get localOcrPreparing => 'Menyiapkan model…';

  @override
  String get localOcrDetecting => 'Mencari teks…';

  @override
  String get localOcrRecognizing => 'Mengenali teks…';

  @override
  String get localOcrPausing => 'Menjeda…';

  @override
  String get localOcrCancelling => 'Membatalkan…';

  @override
  String get localOcrCancelled =>
      'Pemindaian dibatalkan · OCR yang selesai disimpan';

  @override
  String get localOcrCompleted => 'OCR selesai';

  @override
  String get localOcrCompletedErrors => 'Selesai dengan kesalahan halaman';

  @override
  String get localOcrFailed =>
      'OCR berhenti setelah kesalahan halaman berulang';

  @override
  String localOcrProgress({required int processed, required int total}) {
    return '$processed / $total halaman diproses';
  }

  @override
  String localOcrOutcomeCounts({
    required int succeeded,
    required int skipped,
    required int failed,
  }) {
    return '$succeeded disimpan · $skipped dilewati · $failed gagal';
  }

  @override
  String get localOcrRetryFailed => 'Coba lagi halaman yang gagal';

  @override
  String get localOcrDismiss => 'Tutup';

  @override
  String get localOcrInterrupted =>
      'Pemindaian terganggu. Lanjutkan untuk meneruskan dari progres yang tersimpan.';

  @override
  String get localOcrLowMemory =>
      'Dijeda karena memori perangkat hampir habis. Tutup aplikasi lain sebelum melanjutkan.';

  @override
  String get localOcrTooHot =>
      'Dijeda karena perangkat terlalu panas. Biarkan dingin sebelum melanjutkan.';

  @override
  String get localOcrLowBattery =>
      'Dijeda karena baterai di bawah 15%. Isi daya perangkat sebelum melanjutkan.';

  @override
  String get localOcrChargingRequired =>
      'Sambungkan pengisi daya sebelum melanjutkan pemindaian ini.';

  @override
  String get localOcrBackgroundLimit =>
      'Android menghentikan pemrosesan di latar belakang. Buka Mekuru dan lanjutkan pemindaian.';

  @override
  String get localOcrRuntimeError =>
      'Runtime OCR tidak dapat dilanjutkan di perangkat ini. Progres telah disimpan.';

  @override
  String get localOcrAccessLost =>
      'Sebuah gambar manga tidak dapat dibaca. Pulihkan akses folder sebelum mencoba lagi.';

  @override
  String get localOcrStorageFull =>
      'Penyimpanan kosong tidak cukup untuk melanjutkan.';

  @override
  String get localOcrBusy =>
      'Manga ini sudah memiliki pekerjaan OCR. Jeda atau batalkan dulu sebelum memulai yang lain.';

  @override
  String get localOcrModelBusy =>
      'Hentikan OCR dan unduhan yang aktif sebelum mengubah model yang terpasang.';

  @override
  String get localOcrLicenseTitle => 'Model dan runtime OCR manga';

  @override
  String get localOcrLicenseRecognizer =>
      'manga-ocr oleh kha-white. Digunakan untuk pengenalan teks. Apache-2.0.';

  @override
  String get localOcrLicenseDetector =>
      'Comic Text Detector oleh dmMaze dan kontributor. Digunakan untuk mendeteksi teks manga. Proyek GPL-3.0; lihat asal artefak dan pemberitahuan kode sumber.';

  @override
  String get localOcrLicenseRuntime =>
      'ONNX Runtime oleh Microsoft dan kontributor; OpenCV oleh kontributor OpenCV. Digunakan untuk inferensi lokal dan pemrosesan gambar.';

  @override
  String get localOcrLicenseOpen =>
      'Lihat lisensi dan pemberitahuan kode sumber';

  @override
  String get localOcrPageErrors => 'Kesalahan halaman';

  @override
  String localOcrPageError({required int page, required String reason}) {
    return 'Halaman $page: $reason';
  }

  @override
  String get localOcrModelCorrupt =>
      'Berkas model gagal diverifikasi. Keluarkan model OCR lalu unduh lagi.';

  @override
  String get localOcrMobileDownloadTitle => 'Unduh melalui data seluler?';

  @override
  String localOcrMobileDownloadBody({required String size}) {
    return 'Ukuran model OCR adalah $size. Anda sedang memakai data seluler atau hotspot, jadi mengunduhnya mungkin memakai kuota data Anda. Progres unduhan yang tersimpan akan digunakan kembali.';
  }

  @override
  String get localOcrWifiLostIos =>
      'Unduhan berhenti karena Wi-Fi terputus. File yang sudah selesai tetap disimpan. Ketuk Unduh untuk melanjutkan.';

  @override
  String get localOcrWaitingWifi =>
      'Menunggu Wi-Fi. Batalkan lalu lanjutkan untuk menggunakan data seluler.';

  @override
  String get localOcrDownloadQueued => 'Menunggu untuk mengunduh…';

  @override
  String get mobileDataVpnTitle => 'Unduh melalui VPN Anda?';

  @override
  String mobileDataVpnBody({required String size}) {
    return 'Anda terhubung melalui VPN, jadi Mekuru tidak dapat mengetahui apakah unduhan ini ($size) akan memakai data seluler.';
  }

  @override
  String get localOcrEstimating => 'Memperkirakan sisa waktu…';

  @override
  String localOcrReadingRegions({required int done, required int total}) {
    return '$done / $total area teks dibaca';
  }

  @override
  String localOcrCurrentPage({required int page}) {
    return 'Mengenali halaman $page';
  }

  @override
  String get localOcrCopyDiagnostics => 'Salin diagnostik OCR';

  @override
  String get localOcrDiagnosticsCopied => 'Diagnostik OCR disalin';

  @override
  String get localOcrSpeedTest => 'Uji kecepatan perangkat';

  @override
  String get localOcrSpeedTestRunning => 'Menguji kecepatan OCR di perangkat…';

  @override
  String localOcrSpeedTestResult({
    required String pageSeconds,
    required int minutes,
  }) {
    return 'Sekitar $pageSeconds dtk per halaman · satu volume 200 halaman memakan waktu sekitar $minutes mnt';
  }

  @override
  String get localOcrSpeedTestCancelled => 'Uji kecepatan dibatalkan';

  @override
  String get ankiConnectAddressLabel => 'Alamat AnkiConnect';

  @override
  String get ankiConnectSetupHelp =>
      'Di Anki pada komputer, pasang add-on AnkiConnect (kode 2055492159), atur \"webBindAddress\": \"0.0.0.0\" di konfigurasinya, lalu mulai ulang Anki. Pastikan perangkat ini dan komputer berada di jaringan yang sama, dan izinkan akses jaringan lokal saat diminta. Lalu masukkan alamat komputer, mis. http://192.168.1.20:8765.';

  @override
  String get ankiConnectInvalidAddress =>
      'Masukkan alamat seperti http://192.168.1.20:8765';

  @override
  String get ankiConnectConnect => 'Hubungkan';

  @override
  String get ankiConnectCouldNotConnect =>
      'Tidak dapat terhubung ke Anki. Periksa alamatnya dan pastikan Anki berjalan di komputer.';

  @override
  String get ankiBackendLabel => 'Kirim kartu ke';

  @override
  String get ankiBackendAnkiMobile => 'AnkiMobile (perangkat ini)';

  @override
  String get ankiBackendAnkiConnect => 'Anki di komputer (AnkiConnect)';

  @override
  String get ankiMobileSetupHelp =>
      'AnkiMobile tidak dapat memberi tahu aplikasi lain tentang tipe catatan, dek, atau kolomnya, jadi ketik di sini. Namanya harus sama persis dengan yang ada di AnkiMobile.';

  @override
  String get ankiMobileNoteTypeLabel => 'Tipe catatan';

  @override
  String get ankiMobileDeckLabel => 'Dek';

  @override
  String get ankiMobileFieldNamesLabel => 'Nama kolom, dipisahkan dengan koma';

  @override
  String get ankiMobileNamesRequired =>
      'Masukkan tipe catatan, dek, dan setidaknya satu nama kolom.';

  @override
  String get ankiMobileCouldNotOpen =>
      'Tidak dapat membuka AnkiMobile. Pastikan aplikasinya terpasang di perangkat ini.';

  @override
  String get catalogTitle => 'Kamus Lainnya';

  @override
  String get catalogEntrySubtitle =>
      'Nama, Jepang–Jepang, bahasa lain, dan lainnya';

  @override
  String get catalogSectionJapaneseEnglish => 'Jepang–Inggris';

  @override
  String get catalogSectionJapaneseJapanese => 'Jepang–Jepang';

  @override
  String get catalogSectionNames => 'Nama';

  @override
  String get catalogSectionOtherLanguages => 'Bahasa Lain';

  @override
  String get catalogJitendexDescription =>
      'Kamus Jepang–Inggris modern berbasis JMdict, dengan contoh kalimat dan tata letak yang lebih jelas.';

  @override
  String get catalogWiktionaryEnglishDescription =>
      'Kata bahasa Jepang dari Wiktionary bahasa Inggris, dengan etimologi, catatan tata bahasa, dan contoh.';

  @override
  String get catalogWiktionaryJapaneseDescription =>
      'Kamus Jepang–Jepang dari Wiktionary bahasa Jepang. Definisinya dalam bahasa Jepang.';

  @override
  String get catalogWiktionaryChineseDescription =>
      'Kata bahasa Jepang dari Wiktionary bahasa Mandarin, dengan definisi dalam bahasa Mandarin.';

  @override
  String get catalogJmnedictDescription =>
      'Cara baca nama Jepang: orang, tempat, perusahaan, dan lainnya.';

  @override
  String get catalogJmdictLanguageDescription =>
      'JMdict dengan definisi dalam bahasa ini.';

  @override
  String get catalogKanjidicLanguageDescription =>
      'Arti kanji dalam bahasa ini, dengan cara baca on dan kun.';

  @override
  String catalogSizes({required String download, required String installed}) {
    return 'Unduhan $download · sekitar $installed di perangkat';
  }

  @override
  String catalogMobileDataBody({required String size}) {
    return 'Ukuran kamus ini sekitar $size. Anda sedang memakai data seluler atau hotspot, jadi mengunduhnya mungkin memakai kuota data Anda.';
  }

  @override
  String get dictionaryDownloadWifiLost =>
      'Unduhan berhenti karena Wi-Fi terputus. Ketuk Unduh untuk mencoba lagi.';

  @override
  String get downloadWifiLostShort => 'Unduhan berhenti karena Wi-Fi terputus.';

  @override
  String get downloadStoppedInBackground =>
      'Unduhan berhenti karena Mekuru berjalan di latar belakang. Ketuk Unduh untuk melanjutkan.';

  @override
  String get catalogFindMoreTitle => 'Cari Kamus Lainnya';

  @override
  String get catalogFindMoreBody =>
      'Situs-situs ini mencantumkan lebih banyak kamus Yomitan, termasuk yang tidak dapat diunduh Mekuru untuk Anda. Unduh file .zip kamus, lalu impor di Pengelola Kamus dengan tombol +.';

  @override
  String get dictionaryManagerMoreDictionariesTooltip => 'Kamus lainnya';

  @override
  String get aboutCatalogDictionariesTitle => 'Jitendex & Wiktionary';

  @override
  String get aboutCatalogDictionariesDescription =>
      'Jitendex, karya Stephen Kraus, dibangun dari JMdict dan contoh kalimat dari proyek Tatoeba (CC BY 2.0 FR). Kamus Wiktionary dibangun dari Wiktionary oleh proyek wiktextract, Kaikki.org, dan Wiktionary to Yomitan.';

  @override
  String get aboutJmnedictLabel => 'JMnedict: ';

  @override
  String dictionaryManagerImportedOnVersion({
    required String date,
    required String version,
  }) {
    return 'Diimpor pada $date · versi $version';
  }

  @override
  String get dictionaryImportParsingCollection => 'Membaca koleksi…';

  @override
  String dictionaryImportImportingCollection({
    required String name,
    required int current,
    required int total,
  }) {
    return 'Mengimpor $name… ($current/$total kamus)';
  }

  @override
  String dictionaryImportImportingEntries({
    required int processed,
    required int total,
  }) {
    return 'Mengimpor… $processed/$total';
  }

  @override
  String get dictionaryImportFinishing =>
      'Menyelesaikan… mungkin perlu waktu sebentar';

  @override
  String dictionaryImportEntriesProgress({
    required int processed,
    required int total,
  }) {
    return '$processed/$total entri';
  }

  @override
  String dictionaryImportedEntries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Berhasil mengimpor $count entri!',
      one: 'Berhasil mengimpor 1 entri!',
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
      other: '$dictionaries kamus diimpor ($entries entri)',
      one: '1 kamus diimpor ($entries entri)',
    );
    return '$_temp0';
  }

  @override
  String get dictionaryImportNoneInCollection =>
      'Tidak ada kamus di dalam koleksi';

  @override
  String backgroundWorkDictionaries({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mengunduh $count kamus',
      one: 'Mengunduh 1 kamus',
    );
    return '$_temp0';
  }

  @override
  String get catalogJmdictInstalledTitle => 'Anda sudah memiliki JMdict';

  @override
  String get catalogJmdictInstalledBody =>
      'Jitendex berbasis JMdict, jadi jika keduanya terinstal, Anda akan melihat sebagian besar definisi dua kali. Jitendex memiliki tata letak yang lebih jelas dan contoh kalimat.\n\n\"Ganti JMdict\" menghapus JMdict setelah Jitendex selesai diinstal. Anda dapat mengunduh JMdict lagi kapan saja dari \"Kamus Lainnya\".';

  @override
  String get catalogReplaceJmdict => 'Ganti JMdict';

  @override
  String youFreeBooksSubtitle({required int classics, required int readers}) {
    final intl.NumberFormat classicsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String classicsString = classicsNumberFormat.format(classics);

    return '$classicsString+ karya klasik dan $readers bacaan berjenjang';
  }

  @override
  String youStatsSubtitle({required String duration}) {
    return '$duration minggu ini';
  }

  @override
  String get youSettingsSubtitle => 'Pembaca, kamus, cadangan, dan lainnya';

  @override
  String get statsScreenTitle => 'Statistik membaca';

  @override
  String get libraryFreeBooksTipInApp =>
      'Tips: Dapatkan buku Jepang gratis, dari bacaan berjenjang hingga karya klasik, langsung di aplikasi ini.';

  @override
  String get freeBooksTitle => 'Buku gratis';

  @override
  String get freeBooksSearchHint => 'Cari judul atau penulis';

  @override
  String get freeBooksNoResults =>
      'Tidak ada buku yang cocok. Coba hapus beberapa filter.';

  @override
  String get freeBooksCatalogFailed => 'Tidak dapat memuat daftar buku.';

  @override
  String get freeBooksSortPopular => 'Paling populer';

  @override
  String get freeBooksSortEasiest => 'Termudah dulu';

  @override
  String get freeBooksSortHardest => 'Tersulit dulu';

  @override
  String get freeBooksSortShortest => 'Terpendek dulu';

  @override
  String get freeBooksSortLongest => 'Terpanjang dulu';

  @override
  String get freeBooksSortByTitle => 'Judul (urutan kana)';

  @override
  String get freeBooksSortByAuthor => 'Penulis (urutan kana)';

  @override
  String get freeBooksLevel => 'Level';

  @override
  String freeBooksLevelEstimate({required int level}) {
    return '~N$level';
  }

  @override
  String get freeBooksLevelBeyondN1 => 'Di atas N1';

  @override
  String get freeBooksLevelEstimateNote =>
      'Level adalah perkiraan berdasarkan kanji dan panjang kalimat setiap buku, bukan penilaian resmi JLPT.';

  @override
  String get freeBooksEstimatedLevel => 'Perkiraan level';

  @override
  String get freeBooksLength => 'Panjang';

  @override
  String get freeBooksLengthNote =>
      'Waktu baca memakai kecepatan pelajar pada umumnya.';

  @override
  String get freeBooksLengthUnder10Minutes => 'Kurang dari 10 mnt';

  @override
  String get freeBooksLengthUnder30Minutes => '10–30 mnt';

  @override
  String get freeBooksLengthUnder1Hour => '30–60 mnt';

  @override
  String get freeBooksLengthUnder3Hours => '1–3 jam';

  @override
  String get freeBooksLengthLonger => 'Lebih dari 3 jam';

  @override
  String freeBooksLengthAtLearnerPace({
    required String time,
    required int characters,
  }) {
    final intl.NumberFormat charactersNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String charactersString = charactersNumberFormat.format(characters);

    return 'Sekitar $time dengan kecepatan pelajar pada umumnya · $charactersString karakter';
  }

  @override
  String get freeBooksGenre => 'Genre';

  @override
  String get freeBooksGenreFiction => 'Fiksi';

  @override
  String get freeBooksGenreChildren => 'Cerita anak';

  @override
  String get freeBooksGenrePoetry => 'Puisi';

  @override
  String get freeBooksGenrePlays => 'Drama';

  @override
  String get freeBooksGenreEssays => 'Esai';

  @override
  String get freeBooksGenreDiaries => 'Catatan harian dan perjalanan';

  @override
  String get freeBooksGenreHistory => 'Sejarah dan biografi';

  @override
  String get freeBooksGenrePhilosophy => 'Filsafat dan agama';

  @override
  String get freeBooksGenreNonfiction => 'Nonfiksi lainnya';

  @override
  String get freeBooksGenreOther => 'Lainnya';

  @override
  String get freeBooksSpelling => 'Ejaan';

  @override
  String get freeBooksSpellingNote =>
      'Ejaan sebelum perang memakai kana lama atau bentuk kanji lama, yang jauh lebih sulit bagi pelajar.';

  @override
  String get freeBooksSpellingModern => 'Modern';

  @override
  String get freeBooksSpellingOldKana => 'Kana sebelum perang';

  @override
  String get freeBooksSpellingOldKanji => 'Kanji dan kana sebelum perang';

  @override
  String get freeBooksSpellingOther => 'Lainnya';

  @override
  String get freeBooksHideInLibrary => 'Sembunyikan buku di perpustakaan saya';

  @override
  String freeBooksResultCount({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString buku',
      one: '$countString buku',
    );
    return '$_temp0';
  }

  @override
  String get freeBooksClearFilters => 'Hapus filter';

  @override
  String get freeBooksEasyPicks => 'Pilihan mudah';

  @override
  String get freeBooksInLibrary => 'Di perpustakaan Anda';

  @override
  String get freeBooksViewOnAozora => 'Lihat di Aozora Bunko';

  @override
  String get freeBooksDownloading => 'Mengunduh…';

  @override
  String get freeBooksRead => 'Baca';

  @override
  String get freeBooksDownloadFailed =>
      'Tidak dapat mengunduh buku. Situs mungkin sedang sibuk atau koneksi Anda terputus; coba lagi.';

  @override
  String get freeBooksImportFailed =>
      'Mekuru tidak dapat menambahkan buku ini ke perpustakaan Anda.';

  @override
  String get freeBooksAozoraAttribution =>
      'Dari Aozora Bunko, perpustakaan gratis buku-buku Jepang yang diketik oleh relawan. Setiap buku menyimpan nama-nama mereka di halaman terakhirnya.';

  @override
  String get freeBooksTabGradedReaders => 'Bacaan berjenjang';

  @override
  String get freeBooksTabAozora => 'Aozora Bunko';

  @override
  String get freeBooksTadokuSearchHint => 'Cari bacaan berjenjang';

  @override
  String get freeBooksTadokuLevelStart => 'Awal';

  @override
  String get freeBooksTadokuPagesOnly => 'Hanya halaman';

  @override
  String get freeBooksTadokuPagesOnlyNote =>
      'PDF buku ini berupa gambar halaman, jadi kata-katanya tidak bisa diketuk. OCR (fitur Pro) dapat membuatnya bisa diketuk.';

  @override
  String get freeBooksTadokuAudio => 'Audionya dapat diputar di tadoku.org.';

  @override
  String get freeBooksViewOnTadoku => 'Lihat di tadoku.org';

  @override
  String get freeBooksTadokuLicense => 'Lisensi: CC BY-NC-ND 4.0';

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

    return '$charactersString karakter';
  }

  @override
  String freeBooksTadokuAttribution({required String publisher}) {
    return 'Bacaan berjenjang dari NPO Tadoku Supporters ($publisher), gratis di bawah CC BY-NC-ND 4.0. Mekuru mengunduhnya dari tadoku.org tanpa perubahan.';
  }

  @override
  String get attributionFreeBooksTitle => 'Buku gratis';

  @override
  String get attributionFreeBooksDescription =>
      'Karya klasik berasal dari Aozora Bunko, yang katalognya dibagikan di bawah CC BY 4.0. Level baca dan panjangnya diperkirakan dengan dataset aozorabunko-clean (CC BY 4.0). Bacaan berjenjang dibuat oleh NPO Tadoku Supporters, dibagikan di bawah CC BY-NC-ND 4.0, dan diunduh tanpa perubahan dari tadoku.org.';

  @override
  String readingProgressPercent({required int percent}) {
    return '$percent% dibaca';
  }

  @override
  String get libraryBookOptions => 'Opsi buku';

  @override
  String get highlightColorYellow => 'Kuning';

  @override
  String get readerSelectSentence => 'Pilih kalimat';

  @override
  String readerPageOf({required int page, required int total}) {
    return 'Halaman $page dari $total';
  }

  @override
  String get readerNextPage => 'Halaman berikutnya';

  @override
  String get readerPreviousPage => 'Halaman sebelumnya';

  @override
  String get readerShowHideControls =>
      'menampilkan atau menyembunyikan kontrol';

  @override
  String get readerSeekBarLabel => 'Posisi membaca';

  @override
  String get readerVolumeKeysTitle => 'Tombol volume membalik halaman';

  @override
  String get readerVolumeKeysDownNext => 'Turun: berikutnya';

  @override
  String get readerVolumeKeysUpNext => 'Naik: berikutnya';

  @override
  String get ndlTextModelTitle => 'Pembaca buku pindaian — NDLOCR-Lite';

  @override
  String get ndlTextModelDescription =>
      'OCR di perangkat menggunakannya untuk buku yang diimpor dari PDF, karena membaca baris teks yang panjang jauh lebih akurat. Bacaan berjenjang hasil pindaian dari Buku gratis memerlukannya. Gambar halaman tetap di perangkat Anda.';

  @override
  String get ndlTextModelPromptTitle => 'Perlu pembaca buku pindaian';

  @override
  String ndlTextModelPromptBody({required String size}) {
    return 'Buku gratis ini berupa halaman teks hasil pindaian. OCR di perangkat membacanya dengan pembaca buku pindaian, unduhan sebesar $size di Unduhan.';
  }

  @override
  String get localOcrLicenseNdl =>
      'Model pengenalan teks NDLOCR-Lite © Perpustakaan Diet Nasional, Jepang (国立国会図書館). Digunakan tanpa modifikasi untuk membaca buku pindaian. CC BY 4.0.';

  @override
  String get lookupTabDictionary => 'Kamus';

  @override
  String get lookupTabSentence => 'Kalimat';

  @override
  String get sentenceTranslationTapToShow => 'Ketuk untuk melihat terjemahan';

  @override
  String sentenceTranslationDownload({required String size}) {
    return 'Unduh terjemahan bahasa Jepang ($size) untuk menerjemahkan kalimat secara offline.';
  }

  @override
  String get sentenceTranslationDownloadIos =>
      'Penerjemahan memerlukan paket bahasa Jepang dari Apple.';

  @override
  String get sentenceTranslationUnsupported =>
      'Terjemahan kalimat tidak tersedia di perangkat ini.';

  @override
  String get sentenceTranslationFailed =>
      'Kalimat ini tidak dapat diterjemahkan.';

  @override
  String get sentenceTranslationEngine => 'Terjemahan mesin';

  @override
  String get sentenceTranslationEngineIos => 'Diterjemahkan oleh Apple';

  @override
  String get sentenceTranslationEdit => 'Edit kalimat';

  @override
  String get sentenceTranslateElsewhere => 'Terjemahkan di aplikasi lain';

  @override
  String get sentenceTranslateElsewhereIos => 'Bagikan';

  @override
  String get sentenceTranslateElsewhereChooser => 'Terjemahkan dengan';

  @override
  String get sentenceTranslateElsewhereNone =>
      'Tidak ada aplikasi di perangkat ini yang dapat menerjemahkan teks';

  @override
  String get settingsSentenceTranslationTitle => 'Terjemahan kalimat';

  @override
  String get settingsSentenceTranslationShown => 'Tampilkan terjemahan';

  @override
  String get settingsSentenceTranslationHidden => 'Sembunyikan sampai diketuk';

  @override
  String get settingsSentenceTranslationOff => 'Nonaktif';

  @override
  String get downloadsSentenceTranslationTitle => 'Terjemahan bahasa Jepang';

  @override
  String get downloadsSentenceTranslationSubtitle =>
      'Terjemahkan kalimat di sekitar kata yang Anda cari, secara offline.';

  @override
  String get ankidroidDataSourceSentenceTranslation => 'Terjemahan Kalimat';

  @override
  String get attributionFirefoxTranslationsTitle => 'Firefox Translations';

  @override
  String get attributionFirefoxTranslationsDescription =>
      'Di Android, terjemahan kalimat menjalankan mesin dan model Firefox Translations dari Mozilla di perangkat Anda.';

  @override
  String get sentenceTranslationLowMemoryTitle =>
      'Ponsel ini mungkin kewalahan';

  @override
  String get sentenceTranslationLowMemoryBody =>
      'Terjemahan kalimat memerlukan sekitar 250 MB memori. Di ponsel ini, fitur ini mungkin lambat atau membuat Mekuru tertutup. Jika itu terjadi, nonaktifkan di Pengaturan › Terjemahan kalimat.';

  @override
  String get sentenceTranslationTurnOff => 'Nonaktifkan';

  @override
  String get settingsTranslationModelTitle => 'Model terjemahan';

  @override
  String get translationModelStandard => 'Standar';

  @override
  String get translationModelHigh => 'Kualitas tinggi';

  @override
  String translationModelStandardOption({required String size}) {
    return 'Standar ($size)';
  }

  @override
  String translationModelHighOption({required String size}) {
    return 'Kualitas tinggi ($size)';
  }

  @override
  String translationHighQualityDownloading({required String percent}) {
    return 'Kualitas tinggi: mengunduh $percent%';
  }

  @override
  String translationModelHighDownloadFirst({required String size}) {
    return 'Belum diunduh. Ketuk untuk mengunduh ($size).';
  }

  @override
  String get translationHighQualityNotReady =>
      'Kualitas tinggi belum siap; menggunakan Standar.';

  @override
  String get translationHighQualityCouldNotLoad =>
      'Kualitas tinggi tidak dapat dimuat; menggunakan Standar.';

  @override
  String get translationHighQualityTooSlow =>
      'Kualitas tinggi terlalu lama; untuk sementara menggunakan Standar.';

  @override
  String get translationHighQualityStarting =>
      'Memulai Kualitas tinggi. Terjemahan pertama mungkin perlu sedikit waktu.';

  @override
  String get translationHighQualityDownloadFailedTitle =>
      'Unduhan Kualitas tinggi gagal';

  @override
  String get translationHighQualityDownloadFailedBody =>
      'Coba lagi dari Unduhan di Mekuru.';

  @override
  String get translationHighQualityNeedsStandard =>
      'Kualitas tinggi tidak dapat dimuat. Unduh Standar untuk menerjemahkan kalimat ini.';

  @override
  String get translationHighQualityLowMemoryBody =>
      'Model kualitas tinggi memerlukan sekitar 2 GB memori. Di ponsel ini, model ini mungkin lambat atau membuat Mekuru tertutup. Jika itu terjadi, kembali ke Standar di Pengaturan › Model terjemahan.';

  @override
  String get translationHighQualityUseStandard => 'Gunakan Standar';

  @override
  String get downloadsHighQualityTitle =>
      'Terjemahan kualitas tinggi (Gemma 4)';

  @override
  String get downloadsHighQualitySubtitle =>
      'Model yang lebih besar untuk terjemahan kalimat yang lebih baik, untuk ponsel dengan memori yang cukup.';

  @override
  String get attributionGemmaTitle => 'Gemma 4';

  @override
  String get attributionGemmaDescription =>
      'Di Android, model terjemahan kualitas tinggi adalah Gemma 4 dari Google, yang berjalan di perangkat Anda dengan LiteRT-LM.';

  @override
  String translationMobileDataBody({required String size}) {
    return 'Ukuran model terjemahan sekitar $size. Anda sedang memakai data seluler atau hotspot, jadi mengunduhnya mungkin memakai kuota data Anda.';
  }

  @override
  String get serverBrowseDownloadInterrupted =>
      'Unduhan terputus. Unduh buku lagi.';

  @override
  String get serverErrorConnectionGone =>
      'Koneksi server telah dihapus atau dinonaktifkan.';

  @override
  String get ocrErrorCertificateUntrusted =>
      'Sertifikat server OCR tidak dipercaya. Jika server memakai sertifikatnya sendiri (ditandatangani sendiri), aktifkan \"Terima sertifikat yang ditandatangani sendiri\" di pengaturan Server OCR Kustom.';

  @override
  String get ocrErrorAuthFailed =>
      'Autentikasi gagal. Periksa shared key di pengaturan Server OCR Kustom.';

  @override
  String get ocrErrorJobForbidden =>
      'Tugas OCR ini milik akun lain. Mulai OCR baru.';

  @override
  String get ocrErrorNoCredits => 'Kredit OCR tidak cukup.';

  @override
  String get ocrErrorJobNotFound =>
      'Tugas OCR tidak ditemukan. Mulai OCR baru.';

  @override
  String get ocrErrorJobInactive =>
      'Tugas OCR sudah tidak aktif. Mulai OCR baru.';

  @override
  String ocrErrorRejected({required String details}) {
    return 'Server OCR menolak permintaan: $details';
  }

  @override
  String ocrErrorServer({required int status}) {
    return 'Kesalahan server OCR ($status). Server mungkin mati atau salah dikonfigurasi.';
  }

  @override
  String get ocrErrorConnectFailed =>
      'Tidak dapat terhubung ke server OCR. Periksa URL server dan pastikan server berjalan.';

  @override
  String get ocrErrorTimedOut => 'Server OCR tidak merespons (waktu habis).';

  @override
  String get ocrErrorHostNotFound =>
      'Alamat server OCR tidak ditemukan. Periksa URL server.';

  @override
  String ocrErrorStatus({required int status, required String details}) {
    return 'Server OCR mengembalikan kesalahan $status: $details';
  }

  @override
  String get ocrErrorMalformedResponse =>
      'Server OCR mengirim jawaban yang tidak dapat dibaca Mekuru. Pastikan URL server mengarah ke server OCR yang kompatibel.';

  @override
  String get ocrErrorServerUrlInvalid =>
      'URL server OCR tidak valid. Gunakan URL lengkap dengan http:// atau https://.';

  @override
  String get ocrErrorSignInFailed => 'Tidak dapat masuk ke layanan OCR.';

  @override
  String ocrErrorPageImageMissing({required String path}) {
    return 'Tidak dapat membaca gambar manga \"$path\". Pastikan folder gambar manga masih ada.';
  }

  @override
  String ocrErrorPageImageAccessLost({required String path}) {
    return 'Tidak dapat membaca gambar manga \"$path\" dari folder yang Anda pilih. Jika akses folder berubah, impor ulang manga.';
  }

  @override
  String get ocrErrorRecognitionFailed => 'Pengenalan teks gagal.';

  @override
  String get localOcrImageUnsupported =>
      'Format atau ukuran gambar halaman tidak dapat dibaca untuk OCR.';

  @override
  String get localOcrTooManyFailures =>
      'Beberapa halaman berturut-turut gagal, jadi pemindaian dihentikan. Progres sudah disimpan.';

  @override
  String get localOcrBookChanged =>
      'Manga ini berubah atau berkasnya hilang. Mulai pemindaian baru.';

  @override
  String get localOcrStillRunning =>
      'OCR masih berjalan atau sedang berhenti. Tunggu sebentar lalu coba lagi.';

  @override
  String get localOcrJobEnded => 'Pemindaian ini sudah berhenti atau selesai.';

  @override
  String get localOcrDownloadNetwork =>
      'Unduhan tidak dapat terhubung. Periksa koneksi internet Anda lalu coba lagi.';

  @override
  String get localOcrDownloadDamaged =>
      'Berkas yang diunduh rusak. Unduh lagi.';

  @override
  String get localOcrModelInstallFailed =>
      'Model yang diunduh tidak dapat dipasang. Coba lagi.';

  @override
  String get proErrorLoadAccess =>
      'Tidak dapat memeriksa akses Pro Anda. Coba lagi nanti.';

  @override
  String get proErrorOffline =>
      'Tidak ada koneksi internet. Periksa koneksi Anda lalu coba lagi.';

  @override
  String get proErrorSignInRequired =>
      'Masuk dengan Google sebelum memakai fitur penagihan OCR.';

  @override
  String get proErrorAppCheck =>
      'Mekuru tidak dapat memverifikasi dirinya ke server. Tunggu beberapa menit lalu coba lagi.';

  @override
  String proErrorStore({required String store}) {
    return 'Tidak dapat menjangkau $store. Coba lagi nanti.';
  }

  @override
  String get proErrorPurchasesUnavailable =>
      'Pembelian tidak tersedia di perangkat ini.';

  @override
  String get proErrorPurchaseNotStarted =>
      'Pembelian tidak dimulai. Coba lagi.';

  @override
  String proErrorPurchaseTimeout({required String store}) {
    return '$store tidak menyelesaikan pembelian tepat waktu. Jika Anda sudah ditagih, ketuk Pulihkan Pembelian.';
  }

  @override
  String get proPurchasePending =>
      'Pembayaran Anda sedang diproses. Pro akan terbuka otomatis setelah dikonfirmasi.';

  @override
  String get proErrorPaymentDeclined =>
      'Pembayaran Anda tidak dapat diproses. Coba metode pembayaran lain.';

  @override
  String get proErrorPurchaseCancelled => 'Pembelian dibatalkan.';

  @override
  String get proErrorPurchaseNotConfirmed =>
      'Pembelian tidak dapat dikonfirmasi. Ketuk Pulihkan Pembelian untuk mencoba lagi.';

  @override
  String get proRestoreNothingFound =>
      'Tidak ada pembelian Pro yang ditemukan untuk akun Google yang masuk di Google Play.';

  @override
  String get proRestoreNothingFoundIos =>
      'Tidak ada pembelian Pro yang ditemukan untuk Akun Apple yang masuk di App Store.';

  @override
  String get proErrorSignInCancelled => 'Masuk dengan Google dibatalkan.';

  @override
  String get proErrorTooManySignIns =>
      'Terlalu banyak percobaan masuk baru-baru ini. Tunggu beberapa menit, lalu coba lagi.';

  @override
  String settingsCustomOcrServerUnhealthy({required String status}) {
    return 'Terhubung, tetapi /health melaporkan status \"$status\", bukan \"ok\".';
  }

  @override
  String get downloadInterrupted =>
      'Unduhan terputus. Ketuk Unduh untuk mencoba lagi.';

  @override
  String get downloadsDownloadComplete => 'Unduhan selesai.';

  @override
  String get downloadsDeleted => 'Dihapus.';

  @override
  String get downloadsDeleteFailed =>
      'Tidak dapat menghapus berkas. Coba lagi.';

  @override
  String get downloadsEnhancedFuriganaInstalledRestart =>
      'Kamus yang ditingkatkan terpasang. Mulai ulang aplikasi untuk menggunakannya.';

  @override
  String get downloadsEnhancedFuriganaInstalledLowRam =>
      'Kamus yang ditingkatkan terpasang. Matikan mode RAM rendah dan mulai ulang aplikasi untuk menggunakannya.';

  @override
  String get downloadsEnhancedFuriganaRemoved =>
      'Kamus yang ditingkatkan dihapus. Mulai ulang aplikasi untuk kembali ke kamus bawaan.';

  @override
  String get downloadNotFinished => 'Unduhan tidak selesai. Coba lagi.';

  @override
  String get commonNoSaveDialog =>
      'Perangkat ini tidak memiliki pemilih file, sehingga Mekuru tidak dapat menyimpan file ke penyimpanan di sini.';

  @override
  String get downloadWaitingConnection => 'Menunggu koneksi internet.';

  @override
  String get downloadRetrying =>
      'Unduhan terputus. Akan dicoba lagi sebentar lagi…';

  @override
  String get downloadsWordFrequencySwitchedOff =>
      'Terpasang, tetapi dinonaktifkan. Aktifkan di Kelola Kamus untuk peringkat hasil pencarian.';

  @override
  String get localOcrCouldNotContinue =>
      'OCR tidak dapat dilanjutkan. Coba lagi.';

  @override
  String get serverErrorUnreadable =>
      'Server mengirim jawaban yang tidak dapat dibaca Mekuru. Pastikan URL mengarah ke server Komga atau Kavita Anda.';

  @override
  String get serverErrorUnknown =>
      'Permintaan tidak dapat diselesaikan. Coba lagi.';

  @override
  String get serverErrorSecureConnection =>
      'Tidak dapat membuat koneksi aman ke server. Jika server tidak memakai https, awali alamatnya dengan http://.';

  @override
  String get dictionaryImportUnreadable =>
      'Berkas ini tidak dapat dibaca sebagai kamus. Impor kamus Yomitan (.zip) atau koleksi (.json).';

  @override
  String get dictionaryImportFailed => 'Kamus tidak dapat diimpor. Coba lagi.';

  @override
  String get settingsLowRamModeTitle => 'Mode RAM rendah';

  @override
  String get settingsLowRamModeSubtitle =>
      'Untuk e-reader e-ink dan perangkat dengan RAM 4 GB atau kurang';

  @override
  String get lowRamModeHintTitle => 'Aktifkan mode RAM rendah?';

  @override
  String get lowRamModeHintBody =>
      'Perangkat ini memiliki RAM 4 GB atau kurang. Mode RAM rendah membuat Mekuru memakai lebih sedikit memori, sehingga Android lebih jarang menutupnya saat Anda berpindah aplikasi. Mode ini menonaktifkan terjemahan kalimat, OCR di perangkat, Kamus Furigana yang Ditingkatkan, dan animasi. Anda dapat mengubahnya di Pengaturan › Mode RAM rendah.';

  @override
  String get lowRamModeHintDontShowAgain => 'Jangan tampilkan lagi';

  @override
  String get lowRamModeTurnOn => 'Aktifkan';

  @override
  String get lowRamModeNotNow => 'Nanti saja';

  @override
  String get lowRamModeCloseBody =>
      'Kamus Furigana yang Ditingkatkan memakai sekitar 250 MB memori sampai Mekuru ditutup. Tutup Mekuru sekarang untuk mengosongkannya, lalu buka lagi.';

  @override
  String get lowRamModeCloseNow => 'Tutup Mekuru sekarang';

  @override
  String get lowRamModeOffHere => 'Nonaktif dalam mode RAM rendah';

  @override
  String get readerSearchTooltip => 'Cari di buku';

  @override
  String get readerSearchHint => 'Cari di buku ini';

  @override
  String get readerSearchNoResults => 'Tidak ada hasil di buku ini';

  @override
  String readerSearchResultCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hasil',
      one: '1 hasil',
    );
    return '$_temp0';
  }

  @override
  String readerSearchResultsCapped({required int count}) {
    return 'Menampilkan $count hasil pertama';
  }

  @override
  String get mangaDetectSpreadsTitle => 'Deteksi halaman ganda';

  @override
  String get mangaDetectSpreadsSubtitle =>
      'Tampilkan halaman lebar sendiri di tampilan Dua Halaman';

  @override
  String get mangaShiftSpreadsTitle => 'Geser pasangan satu halaman';

  @override
  String get mangaShiftSpreadsSubtitle =>
      'Untuk buku yang pasangan halamannya salah';

  @override
  String get mangaBackgroundTitle => 'Latar belakang';

  @override
  String get mangaBackgroundBlack => 'Hitam';

  @override
  String get mangaBackgroundGray => 'Abu-abu';

  @override
  String get mangaBackgroundWhite => 'Putih';

  @override
  String get mangaBackgroundAuto => 'Otomatis';

  @override
  String get mangaBackgroundBlur => 'Buram';

  @override
  String get readerAddNote => 'Tambah catatan';

  @override
  String get libraryDeleteBookFailed =>
      'Tidak dapat menghapus buku. Buku masih ada di Pustaka Anda. Coba lagi.';

  @override
  String get readerBookmarkDeleteFailed =>
      'Tidak dapat menghapus penanda halaman. Coba lagi.';

  @override
  String get readerHighlightDeleteFailed =>
      'Tidak dapat menghapus sorotan. Coba lagi.';

  @override
  String get readerNoteSaveFailed =>
      'Tidak dapat menyimpan catatan. Coba lagi.';

  @override
  String get commonLoadFailed =>
      'Tidak dapat memuat. Tutup Mekuru, lalu buka lagi.';

  @override
  String get commonSearchFailed => 'Pencarian gagal. Coba lagi.';

  @override
  String commonExportFailed({required String format}) {
    return 'Tidak dapat mengekspor $format. Coba lagi.';
  }

  @override
  String get ocrDeleteFailed => 'Tidak dapat menghapus teks OCR. Coba lagi.';

  @override
  String get libraryConvertToMangaFailed =>
      'Tidak dapat mengonversi buku. Coba lagi.';

  @override
  String get libraryCoverChangeFailed =>
      'Tidak dapat mengubah sampul. Coba lagi.';

  @override
  String get libraryReadFolderFailed =>
      'Tidak dapat membaca folder. Pilih lagi.';

  @override
  String get backupFullJobExportDoneTitle => 'Pencadangan selesai';

  @override
  String get backupFullNotSavedTitle => 'Cadangan belum disimpan';

  @override
  String backupFullNotSaved({required String size}) {
    return 'Cadangan lengkap ($size) sudah siap, tetapi belum disimpan. Pilih tempat menyimpannya.';
  }

  @override
  String get backupFullDiscardButton => 'Tutup tanpa menyimpan';

  @override
  String get backupFullDiscardConfirm =>
      'Hapus cadangan ini? Anda belum menyimpannya di mana pun.';

  @override
  String get backupFullJobRestoreDoneTitle => 'Pemulihan siap';

  @override
  String get backupNotCreated => 'Tidak dapat membuat cadangan. Coba lagi.';

  @override
  String get backupExportNotFinished =>
      'Tidak dapat mengekspor cadangan. Coba lagi.';

  @override
  String get backupFileNotOpened => 'Tidak dapat membuka file. Coba lagi.';

  @override
  String get backupRestoreNotFinished =>
      'Tidak dapat memulihkan cadangan. Coba lagi.';

  @override
  String get backupTooNew =>
      'Cadangan ini dibuat dengan Mekuru yang lebih baru. Perbarui Mekuru, lalu coba lagi.';

  @override
  String get backupFileUnreadable =>
      'File cadangan ini tidak dapat dibaca. Pilih file lain.';

  @override
  String get backupApplyNotFinished =>
      'Tidak dapat memperbarui buku dari cadangan. Coba lagi.';

  @override
  String get backupFullNotStarted =>
      'Tidak dapat memulai cadangan lengkap. Coba lagi.';

  @override
  String get backupFullRestoreNotStarted =>
      'Tidak dapat memulai pemulihan lengkap. Coba lagi.';

  @override
  String get dictionaryManagerPendingBackupFailed =>
      'Tidak dapat menerapkan pengaturan cadangan. Coba lagi.';

  @override
  String get libraryFavoriteChangeFailed =>
      'Tidak dapat mengubah favorit Anda. Coba lagi.';

  @override
  String get libraryRenameBookFailed =>
      'Tidak dapat mengganti nama buku. Coba lagi.';

  @override
  String get libraryRenameCollectionFailed =>
      'Tidak dapat mengganti nama koleksi. Coba lagi.';

  @override
  String get libraryDeleteCollectionFailed =>
      'Tidak dapat menghapus koleksi. Coba lagi.';

  @override
  String get libraryCreateCollectionFailed =>
      'Tidak dapat membuat koleksi. Coba lagi.';

  @override
  String get libraryCollectionChangeFailed =>
      'Tidak dapat menyimpan perubahan pada koleksi Anda. Coba lagi.';

  @override
  String get mangaPageImageLoadFailed =>
      'Tidak dapat memuat gambar halaman ini.';

  @override
  String get mangaReaderPagesMissing =>
      'Data halaman manga ini tidak ada. Impor ulang manga.';

  @override
  String get readerStoppedWhileOpening =>
      'Pembaca berhenti saat membuka buku. Ketuk Coba lagi untuk mengulang.';

  @override
  String get readerBookFileUnreadable =>
      'File buku ini tidak ada atau tidak dapat dibaca. Impor ulang buku.';

  @override
  String get readerCouldNotOpen =>
      'Buku tidak dapat dibuka. Ketuk Coba lagi untuk mengulang.';

  @override
  String get userDictionaryName => 'Definisi saya';

  @override
  String get userDictionarySubtitle => 'Definisi yang Anda tambahkan';

  @override
  String get userDictionaryDeleteBody =>
      'Hapus Definisi saya?\nSemua definisi yang Anda tulis sendiri akan hilang. Tindakan ini tidak dapat dibatalkan.';

  @override
  String get userDefinitionAdd => 'Tambah definisi saya';

  @override
  String get userDefinitionEdit => 'Edit definisi saya';

  @override
  String get userDefinitionTermLabel => 'Kata';

  @override
  String get userDefinitionReadingLabel => 'Bacaan (opsional)';

  @override
  String get userDefinitionDefinitionLabel => 'Definisi';

  @override
  String userDefinitionDeleteTitle({required String term}) {
    return 'Hapus definisi Anda untuk “$term”?';
  }

  @override
  String get wordAudioPlayTooltip => 'Putar audio kata';

  @override
  String get wordAudioFailed => 'Tidak dapat memutar audio kata ini.';

  @override
  String wordAudioMobileBody({required String size}) {
    return 'Audio kata memerlukan daftar kata berukuran $size. Anda sedang memakai data seluler atau hotspot, jadi mengunduhnya mungkin memakai kuota data Anda.';
  }

  @override
  String get wordAudioTitle => 'Audio kata';

  @override
  String get wordAudioDescription =>
      'Suara AI membacakan kata-kata kamus. Daftar kata ini hanya perlu diunduh sekali; suara tiap kata lalu diunduh saat Anda mengetuk ikon speakernya. Aksen nada mengikuti dialek Tokyo dan mungkin kurang tepat pada kata yang jarang dipakai.';

  @override
  String get wordAudioReady =>
      'Daftar kata terpasang. Ketuk ikon speaker saat penelusuran.';

  @override
  String get aboutWordAudioTitle => 'Audio kata';

  @override
  String get aboutWordAudioDescription =>
      'Audio kata dibuat oleh AI dengan Google Cloud Text-to-Speech. Audio ini bukan rekaman suara orang. Aksen nada mengikuti dialek Tokyo dan mungkin kurang tepat pada kata yang jarang dipakai.';

  @override
  String get aboutWordAudioVoiceLabel => 'Suara: ';

  @override
  String get aboutWordAudioAccentsLabel => 'Aksen nada: ';

  @override
  String get aboutWordAudioOtherAccentsLabel => 'Aksen kata lain: ';

  @override
  String get aboutWordAudioWordsLabel => 'Daftar kata: ';

  @override
  String get ankidroidDataSourceWordAudio => 'Audio Kata';

  @override
  String get ankidroidWordAudioPreview => 'Audio untuk kata ini';

  @override
  String ankidroidPitchGraphPreview({required String readings}) {
    return 'Grafik aksen nada untuk $readings';
  }

  @override
  String get wordAudioAnkiFailed =>
      'Kartu dikirim tanpa audio karena audio kata tidak dapat ditambahkan.';

  @override
  String get wordAudioPackTitle => 'Paket offline audio kata';

  @override
  String get wordAudioPackDescription =>
      'Audio semua kata di perangkat ini, sehingga ikon speaker dan kartu Anki berfungsi tanpa koneksi.';

  @override
  String get wordAudioPackReady => 'Terpasang. Audio kata berfungsi offline.';

  @override
  String wordAudioPackWarning({required String size}) {
    return 'Unduhan ini berukuran $size dan disimpan di perangkat Anda. Audio kata tetap berfungsi tanpanya: tiap kata diunduh saat Anda mengetuk ikon speakernya.';
  }

  @override
  String wordAudioPackMobileBody({required String size}) {
    return 'Ukuran paket offline $size. Anda sedang memakai data seluler atau hotspot, jadi mengunduhnya mungkin memakai kuota data Anda.';
  }

  @override
  String get wordAudioPackFailedTitle => 'Unduhan audio kata gagal';

  @override
  String get backgroundWorkWordAudio => 'Mengunduh audio kata';

  @override
  String get dictionarySearchByRadical => 'Cari berdasarkan radikal';

  @override
  String get radicalPickerHint => 'Ketuk bagian yang terlihat pada kanji';

  @override
  String radicalPickerMatches({required int count}) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString kanji cocok',
      one: '$countString kanji cocok',
    );
    return '$_temp0';
  }

  @override
  String get aboutRadkfileLabel => 'Pencarian radikal (RADKFILE/KRADFILE): ';

  @override
  String get dictionarySearchByHandwriting => 'Gambar kanji';

  @override
  String get handwritingHint =>
      'Tulis satu kanji, sebisa mungkin sesuai urutan goresan';

  @override
  String get handwritingUndoStroke => 'Urungkan goresan';

  @override
  String handwritingMobileDataBody({required String size}) {
    return 'Model tulisan tangan sekitar $size. Anda menggunakan data seluler atau hotspot, jadi mengunduhnya mungkin memakai kuota data Anda.';
  }

  @override
  String get downloadsHandwritingTitle => 'Pengenalan Tulisan Tangan';

  @override
  String downloadsHandwritingDescription({required String size}) {
    return 'Gambar kanji untuk mencarinya. Model ML Kit dari Google, sekitar $size';
  }

  @override
  String get downloadsHandwritingDownloaded =>
      'Gambar kanji di pencarian kamus dan penelusuran';

  @override
  String get downloadsDeleteHandwritingTooltip => 'Hapus model tulisan tangan';

  @override
  String get downloadsDeleteHandwritingTitle => 'Hapus Model Tulisan Tangan';

  @override
  String get downloadsDeleteHandwritingBody =>
      'Hapus model pengenalan tulisan tangan? Anda dapat mengunduhnya lagi nanti.';

  @override
  String get downloadsHandwritingAttributionPrefix =>
      'Pengenalan tulisan tangan oleh ';
}
