// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database_provider.dart';

// ignore_for_file: type=lint
class $BooksTable extends Books with TableInfo<$BooksTable, Book> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookTypeMeta = const VerificationMeta(
    'bookType',
  );
  @override
  late final GeneratedColumn<String> bookType = GeneratedColumn<String>(
    'book_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('epub'),
  );
  static const VerificationMeta _coverImagePathMeta = const VerificationMeta(
    'coverImagePath',
  );
  @override
  late final GeneratedColumn<String> coverImagePath = GeneratedColumn<String>(
    'cover_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalPagesMeta = const VerificationMeta(
    'totalPages',
  );
  @override
  late final GeneratedColumn<int> totalPages = GeneratedColumn<int>(
    'total_pages',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastReadCfiMeta = const VerificationMeta(
    'lastReadCfi',
  );
  @override
  late final GeneratedColumn<String> lastReadCfi = GeneratedColumn<String>(
    'last_read_cfi',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readProgressMeta = const VerificationMeta(
    'readProgress',
  );
  @override
  late final GeneratedColumn<double> readProgress = GeneratedColumn<double>(
    'read_progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _dateAddedMeta = const VerificationMeta(
    'dateAdded',
  );
  @override
  late final GeneratedColumn<DateTime> dateAdded = GeneratedColumn<DateTime>(
    'date_added',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _lastReadAtMeta = const VerificationMeta(
    'lastReadAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReadAt = GeneratedColumn<DateTime>(
    'last_read_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageProgressionDirectionMeta =
      const VerificationMeta('pageProgressionDirection');
  @override
  late final GeneratedColumn<String> pageProgressionDirection =
      GeneratedColumn<String>(
        'page_progression_direction',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _primaryWritingModeMeta =
      const VerificationMeta('primaryWritingMode');
  @override
  late final GeneratedColumn<String> primaryWritingMode =
      GeneratedColumn<String>(
        'primary_writing_mode',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _hasVerticalCssMeta = const VerificationMeta(
    'hasVerticalCss',
  );
  @override
  late final GeneratedColumn<bool> hasVerticalCss = GeneratedColumn<bool>(
    'has_vertical_css',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_vertical_css" IN (0, 1))',
    ),
  );
  static const VerificationMeta _overrideVerticalTextMeta =
      const VerificationMeta('overrideVerticalText');
  @override
  late final GeneratedColumn<bool> overrideVerticalText = GeneratedColumn<bool>(
    'override_vertical_text',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("override_vertical_text" IN (0, 1))',
    ),
  );
  static const VerificationMeta _overrideReadingDirectionMeta =
      const VerificationMeta('overrideReadingDirection');
  @override
  late final GeneratedColumn<String> overrideReadingDirection =
      GeneratedColumn<String>(
        'override_reading_direction',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _furiganaModeMeta = const VerificationMeta(
    'furiganaMode',
  );
  @override
  late final GeneratedColumn<String> furiganaMode = GeneratedColumn<String>(
    'furigana_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverConnectionIdMeta =
      const VerificationMeta('serverConnectionId');
  @override
  late final GeneratedColumn<int> serverConnectionId = GeneratedColumn<int>(
    'server_connection_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remoteIdsMeta = const VerificationMeta(
    'remoteIds',
  );
  @override
  late final GeneratedColumn<String> remoteIds = GeneratedColumn<String>(
    'remote_ids',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReadHrefMeta = const VerificationMeta(
    'lastReadHref',
  );
  @override
  late final GeneratedColumn<String> lastReadHref = GeneratedColumn<String>(
    'last_read_href',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReadProgressionMeta =
      const VerificationMeta('lastReadProgression');
  @override
  late final GeneratedColumn<double> lastReadProgression =
      GeneratedColumn<double>(
        'last_read_progression',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceFingerprintMeta = const VerificationMeta(
    'sourceFingerprint',
  );
  @override
  late final GeneratedColumn<String> sourceFingerprint =
      GeneratedColumn<String>(
        'source_fingerprint',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _mangaSpreadShiftMeta = const VerificationMeta(
    'mangaSpreadShift',
  );
  @override
  late final GeneratedColumn<bool> mangaSpreadShift = GeneratedColumn<bool>(
    'manga_spread_shift',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("manga_spread_shift" IN (0, 1))',
    ),
  );
  static const VerificationMeta _mangaViewModeMeta = const VerificationMeta(
    'mangaViewMode',
  );
  @override
  late final GeneratedColumn<String> mangaViewMode = GeneratedColumn<String>(
    'manga_view_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    filePath,
    bookType,
    coverImagePath,
    totalPages,
    lastReadCfi,
    readProgress,
    dateAdded,
    lastReadAt,
    language,
    pageProgressionDirection,
    primaryWritingMode,
    hasVerticalCss,
    overrideVerticalText,
    overrideReadingDirection,
    furiganaMode,
    serverConnectionId,
    remoteIds,
    lastSyncedAt,
    lastReadHref,
    lastReadProgression,
    sourceId,
    sourceFingerprint,
    mangaSpreadShift,
    mangaViewMode,
    isFavorite,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'books';
  @override
  VerificationContext validateIntegrity(
    Insertable<Book> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('book_type')) {
      context.handle(
        _bookTypeMeta,
        bookType.isAcceptableOrUnknown(data['book_type']!, _bookTypeMeta),
      );
    }
    if (data.containsKey('cover_image_path')) {
      context.handle(
        _coverImagePathMeta,
        coverImagePath.isAcceptableOrUnknown(
          data['cover_image_path']!,
          _coverImagePathMeta,
        ),
      );
    }
    if (data.containsKey('total_pages')) {
      context.handle(
        _totalPagesMeta,
        totalPages.isAcceptableOrUnknown(data['total_pages']!, _totalPagesMeta),
      );
    }
    if (data.containsKey('last_read_cfi')) {
      context.handle(
        _lastReadCfiMeta,
        lastReadCfi.isAcceptableOrUnknown(
          data['last_read_cfi']!,
          _lastReadCfiMeta,
        ),
      );
    }
    if (data.containsKey('read_progress')) {
      context.handle(
        _readProgressMeta,
        readProgress.isAcceptableOrUnknown(
          data['read_progress']!,
          _readProgressMeta,
        ),
      );
    }
    if (data.containsKey('date_added')) {
      context.handle(
        _dateAddedMeta,
        dateAdded.isAcceptableOrUnknown(data['date_added']!, _dateAddedMeta),
      );
    }
    if (data.containsKey('last_read_at')) {
      context.handle(
        _lastReadAtMeta,
        lastReadAt.isAcceptableOrUnknown(
          data['last_read_at']!,
          _lastReadAtMeta,
        ),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('page_progression_direction')) {
      context.handle(
        _pageProgressionDirectionMeta,
        pageProgressionDirection.isAcceptableOrUnknown(
          data['page_progression_direction']!,
          _pageProgressionDirectionMeta,
        ),
      );
    }
    if (data.containsKey('primary_writing_mode')) {
      context.handle(
        _primaryWritingModeMeta,
        primaryWritingMode.isAcceptableOrUnknown(
          data['primary_writing_mode']!,
          _primaryWritingModeMeta,
        ),
      );
    }
    if (data.containsKey('has_vertical_css')) {
      context.handle(
        _hasVerticalCssMeta,
        hasVerticalCss.isAcceptableOrUnknown(
          data['has_vertical_css']!,
          _hasVerticalCssMeta,
        ),
      );
    }
    if (data.containsKey('override_vertical_text')) {
      context.handle(
        _overrideVerticalTextMeta,
        overrideVerticalText.isAcceptableOrUnknown(
          data['override_vertical_text']!,
          _overrideVerticalTextMeta,
        ),
      );
    }
    if (data.containsKey('override_reading_direction')) {
      context.handle(
        _overrideReadingDirectionMeta,
        overrideReadingDirection.isAcceptableOrUnknown(
          data['override_reading_direction']!,
          _overrideReadingDirectionMeta,
        ),
      );
    }
    if (data.containsKey('furigana_mode')) {
      context.handle(
        _furiganaModeMeta,
        furiganaMode.isAcceptableOrUnknown(
          data['furigana_mode']!,
          _furiganaModeMeta,
        ),
      );
    }
    if (data.containsKey('server_connection_id')) {
      context.handle(
        _serverConnectionIdMeta,
        serverConnectionId.isAcceptableOrUnknown(
          data['server_connection_id']!,
          _serverConnectionIdMeta,
        ),
      );
    }
    if (data.containsKey('remote_ids')) {
      context.handle(
        _remoteIdsMeta,
        remoteIds.isAcceptableOrUnknown(data['remote_ids']!, _remoteIdsMeta),
      );
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_read_href')) {
      context.handle(
        _lastReadHrefMeta,
        lastReadHref.isAcceptableOrUnknown(
          data['last_read_href']!,
          _lastReadHrefMeta,
        ),
      );
    }
    if (data.containsKey('last_read_progression')) {
      context.handle(
        _lastReadProgressionMeta,
        lastReadProgression.isAcceptableOrUnknown(
          data['last_read_progression']!,
          _lastReadProgressionMeta,
        ),
      );
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('source_fingerprint')) {
      context.handle(
        _sourceFingerprintMeta,
        sourceFingerprint.isAcceptableOrUnknown(
          data['source_fingerprint']!,
          _sourceFingerprintMeta,
        ),
      );
    }
    if (data.containsKey('manga_spread_shift')) {
      context.handle(
        _mangaSpreadShiftMeta,
        mangaSpreadShift.isAcceptableOrUnknown(
          data['manga_spread_shift']!,
          _mangaSpreadShiftMeta,
        ),
      );
    }
    if (data.containsKey('manga_view_mode')) {
      context.handle(
        _mangaViewModeMeta,
        mangaViewMode.isAcceptableOrUnknown(
          data['manga_view_mode']!,
          _mangaViewModeMeta,
        ),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Book map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Book(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      bookType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_type'],
      )!,
      coverImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_image_path'],
      ),
      totalPages: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_pages'],
      )!,
      lastReadCfi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_read_cfi'],
      ),
      readProgress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}read_progress'],
      )!,
      dateAdded: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_added'],
      )!,
      lastReadAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_read_at'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      ),
      pageProgressionDirection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}page_progression_direction'],
      ),
      primaryWritingMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_writing_mode'],
      ),
      hasVerticalCss: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_vertical_css'],
      ),
      overrideVerticalText: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}override_vertical_text'],
      ),
      overrideReadingDirection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}override_reading_direction'],
      ),
      furiganaMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}furigana_mode'],
      ),
      serverConnectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_connection_id'],
      ),
      remoteIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_ids'],
      ),
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      ),
      lastReadHref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_read_href'],
      ),
      lastReadProgression: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}last_read_progression'],
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      ),
      sourceFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_fingerprint'],
      ),
      mangaSpreadShift: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}manga_spread_shift'],
      ),
      mangaViewMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manga_view_mode'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
    );
  }

  @override
  $BooksTable createAlias(String alias) {
    return $BooksTable(attachedDatabase, alias);
  }
}

class Book extends DataClass implements Insertable<Book> {
  final int id;
  final String title;
  final String filePath;

  /// Book format: 'epub' or 'manga'. Defaults to 'epub' for backward compat.
  final String bookType;
  final String? coverImagePath;
  final int totalPages;
  final String? lastReadCfi;
  final double readProgress;
  final DateTime dateAdded;
  final DateTime? lastReadAt;
  final String? language;
  final String? pageProgressionDirection;

  /// The `primary-writing-mode` from OPF metadata (e.g. `vertical-rl`,
  /// `horizontal-tb`). Used to determine whether content is vertical text.
  final String? primaryWritingMode;

  /// Whether the EPUB's stylesheets/content declare a vertical
  /// `writing-mode` (sniffed at import). Fallback vertical-text signal when
  /// [primaryWritingMode] is absent. `null` means the book was imported
  /// before sniffing existed — the legacy language/ppd heuristic applies.
  final bool? hasVerticalCss;

  /// User's per-book override for vertical text display.
  /// `null` means "use the book's default" (based on language/ppd).
  final bool? overrideVerticalText;

  /// User's per-book override for reading direction ('ltr' or 'rtl').
  /// `null` means "use the book's default" (based on language/ppd).
  final String? overrideReadingDirection;

  /// Unused since 1.84.0, when furigana became one setting for every book
  /// (`ReaderSettings.furiganaMode`). Columns are never dropped.
  final String? furiganaMode;

  /// ServerConnections row this book is linked to for sync; null for purely
  /// local books. FK enforcement is off app-wide — cleanup is manual in the
  /// repositories.
  final int? serverConnectionId;

  /// Per-server remote id bundle as raw JSON (Komga: {bookId, seriesId};
  /// Kavita: {chapterId, volumeId, seriesId, libraryId}). Parse on read.
  final String? remoteIds;

  /// Last time progress was successfully synced with the linked server.
  final DateTime? lastSyncedAt;

  /// EPUB locator extras beside [lastReadCfi]: current spine item href and
  /// progression within it (0..1), for server progress APIs that speak
  /// href+progression rather than CFI.
  final String? lastReadHref;
  final double? lastReadProgression;

  /// Where a free book was downloaded from: `aozora:<work id>` or
  /// `tadoku:<book id>`; null for every other book. Free books find their
  /// library copy by it, never by title: hundreds of Aozora works share one.
  final String? sourceId;

  /// The `fileFingerprint` of the file the book was imported from. The same
  /// file opened in Mekuru again opens this book. Null for a book from a
  /// folder, and for one imported before schema 30.
  final String? sourceFingerprint;

  /// Manga: Spread view pairs pages one page later ("Shift pairs by one
  /// page"), for books whose pages pair up wrongly. Null is off.
  final bool? mangaSpreadShift;

  /// Manga: the view mode picked for this book (stored as the enum's
  /// `MangaViewModeStorage.storageValue`). Null follows the setting for all
  /// manga (`ReaderSettings.mangaViewMode`).
  final String? mangaViewMode;

  /// Favorites come first on the library page, ahead of the selected sort.
  /// Not shown or offered inside a folder, which has its own manual order.
  final bool isFavorite;
  const Book({
    required this.id,
    required this.title,
    required this.filePath,
    required this.bookType,
    this.coverImagePath,
    required this.totalPages,
    this.lastReadCfi,
    required this.readProgress,
    required this.dateAdded,
    this.lastReadAt,
    this.language,
    this.pageProgressionDirection,
    this.primaryWritingMode,
    this.hasVerticalCss,
    this.overrideVerticalText,
    this.overrideReadingDirection,
    this.furiganaMode,
    this.serverConnectionId,
    this.remoteIds,
    this.lastSyncedAt,
    this.lastReadHref,
    this.lastReadProgression,
    this.sourceId,
    this.sourceFingerprint,
    this.mangaSpreadShift,
    this.mangaViewMode,
    required this.isFavorite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['file_path'] = Variable<String>(filePath);
    map['book_type'] = Variable<String>(bookType);
    if (!nullToAbsent || coverImagePath != null) {
      map['cover_image_path'] = Variable<String>(coverImagePath);
    }
    map['total_pages'] = Variable<int>(totalPages);
    if (!nullToAbsent || lastReadCfi != null) {
      map['last_read_cfi'] = Variable<String>(lastReadCfi);
    }
    map['read_progress'] = Variable<double>(readProgress);
    map['date_added'] = Variable<DateTime>(dateAdded);
    if (!nullToAbsent || lastReadAt != null) {
      map['last_read_at'] = Variable<DateTime>(lastReadAt);
    }
    if (!nullToAbsent || language != null) {
      map['language'] = Variable<String>(language);
    }
    if (!nullToAbsent || pageProgressionDirection != null) {
      map['page_progression_direction'] = Variable<String>(
        pageProgressionDirection,
      );
    }
    if (!nullToAbsent || primaryWritingMode != null) {
      map['primary_writing_mode'] = Variable<String>(primaryWritingMode);
    }
    if (!nullToAbsent || hasVerticalCss != null) {
      map['has_vertical_css'] = Variable<bool>(hasVerticalCss);
    }
    if (!nullToAbsent || overrideVerticalText != null) {
      map['override_vertical_text'] = Variable<bool>(overrideVerticalText);
    }
    if (!nullToAbsent || overrideReadingDirection != null) {
      map['override_reading_direction'] = Variable<String>(
        overrideReadingDirection,
      );
    }
    if (!nullToAbsent || furiganaMode != null) {
      map['furigana_mode'] = Variable<String>(furiganaMode);
    }
    if (!nullToAbsent || serverConnectionId != null) {
      map['server_connection_id'] = Variable<int>(serverConnectionId);
    }
    if (!nullToAbsent || remoteIds != null) {
      map['remote_ids'] = Variable<String>(remoteIds);
    }
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    if (!nullToAbsent || lastReadHref != null) {
      map['last_read_href'] = Variable<String>(lastReadHref);
    }
    if (!nullToAbsent || lastReadProgression != null) {
      map['last_read_progression'] = Variable<double>(lastReadProgression);
    }
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    if (!nullToAbsent || sourceFingerprint != null) {
      map['source_fingerprint'] = Variable<String>(sourceFingerprint);
    }
    if (!nullToAbsent || mangaSpreadShift != null) {
      map['manga_spread_shift'] = Variable<bool>(mangaSpreadShift);
    }
    if (!nullToAbsent || mangaViewMode != null) {
      map['manga_view_mode'] = Variable<String>(mangaViewMode);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    return map;
  }

  BooksCompanion toCompanion(bool nullToAbsent) {
    return BooksCompanion(
      id: Value(id),
      title: Value(title),
      filePath: Value(filePath),
      bookType: Value(bookType),
      coverImagePath: coverImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(coverImagePath),
      totalPages: Value(totalPages),
      lastReadCfi: lastReadCfi == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadCfi),
      readProgress: Value(readProgress),
      dateAdded: Value(dateAdded),
      lastReadAt: lastReadAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadAt),
      language: language == null && nullToAbsent
          ? const Value.absent()
          : Value(language),
      pageProgressionDirection: pageProgressionDirection == null && nullToAbsent
          ? const Value.absent()
          : Value(pageProgressionDirection),
      primaryWritingMode: primaryWritingMode == null && nullToAbsent
          ? const Value.absent()
          : Value(primaryWritingMode),
      hasVerticalCss: hasVerticalCss == null && nullToAbsent
          ? const Value.absent()
          : Value(hasVerticalCss),
      overrideVerticalText: overrideVerticalText == null && nullToAbsent
          ? const Value.absent()
          : Value(overrideVerticalText),
      overrideReadingDirection: overrideReadingDirection == null && nullToAbsent
          ? const Value.absent()
          : Value(overrideReadingDirection),
      furiganaMode: furiganaMode == null && nullToAbsent
          ? const Value.absent()
          : Value(furiganaMode),
      serverConnectionId: serverConnectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverConnectionId),
      remoteIds: remoteIds == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteIds),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      lastReadHref: lastReadHref == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadHref),
      lastReadProgression: lastReadProgression == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadProgression),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      sourceFingerprint: sourceFingerprint == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceFingerprint),
      mangaSpreadShift: mangaSpreadShift == null && nullToAbsent
          ? const Value.absent()
          : Value(mangaSpreadShift),
      mangaViewMode: mangaViewMode == null && nullToAbsent
          ? const Value.absent()
          : Value(mangaViewMode),
      isFavorite: Value(isFavorite),
    );
  }

  factory Book.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Book(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      filePath: serializer.fromJson<String>(json['filePath']),
      bookType: serializer.fromJson<String>(json['bookType']),
      coverImagePath: serializer.fromJson<String?>(json['coverImagePath']),
      totalPages: serializer.fromJson<int>(json['totalPages']),
      lastReadCfi: serializer.fromJson<String?>(json['lastReadCfi']),
      readProgress: serializer.fromJson<double>(json['readProgress']),
      dateAdded: serializer.fromJson<DateTime>(json['dateAdded']),
      lastReadAt: serializer.fromJson<DateTime?>(json['lastReadAt']),
      language: serializer.fromJson<String?>(json['language']),
      pageProgressionDirection: serializer.fromJson<String?>(
        json['pageProgressionDirection'],
      ),
      primaryWritingMode: serializer.fromJson<String?>(
        json['primaryWritingMode'],
      ),
      hasVerticalCss: serializer.fromJson<bool?>(json['hasVerticalCss']),
      overrideVerticalText: serializer.fromJson<bool?>(
        json['overrideVerticalText'],
      ),
      overrideReadingDirection: serializer.fromJson<String?>(
        json['overrideReadingDirection'],
      ),
      furiganaMode: serializer.fromJson<String?>(json['furiganaMode']),
      serverConnectionId: serializer.fromJson<int?>(json['serverConnectionId']),
      remoteIds: serializer.fromJson<String?>(json['remoteIds']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      lastReadHref: serializer.fromJson<String?>(json['lastReadHref']),
      lastReadProgression: serializer.fromJson<double?>(
        json['lastReadProgression'],
      ),
      sourceId: serializer.fromJson<String?>(json['sourceId']),
      sourceFingerprint: serializer.fromJson<String?>(
        json['sourceFingerprint'],
      ),
      mangaSpreadShift: serializer.fromJson<bool?>(json['mangaSpreadShift']),
      mangaViewMode: serializer.fromJson<String?>(json['mangaViewMode']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'filePath': serializer.toJson<String>(filePath),
      'bookType': serializer.toJson<String>(bookType),
      'coverImagePath': serializer.toJson<String?>(coverImagePath),
      'totalPages': serializer.toJson<int>(totalPages),
      'lastReadCfi': serializer.toJson<String?>(lastReadCfi),
      'readProgress': serializer.toJson<double>(readProgress),
      'dateAdded': serializer.toJson<DateTime>(dateAdded),
      'lastReadAt': serializer.toJson<DateTime?>(lastReadAt),
      'language': serializer.toJson<String?>(language),
      'pageProgressionDirection': serializer.toJson<String?>(
        pageProgressionDirection,
      ),
      'primaryWritingMode': serializer.toJson<String?>(primaryWritingMode),
      'hasVerticalCss': serializer.toJson<bool?>(hasVerticalCss),
      'overrideVerticalText': serializer.toJson<bool?>(overrideVerticalText),
      'overrideReadingDirection': serializer.toJson<String?>(
        overrideReadingDirection,
      ),
      'furiganaMode': serializer.toJson<String?>(furiganaMode),
      'serverConnectionId': serializer.toJson<int?>(serverConnectionId),
      'remoteIds': serializer.toJson<String?>(remoteIds),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'lastReadHref': serializer.toJson<String?>(lastReadHref),
      'lastReadProgression': serializer.toJson<double?>(lastReadProgression),
      'sourceId': serializer.toJson<String?>(sourceId),
      'sourceFingerprint': serializer.toJson<String?>(sourceFingerprint),
      'mangaSpreadShift': serializer.toJson<bool?>(mangaSpreadShift),
      'mangaViewMode': serializer.toJson<String?>(mangaViewMode),
      'isFavorite': serializer.toJson<bool>(isFavorite),
    };
  }

  Book copyWith({
    int? id,
    String? title,
    String? filePath,
    String? bookType,
    Value<String?> coverImagePath = const Value.absent(),
    int? totalPages,
    Value<String?> lastReadCfi = const Value.absent(),
    double? readProgress,
    DateTime? dateAdded,
    Value<DateTime?> lastReadAt = const Value.absent(),
    Value<String?> language = const Value.absent(),
    Value<String?> pageProgressionDirection = const Value.absent(),
    Value<String?> primaryWritingMode = const Value.absent(),
    Value<bool?> hasVerticalCss = const Value.absent(),
    Value<bool?> overrideVerticalText = const Value.absent(),
    Value<String?> overrideReadingDirection = const Value.absent(),
    Value<String?> furiganaMode = const Value.absent(),
    Value<int?> serverConnectionId = const Value.absent(),
    Value<String?> remoteIds = const Value.absent(),
    Value<DateTime?> lastSyncedAt = const Value.absent(),
    Value<String?> lastReadHref = const Value.absent(),
    Value<double?> lastReadProgression = const Value.absent(),
    Value<String?> sourceId = const Value.absent(),
    Value<String?> sourceFingerprint = const Value.absent(),
    Value<bool?> mangaSpreadShift = const Value.absent(),
    Value<String?> mangaViewMode = const Value.absent(),
    bool? isFavorite,
  }) => Book(
    id: id ?? this.id,
    title: title ?? this.title,
    filePath: filePath ?? this.filePath,
    bookType: bookType ?? this.bookType,
    coverImagePath: coverImagePath.present
        ? coverImagePath.value
        : this.coverImagePath,
    totalPages: totalPages ?? this.totalPages,
    lastReadCfi: lastReadCfi.present ? lastReadCfi.value : this.lastReadCfi,
    readProgress: readProgress ?? this.readProgress,
    dateAdded: dateAdded ?? this.dateAdded,
    lastReadAt: lastReadAt.present ? lastReadAt.value : this.lastReadAt,
    language: language.present ? language.value : this.language,
    pageProgressionDirection: pageProgressionDirection.present
        ? pageProgressionDirection.value
        : this.pageProgressionDirection,
    primaryWritingMode: primaryWritingMode.present
        ? primaryWritingMode.value
        : this.primaryWritingMode,
    hasVerticalCss: hasVerticalCss.present
        ? hasVerticalCss.value
        : this.hasVerticalCss,
    overrideVerticalText: overrideVerticalText.present
        ? overrideVerticalText.value
        : this.overrideVerticalText,
    overrideReadingDirection: overrideReadingDirection.present
        ? overrideReadingDirection.value
        : this.overrideReadingDirection,
    furiganaMode: furiganaMode.present ? furiganaMode.value : this.furiganaMode,
    serverConnectionId: serverConnectionId.present
        ? serverConnectionId.value
        : this.serverConnectionId,
    remoteIds: remoteIds.present ? remoteIds.value : this.remoteIds,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
    lastReadHref: lastReadHref.present ? lastReadHref.value : this.lastReadHref,
    lastReadProgression: lastReadProgression.present
        ? lastReadProgression.value
        : this.lastReadProgression,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    sourceFingerprint: sourceFingerprint.present
        ? sourceFingerprint.value
        : this.sourceFingerprint,
    mangaSpreadShift: mangaSpreadShift.present
        ? mangaSpreadShift.value
        : this.mangaSpreadShift,
    mangaViewMode: mangaViewMode.present
        ? mangaViewMode.value
        : this.mangaViewMode,
    isFavorite: isFavorite ?? this.isFavorite,
  );
  Book copyWithCompanion(BooksCompanion data) {
    return Book(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      bookType: data.bookType.present ? data.bookType.value : this.bookType,
      coverImagePath: data.coverImagePath.present
          ? data.coverImagePath.value
          : this.coverImagePath,
      totalPages: data.totalPages.present
          ? data.totalPages.value
          : this.totalPages,
      lastReadCfi: data.lastReadCfi.present
          ? data.lastReadCfi.value
          : this.lastReadCfi,
      readProgress: data.readProgress.present
          ? data.readProgress.value
          : this.readProgress,
      dateAdded: data.dateAdded.present ? data.dateAdded.value : this.dateAdded,
      lastReadAt: data.lastReadAt.present
          ? data.lastReadAt.value
          : this.lastReadAt,
      language: data.language.present ? data.language.value : this.language,
      pageProgressionDirection: data.pageProgressionDirection.present
          ? data.pageProgressionDirection.value
          : this.pageProgressionDirection,
      primaryWritingMode: data.primaryWritingMode.present
          ? data.primaryWritingMode.value
          : this.primaryWritingMode,
      hasVerticalCss: data.hasVerticalCss.present
          ? data.hasVerticalCss.value
          : this.hasVerticalCss,
      overrideVerticalText: data.overrideVerticalText.present
          ? data.overrideVerticalText.value
          : this.overrideVerticalText,
      overrideReadingDirection: data.overrideReadingDirection.present
          ? data.overrideReadingDirection.value
          : this.overrideReadingDirection,
      furiganaMode: data.furiganaMode.present
          ? data.furiganaMode.value
          : this.furiganaMode,
      serverConnectionId: data.serverConnectionId.present
          ? data.serverConnectionId.value
          : this.serverConnectionId,
      remoteIds: data.remoteIds.present ? data.remoteIds.value : this.remoteIds,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      lastReadHref: data.lastReadHref.present
          ? data.lastReadHref.value
          : this.lastReadHref,
      lastReadProgression: data.lastReadProgression.present
          ? data.lastReadProgression.value
          : this.lastReadProgression,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      sourceFingerprint: data.sourceFingerprint.present
          ? data.sourceFingerprint.value
          : this.sourceFingerprint,
      mangaSpreadShift: data.mangaSpreadShift.present
          ? data.mangaSpreadShift.value
          : this.mangaSpreadShift,
      mangaViewMode: data.mangaViewMode.present
          ? data.mangaViewMode.value
          : this.mangaViewMode,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Book(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('filePath: $filePath, ')
          ..write('bookType: $bookType, ')
          ..write('coverImagePath: $coverImagePath, ')
          ..write('totalPages: $totalPages, ')
          ..write('lastReadCfi: $lastReadCfi, ')
          ..write('readProgress: $readProgress, ')
          ..write('dateAdded: $dateAdded, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('language: $language, ')
          ..write('pageProgressionDirection: $pageProgressionDirection, ')
          ..write('primaryWritingMode: $primaryWritingMode, ')
          ..write('hasVerticalCss: $hasVerticalCss, ')
          ..write('overrideVerticalText: $overrideVerticalText, ')
          ..write('overrideReadingDirection: $overrideReadingDirection, ')
          ..write('furiganaMode: $furiganaMode, ')
          ..write('serverConnectionId: $serverConnectionId, ')
          ..write('remoteIds: $remoteIds, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('lastReadHref: $lastReadHref, ')
          ..write('lastReadProgression: $lastReadProgression, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceFingerprint: $sourceFingerprint, ')
          ..write('mangaSpreadShift: $mangaSpreadShift, ')
          ..write('mangaViewMode: $mangaViewMode, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    filePath,
    bookType,
    coverImagePath,
    totalPages,
    lastReadCfi,
    readProgress,
    dateAdded,
    lastReadAt,
    language,
    pageProgressionDirection,
    primaryWritingMode,
    hasVerticalCss,
    overrideVerticalText,
    overrideReadingDirection,
    furiganaMode,
    serverConnectionId,
    remoteIds,
    lastSyncedAt,
    lastReadHref,
    lastReadProgression,
    sourceId,
    sourceFingerprint,
    mangaSpreadShift,
    mangaViewMode,
    isFavorite,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Book &&
          other.id == this.id &&
          other.title == this.title &&
          other.filePath == this.filePath &&
          other.bookType == this.bookType &&
          other.coverImagePath == this.coverImagePath &&
          other.totalPages == this.totalPages &&
          other.lastReadCfi == this.lastReadCfi &&
          other.readProgress == this.readProgress &&
          other.dateAdded == this.dateAdded &&
          other.lastReadAt == this.lastReadAt &&
          other.language == this.language &&
          other.pageProgressionDirection == this.pageProgressionDirection &&
          other.primaryWritingMode == this.primaryWritingMode &&
          other.hasVerticalCss == this.hasVerticalCss &&
          other.overrideVerticalText == this.overrideVerticalText &&
          other.overrideReadingDirection == this.overrideReadingDirection &&
          other.furiganaMode == this.furiganaMode &&
          other.serverConnectionId == this.serverConnectionId &&
          other.remoteIds == this.remoteIds &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.lastReadHref == this.lastReadHref &&
          other.lastReadProgression == this.lastReadProgression &&
          other.sourceId == this.sourceId &&
          other.sourceFingerprint == this.sourceFingerprint &&
          other.mangaSpreadShift == this.mangaSpreadShift &&
          other.mangaViewMode == this.mangaViewMode &&
          other.isFavorite == this.isFavorite);
}

class BooksCompanion extends UpdateCompanion<Book> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> filePath;
  final Value<String> bookType;
  final Value<String?> coverImagePath;
  final Value<int> totalPages;
  final Value<String?> lastReadCfi;
  final Value<double> readProgress;
  final Value<DateTime> dateAdded;
  final Value<DateTime?> lastReadAt;
  final Value<String?> language;
  final Value<String?> pageProgressionDirection;
  final Value<String?> primaryWritingMode;
  final Value<bool?> hasVerticalCss;
  final Value<bool?> overrideVerticalText;
  final Value<String?> overrideReadingDirection;
  final Value<String?> furiganaMode;
  final Value<int?> serverConnectionId;
  final Value<String?> remoteIds;
  final Value<DateTime?> lastSyncedAt;
  final Value<String?> lastReadHref;
  final Value<double?> lastReadProgression;
  final Value<String?> sourceId;
  final Value<String?> sourceFingerprint;
  final Value<bool?> mangaSpreadShift;
  final Value<String?> mangaViewMode;
  final Value<bool> isFavorite;
  const BooksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.filePath = const Value.absent(),
    this.bookType = const Value.absent(),
    this.coverImagePath = const Value.absent(),
    this.totalPages = const Value.absent(),
    this.lastReadCfi = const Value.absent(),
    this.readProgress = const Value.absent(),
    this.dateAdded = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    this.language = const Value.absent(),
    this.pageProgressionDirection = const Value.absent(),
    this.primaryWritingMode = const Value.absent(),
    this.hasVerticalCss = const Value.absent(),
    this.overrideVerticalText = const Value.absent(),
    this.overrideReadingDirection = const Value.absent(),
    this.furiganaMode = const Value.absent(),
    this.serverConnectionId = const Value.absent(),
    this.remoteIds = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.lastReadHref = const Value.absent(),
    this.lastReadProgression = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sourceFingerprint = const Value.absent(),
    this.mangaSpreadShift = const Value.absent(),
    this.mangaViewMode = const Value.absent(),
    this.isFavorite = const Value.absent(),
  });
  BooksCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String filePath,
    this.bookType = const Value.absent(),
    this.coverImagePath = const Value.absent(),
    this.totalPages = const Value.absent(),
    this.lastReadCfi = const Value.absent(),
    this.readProgress = const Value.absent(),
    this.dateAdded = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    this.language = const Value.absent(),
    this.pageProgressionDirection = const Value.absent(),
    this.primaryWritingMode = const Value.absent(),
    this.hasVerticalCss = const Value.absent(),
    this.overrideVerticalText = const Value.absent(),
    this.overrideReadingDirection = const Value.absent(),
    this.furiganaMode = const Value.absent(),
    this.serverConnectionId = const Value.absent(),
    this.remoteIds = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.lastReadHref = const Value.absent(),
    this.lastReadProgression = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sourceFingerprint = const Value.absent(),
    this.mangaSpreadShift = const Value.absent(),
    this.mangaViewMode = const Value.absent(),
    this.isFavorite = const Value.absent(),
  }) : title = Value(title),
       filePath = Value(filePath);
  static Insertable<Book> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? filePath,
    Expression<String>? bookType,
    Expression<String>? coverImagePath,
    Expression<int>? totalPages,
    Expression<String>? lastReadCfi,
    Expression<double>? readProgress,
    Expression<DateTime>? dateAdded,
    Expression<DateTime>? lastReadAt,
    Expression<String>? language,
    Expression<String>? pageProgressionDirection,
    Expression<String>? primaryWritingMode,
    Expression<bool>? hasVerticalCss,
    Expression<bool>? overrideVerticalText,
    Expression<String>? overrideReadingDirection,
    Expression<String>? furiganaMode,
    Expression<int>? serverConnectionId,
    Expression<String>? remoteIds,
    Expression<DateTime>? lastSyncedAt,
    Expression<String>? lastReadHref,
    Expression<double>? lastReadProgression,
    Expression<String>? sourceId,
    Expression<String>? sourceFingerprint,
    Expression<bool>? mangaSpreadShift,
    Expression<String>? mangaViewMode,
    Expression<bool>? isFavorite,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (filePath != null) 'file_path': filePath,
      if (bookType != null) 'book_type': bookType,
      if (coverImagePath != null) 'cover_image_path': coverImagePath,
      if (totalPages != null) 'total_pages': totalPages,
      if (lastReadCfi != null) 'last_read_cfi': lastReadCfi,
      if (readProgress != null) 'read_progress': readProgress,
      if (dateAdded != null) 'date_added': dateAdded,
      if (lastReadAt != null) 'last_read_at': lastReadAt,
      if (language != null) 'language': language,
      if (pageProgressionDirection != null)
        'page_progression_direction': pageProgressionDirection,
      if (primaryWritingMode != null)
        'primary_writing_mode': primaryWritingMode,
      if (hasVerticalCss != null) 'has_vertical_css': hasVerticalCss,
      if (overrideVerticalText != null)
        'override_vertical_text': overrideVerticalText,
      if (overrideReadingDirection != null)
        'override_reading_direction': overrideReadingDirection,
      if (furiganaMode != null) 'furigana_mode': furiganaMode,
      if (serverConnectionId != null)
        'server_connection_id': serverConnectionId,
      if (remoteIds != null) 'remote_ids': remoteIds,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (lastReadHref != null) 'last_read_href': lastReadHref,
      if (lastReadProgression != null)
        'last_read_progression': lastReadProgression,
      if (sourceId != null) 'source_id': sourceId,
      if (sourceFingerprint != null) 'source_fingerprint': sourceFingerprint,
      if (mangaSpreadShift != null) 'manga_spread_shift': mangaSpreadShift,
      if (mangaViewMode != null) 'manga_view_mode': mangaViewMode,
      if (isFavorite != null) 'is_favorite': isFavorite,
    });
  }

  BooksCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? filePath,
    Value<String>? bookType,
    Value<String?>? coverImagePath,
    Value<int>? totalPages,
    Value<String?>? lastReadCfi,
    Value<double>? readProgress,
    Value<DateTime>? dateAdded,
    Value<DateTime?>? lastReadAt,
    Value<String?>? language,
    Value<String?>? pageProgressionDirection,
    Value<String?>? primaryWritingMode,
    Value<bool?>? hasVerticalCss,
    Value<bool?>? overrideVerticalText,
    Value<String?>? overrideReadingDirection,
    Value<String?>? furiganaMode,
    Value<int?>? serverConnectionId,
    Value<String?>? remoteIds,
    Value<DateTime?>? lastSyncedAt,
    Value<String?>? lastReadHref,
    Value<double?>? lastReadProgression,
    Value<String?>? sourceId,
    Value<String?>? sourceFingerprint,
    Value<bool?>? mangaSpreadShift,
    Value<String?>? mangaViewMode,
    Value<bool>? isFavorite,
  }) {
    return BooksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      filePath: filePath ?? this.filePath,
      bookType: bookType ?? this.bookType,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      totalPages: totalPages ?? this.totalPages,
      lastReadCfi: lastReadCfi ?? this.lastReadCfi,
      readProgress: readProgress ?? this.readProgress,
      dateAdded: dateAdded ?? this.dateAdded,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      language: language ?? this.language,
      pageProgressionDirection:
          pageProgressionDirection ?? this.pageProgressionDirection,
      primaryWritingMode: primaryWritingMode ?? this.primaryWritingMode,
      hasVerticalCss: hasVerticalCss ?? this.hasVerticalCss,
      overrideVerticalText: overrideVerticalText ?? this.overrideVerticalText,
      overrideReadingDirection:
          overrideReadingDirection ?? this.overrideReadingDirection,
      furiganaMode: furiganaMode ?? this.furiganaMode,
      serverConnectionId: serverConnectionId ?? this.serverConnectionId,
      remoteIds: remoteIds ?? this.remoteIds,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastReadHref: lastReadHref ?? this.lastReadHref,
      lastReadProgression: lastReadProgression ?? this.lastReadProgression,
      sourceId: sourceId ?? this.sourceId,
      sourceFingerprint: sourceFingerprint ?? this.sourceFingerprint,
      mangaSpreadShift: mangaSpreadShift ?? this.mangaSpreadShift,
      mangaViewMode: mangaViewMode ?? this.mangaViewMode,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (bookType.present) {
      map['book_type'] = Variable<String>(bookType.value);
    }
    if (coverImagePath.present) {
      map['cover_image_path'] = Variable<String>(coverImagePath.value);
    }
    if (totalPages.present) {
      map['total_pages'] = Variable<int>(totalPages.value);
    }
    if (lastReadCfi.present) {
      map['last_read_cfi'] = Variable<String>(lastReadCfi.value);
    }
    if (readProgress.present) {
      map['read_progress'] = Variable<double>(readProgress.value);
    }
    if (dateAdded.present) {
      map['date_added'] = Variable<DateTime>(dateAdded.value);
    }
    if (lastReadAt.present) {
      map['last_read_at'] = Variable<DateTime>(lastReadAt.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (pageProgressionDirection.present) {
      map['page_progression_direction'] = Variable<String>(
        pageProgressionDirection.value,
      );
    }
    if (primaryWritingMode.present) {
      map['primary_writing_mode'] = Variable<String>(primaryWritingMode.value);
    }
    if (hasVerticalCss.present) {
      map['has_vertical_css'] = Variable<bool>(hasVerticalCss.value);
    }
    if (overrideVerticalText.present) {
      map['override_vertical_text'] = Variable<bool>(
        overrideVerticalText.value,
      );
    }
    if (overrideReadingDirection.present) {
      map['override_reading_direction'] = Variable<String>(
        overrideReadingDirection.value,
      );
    }
    if (furiganaMode.present) {
      map['furigana_mode'] = Variable<String>(furiganaMode.value);
    }
    if (serverConnectionId.present) {
      map['server_connection_id'] = Variable<int>(serverConnectionId.value);
    }
    if (remoteIds.present) {
      map['remote_ids'] = Variable<String>(remoteIds.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (lastReadHref.present) {
      map['last_read_href'] = Variable<String>(lastReadHref.value);
    }
    if (lastReadProgression.present) {
      map['last_read_progression'] = Variable<double>(
        lastReadProgression.value,
      );
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (sourceFingerprint.present) {
      map['source_fingerprint'] = Variable<String>(sourceFingerprint.value);
    }
    if (mangaSpreadShift.present) {
      map['manga_spread_shift'] = Variable<bool>(mangaSpreadShift.value);
    }
    if (mangaViewMode.present) {
      map['manga_view_mode'] = Variable<String>(mangaViewMode.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BooksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('filePath: $filePath, ')
          ..write('bookType: $bookType, ')
          ..write('coverImagePath: $coverImagePath, ')
          ..write('totalPages: $totalPages, ')
          ..write('lastReadCfi: $lastReadCfi, ')
          ..write('readProgress: $readProgress, ')
          ..write('dateAdded: $dateAdded, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('language: $language, ')
          ..write('pageProgressionDirection: $pageProgressionDirection, ')
          ..write('primaryWritingMode: $primaryWritingMode, ')
          ..write('hasVerticalCss: $hasVerticalCss, ')
          ..write('overrideVerticalText: $overrideVerticalText, ')
          ..write('overrideReadingDirection: $overrideReadingDirection, ')
          ..write('furiganaMode: $furiganaMode, ')
          ..write('serverConnectionId: $serverConnectionId, ')
          ..write('remoteIds: $remoteIds, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('lastReadHref: $lastReadHref, ')
          ..write('lastReadProgression: $lastReadProgression, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceFingerprint: $sourceFingerprint, ')
          ..write('mangaSpreadShift: $mangaSpreadShift, ')
          ..write('mangaViewMode: $mangaViewMode, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }
}

class $SavedWordsTable extends SavedWords
    with TableInfo<$SavedWordsTable, SavedWord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _expressionMeta = const VerificationMeta(
    'expression',
  );
  @override
  late final GeneratedColumn<String> expression = GeneratedColumn<String>(
    'expression',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _glossariesMeta = const VerificationMeta(
    'glossaries',
  );
  @override
  late final GeneratedColumn<String> glossaries = GeneratedColumn<String>(
    'glossaries',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sentenceContextMeta = const VerificationMeta(
    'sentenceContext',
  );
  @override
  late final GeneratedColumn<String> sentenceContext = GeneratedColumn<String>(
    'sentence_context',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dateAddedMeta = const VerificationMeta(
    'dateAdded',
  );
  @override
  late final GeneratedColumn<DateTime> dateAdded = GeneratedColumn<DateTime>(
    'date_added',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    expression,
    reading,
    glossaries,
    sentenceContext,
    dateAdded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_words';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedWord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('expression')) {
      context.handle(
        _expressionMeta,
        expression.isAcceptableOrUnknown(data['expression']!, _expressionMeta),
      );
    } else if (isInserting) {
      context.missing(_expressionMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    }
    if (data.containsKey('glossaries')) {
      context.handle(
        _glossariesMeta,
        glossaries.isAcceptableOrUnknown(data['glossaries']!, _glossariesMeta),
      );
    } else if (isInserting) {
      context.missing(_glossariesMeta);
    }
    if (data.containsKey('sentence_context')) {
      context.handle(
        _sentenceContextMeta,
        sentenceContext.isAcceptableOrUnknown(
          data['sentence_context']!,
          _sentenceContextMeta,
        ),
      );
    }
    if (data.containsKey('date_added')) {
      context.handle(
        _dateAddedMeta,
        dateAdded.isAcceptableOrUnknown(data['date_added']!, _dateAddedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedWord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedWord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      expression: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expression'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      )!,
      glossaries: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}glossaries'],
      )!,
      sentenceContext: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sentence_context'],
      )!,
      dateAdded: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_added'],
      )!,
    );
  }

  @override
  $SavedWordsTable createAlias(String alias) {
    return $SavedWordsTable(attachedDatabase, alias);
  }
}

class SavedWord extends DataClass implements Insertable<SavedWord> {
  final int id;
  final String expression;
  final String reading;
  final String glossaries;
  final String sentenceContext;
  final DateTime dateAdded;
  const SavedWord({
    required this.id,
    required this.expression,
    required this.reading,
    required this.glossaries,
    required this.sentenceContext,
    required this.dateAdded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['expression'] = Variable<String>(expression);
    map['reading'] = Variable<String>(reading);
    map['glossaries'] = Variable<String>(glossaries);
    map['sentence_context'] = Variable<String>(sentenceContext);
    map['date_added'] = Variable<DateTime>(dateAdded);
    return map;
  }

  SavedWordsCompanion toCompanion(bool nullToAbsent) {
    return SavedWordsCompanion(
      id: Value(id),
      expression: Value(expression),
      reading: Value(reading),
      glossaries: Value(glossaries),
      sentenceContext: Value(sentenceContext),
      dateAdded: Value(dateAdded),
    );
  }

  factory SavedWord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedWord(
      id: serializer.fromJson<int>(json['id']),
      expression: serializer.fromJson<String>(json['expression']),
      reading: serializer.fromJson<String>(json['reading']),
      glossaries: serializer.fromJson<String>(json['glossaries']),
      sentenceContext: serializer.fromJson<String>(json['sentenceContext']),
      dateAdded: serializer.fromJson<DateTime>(json['dateAdded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'expression': serializer.toJson<String>(expression),
      'reading': serializer.toJson<String>(reading),
      'glossaries': serializer.toJson<String>(glossaries),
      'sentenceContext': serializer.toJson<String>(sentenceContext),
      'dateAdded': serializer.toJson<DateTime>(dateAdded),
    };
  }

  SavedWord copyWith({
    int? id,
    String? expression,
    String? reading,
    String? glossaries,
    String? sentenceContext,
    DateTime? dateAdded,
  }) => SavedWord(
    id: id ?? this.id,
    expression: expression ?? this.expression,
    reading: reading ?? this.reading,
    glossaries: glossaries ?? this.glossaries,
    sentenceContext: sentenceContext ?? this.sentenceContext,
    dateAdded: dateAdded ?? this.dateAdded,
  );
  SavedWord copyWithCompanion(SavedWordsCompanion data) {
    return SavedWord(
      id: data.id.present ? data.id.value : this.id,
      expression: data.expression.present
          ? data.expression.value
          : this.expression,
      reading: data.reading.present ? data.reading.value : this.reading,
      glossaries: data.glossaries.present
          ? data.glossaries.value
          : this.glossaries,
      sentenceContext: data.sentenceContext.present
          ? data.sentenceContext.value
          : this.sentenceContext,
      dateAdded: data.dateAdded.present ? data.dateAdded.value : this.dateAdded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedWord(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('glossaries: $glossaries, ')
          ..write('sentenceContext: $sentenceContext, ')
          ..write('dateAdded: $dateAdded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    expression,
    reading,
    glossaries,
    sentenceContext,
    dateAdded,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedWord &&
          other.id == this.id &&
          other.expression == this.expression &&
          other.reading == this.reading &&
          other.glossaries == this.glossaries &&
          other.sentenceContext == this.sentenceContext &&
          other.dateAdded == this.dateAdded);
}

class SavedWordsCompanion extends UpdateCompanion<SavedWord> {
  final Value<int> id;
  final Value<String> expression;
  final Value<String> reading;
  final Value<String> glossaries;
  final Value<String> sentenceContext;
  final Value<DateTime> dateAdded;
  const SavedWordsCompanion({
    this.id = const Value.absent(),
    this.expression = const Value.absent(),
    this.reading = const Value.absent(),
    this.glossaries = const Value.absent(),
    this.sentenceContext = const Value.absent(),
    this.dateAdded = const Value.absent(),
  });
  SavedWordsCompanion.insert({
    this.id = const Value.absent(),
    required String expression,
    this.reading = const Value.absent(),
    required String glossaries,
    this.sentenceContext = const Value.absent(),
    this.dateAdded = const Value.absent(),
  }) : expression = Value(expression),
       glossaries = Value(glossaries);
  static Insertable<SavedWord> custom({
    Expression<int>? id,
    Expression<String>? expression,
    Expression<String>? reading,
    Expression<String>? glossaries,
    Expression<String>? sentenceContext,
    Expression<DateTime>? dateAdded,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expression != null) 'expression': expression,
      if (reading != null) 'reading': reading,
      if (glossaries != null) 'glossaries': glossaries,
      if (sentenceContext != null) 'sentence_context': sentenceContext,
      if (dateAdded != null) 'date_added': dateAdded,
    });
  }

  SavedWordsCompanion copyWith({
    Value<int>? id,
    Value<String>? expression,
    Value<String>? reading,
    Value<String>? glossaries,
    Value<String>? sentenceContext,
    Value<DateTime>? dateAdded,
  }) {
    return SavedWordsCompanion(
      id: id ?? this.id,
      expression: expression ?? this.expression,
      reading: reading ?? this.reading,
      glossaries: glossaries ?? this.glossaries,
      sentenceContext: sentenceContext ?? this.sentenceContext,
      dateAdded: dateAdded ?? this.dateAdded,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (expression.present) {
      map['expression'] = Variable<String>(expression.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (glossaries.present) {
      map['glossaries'] = Variable<String>(glossaries.value);
    }
    if (sentenceContext.present) {
      map['sentence_context'] = Variable<String>(sentenceContext.value);
    }
    if (dateAdded.present) {
      map['date_added'] = Variable<DateTime>(dateAdded.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedWordsCompanion(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('glossaries: $glossaries, ')
          ..write('sentenceContext: $sentenceContext, ')
          ..write('dateAdded: $dateAdded')
          ..write(')'))
        .toString();
  }
}

class $DictionaryMetasTable extends DictionaryMetas
    with TableInfo<$DictionaryMetasTable, DictionaryMeta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DictionaryMetasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _dateImportedMeta = const VerificationMeta(
    'dateImported',
  );
  @override
  late final GeneratedColumn<DateTime> dateImported = GeneratedColumn<DateTime>(
    'date_imported',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isHiddenMeta = const VerificationMeta(
    'isHidden',
  );
  @override
  late final GeneratedColumn<bool> isHidden = GeneratedColumn<bool>(
    'is_hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<String> revision = GeneratedColumn<String>(
    'revision',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    isEnabled,
    dateImported,
    sortOrder,
    isHidden,
    revision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dictionary_metas';
  @override
  VerificationContext validateIntegrity(
    Insertable<DictionaryMeta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('date_imported')) {
      context.handle(
        _dateImportedMeta,
        dateImported.isAcceptableOrUnknown(
          data['date_imported']!,
          _dateImportedMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_hidden')) {
      context.handle(
        _isHiddenMeta,
        isHidden.isAcceptableOrUnknown(data['is_hidden']!, _isHiddenMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DictionaryMeta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DictionaryMeta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      dateImported: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_imported'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isHidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_hidden'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revision'],
      ),
    );
  }

  @override
  $DictionaryMetasTable createAlias(String alias) {
    return $DictionaryMetasTable(attachedDatabase, alias);
  }
}

class DictionaryMeta extends DataClass implements Insertable<DictionaryMeta> {
  final int id;
  final String name;
  final bool isEnabled;
  final DateTime dateImported;
  final int sortOrder;
  final bool isHidden;

  /// index.json `revision`, shown as the dictionary's version. Null for
  /// dictionaries imported before schema 24.
  final String? revision;
  const DictionaryMeta({
    required this.id,
    required this.name,
    required this.isEnabled,
    required this.dateImported,
    required this.sortOrder,
    required this.isHidden,
    this.revision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['date_imported'] = Variable<DateTime>(dateImported);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_hidden'] = Variable<bool>(isHidden);
    if (!nullToAbsent || revision != null) {
      map['revision'] = Variable<String>(revision);
    }
    return map;
  }

  DictionaryMetasCompanion toCompanion(bool nullToAbsent) {
    return DictionaryMetasCompanion(
      id: Value(id),
      name: Value(name),
      isEnabled: Value(isEnabled),
      dateImported: Value(dateImported),
      sortOrder: Value(sortOrder),
      isHidden: Value(isHidden),
      revision: revision == null && nullToAbsent
          ? const Value.absent()
          : Value(revision),
    );
  }

  factory DictionaryMeta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DictionaryMeta(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      dateImported: serializer.fromJson<DateTime>(json['dateImported']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isHidden: serializer.fromJson<bool>(json['isHidden']),
      revision: serializer.fromJson<String?>(json['revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'dateImported': serializer.toJson<DateTime>(dateImported),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isHidden': serializer.toJson<bool>(isHidden),
      'revision': serializer.toJson<String?>(revision),
    };
  }

  DictionaryMeta copyWith({
    int? id,
    String? name,
    bool? isEnabled,
    DateTime? dateImported,
    int? sortOrder,
    bool? isHidden,
    Value<String?> revision = const Value.absent(),
  }) => DictionaryMeta(
    id: id ?? this.id,
    name: name ?? this.name,
    isEnabled: isEnabled ?? this.isEnabled,
    dateImported: dateImported ?? this.dateImported,
    sortOrder: sortOrder ?? this.sortOrder,
    isHidden: isHidden ?? this.isHidden,
    revision: revision.present ? revision.value : this.revision,
  );
  DictionaryMeta copyWithCompanion(DictionaryMetasCompanion data) {
    return DictionaryMeta(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      dateImported: data.dateImported.present
          ? data.dateImported.value
          : this.dateImported,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isHidden: data.isHidden.present ? data.isHidden.value : this.isHidden,
      revision: data.revision.present ? data.revision.value : this.revision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DictionaryMeta(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('dateImported: $dateImported, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isHidden: $isHidden, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    isEnabled,
    dateImported,
    sortOrder,
    isHidden,
    revision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DictionaryMeta &&
          other.id == this.id &&
          other.name == this.name &&
          other.isEnabled == this.isEnabled &&
          other.dateImported == this.dateImported &&
          other.sortOrder == this.sortOrder &&
          other.isHidden == this.isHidden &&
          other.revision == this.revision);
}

class DictionaryMetasCompanion extends UpdateCompanion<DictionaryMeta> {
  final Value<int> id;
  final Value<String> name;
  final Value<bool> isEnabled;
  final Value<DateTime> dateImported;
  final Value<int> sortOrder;
  final Value<bool> isHidden;
  final Value<String?> revision;
  const DictionaryMetasCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.dateImported = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.revision = const Value.absent(),
  });
  DictionaryMetasCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.isEnabled = const Value.absent(),
    this.dateImported = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isHidden = const Value.absent(),
    this.revision = const Value.absent(),
  }) : name = Value(name);
  static Insertable<DictionaryMeta> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<bool>? isEnabled,
    Expression<DateTime>? dateImported,
    Expression<int>? sortOrder,
    Expression<bool>? isHidden,
    Expression<String>? revision,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (dateImported != null) 'date_imported': dateImported,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isHidden != null) 'is_hidden': isHidden,
      if (revision != null) 'revision': revision,
    });
  }

  DictionaryMetasCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<bool>? isEnabled,
    Value<DateTime>? dateImported,
    Value<int>? sortOrder,
    Value<bool>? isHidden,
    Value<String?>? revision,
  }) {
    return DictionaryMetasCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isEnabled: isEnabled ?? this.isEnabled,
      dateImported: dateImported ?? this.dateImported,
      sortOrder: sortOrder ?? this.sortOrder,
      isHidden: isHidden ?? this.isHidden,
      revision: revision ?? this.revision,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (dateImported.present) {
      map['date_imported'] = Variable<DateTime>(dateImported.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isHidden.present) {
      map['is_hidden'] = Variable<bool>(isHidden.value);
    }
    if (revision.present) {
      map['revision'] = Variable<String>(revision.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DictionaryMetasCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('dateImported: $dateImported, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isHidden: $isHidden, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }
}

class $DictionaryEntriesTable extends DictionaryEntries
    with TableInfo<$DictionaryEntriesTable, DictionaryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DictionaryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _expressionMeta = const VerificationMeta(
    'expression',
  );
  @override
  late final GeneratedColumn<String> expression = GeneratedColumn<String>(
    'expression',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _entryKindMeta = const VerificationMeta(
    'entryKind',
  );
  @override
  late final GeneratedColumn<String> entryKind = GeneratedColumn<String>(
    'entry_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(DictionaryEntryKinds.regular),
  );
  static const VerificationMeta _kanjiOnyomiMeta = const VerificationMeta(
    'kanjiOnyomi',
  );
  @override
  late final GeneratedColumn<String> kanjiOnyomi = GeneratedColumn<String>(
    'kanji_onyomi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _kanjiKunyomiMeta = const VerificationMeta(
    'kanjiKunyomi',
  );
  @override
  late final GeneratedColumn<String> kanjiKunyomi = GeneratedColumn<String>(
    'kanji_kunyomi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _definitionTagsMeta = const VerificationMeta(
    'definitionTags',
  );
  @override
  late final GeneratedColumn<String> definitionTags = GeneratedColumn<String>(
    'definition_tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _rulesMeta = const VerificationMeta('rules');
  @override
  late final GeneratedColumn<String> rules = GeneratedColumn<String>(
    'rules',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _termTagsMeta = const VerificationMeta(
    'termTags',
  );
  @override
  late final GeneratedColumn<String> termTags = GeneratedColumn<String>(
    'term_tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _glossariesMeta = const VerificationMeta(
    'glossaries',
  );
  @override
  late final GeneratedColumn<String> glossaries = GeneratedColumn<String>(
    'glossaries',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _searchTextMeta = const VerificationMeta(
    'searchText',
  );
  @override
  late final GeneratedColumn<String> searchText = GeneratedColumn<String>(
    'search_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dictionaryIdMeta = const VerificationMeta(
    'dictionaryId',
  );
  @override
  late final GeneratedColumn<int> dictionaryId = GeneratedColumn<int>(
    'dictionary_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    expression,
    reading,
    entryKind,
    kanjiOnyomi,
    kanjiKunyomi,
    definitionTags,
    rules,
    termTags,
    glossaries,
    searchText,
    dictionaryId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dictionary_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<DictionaryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('expression')) {
      context.handle(
        _expressionMeta,
        expression.isAcceptableOrUnknown(data['expression']!, _expressionMeta),
      );
    } else if (isInserting) {
      context.missing(_expressionMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    }
    if (data.containsKey('entry_kind')) {
      context.handle(
        _entryKindMeta,
        entryKind.isAcceptableOrUnknown(data['entry_kind']!, _entryKindMeta),
      );
    }
    if (data.containsKey('kanji_onyomi')) {
      context.handle(
        _kanjiOnyomiMeta,
        kanjiOnyomi.isAcceptableOrUnknown(
          data['kanji_onyomi']!,
          _kanjiOnyomiMeta,
        ),
      );
    }
    if (data.containsKey('kanji_kunyomi')) {
      context.handle(
        _kanjiKunyomiMeta,
        kanjiKunyomi.isAcceptableOrUnknown(
          data['kanji_kunyomi']!,
          _kanjiKunyomiMeta,
        ),
      );
    }
    if (data.containsKey('definition_tags')) {
      context.handle(
        _definitionTagsMeta,
        definitionTags.isAcceptableOrUnknown(
          data['definition_tags']!,
          _definitionTagsMeta,
        ),
      );
    }
    if (data.containsKey('rules')) {
      context.handle(
        _rulesMeta,
        rules.isAcceptableOrUnknown(data['rules']!, _rulesMeta),
      );
    }
    if (data.containsKey('term_tags')) {
      context.handle(
        _termTagsMeta,
        termTags.isAcceptableOrUnknown(data['term_tags']!, _termTagsMeta),
      );
    }
    if (data.containsKey('glossaries')) {
      context.handle(
        _glossariesMeta,
        glossaries.isAcceptableOrUnknown(data['glossaries']!, _glossariesMeta),
      );
    } else if (isInserting) {
      context.missing(_glossariesMeta);
    }
    if (data.containsKey('search_text')) {
      context.handle(
        _searchTextMeta,
        searchText.isAcceptableOrUnknown(data['search_text']!, _searchTextMeta),
      );
    }
    if (data.containsKey('dictionary_id')) {
      context.handle(
        _dictionaryIdMeta,
        dictionaryId.isAcceptableOrUnknown(
          data['dictionary_id']!,
          _dictionaryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dictionaryIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DictionaryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DictionaryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      expression: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expression'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      )!,
      entryKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_kind'],
      )!,
      kanjiOnyomi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kanji_onyomi'],
      )!,
      kanjiKunyomi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kanji_kunyomi'],
      )!,
      definitionTags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition_tags'],
      )!,
      rules: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rules'],
      )!,
      termTags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}term_tags'],
      )!,
      glossaries: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}glossaries'],
      )!,
      searchText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_text'],
      )!,
      dictionaryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dictionary_id'],
      )!,
    );
  }

  @override
  $DictionaryEntriesTable createAlias(String alias) {
    return $DictionaryEntriesTable(attachedDatabase, alias);
  }
}

class DictionaryEntry extends DataClass implements Insertable<DictionaryEntry> {
  final int id;
  final String expression;
  final String reading;
  final String entryKind;
  final String kanjiOnyomi;
  final String kanjiKunyomi;
  final String definitionTags;
  final String rules;
  final String termTags;
  final String glossaries;

  /// Lowercased plain-text rendering of [glossaries] (one gloss per line),
  /// extracted at insert time. This is what the English-search FTS index
  /// tokenizes — raw [glossaries] may be Yomitan structured-content JSON
  /// whose markup noise ("content", "tag", "li", …) would otherwise pollute
  /// the index and skew bm25 ranking. Kept in sync by
  /// DictionaryRepository.batchInsertEntries; writers that update
  /// [glossaries] later must refresh this column too.
  final String searchText;
  final int dictionaryId;
  const DictionaryEntry({
    required this.id,
    required this.expression,
    required this.reading,
    required this.entryKind,
    required this.kanjiOnyomi,
    required this.kanjiKunyomi,
    required this.definitionTags,
    required this.rules,
    required this.termTags,
    required this.glossaries,
    required this.searchText,
    required this.dictionaryId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['expression'] = Variable<String>(expression);
    map['reading'] = Variable<String>(reading);
    map['entry_kind'] = Variable<String>(entryKind);
    map['kanji_onyomi'] = Variable<String>(kanjiOnyomi);
    map['kanji_kunyomi'] = Variable<String>(kanjiKunyomi);
    map['definition_tags'] = Variable<String>(definitionTags);
    map['rules'] = Variable<String>(rules);
    map['term_tags'] = Variable<String>(termTags);
    map['glossaries'] = Variable<String>(glossaries);
    map['search_text'] = Variable<String>(searchText);
    map['dictionary_id'] = Variable<int>(dictionaryId);
    return map;
  }

  DictionaryEntriesCompanion toCompanion(bool nullToAbsent) {
    return DictionaryEntriesCompanion(
      id: Value(id),
      expression: Value(expression),
      reading: Value(reading),
      entryKind: Value(entryKind),
      kanjiOnyomi: Value(kanjiOnyomi),
      kanjiKunyomi: Value(kanjiKunyomi),
      definitionTags: Value(definitionTags),
      rules: Value(rules),
      termTags: Value(termTags),
      glossaries: Value(glossaries),
      searchText: Value(searchText),
      dictionaryId: Value(dictionaryId),
    );
  }

  factory DictionaryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DictionaryEntry(
      id: serializer.fromJson<int>(json['id']),
      expression: serializer.fromJson<String>(json['expression']),
      reading: serializer.fromJson<String>(json['reading']),
      entryKind: serializer.fromJson<String>(json['entryKind']),
      kanjiOnyomi: serializer.fromJson<String>(json['kanjiOnyomi']),
      kanjiKunyomi: serializer.fromJson<String>(json['kanjiKunyomi']),
      definitionTags: serializer.fromJson<String>(json['definitionTags']),
      rules: serializer.fromJson<String>(json['rules']),
      termTags: serializer.fromJson<String>(json['termTags']),
      glossaries: serializer.fromJson<String>(json['glossaries']),
      searchText: serializer.fromJson<String>(json['searchText']),
      dictionaryId: serializer.fromJson<int>(json['dictionaryId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'expression': serializer.toJson<String>(expression),
      'reading': serializer.toJson<String>(reading),
      'entryKind': serializer.toJson<String>(entryKind),
      'kanjiOnyomi': serializer.toJson<String>(kanjiOnyomi),
      'kanjiKunyomi': serializer.toJson<String>(kanjiKunyomi),
      'definitionTags': serializer.toJson<String>(definitionTags),
      'rules': serializer.toJson<String>(rules),
      'termTags': serializer.toJson<String>(termTags),
      'glossaries': serializer.toJson<String>(glossaries),
      'searchText': serializer.toJson<String>(searchText),
      'dictionaryId': serializer.toJson<int>(dictionaryId),
    };
  }

  DictionaryEntry copyWith({
    int? id,
    String? expression,
    String? reading,
    String? entryKind,
    String? kanjiOnyomi,
    String? kanjiKunyomi,
    String? definitionTags,
    String? rules,
    String? termTags,
    String? glossaries,
    String? searchText,
    int? dictionaryId,
  }) => DictionaryEntry(
    id: id ?? this.id,
    expression: expression ?? this.expression,
    reading: reading ?? this.reading,
    entryKind: entryKind ?? this.entryKind,
    kanjiOnyomi: kanjiOnyomi ?? this.kanjiOnyomi,
    kanjiKunyomi: kanjiKunyomi ?? this.kanjiKunyomi,
    definitionTags: definitionTags ?? this.definitionTags,
    rules: rules ?? this.rules,
    termTags: termTags ?? this.termTags,
    glossaries: glossaries ?? this.glossaries,
    searchText: searchText ?? this.searchText,
    dictionaryId: dictionaryId ?? this.dictionaryId,
  );
  DictionaryEntry copyWithCompanion(DictionaryEntriesCompanion data) {
    return DictionaryEntry(
      id: data.id.present ? data.id.value : this.id,
      expression: data.expression.present
          ? data.expression.value
          : this.expression,
      reading: data.reading.present ? data.reading.value : this.reading,
      entryKind: data.entryKind.present ? data.entryKind.value : this.entryKind,
      kanjiOnyomi: data.kanjiOnyomi.present
          ? data.kanjiOnyomi.value
          : this.kanjiOnyomi,
      kanjiKunyomi: data.kanjiKunyomi.present
          ? data.kanjiKunyomi.value
          : this.kanjiKunyomi,
      definitionTags: data.definitionTags.present
          ? data.definitionTags.value
          : this.definitionTags,
      rules: data.rules.present ? data.rules.value : this.rules,
      termTags: data.termTags.present ? data.termTags.value : this.termTags,
      glossaries: data.glossaries.present
          ? data.glossaries.value
          : this.glossaries,
      searchText: data.searchText.present
          ? data.searchText.value
          : this.searchText,
      dictionaryId: data.dictionaryId.present
          ? data.dictionaryId.value
          : this.dictionaryId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DictionaryEntry(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('entryKind: $entryKind, ')
          ..write('kanjiOnyomi: $kanjiOnyomi, ')
          ..write('kanjiKunyomi: $kanjiKunyomi, ')
          ..write('definitionTags: $definitionTags, ')
          ..write('rules: $rules, ')
          ..write('termTags: $termTags, ')
          ..write('glossaries: $glossaries, ')
          ..write('searchText: $searchText, ')
          ..write('dictionaryId: $dictionaryId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    expression,
    reading,
    entryKind,
    kanjiOnyomi,
    kanjiKunyomi,
    definitionTags,
    rules,
    termTags,
    glossaries,
    searchText,
    dictionaryId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DictionaryEntry &&
          other.id == this.id &&
          other.expression == this.expression &&
          other.reading == this.reading &&
          other.entryKind == this.entryKind &&
          other.kanjiOnyomi == this.kanjiOnyomi &&
          other.kanjiKunyomi == this.kanjiKunyomi &&
          other.definitionTags == this.definitionTags &&
          other.rules == this.rules &&
          other.termTags == this.termTags &&
          other.glossaries == this.glossaries &&
          other.searchText == this.searchText &&
          other.dictionaryId == this.dictionaryId);
}

class DictionaryEntriesCompanion extends UpdateCompanion<DictionaryEntry> {
  final Value<int> id;
  final Value<String> expression;
  final Value<String> reading;
  final Value<String> entryKind;
  final Value<String> kanjiOnyomi;
  final Value<String> kanjiKunyomi;
  final Value<String> definitionTags;
  final Value<String> rules;
  final Value<String> termTags;
  final Value<String> glossaries;
  final Value<String> searchText;
  final Value<int> dictionaryId;
  const DictionaryEntriesCompanion({
    this.id = const Value.absent(),
    this.expression = const Value.absent(),
    this.reading = const Value.absent(),
    this.entryKind = const Value.absent(),
    this.kanjiOnyomi = const Value.absent(),
    this.kanjiKunyomi = const Value.absent(),
    this.definitionTags = const Value.absent(),
    this.rules = const Value.absent(),
    this.termTags = const Value.absent(),
    this.glossaries = const Value.absent(),
    this.searchText = const Value.absent(),
    this.dictionaryId = const Value.absent(),
  });
  DictionaryEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String expression,
    this.reading = const Value.absent(),
    this.entryKind = const Value.absent(),
    this.kanjiOnyomi = const Value.absent(),
    this.kanjiKunyomi = const Value.absent(),
    this.definitionTags = const Value.absent(),
    this.rules = const Value.absent(),
    this.termTags = const Value.absent(),
    required String glossaries,
    this.searchText = const Value.absent(),
    required int dictionaryId,
  }) : expression = Value(expression),
       glossaries = Value(glossaries),
       dictionaryId = Value(dictionaryId);
  static Insertable<DictionaryEntry> custom({
    Expression<int>? id,
    Expression<String>? expression,
    Expression<String>? reading,
    Expression<String>? entryKind,
    Expression<String>? kanjiOnyomi,
    Expression<String>? kanjiKunyomi,
    Expression<String>? definitionTags,
    Expression<String>? rules,
    Expression<String>? termTags,
    Expression<String>? glossaries,
    Expression<String>? searchText,
    Expression<int>? dictionaryId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expression != null) 'expression': expression,
      if (reading != null) 'reading': reading,
      if (entryKind != null) 'entry_kind': entryKind,
      if (kanjiOnyomi != null) 'kanji_onyomi': kanjiOnyomi,
      if (kanjiKunyomi != null) 'kanji_kunyomi': kanjiKunyomi,
      if (definitionTags != null) 'definition_tags': definitionTags,
      if (rules != null) 'rules': rules,
      if (termTags != null) 'term_tags': termTags,
      if (glossaries != null) 'glossaries': glossaries,
      if (searchText != null) 'search_text': searchText,
      if (dictionaryId != null) 'dictionary_id': dictionaryId,
    });
  }

  DictionaryEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? expression,
    Value<String>? reading,
    Value<String>? entryKind,
    Value<String>? kanjiOnyomi,
    Value<String>? kanjiKunyomi,
    Value<String>? definitionTags,
    Value<String>? rules,
    Value<String>? termTags,
    Value<String>? glossaries,
    Value<String>? searchText,
    Value<int>? dictionaryId,
  }) {
    return DictionaryEntriesCompanion(
      id: id ?? this.id,
      expression: expression ?? this.expression,
      reading: reading ?? this.reading,
      entryKind: entryKind ?? this.entryKind,
      kanjiOnyomi: kanjiOnyomi ?? this.kanjiOnyomi,
      kanjiKunyomi: kanjiKunyomi ?? this.kanjiKunyomi,
      definitionTags: definitionTags ?? this.definitionTags,
      rules: rules ?? this.rules,
      termTags: termTags ?? this.termTags,
      glossaries: glossaries ?? this.glossaries,
      searchText: searchText ?? this.searchText,
      dictionaryId: dictionaryId ?? this.dictionaryId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (expression.present) {
      map['expression'] = Variable<String>(expression.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (entryKind.present) {
      map['entry_kind'] = Variable<String>(entryKind.value);
    }
    if (kanjiOnyomi.present) {
      map['kanji_onyomi'] = Variable<String>(kanjiOnyomi.value);
    }
    if (kanjiKunyomi.present) {
      map['kanji_kunyomi'] = Variable<String>(kanjiKunyomi.value);
    }
    if (definitionTags.present) {
      map['definition_tags'] = Variable<String>(definitionTags.value);
    }
    if (rules.present) {
      map['rules'] = Variable<String>(rules.value);
    }
    if (termTags.present) {
      map['term_tags'] = Variable<String>(termTags.value);
    }
    if (glossaries.present) {
      map['glossaries'] = Variable<String>(glossaries.value);
    }
    if (searchText.present) {
      map['search_text'] = Variable<String>(searchText.value);
    }
    if (dictionaryId.present) {
      map['dictionary_id'] = Variable<int>(dictionaryId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DictionaryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('entryKind: $entryKind, ')
          ..write('kanjiOnyomi: $kanjiOnyomi, ')
          ..write('kanjiKunyomi: $kanjiKunyomi, ')
          ..write('definitionTags: $definitionTags, ')
          ..write('rules: $rules, ')
          ..write('termTags: $termTags, ')
          ..write('glossaries: $glossaries, ')
          ..write('searchText: $searchText, ')
          ..write('dictionaryId: $dictionaryId')
          ..write(')'))
        .toString();
  }
}

class $PitchAccentsTable extends PitchAccents
    with TableInfo<$PitchAccentsTable, PitchAccent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PitchAccentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _expressionMeta = const VerificationMeta(
    'expression',
  );
  @override
  late final GeneratedColumn<String> expression = GeneratedColumn<String>(
    'expression',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _downstepPositionMeta = const VerificationMeta(
    'downstepPosition',
  );
  @override
  late final GeneratedColumn<int> downstepPosition = GeneratedColumn<int>(
    'downstep_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dictionaryIdMeta = const VerificationMeta(
    'dictionaryId',
  );
  @override
  late final GeneratedColumn<int> dictionaryId = GeneratedColumn<int>(
    'dictionary_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    expression,
    reading,
    downstepPosition,
    dictionaryId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pitch_accents';
  @override
  VerificationContext validateIntegrity(
    Insertable<PitchAccent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('expression')) {
      context.handle(
        _expressionMeta,
        expression.isAcceptableOrUnknown(data['expression']!, _expressionMeta),
      );
    } else if (isInserting) {
      context.missing(_expressionMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    }
    if (data.containsKey('downstep_position')) {
      context.handle(
        _downstepPositionMeta,
        downstepPosition.isAcceptableOrUnknown(
          data['downstep_position']!,
          _downstepPositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downstepPositionMeta);
    }
    if (data.containsKey('dictionary_id')) {
      context.handle(
        _dictionaryIdMeta,
        dictionaryId.isAcceptableOrUnknown(
          data['dictionary_id']!,
          _dictionaryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dictionaryIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PitchAccent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PitchAccent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      expression: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expression'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      )!,
      downstepPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}downstep_position'],
      )!,
      dictionaryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dictionary_id'],
      )!,
    );
  }

  @override
  $PitchAccentsTable createAlias(String alias) {
    return $PitchAccentsTable(attachedDatabase, alias);
  }
}

class PitchAccent extends DataClass implements Insertable<PitchAccent> {
  final int id;
  final String expression;
  final String reading;
  final int downstepPosition;
  final int dictionaryId;
  const PitchAccent({
    required this.id,
    required this.expression,
    required this.reading,
    required this.downstepPosition,
    required this.dictionaryId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['expression'] = Variable<String>(expression);
    map['reading'] = Variable<String>(reading);
    map['downstep_position'] = Variable<int>(downstepPosition);
    map['dictionary_id'] = Variable<int>(dictionaryId);
    return map;
  }

  PitchAccentsCompanion toCompanion(bool nullToAbsent) {
    return PitchAccentsCompanion(
      id: Value(id),
      expression: Value(expression),
      reading: Value(reading),
      downstepPosition: Value(downstepPosition),
      dictionaryId: Value(dictionaryId),
    );
  }

  factory PitchAccent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PitchAccent(
      id: serializer.fromJson<int>(json['id']),
      expression: serializer.fromJson<String>(json['expression']),
      reading: serializer.fromJson<String>(json['reading']),
      downstepPosition: serializer.fromJson<int>(json['downstepPosition']),
      dictionaryId: serializer.fromJson<int>(json['dictionaryId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'expression': serializer.toJson<String>(expression),
      'reading': serializer.toJson<String>(reading),
      'downstepPosition': serializer.toJson<int>(downstepPosition),
      'dictionaryId': serializer.toJson<int>(dictionaryId),
    };
  }

  PitchAccent copyWith({
    int? id,
    String? expression,
    String? reading,
    int? downstepPosition,
    int? dictionaryId,
  }) => PitchAccent(
    id: id ?? this.id,
    expression: expression ?? this.expression,
    reading: reading ?? this.reading,
    downstepPosition: downstepPosition ?? this.downstepPosition,
    dictionaryId: dictionaryId ?? this.dictionaryId,
  );
  PitchAccent copyWithCompanion(PitchAccentsCompanion data) {
    return PitchAccent(
      id: data.id.present ? data.id.value : this.id,
      expression: data.expression.present
          ? data.expression.value
          : this.expression,
      reading: data.reading.present ? data.reading.value : this.reading,
      downstepPosition: data.downstepPosition.present
          ? data.downstepPosition.value
          : this.downstepPosition,
      dictionaryId: data.dictionaryId.present
          ? data.dictionaryId.value
          : this.dictionaryId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PitchAccent(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('downstepPosition: $downstepPosition, ')
          ..write('dictionaryId: $dictionaryId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, expression, reading, downstepPosition, dictionaryId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PitchAccent &&
          other.id == this.id &&
          other.expression == this.expression &&
          other.reading == this.reading &&
          other.downstepPosition == this.downstepPosition &&
          other.dictionaryId == this.dictionaryId);
}

class PitchAccentsCompanion extends UpdateCompanion<PitchAccent> {
  final Value<int> id;
  final Value<String> expression;
  final Value<String> reading;
  final Value<int> downstepPosition;
  final Value<int> dictionaryId;
  const PitchAccentsCompanion({
    this.id = const Value.absent(),
    this.expression = const Value.absent(),
    this.reading = const Value.absent(),
    this.downstepPosition = const Value.absent(),
    this.dictionaryId = const Value.absent(),
  });
  PitchAccentsCompanion.insert({
    this.id = const Value.absent(),
    required String expression,
    this.reading = const Value.absent(),
    required int downstepPosition,
    required int dictionaryId,
  }) : expression = Value(expression),
       downstepPosition = Value(downstepPosition),
       dictionaryId = Value(dictionaryId);
  static Insertable<PitchAccent> custom({
    Expression<int>? id,
    Expression<String>? expression,
    Expression<String>? reading,
    Expression<int>? downstepPosition,
    Expression<int>? dictionaryId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expression != null) 'expression': expression,
      if (reading != null) 'reading': reading,
      if (downstepPosition != null) 'downstep_position': downstepPosition,
      if (dictionaryId != null) 'dictionary_id': dictionaryId,
    });
  }

  PitchAccentsCompanion copyWith({
    Value<int>? id,
    Value<String>? expression,
    Value<String>? reading,
    Value<int>? downstepPosition,
    Value<int>? dictionaryId,
  }) {
    return PitchAccentsCompanion(
      id: id ?? this.id,
      expression: expression ?? this.expression,
      reading: reading ?? this.reading,
      downstepPosition: downstepPosition ?? this.downstepPosition,
      dictionaryId: dictionaryId ?? this.dictionaryId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (expression.present) {
      map['expression'] = Variable<String>(expression.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (downstepPosition.present) {
      map['downstep_position'] = Variable<int>(downstepPosition.value);
    }
    if (dictionaryId.present) {
      map['dictionary_id'] = Variable<int>(dictionaryId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PitchAccentsCompanion(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('downstepPosition: $downstepPosition, ')
          ..write('dictionaryId: $dictionaryId')
          ..write(')'))
        .toString();
  }
}

class $FrequenciesTable extends Frequencies
    with TableInfo<$FrequenciesTable, Frequency> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FrequenciesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _expressionMeta = const VerificationMeta(
    'expression',
  );
  @override
  late final GeneratedColumn<String> expression = GeneratedColumn<String>(
    'expression',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _frequencyRankMeta = const VerificationMeta(
    'frequencyRank',
  );
  @override
  late final GeneratedColumn<int> frequencyRank = GeneratedColumn<int>(
    'frequency_rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dictionaryIdMeta = const VerificationMeta(
    'dictionaryId',
  );
  @override
  late final GeneratedColumn<int> dictionaryId = GeneratedColumn<int>(
    'dictionary_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    expression,
    reading,
    frequencyRank,
    dictionaryId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'frequencies';
  @override
  VerificationContext validateIntegrity(
    Insertable<Frequency> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('expression')) {
      context.handle(
        _expressionMeta,
        expression.isAcceptableOrUnknown(data['expression']!, _expressionMeta),
      );
    } else if (isInserting) {
      context.missing(_expressionMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    }
    if (data.containsKey('frequency_rank')) {
      context.handle(
        _frequencyRankMeta,
        frequencyRank.isAcceptableOrUnknown(
          data['frequency_rank']!,
          _frequencyRankMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_frequencyRankMeta);
    }
    if (data.containsKey('dictionary_id')) {
      context.handle(
        _dictionaryIdMeta,
        dictionaryId.isAcceptableOrUnknown(
          data['dictionary_id']!,
          _dictionaryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dictionaryIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Frequency map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Frequency(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      expression: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expression'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      )!,
      frequencyRank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}frequency_rank'],
      )!,
      dictionaryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dictionary_id'],
      )!,
    );
  }

  @override
  $FrequenciesTable createAlias(String alias) {
    return $FrequenciesTable(attachedDatabase, alias);
  }
}

class Frequency extends DataClass implements Insertable<Frequency> {
  final int id;
  final String expression;
  final String reading;
  final int frequencyRank;
  final int dictionaryId;
  const Frequency({
    required this.id,
    required this.expression,
    required this.reading,
    required this.frequencyRank,
    required this.dictionaryId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['expression'] = Variable<String>(expression);
    map['reading'] = Variable<String>(reading);
    map['frequency_rank'] = Variable<int>(frequencyRank);
    map['dictionary_id'] = Variable<int>(dictionaryId);
    return map;
  }

  FrequenciesCompanion toCompanion(bool nullToAbsent) {
    return FrequenciesCompanion(
      id: Value(id),
      expression: Value(expression),
      reading: Value(reading),
      frequencyRank: Value(frequencyRank),
      dictionaryId: Value(dictionaryId),
    );
  }

  factory Frequency.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Frequency(
      id: serializer.fromJson<int>(json['id']),
      expression: serializer.fromJson<String>(json['expression']),
      reading: serializer.fromJson<String>(json['reading']),
      frequencyRank: serializer.fromJson<int>(json['frequencyRank']),
      dictionaryId: serializer.fromJson<int>(json['dictionaryId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'expression': serializer.toJson<String>(expression),
      'reading': serializer.toJson<String>(reading),
      'frequencyRank': serializer.toJson<int>(frequencyRank),
      'dictionaryId': serializer.toJson<int>(dictionaryId),
    };
  }

  Frequency copyWith({
    int? id,
    String? expression,
    String? reading,
    int? frequencyRank,
    int? dictionaryId,
  }) => Frequency(
    id: id ?? this.id,
    expression: expression ?? this.expression,
    reading: reading ?? this.reading,
    frequencyRank: frequencyRank ?? this.frequencyRank,
    dictionaryId: dictionaryId ?? this.dictionaryId,
  );
  Frequency copyWithCompanion(FrequenciesCompanion data) {
    return Frequency(
      id: data.id.present ? data.id.value : this.id,
      expression: data.expression.present
          ? data.expression.value
          : this.expression,
      reading: data.reading.present ? data.reading.value : this.reading,
      frequencyRank: data.frequencyRank.present
          ? data.frequencyRank.value
          : this.frequencyRank,
      dictionaryId: data.dictionaryId.present
          ? data.dictionaryId.value
          : this.dictionaryId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Frequency(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('frequencyRank: $frequencyRank, ')
          ..write('dictionaryId: $dictionaryId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, expression, reading, frequencyRank, dictionaryId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Frequency &&
          other.id == this.id &&
          other.expression == this.expression &&
          other.reading == this.reading &&
          other.frequencyRank == this.frequencyRank &&
          other.dictionaryId == this.dictionaryId);
}

class FrequenciesCompanion extends UpdateCompanion<Frequency> {
  final Value<int> id;
  final Value<String> expression;
  final Value<String> reading;
  final Value<int> frequencyRank;
  final Value<int> dictionaryId;
  const FrequenciesCompanion({
    this.id = const Value.absent(),
    this.expression = const Value.absent(),
    this.reading = const Value.absent(),
    this.frequencyRank = const Value.absent(),
    this.dictionaryId = const Value.absent(),
  });
  FrequenciesCompanion.insert({
    this.id = const Value.absent(),
    required String expression,
    this.reading = const Value.absent(),
    required int frequencyRank,
    required int dictionaryId,
  }) : expression = Value(expression),
       frequencyRank = Value(frequencyRank),
       dictionaryId = Value(dictionaryId);
  static Insertable<Frequency> custom({
    Expression<int>? id,
    Expression<String>? expression,
    Expression<String>? reading,
    Expression<int>? frequencyRank,
    Expression<int>? dictionaryId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expression != null) 'expression': expression,
      if (reading != null) 'reading': reading,
      if (frequencyRank != null) 'frequency_rank': frequencyRank,
      if (dictionaryId != null) 'dictionary_id': dictionaryId,
    });
  }

  FrequenciesCompanion copyWith({
    Value<int>? id,
    Value<String>? expression,
    Value<String>? reading,
    Value<int>? frequencyRank,
    Value<int>? dictionaryId,
  }) {
    return FrequenciesCompanion(
      id: id ?? this.id,
      expression: expression ?? this.expression,
      reading: reading ?? this.reading,
      frequencyRank: frequencyRank ?? this.frequencyRank,
      dictionaryId: dictionaryId ?? this.dictionaryId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (expression.present) {
      map['expression'] = Variable<String>(expression.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (frequencyRank.present) {
      map['frequency_rank'] = Variable<int>(frequencyRank.value);
    }
    if (dictionaryId.present) {
      map['dictionary_id'] = Variable<int>(dictionaryId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FrequenciesCompanion(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('frequencyRank: $frequencyRank, ')
          ..write('dictionaryId: $dictionaryId')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, Bookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (id)',
    ),
  );
  static const VerificationMeta _cfiMeta = const VerificationMeta('cfi');
  @override
  late final GeneratedColumn<String> cfi = GeneratedColumn<String>(
    'cfi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _chapterTitleMeta = const VerificationMeta(
    'chapterTitle',
  );
  @override
  late final GeneratedColumn<String> chapterTitle = GeneratedColumn<String>(
    'chapter_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _userNoteMeta = const VerificationMeta(
    'userNote',
  );
  @override
  late final GeneratedColumn<String> userNote = GeneratedColumn<String>(
    'user_note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dateAddedMeta = const VerificationMeta(
    'dateAdded',
  );
  @override
  late final GeneratedColumn<DateTime> dateAdded = GeneratedColumn<DateTime>(
    'date_added',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    cfi,
    progress,
    chapterTitle,
    userNote,
    dateAdded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('cfi')) {
      context.handle(
        _cfiMeta,
        cfi.isAcceptableOrUnknown(data['cfi']!, _cfiMeta),
      );
    } else if (isInserting) {
      context.missing(_cfiMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('chapter_title')) {
      context.handle(
        _chapterTitleMeta,
        chapterTitle.isAcceptableOrUnknown(
          data['chapter_title']!,
          _chapterTitleMeta,
        ),
      );
    }
    if (data.containsKey('user_note')) {
      context.handle(
        _userNoteMeta,
        userNote.isAcceptableOrUnknown(data['user_note']!, _userNoteMeta),
      );
    }
    if (data.containsKey('date_added')) {
      context.handle(
        _dateAddedMeta,
        dateAdded.isAcceptableOrUnknown(data['date_added']!, _dateAddedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Bookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bookmark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      )!,
      cfi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cfi'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      chapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_title'],
      )!,
      userNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_note'],
      )!,
      dateAdded: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_added'],
      )!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class Bookmark extends DataClass implements Insertable<Bookmark> {
  final int id;
  final int bookId;
  final String cfi;
  final double progress;
  final String chapterTitle;
  final String userNote;
  final DateTime dateAdded;
  const Bookmark({
    required this.id,
    required this.bookId,
    required this.cfi,
    required this.progress,
    required this.chapterTitle,
    required this.userNote,
    required this.dateAdded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book_id'] = Variable<int>(bookId);
    map['cfi'] = Variable<String>(cfi);
    map['progress'] = Variable<double>(progress);
    map['chapter_title'] = Variable<String>(chapterTitle);
    map['user_note'] = Variable<String>(userNote);
    map['date_added'] = Variable<DateTime>(dateAdded);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      bookId: Value(bookId),
      cfi: Value(cfi),
      progress: Value(progress),
      chapterTitle: Value(chapterTitle),
      userNote: Value(userNote),
      dateAdded: Value(dateAdded),
    );
  }

  factory Bookmark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bookmark(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int>(json['bookId']),
      cfi: serializer.fromJson<String>(json['cfi']),
      progress: serializer.fromJson<double>(json['progress']),
      chapterTitle: serializer.fromJson<String>(json['chapterTitle']),
      userNote: serializer.fromJson<String>(json['userNote']),
      dateAdded: serializer.fromJson<DateTime>(json['dateAdded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookId': serializer.toJson<int>(bookId),
      'cfi': serializer.toJson<String>(cfi),
      'progress': serializer.toJson<double>(progress),
      'chapterTitle': serializer.toJson<String>(chapterTitle),
      'userNote': serializer.toJson<String>(userNote),
      'dateAdded': serializer.toJson<DateTime>(dateAdded),
    };
  }

  Bookmark copyWith({
    int? id,
    int? bookId,
    String? cfi,
    double? progress,
    String? chapterTitle,
    String? userNote,
    DateTime? dateAdded,
  }) => Bookmark(
    id: id ?? this.id,
    bookId: bookId ?? this.bookId,
    cfi: cfi ?? this.cfi,
    progress: progress ?? this.progress,
    chapterTitle: chapterTitle ?? this.chapterTitle,
    userNote: userNote ?? this.userNote,
    dateAdded: dateAdded ?? this.dateAdded,
  );
  Bookmark copyWithCompanion(BookmarksCompanion data) {
    return Bookmark(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      cfi: data.cfi.present ? data.cfi.value : this.cfi,
      progress: data.progress.present ? data.progress.value : this.progress,
      chapterTitle: data.chapterTitle.present
          ? data.chapterTitle.value
          : this.chapterTitle,
      userNote: data.userNote.present ? data.userNote.value : this.userNote,
      dateAdded: data.dateAdded.present ? data.dateAdded.value : this.dateAdded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bookmark(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('cfi: $cfi, ')
          ..write('progress: $progress, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('userNote: $userNote, ')
          ..write('dateAdded: $dateAdded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, bookId, cfi, progress, chapterTitle, userNote, dateAdded);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bookmark &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.cfi == this.cfi &&
          other.progress == this.progress &&
          other.chapterTitle == this.chapterTitle &&
          other.userNote == this.userNote &&
          other.dateAdded == this.dateAdded);
}

class BookmarksCompanion extends UpdateCompanion<Bookmark> {
  final Value<int> id;
  final Value<int> bookId;
  final Value<String> cfi;
  final Value<double> progress;
  final Value<String> chapterTitle;
  final Value<String> userNote;
  final Value<DateTime> dateAdded;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.cfi = const Value.absent(),
    this.progress = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.userNote = const Value.absent(),
    this.dateAdded = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    required int bookId,
    required String cfi,
    this.progress = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.userNote = const Value.absent(),
    this.dateAdded = const Value.absent(),
  }) : bookId = Value(bookId),
       cfi = Value(cfi);
  static Insertable<Bookmark> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<String>? cfi,
    Expression<double>? progress,
    Expression<String>? chapterTitle,
    Expression<String>? userNote,
    Expression<DateTime>? dateAdded,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (cfi != null) 'cfi': cfi,
      if (progress != null) 'progress': progress,
      if (chapterTitle != null) 'chapter_title': chapterTitle,
      if (userNote != null) 'user_note': userNote,
      if (dateAdded != null) 'date_added': dateAdded,
    });
  }

  BookmarksCompanion copyWith({
    Value<int>? id,
    Value<int>? bookId,
    Value<String>? cfi,
    Value<double>? progress,
    Value<String>? chapterTitle,
    Value<String>? userNote,
    Value<DateTime>? dateAdded,
  }) {
    return BookmarksCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      cfi: cfi ?? this.cfi,
      progress: progress ?? this.progress,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      userNote: userNote ?? this.userNote,
      dateAdded: dateAdded ?? this.dateAdded,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (cfi.present) {
      map['cfi'] = Variable<String>(cfi.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (chapterTitle.present) {
      map['chapter_title'] = Variable<String>(chapterTitle.value);
    }
    if (userNote.present) {
      map['user_note'] = Variable<String>(userNote.value);
    }
    if (dateAdded.present) {
      map['date_added'] = Variable<DateTime>(dateAdded.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('cfi: $cfi, ')
          ..write('progress: $progress, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('userNote: $userNote, ')
          ..write('dateAdded: $dateAdded')
          ..write(')'))
        .toString();
  }
}

class $HighlightsTable extends Highlights
    with TableInfo<$HighlightsTable, Highlight> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HighlightsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (id)',
    ),
  );
  static const VerificationMeta _cfiRangeMeta = const VerificationMeta(
    'cfiRange',
  );
  @override
  late final GeneratedColumn<String> cfiRange = GeneratedColumn<String>(
    'cfi_range',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedTextMeta = const VerificationMeta(
    'selectedText',
  );
  @override
  late final GeneratedColumn<String> selectedText = GeneratedColumn<String>(
    'selected_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('yellow'),
  );
  static const VerificationMeta _userNoteMeta = const VerificationMeta(
    'userNote',
  );
  @override
  late final GeneratedColumn<String> userNote = GeneratedColumn<String>(
    'user_note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dateAddedMeta = const VerificationMeta(
    'dateAdded',
  );
  @override
  late final GeneratedColumn<DateTime> dateAdded = GeneratedColumn<DateTime>(
    'date_added',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    cfiRange,
    selectedText,
    color,
    userNote,
    dateAdded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'highlights';
  @override
  VerificationContext validateIntegrity(
    Insertable<Highlight> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('cfi_range')) {
      context.handle(
        _cfiRangeMeta,
        cfiRange.isAcceptableOrUnknown(data['cfi_range']!, _cfiRangeMeta),
      );
    } else if (isInserting) {
      context.missing(_cfiRangeMeta);
    }
    if (data.containsKey('selected_text')) {
      context.handle(
        _selectedTextMeta,
        selectedText.isAcceptableOrUnknown(
          data['selected_text']!,
          _selectedTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_selectedTextMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('user_note')) {
      context.handle(
        _userNoteMeta,
        userNote.isAcceptableOrUnknown(data['user_note']!, _userNoteMeta),
      );
    }
    if (data.containsKey('date_added')) {
      context.handle(
        _dateAddedMeta,
        dateAdded.isAcceptableOrUnknown(data['date_added']!, _dateAddedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Highlight map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Highlight(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      )!,
      cfiRange: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cfi_range'],
      )!,
      selectedText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_text'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      userNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_note'],
      )!,
      dateAdded: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_added'],
      )!,
    );
  }

  @override
  $HighlightsTable createAlias(String alias) {
    return $HighlightsTable(attachedDatabase, alias);
  }
}

class Highlight extends DataClass implements Insertable<Highlight> {
  final int id;
  final int bookId;
  final String cfiRange;
  final String selectedText;
  final String color;
  final String userNote;
  final DateTime dateAdded;
  const Highlight({
    required this.id,
    required this.bookId,
    required this.cfiRange,
    required this.selectedText,
    required this.color,
    required this.userNote,
    required this.dateAdded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book_id'] = Variable<int>(bookId);
    map['cfi_range'] = Variable<String>(cfiRange);
    map['selected_text'] = Variable<String>(selectedText);
    map['color'] = Variable<String>(color);
    map['user_note'] = Variable<String>(userNote);
    map['date_added'] = Variable<DateTime>(dateAdded);
    return map;
  }

  HighlightsCompanion toCompanion(bool nullToAbsent) {
    return HighlightsCompanion(
      id: Value(id),
      bookId: Value(bookId),
      cfiRange: Value(cfiRange),
      selectedText: Value(selectedText),
      color: Value(color),
      userNote: Value(userNote),
      dateAdded: Value(dateAdded),
    );
  }

  factory Highlight.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Highlight(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int>(json['bookId']),
      cfiRange: serializer.fromJson<String>(json['cfiRange']),
      selectedText: serializer.fromJson<String>(json['selectedText']),
      color: serializer.fromJson<String>(json['color']),
      userNote: serializer.fromJson<String>(json['userNote']),
      dateAdded: serializer.fromJson<DateTime>(json['dateAdded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookId': serializer.toJson<int>(bookId),
      'cfiRange': serializer.toJson<String>(cfiRange),
      'selectedText': serializer.toJson<String>(selectedText),
      'color': serializer.toJson<String>(color),
      'userNote': serializer.toJson<String>(userNote),
      'dateAdded': serializer.toJson<DateTime>(dateAdded),
    };
  }

  Highlight copyWith({
    int? id,
    int? bookId,
    String? cfiRange,
    String? selectedText,
    String? color,
    String? userNote,
    DateTime? dateAdded,
  }) => Highlight(
    id: id ?? this.id,
    bookId: bookId ?? this.bookId,
    cfiRange: cfiRange ?? this.cfiRange,
    selectedText: selectedText ?? this.selectedText,
    color: color ?? this.color,
    userNote: userNote ?? this.userNote,
    dateAdded: dateAdded ?? this.dateAdded,
  );
  Highlight copyWithCompanion(HighlightsCompanion data) {
    return Highlight(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      cfiRange: data.cfiRange.present ? data.cfiRange.value : this.cfiRange,
      selectedText: data.selectedText.present
          ? data.selectedText.value
          : this.selectedText,
      color: data.color.present ? data.color.value : this.color,
      userNote: data.userNote.present ? data.userNote.value : this.userNote,
      dateAdded: data.dateAdded.present ? data.dateAdded.value : this.dateAdded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Highlight(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('cfiRange: $cfiRange, ')
          ..write('selectedText: $selectedText, ')
          ..write('color: $color, ')
          ..write('userNote: $userNote, ')
          ..write('dateAdded: $dateAdded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    cfiRange,
    selectedText,
    color,
    userNote,
    dateAdded,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Highlight &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.cfiRange == this.cfiRange &&
          other.selectedText == this.selectedText &&
          other.color == this.color &&
          other.userNote == this.userNote &&
          other.dateAdded == this.dateAdded);
}

class HighlightsCompanion extends UpdateCompanion<Highlight> {
  final Value<int> id;
  final Value<int> bookId;
  final Value<String> cfiRange;
  final Value<String> selectedText;
  final Value<String> color;
  final Value<String> userNote;
  final Value<DateTime> dateAdded;
  const HighlightsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.cfiRange = const Value.absent(),
    this.selectedText = const Value.absent(),
    this.color = const Value.absent(),
    this.userNote = const Value.absent(),
    this.dateAdded = const Value.absent(),
  });
  HighlightsCompanion.insert({
    this.id = const Value.absent(),
    required int bookId,
    required String cfiRange,
    required String selectedText,
    this.color = const Value.absent(),
    this.userNote = const Value.absent(),
    this.dateAdded = const Value.absent(),
  }) : bookId = Value(bookId),
       cfiRange = Value(cfiRange),
       selectedText = Value(selectedText);
  static Insertable<Highlight> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<String>? cfiRange,
    Expression<String>? selectedText,
    Expression<String>? color,
    Expression<String>? userNote,
    Expression<DateTime>? dateAdded,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (cfiRange != null) 'cfi_range': cfiRange,
      if (selectedText != null) 'selected_text': selectedText,
      if (color != null) 'color': color,
      if (userNote != null) 'user_note': userNote,
      if (dateAdded != null) 'date_added': dateAdded,
    });
  }

  HighlightsCompanion copyWith({
    Value<int>? id,
    Value<int>? bookId,
    Value<String>? cfiRange,
    Value<String>? selectedText,
    Value<String>? color,
    Value<String>? userNote,
    Value<DateTime>? dateAdded,
  }) {
    return HighlightsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      cfiRange: cfiRange ?? this.cfiRange,
      selectedText: selectedText ?? this.selectedText,
      color: color ?? this.color,
      userNote: userNote ?? this.userNote,
      dateAdded: dateAdded ?? this.dateAdded,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (cfiRange.present) {
      map['cfi_range'] = Variable<String>(cfiRange.value);
    }
    if (selectedText.present) {
      map['selected_text'] = Variable<String>(selectedText.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (userNote.present) {
      map['user_note'] = Variable<String>(userNote.value);
    }
    if (dateAdded.present) {
      map['date_added'] = Variable<DateTime>(dateAdded.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HighlightsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('cfiRange: $cfiRange, ')
          ..write('selectedText: $selectedText, ')
          ..write('color: $color, ')
          ..write('userNote: $userNote, ')
          ..write('dateAdded: $dateAdded')
          ..write(')'))
        .toString();
  }
}

class $PendingBookDatasTable extends PendingBookDatas
    with TableInfo<$PendingBookDatasTable, PendingBookData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingBookDatasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bookKeyMeta = const VerificationMeta(
    'bookKey',
  );
  @override
  late final GeneratedColumn<String> bookKey = GeneratedColumn<String>(
    'book_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataJsonMeta = const VerificationMeta(
    'dataJson',
  );
  @override
  late final GeneratedColumn<String> dataJson = GeneratedColumn<String>(
    'data_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateAddedMeta = const VerificationMeta(
    'dateAdded',
  );
  @override
  late final GeneratedColumn<DateTime> dateAdded = GeneratedColumn<DateTime>(
    'date_added',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, bookKey, dataJson, dateAdded];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_book_datas';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingBookData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_key')) {
      context.handle(
        _bookKeyMeta,
        bookKey.isAcceptableOrUnknown(data['book_key']!, _bookKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_bookKeyMeta);
    }
    if (data.containsKey('data_json')) {
      context.handle(
        _dataJsonMeta,
        dataJson.isAcceptableOrUnknown(data['data_json']!, _dataJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_dataJsonMeta);
    }
    if (data.containsKey('date_added')) {
      context.handle(
        _dateAddedMeta,
        dateAdded.isAcceptableOrUnknown(data['date_added']!, _dateAddedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingBookData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingBookData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_key'],
      )!,
      dataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_json'],
      )!,
      dateAdded: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date_added'],
      )!,
    );
  }

  @override
  $PendingBookDatasTable createAlias(String alias) {
    return $PendingBookDatasTable(attachedDatabase, alias);
  }
}

class PendingBookData extends DataClass implements Insertable<PendingBookData> {
  final int id;

  /// Book identity key: "{bookType}::{normalizedTitle}".
  final String bookKey;

  /// Full book entry JSON blob (bookmarks, highlights, progress, overrides).
  final String dataJson;
  final DateTime dateAdded;
  const PendingBookData({
    required this.id,
    required this.bookKey,
    required this.dataJson,
    required this.dateAdded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book_key'] = Variable<String>(bookKey);
    map['data_json'] = Variable<String>(dataJson);
    map['date_added'] = Variable<DateTime>(dateAdded);
    return map;
  }

  PendingBookDatasCompanion toCompanion(bool nullToAbsent) {
    return PendingBookDatasCompanion(
      id: Value(id),
      bookKey: Value(bookKey),
      dataJson: Value(dataJson),
      dateAdded: Value(dateAdded),
    );
  }

  factory PendingBookData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingBookData(
      id: serializer.fromJson<int>(json['id']),
      bookKey: serializer.fromJson<String>(json['bookKey']),
      dataJson: serializer.fromJson<String>(json['dataJson']),
      dateAdded: serializer.fromJson<DateTime>(json['dateAdded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookKey': serializer.toJson<String>(bookKey),
      'dataJson': serializer.toJson<String>(dataJson),
      'dateAdded': serializer.toJson<DateTime>(dateAdded),
    };
  }

  PendingBookData copyWith({
    int? id,
    String? bookKey,
    String? dataJson,
    DateTime? dateAdded,
  }) => PendingBookData(
    id: id ?? this.id,
    bookKey: bookKey ?? this.bookKey,
    dataJson: dataJson ?? this.dataJson,
    dateAdded: dateAdded ?? this.dateAdded,
  );
  PendingBookData copyWithCompanion(PendingBookDatasCompanion data) {
    return PendingBookData(
      id: data.id.present ? data.id.value : this.id,
      bookKey: data.bookKey.present ? data.bookKey.value : this.bookKey,
      dataJson: data.dataJson.present ? data.dataJson.value : this.dataJson,
      dateAdded: data.dateAdded.present ? data.dateAdded.value : this.dateAdded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingBookData(')
          ..write('id: $id, ')
          ..write('bookKey: $bookKey, ')
          ..write('dataJson: $dataJson, ')
          ..write('dateAdded: $dateAdded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, bookKey, dataJson, dateAdded);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingBookData &&
          other.id == this.id &&
          other.bookKey == this.bookKey &&
          other.dataJson == this.dataJson &&
          other.dateAdded == this.dateAdded);
}

class PendingBookDatasCompanion extends UpdateCompanion<PendingBookData> {
  final Value<int> id;
  final Value<String> bookKey;
  final Value<String> dataJson;
  final Value<DateTime> dateAdded;
  const PendingBookDatasCompanion({
    this.id = const Value.absent(),
    this.bookKey = const Value.absent(),
    this.dataJson = const Value.absent(),
    this.dateAdded = const Value.absent(),
  });
  PendingBookDatasCompanion.insert({
    this.id = const Value.absent(),
    required String bookKey,
    required String dataJson,
    this.dateAdded = const Value.absent(),
  }) : bookKey = Value(bookKey),
       dataJson = Value(dataJson);
  static Insertable<PendingBookData> custom({
    Expression<int>? id,
    Expression<String>? bookKey,
    Expression<String>? dataJson,
    Expression<DateTime>? dateAdded,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookKey != null) 'book_key': bookKey,
      if (dataJson != null) 'data_json': dataJson,
      if (dateAdded != null) 'date_added': dateAdded,
    });
  }

  PendingBookDatasCompanion copyWith({
    Value<int>? id,
    Value<String>? bookKey,
    Value<String>? dataJson,
    Value<DateTime>? dateAdded,
  }) {
    return PendingBookDatasCompanion(
      id: id ?? this.id,
      bookKey: bookKey ?? this.bookKey,
      dataJson: dataJson ?? this.dataJson,
      dateAdded: dateAdded ?? this.dateAdded,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookKey.present) {
      map['book_key'] = Variable<String>(bookKey.value);
    }
    if (dataJson.present) {
      map['data_json'] = Variable<String>(dataJson.value);
    }
    if (dateAdded.present) {
      map['date_added'] = Variable<DateTime>(dateAdded.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingBookDatasCompanion(')
          ..write('id: $id, ')
          ..write('bookKey: $bookKey, ')
          ..write('dataJson: $dataJson, ')
          ..write('dateAdded: $dateAdded')
          ..write(')'))
        .toString();
  }
}

class $ReadingSessionsTable extends ReadingSessions
    with TableInfo<$ReadingSessionsTable, ReadingSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookFormatMeta = const VerificationMeta(
    'bookFormat',
  );
  @override
  late final GeneratedColumn<String> bookFormat = GeneratedColumn<String>(
    'book_format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pagesTurnedMeta = const VerificationMeta(
    'pagesTurned',
  );
  @override
  late final GeneratedColumn<int> pagesTurned = GeneratedColumn<int>(
    'pages_turned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _charactersReadMeta = const VerificationMeta(
    'charactersRead',
  );
  @override
  late final GeneratedColumn<int> charactersRead = GeneratedColumn<int>(
    'characters_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lookupsMeta = const VerificationMeta(
    'lookups',
  );
  @override
  late final GeneratedColumn<int> lookups = GeneratedColumn<int>(
    'lookups',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wordsSavedMeta = const VerificationMeta(
    'wordsSaved',
  );
  @override
  late final GeneratedColumn<int> wordsSaved = GeneratedColumn<int>(
    'words_saved',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    bookFormat,
    startedAt,
    durationMs,
    pagesTurned,
    charactersRead,
    lookups,
    wordsSaved,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    }
    if (data.containsKey('book_format')) {
      context.handle(
        _bookFormatMeta,
        bookFormat.isAcceptableOrUnknown(data['book_format']!, _bookFormatMeta),
      );
    } else if (isInserting) {
      context.missing(_bookFormatMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('pages_turned')) {
      context.handle(
        _pagesTurnedMeta,
        pagesTurned.isAcceptableOrUnknown(
          data['pages_turned']!,
          _pagesTurnedMeta,
        ),
      );
    }
    if (data.containsKey('characters_read')) {
      context.handle(
        _charactersReadMeta,
        charactersRead.isAcceptableOrUnknown(
          data['characters_read']!,
          _charactersReadMeta,
        ),
      );
    }
    if (data.containsKey('lookups')) {
      context.handle(
        _lookupsMeta,
        lookups.isAcceptableOrUnknown(data['lookups']!, _lookupsMeta),
      );
    }
    if (data.containsKey('words_saved')) {
      context.handle(
        _wordsSavedMeta,
        wordsSaved.isAcceptableOrUnknown(data['words_saved']!, _wordsSavedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      ),
      bookFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_format'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      pagesTurned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pages_turned'],
      )!,
      charactersRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}characters_read'],
      )!,
      lookups: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lookups'],
      )!,
      wordsSaved: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}words_saved'],
      )!,
    );
  }

  @override
  $ReadingSessionsTable createAlias(String alias) {
    return $ReadingSessionsTable(attachedDatabase, alias);
  }
}

class ReadingSession extends DataClass implements Insertable<ReadingSession> {
  final int id;
  final int? bookId;
  final String bookFormat;
  final DateTime startedAt;
  final int durationMs;
  final int pagesTurned;
  final int charactersRead;
  final int lookups;
  final int wordsSaved;
  const ReadingSession({
    required this.id,
    this.bookId,
    required this.bookFormat,
    required this.startedAt,
    required this.durationMs,
    required this.pagesTurned,
    required this.charactersRead,
    required this.lookups,
    required this.wordsSaved,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<int>(bookId);
    }
    map['book_format'] = Variable<String>(bookFormat);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['duration_ms'] = Variable<int>(durationMs);
    map['pages_turned'] = Variable<int>(pagesTurned);
    map['characters_read'] = Variable<int>(charactersRead);
    map['lookups'] = Variable<int>(lookups);
    map['words_saved'] = Variable<int>(wordsSaved);
    return map;
  }

  ReadingSessionsCompanion toCompanion(bool nullToAbsent) {
    return ReadingSessionsCompanion(
      id: Value(id),
      bookId: bookId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookId),
      bookFormat: Value(bookFormat),
      startedAt: Value(startedAt),
      durationMs: Value(durationMs),
      pagesTurned: Value(pagesTurned),
      charactersRead: Value(charactersRead),
      lookups: Value(lookups),
      wordsSaved: Value(wordsSaved),
    );
  }

  factory ReadingSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingSession(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int?>(json['bookId']),
      bookFormat: serializer.fromJson<String>(json['bookFormat']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      pagesTurned: serializer.fromJson<int>(json['pagesTurned']),
      charactersRead: serializer.fromJson<int>(json['charactersRead']),
      lookups: serializer.fromJson<int>(json['lookups']),
      wordsSaved: serializer.fromJson<int>(json['wordsSaved']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookId': serializer.toJson<int?>(bookId),
      'bookFormat': serializer.toJson<String>(bookFormat),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'durationMs': serializer.toJson<int>(durationMs),
      'pagesTurned': serializer.toJson<int>(pagesTurned),
      'charactersRead': serializer.toJson<int>(charactersRead),
      'lookups': serializer.toJson<int>(lookups),
      'wordsSaved': serializer.toJson<int>(wordsSaved),
    };
  }

  ReadingSession copyWith({
    int? id,
    Value<int?> bookId = const Value.absent(),
    String? bookFormat,
    DateTime? startedAt,
    int? durationMs,
    int? pagesTurned,
    int? charactersRead,
    int? lookups,
    int? wordsSaved,
  }) => ReadingSession(
    id: id ?? this.id,
    bookId: bookId.present ? bookId.value : this.bookId,
    bookFormat: bookFormat ?? this.bookFormat,
    startedAt: startedAt ?? this.startedAt,
    durationMs: durationMs ?? this.durationMs,
    pagesTurned: pagesTurned ?? this.pagesTurned,
    charactersRead: charactersRead ?? this.charactersRead,
    lookups: lookups ?? this.lookups,
    wordsSaved: wordsSaved ?? this.wordsSaved,
  );
  ReadingSession copyWithCompanion(ReadingSessionsCompanion data) {
    return ReadingSession(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      bookFormat: data.bookFormat.present
          ? data.bookFormat.value
          : this.bookFormat,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      pagesTurned: data.pagesTurned.present
          ? data.pagesTurned.value
          : this.pagesTurned,
      charactersRead: data.charactersRead.present
          ? data.charactersRead.value
          : this.charactersRead,
      lookups: data.lookups.present ? data.lookups.value : this.lookups,
      wordsSaved: data.wordsSaved.present
          ? data.wordsSaved.value
          : this.wordsSaved,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingSession(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('bookFormat: $bookFormat, ')
          ..write('startedAt: $startedAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('pagesTurned: $pagesTurned, ')
          ..write('charactersRead: $charactersRead, ')
          ..write('lookups: $lookups, ')
          ..write('wordsSaved: $wordsSaved')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    bookFormat,
    startedAt,
    durationMs,
    pagesTurned,
    charactersRead,
    lookups,
    wordsSaved,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingSession &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.bookFormat == this.bookFormat &&
          other.startedAt == this.startedAt &&
          other.durationMs == this.durationMs &&
          other.pagesTurned == this.pagesTurned &&
          other.charactersRead == this.charactersRead &&
          other.lookups == this.lookups &&
          other.wordsSaved == this.wordsSaved);
}

class ReadingSessionsCompanion extends UpdateCompanion<ReadingSession> {
  final Value<int> id;
  final Value<int?> bookId;
  final Value<String> bookFormat;
  final Value<DateTime> startedAt;
  final Value<int> durationMs;
  final Value<int> pagesTurned;
  final Value<int> charactersRead;
  final Value<int> lookups;
  final Value<int> wordsSaved;
  const ReadingSessionsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.bookFormat = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.pagesTurned = const Value.absent(),
    this.charactersRead = const Value.absent(),
    this.lookups = const Value.absent(),
    this.wordsSaved = const Value.absent(),
  });
  ReadingSessionsCompanion.insert({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    required String bookFormat,
    required DateTime startedAt,
    required int durationMs,
    this.pagesTurned = const Value.absent(),
    this.charactersRead = const Value.absent(),
    this.lookups = const Value.absent(),
    this.wordsSaved = const Value.absent(),
  }) : bookFormat = Value(bookFormat),
       startedAt = Value(startedAt),
       durationMs = Value(durationMs);
  static Insertable<ReadingSession> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<String>? bookFormat,
    Expression<DateTime>? startedAt,
    Expression<int>? durationMs,
    Expression<int>? pagesTurned,
    Expression<int>? charactersRead,
    Expression<int>? lookups,
    Expression<int>? wordsSaved,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (bookFormat != null) 'book_format': bookFormat,
      if (startedAt != null) 'started_at': startedAt,
      if (durationMs != null) 'duration_ms': durationMs,
      if (pagesTurned != null) 'pages_turned': pagesTurned,
      if (charactersRead != null) 'characters_read': charactersRead,
      if (lookups != null) 'lookups': lookups,
      if (wordsSaved != null) 'words_saved': wordsSaved,
    });
  }

  ReadingSessionsCompanion copyWith({
    Value<int>? id,
    Value<int?>? bookId,
    Value<String>? bookFormat,
    Value<DateTime>? startedAt,
    Value<int>? durationMs,
    Value<int>? pagesTurned,
    Value<int>? charactersRead,
    Value<int>? lookups,
    Value<int>? wordsSaved,
  }) {
    return ReadingSessionsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      bookFormat: bookFormat ?? this.bookFormat,
      startedAt: startedAt ?? this.startedAt,
      durationMs: durationMs ?? this.durationMs,
      pagesTurned: pagesTurned ?? this.pagesTurned,
      charactersRead: charactersRead ?? this.charactersRead,
      lookups: lookups ?? this.lookups,
      wordsSaved: wordsSaved ?? this.wordsSaved,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (bookFormat.present) {
      map['book_format'] = Variable<String>(bookFormat.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (pagesTurned.present) {
      map['pages_turned'] = Variable<int>(pagesTurned.value);
    }
    if (charactersRead.present) {
      map['characters_read'] = Variable<int>(charactersRead.value);
    }
    if (lookups.present) {
      map['lookups'] = Variable<int>(lookups.value);
    }
    if (wordsSaved.present) {
      map['words_saved'] = Variable<int>(wordsSaved.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingSessionsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('bookFormat: $bookFormat, ')
          ..write('startedAt: $startedAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('pagesTurned: $pagesTurned, ')
          ..write('charactersRead: $charactersRead, ')
          ..write('lookups: $lookups, ')
          ..write('wordsSaved: $wordsSaved')
          ..write(')'))
        .toString();
  }
}

class $WordEventsTable extends WordEvents
    with TableInfo<$WordEventsTable, WordEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expressionMeta = const VerificationMeta(
    'expression',
  );
  @override
  late final GeneratedColumn<String> expression = GeneratedColumn<String>(
    'expression',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('other'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    expression,
    source,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('expression')) {
      context.handle(
        _expressionMeta,
        expression.isAcceptableOrUnknown(data['expression']!, _expressionMeta),
      );
    } else if (isInserting) {
      context.missing(_expressionMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WordEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      expression: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expression'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WordEventsTable createAlias(String alias) {
    return $WordEventsTable(attachedDatabase, alias);
  }
}

class WordEvent extends DataClass implements Insertable<WordEvent> {
  final int id;
  final String kind;
  final String expression;
  final String source;
  final DateTime createdAt;
  const WordEvent({
    required this.id,
    required this.kind,
    required this.expression,
    required this.source,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['expression'] = Variable<String>(expression);
    map['source'] = Variable<String>(source);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WordEventsCompanion toCompanion(bool nullToAbsent) {
    return WordEventsCompanion(
      id: Value(id),
      kind: Value(kind),
      expression: Value(expression),
      source: Value(source),
      createdAt: Value(createdAt),
    );
  }

  factory WordEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordEvent(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      expression: serializer.fromJson<String>(json['expression']),
      source: serializer.fromJson<String>(json['source']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'expression': serializer.toJson<String>(expression),
      'source': serializer.toJson<String>(source),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  WordEvent copyWith({
    int? id,
    String? kind,
    String? expression,
    String? source,
    DateTime? createdAt,
  }) => WordEvent(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    expression: expression ?? this.expression,
    source: source ?? this.source,
    createdAt: createdAt ?? this.createdAt,
  );
  WordEvent copyWithCompanion(WordEventsCompanion data) {
    return WordEvent(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      expression: data.expression.present
          ? data.expression.value
          : this.expression,
      source: data.source.present ? data.source.value : this.source,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordEvent(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('expression: $expression, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, expression, source, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordEvent &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.expression == this.expression &&
          other.source == this.source &&
          other.createdAt == this.createdAt);
}

class WordEventsCompanion extends UpdateCompanion<WordEvent> {
  final Value<int> id;
  final Value<String> kind;
  final Value<String> expression;
  final Value<String> source;
  final Value<DateTime> createdAt;
  const WordEventsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.expression = const Value.absent(),
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  WordEventsCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required String expression,
    this.source = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : kind = Value(kind),
       expression = Value(expression);
  static Insertable<WordEvent> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? expression,
    Expression<String>? source,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (expression != null) 'expression': expression,
      if (source != null) 'source': source,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  WordEventsCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<String>? expression,
    Value<String>? source,
    Value<DateTime>? createdAt,
  }) {
    return WordEventsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      expression: expression ?? this.expression,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (expression.present) {
      map['expression'] = Variable<String>(expression.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordEventsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('expression: $expression, ')
          ..write('source: $source, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CollectionsTable extends Collections
    with TableInfo<$CollectionsTable, Collection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, isFavorite];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collections';
  @override
  VerificationContext validateIntegrity(
    Insertable<Collection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Collection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Collection(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
    );
  }

  @override
  $CollectionsTable createAlias(String alias) {
    return $CollectionsTable(attachedDatabase, alias);
  }
}

class Collection extends DataClass implements Insertable<Collection> {
  final int id;
  final String name;

  /// Favorite folders come first on the library page.
  final bool isFavorite;
  const Collection({
    required this.id,
    required this.name,
    required this.isFavorite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['is_favorite'] = Variable<bool>(isFavorite);
    return map;
  }

  CollectionsCompanion toCompanion(bool nullToAbsent) {
    return CollectionsCompanion(
      id: Value(id),
      name: Value(name),
      isFavorite: Value(isFavorite),
    );
  }

  factory Collection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Collection(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'isFavorite': serializer.toJson<bool>(isFavorite),
    };
  }

  Collection copyWith({int? id, String? name, bool? isFavorite}) => Collection(
    id: id ?? this.id,
    name: name ?? this.name,
    isFavorite: isFavorite ?? this.isFavorite,
  );
  Collection copyWithCompanion(CollectionsCompanion data) {
    return Collection(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Collection(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, isFavorite);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Collection &&
          other.id == this.id &&
          other.name == this.name &&
          other.isFavorite == this.isFavorite);
}

class CollectionsCompanion extends UpdateCompanion<Collection> {
  final Value<int> id;
  final Value<String> name;
  final Value<bool> isFavorite;
  const CollectionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isFavorite = const Value.absent(),
  });
  CollectionsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.isFavorite = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Collection> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<bool>? isFavorite,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isFavorite != null) 'is_favorite': isFavorite,
    });
  }

  CollectionsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<bool>? isFavorite,
  }) {
    return CollectionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }
}

class $BookCollectionsTable extends BookCollections
    with TableInfo<$BookCollectionsTable, BookCollection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookCollectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (id)',
    ),
  );
  static const VerificationMeta _collectionIdMeta = const VerificationMeta(
    'collectionId',
  );
  @override
  late final GeneratedColumn<int> collectionId = GeneratedColumn<int>(
    'collection_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES collections (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [bookId, collectionId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_collections';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookCollection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('collection_id')) {
      context.handle(
        _collectionIdMeta,
        collectionId.isAcceptableOrUnknown(
          data['collection_id']!,
          _collectionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_collectionIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, collectionId};
  @override
  BookCollection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookCollection(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}book_id'],
      )!,
      collectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}collection_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $BookCollectionsTable createAlias(String alias) {
    return $BookCollectionsTable(attachedDatabase, alias);
  }
}

class BookCollection extends DataClass implements Insertable<BookCollection> {
  final int bookId;
  final int collectionId;

  /// Manual order within one collection. Rows written before v22 all sit
  /// at 0; the folder grid tie-breaks those by the library sort, so an
  /// un-reordered collection looks exactly as it did.
  final int position;
  const BookCollection({
    required this.bookId,
    required this.collectionId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['collection_id'] = Variable<int>(collectionId);
    map['position'] = Variable<int>(position);
    return map;
  }

  BookCollectionsCompanion toCompanion(bool nullToAbsent) {
    return BookCollectionsCompanion(
      bookId: Value(bookId),
      collectionId: Value(collectionId),
      position: Value(position),
    );
  }

  factory BookCollection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookCollection(
      bookId: serializer.fromJson<int>(json['bookId']),
      collectionId: serializer.fromJson<int>(json['collectionId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<int>(bookId),
      'collectionId': serializer.toJson<int>(collectionId),
      'position': serializer.toJson<int>(position),
    };
  }

  BookCollection copyWith({int? bookId, int? collectionId, int? position}) =>
      BookCollection(
        bookId: bookId ?? this.bookId,
        collectionId: collectionId ?? this.collectionId,
        position: position ?? this.position,
      );
  BookCollection copyWithCompanion(BookCollectionsCompanion data) {
    return BookCollection(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      collectionId: data.collectionId.present
          ? data.collectionId.value
          : this.collectionId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookCollection(')
          ..write('bookId: $bookId, ')
          ..write('collectionId: $collectionId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bookId, collectionId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookCollection &&
          other.bookId == this.bookId &&
          other.collectionId == this.collectionId &&
          other.position == this.position);
}

class BookCollectionsCompanion extends UpdateCompanion<BookCollection> {
  final Value<int> bookId;
  final Value<int> collectionId;
  final Value<int> position;
  final Value<int> rowid;
  const BookCollectionsCompanion({
    this.bookId = const Value.absent(),
    this.collectionId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookCollectionsCompanion.insert({
    required int bookId,
    required int collectionId,
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bookId = Value(bookId),
       collectionId = Value(collectionId);
  static Insertable<BookCollection> custom({
    Expression<int>? bookId,
    Expression<int>? collectionId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (collectionId != null) 'collection_id': collectionId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookCollectionsCompanion copyWith({
    Value<int>? bookId,
    Value<int>? collectionId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return BookCollectionsCompanion(
      bookId: bookId ?? this.bookId,
      collectionId: collectionId ?? this.collectionId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (collectionId.present) {
      map['collection_id'] = Variable<int>(collectionId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookCollectionsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('collectionId: $collectionId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServerConnectionsTable extends ServerConnections
    with TableInfo<$ServerConnectionsTable, ServerConnection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServerConnectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _serverTypeMeta = const VerificationMeta(
    'serverType',
  );
  @override
  late final GeneratedColumn<String> serverType = GeneratedColumn<String>(
    'server_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseUrlMeta = const VerificationMeta(
    'baseUrl',
  );
  @override
  late final GeneratedColumn<String> baseUrl = GeneratedColumn<String>(
    'base_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _allowSelfSignedCertMeta =
      const VerificationMeta('allowSelfSignedCert');
  @override
  late final GeneratedColumn<bool> allowSelfSignedCert = GeneratedColumn<bool>(
    'allow_self_signed_cert',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allow_self_signed_cert" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverType,
    name,
    baseUrl,
    enabled,
    allowSelfSignedCert,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'server_connections';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServerConnection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('server_type')) {
      context.handle(
        _serverTypeMeta,
        serverType.isAcceptableOrUnknown(data['server_type']!, _serverTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_serverTypeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('base_url')) {
      context.handle(
        _baseUrlMeta,
        baseUrl.isAcceptableOrUnknown(data['base_url']!, _baseUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_baseUrlMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('allow_self_signed_cert')) {
      context.handle(
        _allowSelfSignedCertMeta,
        allowSelfSignedCert.isAcceptableOrUnknown(
          data['allow_self_signed_cert']!,
          _allowSelfSignedCertMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServerConnection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServerConnection(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      serverType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_type'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      baseUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_url'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      allowSelfSignedCert: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allow_self_signed_cert'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ServerConnectionsTable createAlias(String alias) {
    return $ServerConnectionsTable(attachedDatabase, alias);
  }
}

class ServerConnection extends DataClass
    implements Insertable<ServerConnection> {
  final int id;

  /// 'komga' or 'kavita'.
  final String serverType;
  final String name;
  final String baseUrl;

  /// Disabled connections (e.g. restored from backup before credentials are
  /// re-entered) are skipped by sync and browse.
  final bool enabled;

  /// Accept a certificate from this server that fails validation (a
  /// self-signed one). Its book downloads then run in the app, not in the
  /// background downloader, which can't make that exception per server.
  final bool allowSelfSignedCert;
  final DateTime createdAt;
  const ServerConnection({
    required this.id,
    required this.serverType,
    required this.name,
    required this.baseUrl,
    required this.enabled,
    required this.allowSelfSignedCert,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['server_type'] = Variable<String>(serverType);
    map['name'] = Variable<String>(name);
    map['base_url'] = Variable<String>(baseUrl);
    map['enabled'] = Variable<bool>(enabled);
    map['allow_self_signed_cert'] = Variable<bool>(allowSelfSignedCert);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ServerConnectionsCompanion toCompanion(bool nullToAbsent) {
    return ServerConnectionsCompanion(
      id: Value(id),
      serverType: Value(serverType),
      name: Value(name),
      baseUrl: Value(baseUrl),
      enabled: Value(enabled),
      allowSelfSignedCert: Value(allowSelfSignedCert),
      createdAt: Value(createdAt),
    );
  }

  factory ServerConnection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServerConnection(
      id: serializer.fromJson<int>(json['id']),
      serverType: serializer.fromJson<String>(json['serverType']),
      name: serializer.fromJson<String>(json['name']),
      baseUrl: serializer.fromJson<String>(json['baseUrl']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      allowSelfSignedCert: serializer.fromJson<bool>(
        json['allowSelfSignedCert'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'serverType': serializer.toJson<String>(serverType),
      'name': serializer.toJson<String>(name),
      'baseUrl': serializer.toJson<String>(baseUrl),
      'enabled': serializer.toJson<bool>(enabled),
      'allowSelfSignedCert': serializer.toJson<bool>(allowSelfSignedCert),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ServerConnection copyWith({
    int? id,
    String? serverType,
    String? name,
    String? baseUrl,
    bool? enabled,
    bool? allowSelfSignedCert,
    DateTime? createdAt,
  }) => ServerConnection(
    id: id ?? this.id,
    serverType: serverType ?? this.serverType,
    name: name ?? this.name,
    baseUrl: baseUrl ?? this.baseUrl,
    enabled: enabled ?? this.enabled,
    allowSelfSignedCert: allowSelfSignedCert ?? this.allowSelfSignedCert,
    createdAt: createdAt ?? this.createdAt,
  );
  ServerConnection copyWithCompanion(ServerConnectionsCompanion data) {
    return ServerConnection(
      id: data.id.present ? data.id.value : this.id,
      serverType: data.serverType.present
          ? data.serverType.value
          : this.serverType,
      name: data.name.present ? data.name.value : this.name,
      baseUrl: data.baseUrl.present ? data.baseUrl.value : this.baseUrl,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      allowSelfSignedCert: data.allowSelfSignedCert.present
          ? data.allowSelfSignedCert.value
          : this.allowSelfSignedCert,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServerConnection(')
          ..write('id: $id, ')
          ..write('serverType: $serverType, ')
          ..write('name: $name, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('enabled: $enabled, ')
          ..write('allowSelfSignedCert: $allowSelfSignedCert, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverType,
    name,
    baseUrl,
    enabled,
    allowSelfSignedCert,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServerConnection &&
          other.id == this.id &&
          other.serverType == this.serverType &&
          other.name == this.name &&
          other.baseUrl == this.baseUrl &&
          other.enabled == this.enabled &&
          other.allowSelfSignedCert == this.allowSelfSignedCert &&
          other.createdAt == this.createdAt);
}

class ServerConnectionsCompanion extends UpdateCompanion<ServerConnection> {
  final Value<int> id;
  final Value<String> serverType;
  final Value<String> name;
  final Value<String> baseUrl;
  final Value<bool> enabled;
  final Value<bool> allowSelfSignedCert;
  final Value<DateTime> createdAt;
  const ServerConnectionsCompanion({
    this.id = const Value.absent(),
    this.serverType = const Value.absent(),
    this.name = const Value.absent(),
    this.baseUrl = const Value.absent(),
    this.enabled = const Value.absent(),
    this.allowSelfSignedCert = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ServerConnectionsCompanion.insert({
    this.id = const Value.absent(),
    required String serverType,
    required String name,
    required String baseUrl,
    this.enabled = const Value.absent(),
    this.allowSelfSignedCert = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : serverType = Value(serverType),
       name = Value(name),
       baseUrl = Value(baseUrl);
  static Insertable<ServerConnection> custom({
    Expression<int>? id,
    Expression<String>? serverType,
    Expression<String>? name,
    Expression<String>? baseUrl,
    Expression<bool>? enabled,
    Expression<bool>? allowSelfSignedCert,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverType != null) 'server_type': serverType,
      if (name != null) 'name': name,
      if (baseUrl != null) 'base_url': baseUrl,
      if (enabled != null) 'enabled': enabled,
      if (allowSelfSignedCert != null)
        'allow_self_signed_cert': allowSelfSignedCert,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ServerConnectionsCompanion copyWith({
    Value<int>? id,
    Value<String>? serverType,
    Value<String>? name,
    Value<String>? baseUrl,
    Value<bool>? enabled,
    Value<bool>? allowSelfSignedCert,
    Value<DateTime>? createdAt,
  }) {
    return ServerConnectionsCompanion(
      id: id ?? this.id,
      serverType: serverType ?? this.serverType,
      name: name ?? this.name,
      baseUrl: baseUrl ?? this.baseUrl,
      enabled: enabled ?? this.enabled,
      allowSelfSignedCert: allowSelfSignedCert ?? this.allowSelfSignedCert,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (serverType.present) {
      map['server_type'] = Variable<String>(serverType.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (baseUrl.present) {
      map['base_url'] = Variable<String>(baseUrl.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (allowSelfSignedCert.present) {
      map['allow_self_signed_cert'] = Variable<bool>(allowSelfSignedCert.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServerConnectionsCompanion(')
          ..write('id: $id, ')
          ..write('serverType: $serverType, ')
          ..write('name: $name, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('enabled: $enabled, ')
          ..write('allowSelfSignedCert: $allowSelfSignedCert, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $DictionaryMediaTable extends DictionaryMedia
    with TableInfo<$DictionaryMediaTable, DictionaryMediaFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DictionaryMediaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dictionaryIdMeta = const VerificationMeta(
    'dictionaryId',
  );
  @override
  late final GeneratedColumn<int> dictionaryId = GeneratedColumn<int>(
    'dictionary_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [dictionaryId, path, bytes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dictionary_media';
  @override
  VerificationContext validateIntegrity(
    Insertable<DictionaryMediaFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dictionary_id')) {
      context.handle(
        _dictionaryIdMeta,
        dictionaryId.isAcceptableOrUnknown(
          data['dictionary_id']!,
          _dictionaryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dictionaryIdMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dictionaryId, path};
  @override
  DictionaryMediaFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DictionaryMediaFile(
      dictionaryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dictionary_id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
    );
  }

  @override
  $DictionaryMediaTable createAlias(String alias) {
    return $DictionaryMediaTable(attachedDatabase, alias);
  }
}

class DictionaryMediaFile extends DataClass
    implements Insertable<DictionaryMediaFile> {
  final int dictionaryId;

  /// Path inside the zip, with `\` normalized to `/` by the repository.
  final String path;
  final Uint8List bytes;
  const DictionaryMediaFile({
    required this.dictionaryId,
    required this.path,
    required this.bytes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dictionary_id'] = Variable<int>(dictionaryId);
    map['path'] = Variable<String>(path);
    map['bytes'] = Variable<Uint8List>(bytes);
    return map;
  }

  DictionaryMediaCompanion toCompanion(bool nullToAbsent) {
    return DictionaryMediaCompanion(
      dictionaryId: Value(dictionaryId),
      path: Value(path),
      bytes: Value(bytes),
    );
  }

  factory DictionaryMediaFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DictionaryMediaFile(
      dictionaryId: serializer.fromJson<int>(json['dictionaryId']),
      path: serializer.fromJson<String>(json['path']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dictionaryId': serializer.toJson<int>(dictionaryId),
      'path': serializer.toJson<String>(path),
      'bytes': serializer.toJson<Uint8List>(bytes),
    };
  }

  DictionaryMediaFile copyWith({
    int? dictionaryId,
    String? path,
    Uint8List? bytes,
  }) => DictionaryMediaFile(
    dictionaryId: dictionaryId ?? this.dictionaryId,
    path: path ?? this.path,
    bytes: bytes ?? this.bytes,
  );
  DictionaryMediaFile copyWithCompanion(DictionaryMediaCompanion data) {
    return DictionaryMediaFile(
      dictionaryId: data.dictionaryId.present
          ? data.dictionaryId.value
          : this.dictionaryId,
      path: data.path.present ? data.path.value : this.path,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DictionaryMediaFile(')
          ..write('dictionaryId: $dictionaryId, ')
          ..write('path: $path, ')
          ..write('bytes: $bytes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(dictionaryId, path, $driftBlobEquality.hash(bytes));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DictionaryMediaFile &&
          other.dictionaryId == this.dictionaryId &&
          other.path == this.path &&
          $driftBlobEquality.equals(other.bytes, this.bytes));
}

class DictionaryMediaCompanion extends UpdateCompanion<DictionaryMediaFile> {
  final Value<int> dictionaryId;
  final Value<String> path;
  final Value<Uint8List> bytes;
  final Value<int> rowid;
  const DictionaryMediaCompanion({
    this.dictionaryId = const Value.absent(),
    this.path = const Value.absent(),
    this.bytes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DictionaryMediaCompanion.insert({
    required int dictionaryId,
    required String path,
    required Uint8List bytes,
    this.rowid = const Value.absent(),
  }) : dictionaryId = Value(dictionaryId),
       path = Value(path),
       bytes = Value(bytes);
  static Insertable<DictionaryMediaFile> custom({
    Expression<int>? dictionaryId,
    Expression<String>? path,
    Expression<Uint8List>? bytes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dictionaryId != null) 'dictionary_id': dictionaryId,
      if (path != null) 'path': path,
      if (bytes != null) 'bytes': bytes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DictionaryMediaCompanion copyWith({
    Value<int>? dictionaryId,
    Value<String>? path,
    Value<Uint8List>? bytes,
    Value<int>? rowid,
  }) {
    return DictionaryMediaCompanion(
      dictionaryId: dictionaryId ?? this.dictionaryId,
      path: path ?? this.path,
      bytes: bytes ?? this.bytes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dictionaryId.present) {
      map['dictionary_id'] = Variable<int>(dictionaryId.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DictionaryMediaCompanion(')
          ..write('dictionaryId: $dictionaryId, ')
          ..write('path: $path, ')
          ..write('bytes: $bytes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LookedUpWordsTable extends LookedUpWords
    with TableInfo<$LookedUpWordsTable, LookedUpWord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LookedUpWordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _expressionMeta = const VerificationMeta(
    'expression',
  );
  @override
  late final GeneratedColumn<String> expression = GeneratedColumn<String>(
    'expression',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _definitionMeta = const VerificationMeta(
    'definition',
  );
  @override
  late final GeneratedColumn<String> definition = GeneratedColumn<String>(
    'definition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sentenceContextMeta = const VerificationMeta(
    'sentenceContext',
  );
  @override
  late final GeneratedColumn<String> sentenceContext = GeneratedColumn<String>(
    'sentence_context',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('other'),
  );
  static const VerificationMeta _lookupCountMeta = const VerificationMeta(
    'lookupCount',
  );
  @override
  late final GeneratedColumn<int> lookupCount = GeneratedColumn<int>(
    'lookup_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _lastLookedUpAtMeta = const VerificationMeta(
    'lastLookedUpAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastLookedUpAt =
      GeneratedColumn<DateTime>(
        'last_looked_up_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    expression,
    reading,
    definition,
    sentenceContext,
    source,
    lookupCount,
    lastLookedUpAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'looked_up_words';
  @override
  VerificationContext validateIntegrity(
    Insertable<LookedUpWord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('expression')) {
      context.handle(
        _expressionMeta,
        expression.isAcceptableOrUnknown(data['expression']!, _expressionMeta),
      );
    } else if (isInserting) {
      context.missing(_expressionMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    }
    if (data.containsKey('definition')) {
      context.handle(
        _definitionMeta,
        definition.isAcceptableOrUnknown(data['definition']!, _definitionMeta),
      );
    }
    if (data.containsKey('sentence_context')) {
      context.handle(
        _sentenceContextMeta,
        sentenceContext.isAcceptableOrUnknown(
          data['sentence_context']!,
          _sentenceContextMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('lookup_count')) {
      context.handle(
        _lookupCountMeta,
        lookupCount.isAcceptableOrUnknown(
          data['lookup_count']!,
          _lookupCountMeta,
        ),
      );
    }
    if (data.containsKey('last_looked_up_at')) {
      context.handle(
        _lastLookedUpAtMeta,
        lastLookedUpAt.isAcceptableOrUnknown(
          data['last_looked_up_at']!,
          _lastLookedUpAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {expression, reading},
  ];
  @override
  LookedUpWord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LookedUpWord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      expression: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expression'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      )!,
      definition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}definition'],
      )!,
      sentenceContext: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sentence_context'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      lookupCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lookup_count'],
      )!,
      lastLookedUpAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_looked_up_at'],
      )!,
    );
  }

  @override
  $LookedUpWordsTable createAlias(String alias) {
    return $LookedUpWordsTable(attachedDatabase, alias);
  }
}

class LookedUpWord extends DataClass implements Insertable<LookedUpWord> {
  final int id;
  final String expression;
  final String reading;

  /// The first definition on one line, cut to a preview. Saving the word and
  /// opening it read the dictionaries again.
  final String definition;

  /// The sentence of the latest lookup that had one.
  final String sentenceContext;

  /// Where the latest lookup was: 'epub' or 'manga', as WordEvents.source.
  final String source;
  final int lookupCount;
  final DateTime lastLookedUpAt;
  const LookedUpWord({
    required this.id,
    required this.expression,
    required this.reading,
    required this.definition,
    required this.sentenceContext,
    required this.source,
    required this.lookupCount,
    required this.lastLookedUpAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['expression'] = Variable<String>(expression);
    map['reading'] = Variable<String>(reading);
    map['definition'] = Variable<String>(definition);
    map['sentence_context'] = Variable<String>(sentenceContext);
    map['source'] = Variable<String>(source);
    map['lookup_count'] = Variable<int>(lookupCount);
    map['last_looked_up_at'] = Variable<DateTime>(lastLookedUpAt);
    return map;
  }

  LookedUpWordsCompanion toCompanion(bool nullToAbsent) {
    return LookedUpWordsCompanion(
      id: Value(id),
      expression: Value(expression),
      reading: Value(reading),
      definition: Value(definition),
      sentenceContext: Value(sentenceContext),
      source: Value(source),
      lookupCount: Value(lookupCount),
      lastLookedUpAt: Value(lastLookedUpAt),
    );
  }

  factory LookedUpWord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LookedUpWord(
      id: serializer.fromJson<int>(json['id']),
      expression: serializer.fromJson<String>(json['expression']),
      reading: serializer.fromJson<String>(json['reading']),
      definition: serializer.fromJson<String>(json['definition']),
      sentenceContext: serializer.fromJson<String>(json['sentenceContext']),
      source: serializer.fromJson<String>(json['source']),
      lookupCount: serializer.fromJson<int>(json['lookupCount']),
      lastLookedUpAt: serializer.fromJson<DateTime>(json['lastLookedUpAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'expression': serializer.toJson<String>(expression),
      'reading': serializer.toJson<String>(reading),
      'definition': serializer.toJson<String>(definition),
      'sentenceContext': serializer.toJson<String>(sentenceContext),
      'source': serializer.toJson<String>(source),
      'lookupCount': serializer.toJson<int>(lookupCount),
      'lastLookedUpAt': serializer.toJson<DateTime>(lastLookedUpAt),
    };
  }

  LookedUpWord copyWith({
    int? id,
    String? expression,
    String? reading,
    String? definition,
    String? sentenceContext,
    String? source,
    int? lookupCount,
    DateTime? lastLookedUpAt,
  }) => LookedUpWord(
    id: id ?? this.id,
    expression: expression ?? this.expression,
    reading: reading ?? this.reading,
    definition: definition ?? this.definition,
    sentenceContext: sentenceContext ?? this.sentenceContext,
    source: source ?? this.source,
    lookupCount: lookupCount ?? this.lookupCount,
    lastLookedUpAt: lastLookedUpAt ?? this.lastLookedUpAt,
  );
  LookedUpWord copyWithCompanion(LookedUpWordsCompanion data) {
    return LookedUpWord(
      id: data.id.present ? data.id.value : this.id,
      expression: data.expression.present
          ? data.expression.value
          : this.expression,
      reading: data.reading.present ? data.reading.value : this.reading,
      definition: data.definition.present
          ? data.definition.value
          : this.definition,
      sentenceContext: data.sentenceContext.present
          ? data.sentenceContext.value
          : this.sentenceContext,
      source: data.source.present ? data.source.value : this.source,
      lookupCount: data.lookupCount.present
          ? data.lookupCount.value
          : this.lookupCount,
      lastLookedUpAt: data.lastLookedUpAt.present
          ? data.lastLookedUpAt.value
          : this.lastLookedUpAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LookedUpWord(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('definition: $definition, ')
          ..write('sentenceContext: $sentenceContext, ')
          ..write('source: $source, ')
          ..write('lookupCount: $lookupCount, ')
          ..write('lastLookedUpAt: $lastLookedUpAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    expression,
    reading,
    definition,
    sentenceContext,
    source,
    lookupCount,
    lastLookedUpAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LookedUpWord &&
          other.id == this.id &&
          other.expression == this.expression &&
          other.reading == this.reading &&
          other.definition == this.definition &&
          other.sentenceContext == this.sentenceContext &&
          other.source == this.source &&
          other.lookupCount == this.lookupCount &&
          other.lastLookedUpAt == this.lastLookedUpAt);
}

class LookedUpWordsCompanion extends UpdateCompanion<LookedUpWord> {
  final Value<int> id;
  final Value<String> expression;
  final Value<String> reading;
  final Value<String> definition;
  final Value<String> sentenceContext;
  final Value<String> source;
  final Value<int> lookupCount;
  final Value<DateTime> lastLookedUpAt;
  const LookedUpWordsCompanion({
    this.id = const Value.absent(),
    this.expression = const Value.absent(),
    this.reading = const Value.absent(),
    this.definition = const Value.absent(),
    this.sentenceContext = const Value.absent(),
    this.source = const Value.absent(),
    this.lookupCount = const Value.absent(),
    this.lastLookedUpAt = const Value.absent(),
  });
  LookedUpWordsCompanion.insert({
    this.id = const Value.absent(),
    required String expression,
    this.reading = const Value.absent(),
    this.definition = const Value.absent(),
    this.sentenceContext = const Value.absent(),
    this.source = const Value.absent(),
    this.lookupCount = const Value.absent(),
    this.lastLookedUpAt = const Value.absent(),
  }) : expression = Value(expression);
  static Insertable<LookedUpWord> custom({
    Expression<int>? id,
    Expression<String>? expression,
    Expression<String>? reading,
    Expression<String>? definition,
    Expression<String>? sentenceContext,
    Expression<String>? source,
    Expression<int>? lookupCount,
    Expression<DateTime>? lastLookedUpAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expression != null) 'expression': expression,
      if (reading != null) 'reading': reading,
      if (definition != null) 'definition': definition,
      if (sentenceContext != null) 'sentence_context': sentenceContext,
      if (source != null) 'source': source,
      if (lookupCount != null) 'lookup_count': lookupCount,
      if (lastLookedUpAt != null) 'last_looked_up_at': lastLookedUpAt,
    });
  }

  LookedUpWordsCompanion copyWith({
    Value<int>? id,
    Value<String>? expression,
    Value<String>? reading,
    Value<String>? definition,
    Value<String>? sentenceContext,
    Value<String>? source,
    Value<int>? lookupCount,
    Value<DateTime>? lastLookedUpAt,
  }) {
    return LookedUpWordsCompanion(
      id: id ?? this.id,
      expression: expression ?? this.expression,
      reading: reading ?? this.reading,
      definition: definition ?? this.definition,
      sentenceContext: sentenceContext ?? this.sentenceContext,
      source: source ?? this.source,
      lookupCount: lookupCount ?? this.lookupCount,
      lastLookedUpAt: lastLookedUpAt ?? this.lastLookedUpAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (expression.present) {
      map['expression'] = Variable<String>(expression.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
    }
    if (definition.present) {
      map['definition'] = Variable<String>(definition.value);
    }
    if (sentenceContext.present) {
      map['sentence_context'] = Variable<String>(sentenceContext.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (lookupCount.present) {
      map['lookup_count'] = Variable<int>(lookupCount.value);
    }
    if (lastLookedUpAt.present) {
      map['last_looked_up_at'] = Variable<DateTime>(lastLookedUpAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LookedUpWordsCompanion(')
          ..write('id: $id, ')
          ..write('expression: $expression, ')
          ..write('reading: $reading, ')
          ..write('definition: $definition, ')
          ..write('sentenceContext: $sentenceContext, ')
          ..write('source: $source, ')
          ..write('lookupCount: $lookupCount, ')
          ..write('lastLookedUpAt: $lastLookedUpAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BooksTable books = $BooksTable(this);
  late final $SavedWordsTable savedWords = $SavedWordsTable(this);
  late final $DictionaryMetasTable dictionaryMetas = $DictionaryMetasTable(
    this,
  );
  late final $DictionaryEntriesTable dictionaryEntries =
      $DictionaryEntriesTable(this);
  late final $PitchAccentsTable pitchAccents = $PitchAccentsTable(this);
  late final $FrequenciesTable frequencies = $FrequenciesTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $HighlightsTable highlights = $HighlightsTable(this);
  late final $PendingBookDatasTable pendingBookDatas = $PendingBookDatasTable(
    this,
  );
  late final $ReadingSessionsTable readingSessions = $ReadingSessionsTable(
    this,
  );
  late final $WordEventsTable wordEvents = $WordEventsTable(this);
  late final $CollectionsTable collections = $CollectionsTable(this);
  late final $BookCollectionsTable bookCollections = $BookCollectionsTable(
    this,
  );
  late final $ServerConnectionsTable serverConnections =
      $ServerConnectionsTable(this);
  late final $DictionaryMediaTable dictionaryMedia = $DictionaryMediaTable(
    this,
  );
  late final $LookedUpWordsTable lookedUpWords = $LookedUpWordsTable(this);
  late final Index idxExprDictid = Index(
    'idx_expr_dictid',
    'CREATE INDEX idx_expr_dictid ON dictionary_entries (expression, dictionary_id)',
  );
  late final Index idxReadDictid = Index(
    'idx_read_dictid',
    'CREATE INDEX idx_read_dictid ON dictionary_entries (reading, dictionary_id)',
  );
  late final Index idxPitchExpression = Index(
    'idx_pitch_expression',
    'CREATE INDEX idx_pitch_expression ON pitch_accents (expression)',
  );
  late final Index idxPitchReading = Index(
    'idx_pitch_reading',
    'CREATE INDEX idx_pitch_reading ON pitch_accents (reading)',
  );
  late final Index idxPitchExprDictid = Index(
    'idx_pitch_expr_dictid',
    'CREATE INDEX idx_pitch_expr_dictid ON pitch_accents (expression, dictionary_id)',
  );
  late final Index idxFreqExprRank = Index(
    'idx_freq_expr_rank',
    'CREATE INDEX idx_freq_expr_rank ON frequencies (expression, reading, frequency_rank, dictionary_id)',
  );
  late final Index idxFreqReadRank = Index(
    'idx_freq_read_rank',
    'CREATE INDEX idx_freq_read_rank ON frequencies (reading, frequency_rank, dictionary_id)',
  );
  late final Index idxFreqVeryCommon = Index(
    'idx_freq_very_common',
    'CREATE INDEX idx_freq_very_common ON frequencies (expression, reading, frequency_rank, dictionary_id) WHERE frequency_rank <= 5000',
  );
  late final Index idxLookedUpRecent = Index(
    'idx_looked_up_recent',
    'CREATE INDEX idx_looked_up_recent ON looked_up_words (last_looked_up_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    books,
    savedWords,
    dictionaryMetas,
    dictionaryEntries,
    pitchAccents,
    frequencies,
    bookmarks,
    highlights,
    pendingBookDatas,
    readingSessions,
    wordEvents,
    collections,
    bookCollections,
    serverConnections,
    dictionaryMedia,
    lookedUpWords,
    idxExprDictid,
    idxReadDictid,
    idxPitchExpression,
    idxPitchReading,
    idxPitchExprDictid,
    idxFreqExprRank,
    idxFreqReadRank,
    idxFreqVeryCommon,
    idxLookedUpRecent,
  ];
}

typedef $$BooksTableCreateCompanionBuilder =
    BooksCompanion Function({
      Value<int> id,
      required String title,
      required String filePath,
      Value<String> bookType,
      Value<String?> coverImagePath,
      Value<int> totalPages,
      Value<String?> lastReadCfi,
      Value<double> readProgress,
      Value<DateTime> dateAdded,
      Value<DateTime?> lastReadAt,
      Value<String?> language,
      Value<String?> pageProgressionDirection,
      Value<String?> primaryWritingMode,
      Value<bool?> hasVerticalCss,
      Value<bool?> overrideVerticalText,
      Value<String?> overrideReadingDirection,
      Value<String?> furiganaMode,
      Value<int?> serverConnectionId,
      Value<String?> remoteIds,
      Value<DateTime?> lastSyncedAt,
      Value<String?> lastReadHref,
      Value<double?> lastReadProgression,
      Value<String?> sourceId,
      Value<String?> sourceFingerprint,
      Value<bool?> mangaSpreadShift,
      Value<String?> mangaViewMode,
      Value<bool> isFavorite,
    });
typedef $$BooksTableUpdateCompanionBuilder =
    BooksCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> filePath,
      Value<String> bookType,
      Value<String?> coverImagePath,
      Value<int> totalPages,
      Value<String?> lastReadCfi,
      Value<double> readProgress,
      Value<DateTime> dateAdded,
      Value<DateTime?> lastReadAt,
      Value<String?> language,
      Value<String?> pageProgressionDirection,
      Value<String?> primaryWritingMode,
      Value<bool?> hasVerticalCss,
      Value<bool?> overrideVerticalText,
      Value<String?> overrideReadingDirection,
      Value<String?> furiganaMode,
      Value<int?> serverConnectionId,
      Value<String?> remoteIds,
      Value<DateTime?> lastSyncedAt,
      Value<String?> lastReadHref,
      Value<double?> lastReadProgression,
      Value<String?> sourceId,
      Value<String?> sourceFingerprint,
      Value<bool?> mangaSpreadShift,
      Value<String?> mangaViewMode,
      Value<bool> isFavorite,
    });

final class $$BooksTableReferences
    extends BaseReferences<_$AppDatabase, $BooksTable, Book> {
  $$BooksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BookmarksTable, List<Bookmark>>
  _bookmarksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bookmarks,
    aliasName: $_aliasNameGenerator(db.books.id, db.bookmarks.bookId),
  );

  $$BookmarksTableProcessedTableManager get bookmarksRefs {
    final manager = $$BookmarksTableTableManager(
      $_db,
      $_db.bookmarks,
    ).filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_bookmarksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$HighlightsTable, List<Highlight>>
  _highlightsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.highlights,
    aliasName: $_aliasNameGenerator(db.books.id, db.highlights.bookId),
  );

  $$HighlightsTableProcessedTableManager get highlightsRefs {
    final manager = $$HighlightsTableTableManager(
      $_db,
      $_db.highlights,
    ).filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_highlightsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BookCollectionsTable, List<BookCollection>>
  _bookCollectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bookCollections,
    aliasName: $_aliasNameGenerator(db.books.id, db.bookCollections.bookId),
  );

  $$BookCollectionsTableProcessedTableManager get bookCollectionsRefs {
    final manager = $$BookCollectionsTableTableManager(
      $_db,
      $_db.bookCollections,
    ).filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bookCollectionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BooksTableFilterComposer extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookType => $composableBuilder(
    column: $table.bookType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverImagePath => $composableBuilder(
    column: $table.coverImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPages => $composableBuilder(
    column: $table.totalPages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastReadCfi => $composableBuilder(
    column: $table.lastReadCfi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get readProgress => $composableBuilder(
    column: $table.readProgress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateAdded => $composableBuilder(
    column: $table.dateAdded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pageProgressionDirection => $composableBuilder(
    column: $table.pageProgressionDirection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryWritingMode => $composableBuilder(
    column: $table.primaryWritingMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasVerticalCss => $composableBuilder(
    column: $table.hasVerticalCss,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get overrideVerticalText => $composableBuilder(
    column: $table.overrideVerticalText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overrideReadingDirection => $composableBuilder(
    column: $table.overrideReadingDirection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get furiganaMode => $composableBuilder(
    column: $table.furiganaMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverConnectionId => $composableBuilder(
    column: $table.serverConnectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteIds => $composableBuilder(
    column: $table.remoteIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastReadHref => $composableBuilder(
    column: $table.lastReadHref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lastReadProgression => $composableBuilder(
    column: $table.lastReadProgression,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceFingerprint => $composableBuilder(
    column: $table.sourceFingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get mangaSpreadShift => $composableBuilder(
    column: $table.mangaSpreadShift,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mangaViewMode => $composableBuilder(
    column: $table.mangaViewMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> bookmarksRefs(
    Expression<bool> Function($$BookmarksTableFilterComposer f) f,
  ) {
    final $$BookmarksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookmarks,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableFilterComposer(
            $db: $db,
            $table: $db.bookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> highlightsRefs(
    Expression<bool> Function($$HighlightsTableFilterComposer f) f,
  ) {
    final $$HighlightsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.highlights,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HighlightsTableFilterComposer(
            $db: $db,
            $table: $db.highlights,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bookCollectionsRefs(
    Expression<bool> Function($$BookCollectionsTableFilterComposer f) f,
  ) {
    final $$BookCollectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookCollections,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookCollectionsTableFilterComposer(
            $db: $db,
            $table: $db.bookCollections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BooksTableOrderingComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookType => $composableBuilder(
    column: $table.bookType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverImagePath => $composableBuilder(
    column: $table.coverImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPages => $composableBuilder(
    column: $table.totalPages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastReadCfi => $composableBuilder(
    column: $table.lastReadCfi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get readProgress => $composableBuilder(
    column: $table.readProgress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateAdded => $composableBuilder(
    column: $table.dateAdded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pageProgressionDirection => $composableBuilder(
    column: $table.pageProgressionDirection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryWritingMode => $composableBuilder(
    column: $table.primaryWritingMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasVerticalCss => $composableBuilder(
    column: $table.hasVerticalCss,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get overrideVerticalText => $composableBuilder(
    column: $table.overrideVerticalText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overrideReadingDirection => $composableBuilder(
    column: $table.overrideReadingDirection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get furiganaMode => $composableBuilder(
    column: $table.furiganaMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverConnectionId => $composableBuilder(
    column: $table.serverConnectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteIds => $composableBuilder(
    column: $table.remoteIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastReadHref => $composableBuilder(
    column: $table.lastReadHref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lastReadProgression => $composableBuilder(
    column: $table.lastReadProgression,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceFingerprint => $composableBuilder(
    column: $table.sourceFingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get mangaSpreadShift => $composableBuilder(
    column: $table.mangaSpreadShift,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mangaViewMode => $composableBuilder(
    column: $table.mangaViewMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get bookType =>
      $composableBuilder(column: $table.bookType, builder: (column) => column);

  GeneratedColumn<String> get coverImagePath => $composableBuilder(
    column: $table.coverImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalPages => $composableBuilder(
    column: $table.totalPages,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastReadCfi => $composableBuilder(
    column: $table.lastReadCfi,
    builder: (column) => column,
  );

  GeneratedColumn<double> get readProgress => $composableBuilder(
    column: $table.readProgress,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateAdded =>
      $composableBuilder(column: $table.dateAdded, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get pageProgressionDirection => $composableBuilder(
    column: $table.pageProgressionDirection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get primaryWritingMode => $composableBuilder(
    column: $table.primaryWritingMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasVerticalCss => $composableBuilder(
    column: $table.hasVerticalCss,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get overrideVerticalText => $composableBuilder(
    column: $table.overrideVerticalText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get overrideReadingDirection => $composableBuilder(
    column: $table.overrideReadingDirection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get furiganaMode => $composableBuilder(
    column: $table.furiganaMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverConnectionId => $composableBuilder(
    column: $table.serverConnectionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remoteIds =>
      $composableBuilder(column: $table.remoteIds, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastReadHref => $composableBuilder(
    column: $table.lastReadHref,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lastReadProgression => $composableBuilder(
    column: $table.lastReadProgression,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get sourceFingerprint => $composableBuilder(
    column: $table.sourceFingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get mangaSpreadShift => $composableBuilder(
    column: $table.mangaSpreadShift,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mangaViewMode => $composableBuilder(
    column: $table.mangaViewMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  Expression<T> bookmarksRefs<T extends Object>(
    Expression<T> Function($$BookmarksTableAnnotationComposer a) f,
  ) {
    final $$BookmarksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookmarks,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableAnnotationComposer(
            $db: $db,
            $table: $db.bookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> highlightsRefs<T extends Object>(
    Expression<T> Function($$HighlightsTableAnnotationComposer a) f,
  ) {
    final $$HighlightsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.highlights,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HighlightsTableAnnotationComposer(
            $db: $db,
            $table: $db.highlights,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bookCollectionsRefs<T extends Object>(
    Expression<T> Function($$BookCollectionsTableAnnotationComposer a) f,
  ) {
    final $$BookCollectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookCollections,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookCollectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.bookCollections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BooksTable,
          Book,
          $$BooksTableFilterComposer,
          $$BooksTableOrderingComposer,
          $$BooksTableAnnotationComposer,
          $$BooksTableCreateCompanionBuilder,
          $$BooksTableUpdateCompanionBuilder,
          (Book, $$BooksTableReferences),
          Book,
          PrefetchHooks Function({
            bool bookmarksRefs,
            bool highlightsRefs,
            bool bookCollectionsRefs,
          })
        > {
  $$BooksTableTableManager(_$AppDatabase db, $BooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> bookType = const Value.absent(),
                Value<String?> coverImagePath = const Value.absent(),
                Value<int> totalPages = const Value.absent(),
                Value<String?> lastReadCfi = const Value.absent(),
                Value<double> readProgress = const Value.absent(),
                Value<DateTime> dateAdded = const Value.absent(),
                Value<DateTime?> lastReadAt = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<String?> pageProgressionDirection = const Value.absent(),
                Value<String?> primaryWritingMode = const Value.absent(),
                Value<bool?> hasVerticalCss = const Value.absent(),
                Value<bool?> overrideVerticalText = const Value.absent(),
                Value<String?> overrideReadingDirection = const Value.absent(),
                Value<String?> furiganaMode = const Value.absent(),
                Value<int?> serverConnectionId = const Value.absent(),
                Value<String?> remoteIds = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<String?> lastReadHref = const Value.absent(),
                Value<double?> lastReadProgression = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<String?> sourceFingerprint = const Value.absent(),
                Value<bool?> mangaSpreadShift = const Value.absent(),
                Value<String?> mangaViewMode = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
              }) => BooksCompanion(
                id: id,
                title: title,
                filePath: filePath,
                bookType: bookType,
                coverImagePath: coverImagePath,
                totalPages: totalPages,
                lastReadCfi: lastReadCfi,
                readProgress: readProgress,
                dateAdded: dateAdded,
                lastReadAt: lastReadAt,
                language: language,
                pageProgressionDirection: pageProgressionDirection,
                primaryWritingMode: primaryWritingMode,
                hasVerticalCss: hasVerticalCss,
                overrideVerticalText: overrideVerticalText,
                overrideReadingDirection: overrideReadingDirection,
                furiganaMode: furiganaMode,
                serverConnectionId: serverConnectionId,
                remoteIds: remoteIds,
                lastSyncedAt: lastSyncedAt,
                lastReadHref: lastReadHref,
                lastReadProgression: lastReadProgression,
                sourceId: sourceId,
                sourceFingerprint: sourceFingerprint,
                mangaSpreadShift: mangaSpreadShift,
                mangaViewMode: mangaViewMode,
                isFavorite: isFavorite,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String filePath,
                Value<String> bookType = const Value.absent(),
                Value<String?> coverImagePath = const Value.absent(),
                Value<int> totalPages = const Value.absent(),
                Value<String?> lastReadCfi = const Value.absent(),
                Value<double> readProgress = const Value.absent(),
                Value<DateTime> dateAdded = const Value.absent(),
                Value<DateTime?> lastReadAt = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<String?> pageProgressionDirection = const Value.absent(),
                Value<String?> primaryWritingMode = const Value.absent(),
                Value<bool?> hasVerticalCss = const Value.absent(),
                Value<bool?> overrideVerticalText = const Value.absent(),
                Value<String?> overrideReadingDirection = const Value.absent(),
                Value<String?> furiganaMode = const Value.absent(),
                Value<int?> serverConnectionId = const Value.absent(),
                Value<String?> remoteIds = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<String?> lastReadHref = const Value.absent(),
                Value<double?> lastReadProgression = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<String?> sourceFingerprint = const Value.absent(),
                Value<bool?> mangaSpreadShift = const Value.absent(),
                Value<String?> mangaViewMode = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
              }) => BooksCompanion.insert(
                id: id,
                title: title,
                filePath: filePath,
                bookType: bookType,
                coverImagePath: coverImagePath,
                totalPages: totalPages,
                lastReadCfi: lastReadCfi,
                readProgress: readProgress,
                dateAdded: dateAdded,
                lastReadAt: lastReadAt,
                language: language,
                pageProgressionDirection: pageProgressionDirection,
                primaryWritingMode: primaryWritingMode,
                hasVerticalCss: hasVerticalCss,
                overrideVerticalText: overrideVerticalText,
                overrideReadingDirection: overrideReadingDirection,
                furiganaMode: furiganaMode,
                serverConnectionId: serverConnectionId,
                remoteIds: remoteIds,
                lastSyncedAt: lastSyncedAt,
                lastReadHref: lastReadHref,
                lastReadProgression: lastReadProgression,
                sourceId: sourceId,
                sourceFingerprint: sourceFingerprint,
                mangaSpreadShift: mangaSpreadShift,
                mangaViewMode: mangaViewMode,
                isFavorite: isFavorite,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$BooksTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                bookmarksRefs = false,
                highlightsRefs = false,
                bookCollectionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (bookmarksRefs) db.bookmarks,
                    if (highlightsRefs) db.highlights,
                    if (bookCollectionsRefs) db.bookCollections,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (bookmarksRefs)
                        await $_getPrefetchedData<Book, $BooksTable, Bookmark>(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._bookmarksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).bookmarksRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.bookId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (highlightsRefs)
                        await $_getPrefetchedData<Book, $BooksTable, Highlight>(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._highlightsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).highlightsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.bookId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (bookCollectionsRefs)
                        await $_getPrefetchedData<
                          Book,
                          $BooksTable,
                          BookCollection
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._bookCollectionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).bookCollectionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.bookId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BooksTable,
      Book,
      $$BooksTableFilterComposer,
      $$BooksTableOrderingComposer,
      $$BooksTableAnnotationComposer,
      $$BooksTableCreateCompanionBuilder,
      $$BooksTableUpdateCompanionBuilder,
      (Book, $$BooksTableReferences),
      Book,
      PrefetchHooks Function({
        bool bookmarksRefs,
        bool highlightsRefs,
        bool bookCollectionsRefs,
      })
    >;
typedef $$SavedWordsTableCreateCompanionBuilder =
    SavedWordsCompanion Function({
      Value<int> id,
      required String expression,
      Value<String> reading,
      required String glossaries,
      Value<String> sentenceContext,
      Value<DateTime> dateAdded,
    });
typedef $$SavedWordsTableUpdateCompanionBuilder =
    SavedWordsCompanion Function({
      Value<int> id,
      Value<String> expression,
      Value<String> reading,
      Value<String> glossaries,
      Value<String> sentenceContext,
      Value<DateTime> dateAdded,
    });

class $$SavedWordsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedWordsTable> {
  $$SavedWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get glossaries => $composableBuilder(
    column: $table.glossaries,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sentenceContext => $composableBuilder(
    column: $table.sentenceContext,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateAdded => $composableBuilder(
    column: $table.dateAdded,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedWordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedWordsTable> {
  $$SavedWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get glossaries => $composableBuilder(
    column: $table.glossaries,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sentenceContext => $composableBuilder(
    column: $table.sentenceContext,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateAdded => $composableBuilder(
    column: $table.dateAdded,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedWordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedWordsTable> {
  $$SavedWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<String> get glossaries => $composableBuilder(
    column: $table.glossaries,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sentenceContext => $composableBuilder(
    column: $table.sentenceContext,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get dateAdded =>
      $composableBuilder(column: $table.dateAdded, builder: (column) => column);
}

class $$SavedWordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedWordsTable,
          SavedWord,
          $$SavedWordsTableFilterComposer,
          $$SavedWordsTableOrderingComposer,
          $$SavedWordsTableAnnotationComposer,
          $$SavedWordsTableCreateCompanionBuilder,
          $$SavedWordsTableUpdateCompanionBuilder,
          (
            SavedWord,
            BaseReferences<_$AppDatabase, $SavedWordsTable, SavedWord>,
          ),
          SavedWord,
          PrefetchHooks Function()
        > {
  $$SavedWordsTableTableManager(_$AppDatabase db, $SavedWordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> expression = const Value.absent(),
                Value<String> reading = const Value.absent(),
                Value<String> glossaries = const Value.absent(),
                Value<String> sentenceContext = const Value.absent(),
                Value<DateTime> dateAdded = const Value.absent(),
              }) => SavedWordsCompanion(
                id: id,
                expression: expression,
                reading: reading,
                glossaries: glossaries,
                sentenceContext: sentenceContext,
                dateAdded: dateAdded,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String expression,
                Value<String> reading = const Value.absent(),
                required String glossaries,
                Value<String> sentenceContext = const Value.absent(),
                Value<DateTime> dateAdded = const Value.absent(),
              }) => SavedWordsCompanion.insert(
                id: id,
                expression: expression,
                reading: reading,
                glossaries: glossaries,
                sentenceContext: sentenceContext,
                dateAdded: dateAdded,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedWordsTable,
      SavedWord,
      $$SavedWordsTableFilterComposer,
      $$SavedWordsTableOrderingComposer,
      $$SavedWordsTableAnnotationComposer,
      $$SavedWordsTableCreateCompanionBuilder,
      $$SavedWordsTableUpdateCompanionBuilder,
      (SavedWord, BaseReferences<_$AppDatabase, $SavedWordsTable, SavedWord>),
      SavedWord,
      PrefetchHooks Function()
    >;
typedef $$DictionaryMetasTableCreateCompanionBuilder =
    DictionaryMetasCompanion Function({
      Value<int> id,
      required String name,
      Value<bool> isEnabled,
      Value<DateTime> dateImported,
      Value<int> sortOrder,
      Value<bool> isHidden,
      Value<String?> revision,
    });
typedef $$DictionaryMetasTableUpdateCompanionBuilder =
    DictionaryMetasCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<bool> isEnabled,
      Value<DateTime> dateImported,
      Value<int> sortOrder,
      Value<bool> isHidden,
      Value<String?> revision,
    });

class $$DictionaryMetasTableFilterComposer
    extends Composer<_$AppDatabase, $DictionaryMetasTable> {
  $$DictionaryMetasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateImported => $composableBuilder(
    column: $table.dateImported,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DictionaryMetasTableOrderingComposer
    extends Composer<_$AppDatabase, $DictionaryMetasTable> {
  $$DictionaryMetasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateImported => $composableBuilder(
    column: $table.dateImported,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isHidden => $composableBuilder(
    column: $table.isHidden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DictionaryMetasTableAnnotationComposer
    extends Composer<_$AppDatabase, $DictionaryMetasTable> {
  $$DictionaryMetasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<DateTime> get dateImported => $composableBuilder(
    column: $table.dateImported,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isHidden =>
      $composableBuilder(column: $table.isHidden, builder: (column) => column);

  GeneratedColumn<String> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);
}

class $$DictionaryMetasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DictionaryMetasTable,
          DictionaryMeta,
          $$DictionaryMetasTableFilterComposer,
          $$DictionaryMetasTableOrderingComposer,
          $$DictionaryMetasTableAnnotationComposer,
          $$DictionaryMetasTableCreateCompanionBuilder,
          $$DictionaryMetasTableUpdateCompanionBuilder,
          (
            DictionaryMeta,
            BaseReferences<
              _$AppDatabase,
              $DictionaryMetasTable,
              DictionaryMeta
            >,
          ),
          DictionaryMeta,
          PrefetchHooks Function()
        > {
  $$DictionaryMetasTableTableManager(
    _$AppDatabase db,
    $DictionaryMetasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DictionaryMetasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DictionaryMetasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DictionaryMetasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<DateTime> dateImported = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<String?> revision = const Value.absent(),
              }) => DictionaryMetasCompanion(
                id: id,
                name: name,
                isEnabled: isEnabled,
                dateImported: dateImported,
                sortOrder: sortOrder,
                isHidden: isHidden,
                revision: revision,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<bool> isEnabled = const Value.absent(),
                Value<DateTime> dateImported = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isHidden = const Value.absent(),
                Value<String?> revision = const Value.absent(),
              }) => DictionaryMetasCompanion.insert(
                id: id,
                name: name,
                isEnabled: isEnabled,
                dateImported: dateImported,
                sortOrder: sortOrder,
                isHidden: isHidden,
                revision: revision,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DictionaryMetasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DictionaryMetasTable,
      DictionaryMeta,
      $$DictionaryMetasTableFilterComposer,
      $$DictionaryMetasTableOrderingComposer,
      $$DictionaryMetasTableAnnotationComposer,
      $$DictionaryMetasTableCreateCompanionBuilder,
      $$DictionaryMetasTableUpdateCompanionBuilder,
      (
        DictionaryMeta,
        BaseReferences<_$AppDatabase, $DictionaryMetasTable, DictionaryMeta>,
      ),
      DictionaryMeta,
      PrefetchHooks Function()
    >;
typedef $$DictionaryEntriesTableCreateCompanionBuilder =
    DictionaryEntriesCompanion Function({
      Value<int> id,
      required String expression,
      Value<String> reading,
      Value<String> entryKind,
      Value<String> kanjiOnyomi,
      Value<String> kanjiKunyomi,
      Value<String> definitionTags,
      Value<String> rules,
      Value<String> termTags,
      required String glossaries,
      Value<String> searchText,
      required int dictionaryId,
    });
typedef $$DictionaryEntriesTableUpdateCompanionBuilder =
    DictionaryEntriesCompanion Function({
      Value<int> id,
      Value<String> expression,
      Value<String> reading,
      Value<String> entryKind,
      Value<String> kanjiOnyomi,
      Value<String> kanjiKunyomi,
      Value<String> definitionTags,
      Value<String> rules,
      Value<String> termTags,
      Value<String> glossaries,
      Value<String> searchText,
      Value<int> dictionaryId,
    });

class $$DictionaryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $DictionaryEntriesTable> {
  $$DictionaryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryKind => $composableBuilder(
    column: $table.entryKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kanjiOnyomi => $composableBuilder(
    column: $table.kanjiOnyomi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kanjiKunyomi => $composableBuilder(
    column: $table.kanjiKunyomi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definitionTags => $composableBuilder(
    column: $table.definitionTags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rules => $composableBuilder(
    column: $table.rules,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get termTags => $composableBuilder(
    column: $table.termTags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get glossaries => $composableBuilder(
    column: $table.glossaries,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dictionaryId => $composableBuilder(
    column: $table.dictionaryId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DictionaryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $DictionaryEntriesTable> {
  $$DictionaryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryKind => $composableBuilder(
    column: $table.entryKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kanjiOnyomi => $composableBuilder(
    column: $table.kanjiOnyomi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kanjiKunyomi => $composableBuilder(
    column: $table.kanjiKunyomi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definitionTags => $composableBuilder(
    column: $table.definitionTags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rules => $composableBuilder(
    column: $table.rules,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get termTags => $composableBuilder(
    column: $table.termTags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get glossaries => $composableBuilder(
    column: $table.glossaries,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dictionaryId => $composableBuilder(
    column: $table.dictionaryId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DictionaryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DictionaryEntriesTable> {
  $$DictionaryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<String> get entryKind =>
      $composableBuilder(column: $table.entryKind, builder: (column) => column);

  GeneratedColumn<String> get kanjiOnyomi => $composableBuilder(
    column: $table.kanjiOnyomi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kanjiKunyomi => $composableBuilder(
    column: $table.kanjiKunyomi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get definitionTags => $composableBuilder(
    column: $table.definitionTags,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rules =>
      $composableBuilder(column: $table.rules, builder: (column) => column);

  GeneratedColumn<String> get termTags =>
      $composableBuilder(column: $table.termTags, builder: (column) => column);

  GeneratedColumn<String> get glossaries => $composableBuilder(
    column: $table.glossaries,
    builder: (column) => column,
  );

  GeneratedColumn<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dictionaryId => $composableBuilder(
    column: $table.dictionaryId,
    builder: (column) => column,
  );
}

class $$DictionaryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DictionaryEntriesTable,
          DictionaryEntry,
          $$DictionaryEntriesTableFilterComposer,
          $$DictionaryEntriesTableOrderingComposer,
          $$DictionaryEntriesTableAnnotationComposer,
          $$DictionaryEntriesTableCreateCompanionBuilder,
          $$DictionaryEntriesTableUpdateCompanionBuilder,
          (
            DictionaryEntry,
            BaseReferences<
              _$AppDatabase,
              $DictionaryEntriesTable,
              DictionaryEntry
            >,
          ),
          DictionaryEntry,
          PrefetchHooks Function()
        > {
  $$DictionaryEntriesTableTableManager(
    _$AppDatabase db,
    $DictionaryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DictionaryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DictionaryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DictionaryEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> expression = const Value.absent(),
                Value<String> reading = const Value.absent(),
                Value<String> entryKind = const Value.absent(),
                Value<String> kanjiOnyomi = const Value.absent(),
                Value<String> kanjiKunyomi = const Value.absent(),
                Value<String> definitionTags = const Value.absent(),
                Value<String> rules = const Value.absent(),
                Value<String> termTags = const Value.absent(),
                Value<String> glossaries = const Value.absent(),
                Value<String> searchText = const Value.absent(),
                Value<int> dictionaryId = const Value.absent(),
              }) => DictionaryEntriesCompanion(
                id: id,
                expression: expression,
                reading: reading,
                entryKind: entryKind,
                kanjiOnyomi: kanjiOnyomi,
                kanjiKunyomi: kanjiKunyomi,
                definitionTags: definitionTags,
                rules: rules,
                termTags: termTags,
                glossaries: glossaries,
                searchText: searchText,
                dictionaryId: dictionaryId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String expression,
                Value<String> reading = const Value.absent(),
                Value<String> entryKind = const Value.absent(),
                Value<String> kanjiOnyomi = const Value.absent(),
                Value<String> kanjiKunyomi = const Value.absent(),
                Value<String> definitionTags = const Value.absent(),
                Value<String> rules = const Value.absent(),
                Value<String> termTags = const Value.absent(),
                required String glossaries,
                Value<String> searchText = const Value.absent(),
                required int dictionaryId,
              }) => DictionaryEntriesCompanion.insert(
                id: id,
                expression: expression,
                reading: reading,
                entryKind: entryKind,
                kanjiOnyomi: kanjiOnyomi,
                kanjiKunyomi: kanjiKunyomi,
                definitionTags: definitionTags,
                rules: rules,
                termTags: termTags,
                glossaries: glossaries,
                searchText: searchText,
                dictionaryId: dictionaryId,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DictionaryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DictionaryEntriesTable,
      DictionaryEntry,
      $$DictionaryEntriesTableFilterComposer,
      $$DictionaryEntriesTableOrderingComposer,
      $$DictionaryEntriesTableAnnotationComposer,
      $$DictionaryEntriesTableCreateCompanionBuilder,
      $$DictionaryEntriesTableUpdateCompanionBuilder,
      (
        DictionaryEntry,
        BaseReferences<_$AppDatabase, $DictionaryEntriesTable, DictionaryEntry>,
      ),
      DictionaryEntry,
      PrefetchHooks Function()
    >;
typedef $$PitchAccentsTableCreateCompanionBuilder =
    PitchAccentsCompanion Function({
      Value<int> id,
      required String expression,
      Value<String> reading,
      required int downstepPosition,
      required int dictionaryId,
    });
typedef $$PitchAccentsTableUpdateCompanionBuilder =
    PitchAccentsCompanion Function({
      Value<int> id,
      Value<String> expression,
      Value<String> reading,
      Value<int> downstepPosition,
      Value<int> dictionaryId,
    });

class $$PitchAccentsTableFilterComposer
    extends Composer<_$AppDatabase, $PitchAccentsTable> {
  $$PitchAccentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get downstepPosition => $composableBuilder(
    column: $table.downstepPosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dictionaryId => $composableBuilder(
    column: $table.dictionaryId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PitchAccentsTableOrderingComposer
    extends Composer<_$AppDatabase, $PitchAccentsTable> {
  $$PitchAccentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downstepPosition => $composableBuilder(
    column: $table.downstepPosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dictionaryId => $composableBuilder(
    column: $table.dictionaryId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PitchAccentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PitchAccentsTable> {
  $$PitchAccentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<int> get downstepPosition => $composableBuilder(
    column: $table.downstepPosition,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dictionaryId => $composableBuilder(
    column: $table.dictionaryId,
    builder: (column) => column,
  );
}

class $$PitchAccentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PitchAccentsTable,
          PitchAccent,
          $$PitchAccentsTableFilterComposer,
          $$PitchAccentsTableOrderingComposer,
          $$PitchAccentsTableAnnotationComposer,
          $$PitchAccentsTableCreateCompanionBuilder,
          $$PitchAccentsTableUpdateCompanionBuilder,
          (
            PitchAccent,
            BaseReferences<_$AppDatabase, $PitchAccentsTable, PitchAccent>,
          ),
          PitchAccent,
          PrefetchHooks Function()
        > {
  $$PitchAccentsTableTableManager(_$AppDatabase db, $PitchAccentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PitchAccentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PitchAccentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PitchAccentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> expression = const Value.absent(),
                Value<String> reading = const Value.absent(),
                Value<int> downstepPosition = const Value.absent(),
                Value<int> dictionaryId = const Value.absent(),
              }) => PitchAccentsCompanion(
                id: id,
                expression: expression,
                reading: reading,
                downstepPosition: downstepPosition,
                dictionaryId: dictionaryId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String expression,
                Value<String> reading = const Value.absent(),
                required int downstepPosition,
                required int dictionaryId,
              }) => PitchAccentsCompanion.insert(
                id: id,
                expression: expression,
                reading: reading,
                downstepPosition: downstepPosition,
                dictionaryId: dictionaryId,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PitchAccentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PitchAccentsTable,
      PitchAccent,
      $$PitchAccentsTableFilterComposer,
      $$PitchAccentsTableOrderingComposer,
      $$PitchAccentsTableAnnotationComposer,
      $$PitchAccentsTableCreateCompanionBuilder,
      $$PitchAccentsTableUpdateCompanionBuilder,
      (
        PitchAccent,
        BaseReferences<_$AppDatabase, $PitchAccentsTable, PitchAccent>,
      ),
      PitchAccent,
      PrefetchHooks Function()
    >;
typedef $$FrequenciesTableCreateCompanionBuilder =
    FrequenciesCompanion Function({
      Value<int> id,
      required String expression,
      Value<String> reading,
      required int frequencyRank,
      required int dictionaryId,
    });
typedef $$FrequenciesTableUpdateCompanionBuilder =
    FrequenciesCompanion Function({
      Value<int> id,
      Value<String> expression,
      Value<String> reading,
      Value<int> frequencyRank,
      Value<int> dictionaryId,
    });

class $$FrequenciesTableFilterComposer
    extends Composer<_$AppDatabase, $FrequenciesTable> {
  $$FrequenciesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get frequencyRank => $composableBuilder(
    column: $table.frequencyRank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dictionaryId => $composableBuilder(
    column: $table.dictionaryId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FrequenciesTableOrderingComposer
    extends Composer<_$AppDatabase, $FrequenciesTable> {
  $$FrequenciesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get frequencyRank => $composableBuilder(
    column: $table.frequencyRank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dictionaryId => $composableBuilder(
    column: $table.dictionaryId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FrequenciesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FrequenciesTable> {
  $$FrequenciesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<int> get frequencyRank => $composableBuilder(
    column: $table.frequencyRank,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dictionaryId => $composableBuilder(
    column: $table.dictionaryId,
    builder: (column) => column,
  );
}

class $$FrequenciesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FrequenciesTable,
          Frequency,
          $$FrequenciesTableFilterComposer,
          $$FrequenciesTableOrderingComposer,
          $$FrequenciesTableAnnotationComposer,
          $$FrequenciesTableCreateCompanionBuilder,
          $$FrequenciesTableUpdateCompanionBuilder,
          (
            Frequency,
            BaseReferences<_$AppDatabase, $FrequenciesTable, Frequency>,
          ),
          Frequency,
          PrefetchHooks Function()
        > {
  $$FrequenciesTableTableManager(_$AppDatabase db, $FrequenciesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FrequenciesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FrequenciesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FrequenciesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> expression = const Value.absent(),
                Value<String> reading = const Value.absent(),
                Value<int> frequencyRank = const Value.absent(),
                Value<int> dictionaryId = const Value.absent(),
              }) => FrequenciesCompanion(
                id: id,
                expression: expression,
                reading: reading,
                frequencyRank: frequencyRank,
                dictionaryId: dictionaryId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String expression,
                Value<String> reading = const Value.absent(),
                required int frequencyRank,
                required int dictionaryId,
              }) => FrequenciesCompanion.insert(
                id: id,
                expression: expression,
                reading: reading,
                frequencyRank: frequencyRank,
                dictionaryId: dictionaryId,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FrequenciesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FrequenciesTable,
      Frequency,
      $$FrequenciesTableFilterComposer,
      $$FrequenciesTableOrderingComposer,
      $$FrequenciesTableAnnotationComposer,
      $$FrequenciesTableCreateCompanionBuilder,
      $$FrequenciesTableUpdateCompanionBuilder,
      (Frequency, BaseReferences<_$AppDatabase, $FrequenciesTable, Frequency>),
      Frequency,
      PrefetchHooks Function()
    >;
typedef $$BookmarksTableCreateCompanionBuilder =
    BookmarksCompanion Function({
      Value<int> id,
      required int bookId,
      required String cfi,
      Value<double> progress,
      Value<String> chapterTitle,
      Value<String> userNote,
      Value<DateTime> dateAdded,
    });
typedef $$BookmarksTableUpdateCompanionBuilder =
    BookmarksCompanion Function({
      Value<int> id,
      Value<int> bookId,
      Value<String> cfi,
      Value<double> progress,
      Value<String> chapterTitle,
      Value<String> userNote,
      Value<DateTime> dateAdded,
    });

final class $$BookmarksTableReferences
    extends BaseReferences<_$AppDatabase, $BookmarksTable, Bookmark> {
  $$BookmarksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) => db.books.createAlias(
    $_aliasNameGenerator(db.bookmarks.bookId, db.books.id),
  );

  $$BooksTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cfi => $composableBuilder(
    column: $table.cfi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userNote => $composableBuilder(
    column: $table.userNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateAdded => $composableBuilder(
    column: $table.dateAdded,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cfi => $composableBuilder(
    column: $table.cfi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userNote => $composableBuilder(
    column: $table.userNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateAdded => $composableBuilder(
    column: $table.dateAdded,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cfi =>
      $composableBuilder(column: $table.cfi, builder: (column) => column);

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userNote =>
      $composableBuilder(column: $table.userNote, builder: (column) => column);

  GeneratedColumn<DateTime> get dateAdded =>
      $composableBuilder(column: $table.dateAdded, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarksTable,
          Bookmark,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (Bookmark, $$BookmarksTableReferences),
          Bookmark,
          PrefetchHooks Function({bool bookId})
        > {
  $$BookmarksTableTableManager(_$AppDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> bookId = const Value.absent(),
                Value<String> cfi = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<String> chapterTitle = const Value.absent(),
                Value<String> userNote = const Value.absent(),
                Value<DateTime> dateAdded = const Value.absent(),
              }) => BookmarksCompanion(
                id: id,
                bookId: bookId,
                cfi: cfi,
                progress: progress,
                chapterTitle: chapterTitle,
                userNote: userNote,
                dateAdded: dateAdded,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int bookId,
                required String cfi,
                Value<double> progress = const Value.absent(),
                Value<String> chapterTitle = const Value.absent(),
                Value<String> userNote = const Value.absent(),
                Value<DateTime> dateAdded = const Value.absent(),
              }) => BookmarksCompanion.insert(
                id: id,
                bookId: bookId,
                cfi: cfi,
                progress: progress,
                chapterTitle: chapterTitle,
                userNote: userNote,
                dateAdded: dateAdded,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BookmarksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (bookId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.bookId,
                                referencedTable: $$BookmarksTableReferences
                                    ._bookIdTable(db),
                                referencedColumn: $$BookmarksTableReferences
                                    ._bookIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarksTable,
      Bookmark,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (Bookmark, $$BookmarksTableReferences),
      Bookmark,
      PrefetchHooks Function({bool bookId})
    >;
typedef $$HighlightsTableCreateCompanionBuilder =
    HighlightsCompanion Function({
      Value<int> id,
      required int bookId,
      required String cfiRange,
      required String selectedText,
      Value<String> color,
      Value<String> userNote,
      Value<DateTime> dateAdded,
    });
typedef $$HighlightsTableUpdateCompanionBuilder =
    HighlightsCompanion Function({
      Value<int> id,
      Value<int> bookId,
      Value<String> cfiRange,
      Value<String> selectedText,
      Value<String> color,
      Value<String> userNote,
      Value<DateTime> dateAdded,
    });

final class $$HighlightsTableReferences
    extends BaseReferences<_$AppDatabase, $HighlightsTable, Highlight> {
  $$HighlightsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) => db.books.createAlias(
    $_aliasNameGenerator(db.highlights.bookId, db.books.id),
  );

  $$BooksTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HighlightsTableFilterComposer
    extends Composer<_$AppDatabase, $HighlightsTable> {
  $$HighlightsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cfiRange => $composableBuilder(
    column: $table.cfiRange,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedText => $composableBuilder(
    column: $table.selectedText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userNote => $composableBuilder(
    column: $table.userNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateAdded => $composableBuilder(
    column: $table.dateAdded,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HighlightsTableOrderingComposer
    extends Composer<_$AppDatabase, $HighlightsTable> {
  $$HighlightsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cfiRange => $composableBuilder(
    column: $table.cfiRange,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedText => $composableBuilder(
    column: $table.selectedText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userNote => $composableBuilder(
    column: $table.userNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateAdded => $composableBuilder(
    column: $table.dateAdded,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HighlightsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HighlightsTable> {
  $$HighlightsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cfiRange =>
      $composableBuilder(column: $table.cfiRange, builder: (column) => column);

  GeneratedColumn<String> get selectedText => $composableBuilder(
    column: $table.selectedText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get userNote =>
      $composableBuilder(column: $table.userNote, builder: (column) => column);

  GeneratedColumn<DateTime> get dateAdded =>
      $composableBuilder(column: $table.dateAdded, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HighlightsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HighlightsTable,
          Highlight,
          $$HighlightsTableFilterComposer,
          $$HighlightsTableOrderingComposer,
          $$HighlightsTableAnnotationComposer,
          $$HighlightsTableCreateCompanionBuilder,
          $$HighlightsTableUpdateCompanionBuilder,
          (Highlight, $$HighlightsTableReferences),
          Highlight,
          PrefetchHooks Function({bool bookId})
        > {
  $$HighlightsTableTableManager(_$AppDatabase db, $HighlightsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HighlightsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HighlightsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HighlightsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> bookId = const Value.absent(),
                Value<String> cfiRange = const Value.absent(),
                Value<String> selectedText = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> userNote = const Value.absent(),
                Value<DateTime> dateAdded = const Value.absent(),
              }) => HighlightsCompanion(
                id: id,
                bookId: bookId,
                cfiRange: cfiRange,
                selectedText: selectedText,
                color: color,
                userNote: userNote,
                dateAdded: dateAdded,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int bookId,
                required String cfiRange,
                required String selectedText,
                Value<String> color = const Value.absent(),
                Value<String> userNote = const Value.absent(),
                Value<DateTime> dateAdded = const Value.absent(),
              }) => HighlightsCompanion.insert(
                id: id,
                bookId: bookId,
                cfiRange: cfiRange,
                selectedText: selectedText,
                color: color,
                userNote: userNote,
                dateAdded: dateAdded,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$HighlightsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (bookId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.bookId,
                                referencedTable: $$HighlightsTableReferences
                                    ._bookIdTable(db),
                                referencedColumn: $$HighlightsTableReferences
                                    ._bookIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HighlightsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HighlightsTable,
      Highlight,
      $$HighlightsTableFilterComposer,
      $$HighlightsTableOrderingComposer,
      $$HighlightsTableAnnotationComposer,
      $$HighlightsTableCreateCompanionBuilder,
      $$HighlightsTableUpdateCompanionBuilder,
      (Highlight, $$HighlightsTableReferences),
      Highlight,
      PrefetchHooks Function({bool bookId})
    >;
typedef $$PendingBookDatasTableCreateCompanionBuilder =
    PendingBookDatasCompanion Function({
      Value<int> id,
      required String bookKey,
      required String dataJson,
      Value<DateTime> dateAdded,
    });
typedef $$PendingBookDatasTableUpdateCompanionBuilder =
    PendingBookDatasCompanion Function({
      Value<int> id,
      Value<String> bookKey,
      Value<String> dataJson,
      Value<DateTime> dateAdded,
    });

class $$PendingBookDatasTableFilterComposer
    extends Composer<_$AppDatabase, $PendingBookDatasTable> {
  $$PendingBookDatasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookKey => $composableBuilder(
    column: $table.bookKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dateAdded => $composableBuilder(
    column: $table.dateAdded,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingBookDatasTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingBookDatasTable> {
  $$PendingBookDatasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookKey => $composableBuilder(
    column: $table.bookKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dateAdded => $composableBuilder(
    column: $table.dateAdded,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingBookDatasTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingBookDatasTable> {
  $$PendingBookDatasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bookKey =>
      $composableBuilder(column: $table.bookKey, builder: (column) => column);

  GeneratedColumn<String> get dataJson =>
      $composableBuilder(column: $table.dataJson, builder: (column) => column);

  GeneratedColumn<DateTime> get dateAdded =>
      $composableBuilder(column: $table.dateAdded, builder: (column) => column);
}

class $$PendingBookDatasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingBookDatasTable,
          PendingBookData,
          $$PendingBookDatasTableFilterComposer,
          $$PendingBookDatasTableOrderingComposer,
          $$PendingBookDatasTableAnnotationComposer,
          $$PendingBookDatasTableCreateCompanionBuilder,
          $$PendingBookDatasTableUpdateCompanionBuilder,
          (
            PendingBookData,
            BaseReferences<
              _$AppDatabase,
              $PendingBookDatasTable,
              PendingBookData
            >,
          ),
          PendingBookData,
          PrefetchHooks Function()
        > {
  $$PendingBookDatasTableTableManager(
    _$AppDatabase db,
    $PendingBookDatasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingBookDatasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingBookDatasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingBookDatasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> bookKey = const Value.absent(),
                Value<String> dataJson = const Value.absent(),
                Value<DateTime> dateAdded = const Value.absent(),
              }) => PendingBookDatasCompanion(
                id: id,
                bookKey: bookKey,
                dataJson: dataJson,
                dateAdded: dateAdded,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String bookKey,
                required String dataJson,
                Value<DateTime> dateAdded = const Value.absent(),
              }) => PendingBookDatasCompanion.insert(
                id: id,
                bookKey: bookKey,
                dataJson: dataJson,
                dateAdded: dateAdded,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingBookDatasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingBookDatasTable,
      PendingBookData,
      $$PendingBookDatasTableFilterComposer,
      $$PendingBookDatasTableOrderingComposer,
      $$PendingBookDatasTableAnnotationComposer,
      $$PendingBookDatasTableCreateCompanionBuilder,
      $$PendingBookDatasTableUpdateCompanionBuilder,
      (
        PendingBookData,
        BaseReferences<_$AppDatabase, $PendingBookDatasTable, PendingBookData>,
      ),
      PendingBookData,
      PrefetchHooks Function()
    >;
typedef $$ReadingSessionsTableCreateCompanionBuilder =
    ReadingSessionsCompanion Function({
      Value<int> id,
      Value<int?> bookId,
      required String bookFormat,
      required DateTime startedAt,
      required int durationMs,
      Value<int> pagesTurned,
      Value<int> charactersRead,
      Value<int> lookups,
      Value<int> wordsSaved,
    });
typedef $$ReadingSessionsTableUpdateCompanionBuilder =
    ReadingSessionsCompanion Function({
      Value<int> id,
      Value<int?> bookId,
      Value<String> bookFormat,
      Value<DateTime> startedAt,
      Value<int> durationMs,
      Value<int> pagesTurned,
      Value<int> charactersRead,
      Value<int> lookups,
      Value<int> wordsSaved,
    });

class $$ReadingSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookFormat => $composableBuilder(
    column: $table.bookFormat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pagesTurned => $composableBuilder(
    column: $table.pagesTurned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get charactersRead => $composableBuilder(
    column: $table.charactersRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lookups => $composableBuilder(
    column: $table.lookups,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordsSaved => $composableBuilder(
    column: $table.wordsSaved,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookFormat => $composableBuilder(
    column: $table.bookFormat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pagesTurned => $composableBuilder(
    column: $table.pagesTurned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get charactersRead => $composableBuilder(
    column: $table.charactersRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lookups => $composableBuilder(
    column: $table.lookups,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordsSaved => $composableBuilder(
    column: $table.wordsSaved,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingSessionsTable> {
  $$ReadingSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<String> get bookFormat => $composableBuilder(
    column: $table.bookFormat,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pagesTurned => $composableBuilder(
    column: $table.pagesTurned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get charactersRead => $composableBuilder(
    column: $table.charactersRead,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lookups =>
      $composableBuilder(column: $table.lookups, builder: (column) => column);

  GeneratedColumn<int> get wordsSaved => $composableBuilder(
    column: $table.wordsSaved,
    builder: (column) => column,
  );
}

class $$ReadingSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingSessionsTable,
          ReadingSession,
          $$ReadingSessionsTableFilterComposer,
          $$ReadingSessionsTableOrderingComposer,
          $$ReadingSessionsTableAnnotationComposer,
          $$ReadingSessionsTableCreateCompanionBuilder,
          $$ReadingSessionsTableUpdateCompanionBuilder,
          (
            ReadingSession,
            BaseReferences<
              _$AppDatabase,
              $ReadingSessionsTable,
              ReadingSession
            >,
          ),
          ReadingSession,
          PrefetchHooks Function()
        > {
  $$ReadingSessionsTableTableManager(
    _$AppDatabase db,
    $ReadingSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                Value<String> bookFormat = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> pagesTurned = const Value.absent(),
                Value<int> charactersRead = const Value.absent(),
                Value<int> lookups = const Value.absent(),
                Value<int> wordsSaved = const Value.absent(),
              }) => ReadingSessionsCompanion(
                id: id,
                bookId: bookId,
                bookFormat: bookFormat,
                startedAt: startedAt,
                durationMs: durationMs,
                pagesTurned: pagesTurned,
                charactersRead: charactersRead,
                lookups: lookups,
                wordsSaved: wordsSaved,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> bookId = const Value.absent(),
                required String bookFormat,
                required DateTime startedAt,
                required int durationMs,
                Value<int> pagesTurned = const Value.absent(),
                Value<int> charactersRead = const Value.absent(),
                Value<int> lookups = const Value.absent(),
                Value<int> wordsSaved = const Value.absent(),
              }) => ReadingSessionsCompanion.insert(
                id: id,
                bookId: bookId,
                bookFormat: bookFormat,
                startedAt: startedAt,
                durationMs: durationMs,
                pagesTurned: pagesTurned,
                charactersRead: charactersRead,
                lookups: lookups,
                wordsSaved: wordsSaved,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingSessionsTable,
      ReadingSession,
      $$ReadingSessionsTableFilterComposer,
      $$ReadingSessionsTableOrderingComposer,
      $$ReadingSessionsTableAnnotationComposer,
      $$ReadingSessionsTableCreateCompanionBuilder,
      $$ReadingSessionsTableUpdateCompanionBuilder,
      (
        ReadingSession,
        BaseReferences<_$AppDatabase, $ReadingSessionsTable, ReadingSession>,
      ),
      ReadingSession,
      PrefetchHooks Function()
    >;
typedef $$WordEventsTableCreateCompanionBuilder =
    WordEventsCompanion Function({
      Value<int> id,
      required String kind,
      required String expression,
      Value<String> source,
      Value<DateTime> createdAt,
    });
typedef $$WordEventsTableUpdateCompanionBuilder =
    WordEventsCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<String> expression,
      Value<String> source,
      Value<DateTime> createdAt,
    });

class $$WordEventsTableFilterComposer
    extends Composer<_$AppDatabase, $WordEventsTable> {
  $$WordEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WordEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordEventsTable> {
  $$WordEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordEventsTable> {
  $$WordEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$WordEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordEventsTable,
          WordEvent,
          $$WordEventsTableFilterComposer,
          $$WordEventsTableOrderingComposer,
          $$WordEventsTableAnnotationComposer,
          $$WordEventsTableCreateCompanionBuilder,
          $$WordEventsTableUpdateCompanionBuilder,
          (
            WordEvent,
            BaseReferences<_$AppDatabase, $WordEventsTable, WordEvent>,
          ),
          WordEvent,
          PrefetchHooks Function()
        > {
  $$WordEventsTableTableManager(_$AppDatabase db, $WordEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> expression = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => WordEventsCompanion(
                id: id,
                kind: kind,
                expression: expression,
                source: source,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required String expression,
                Value<String> source = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => WordEventsCompanion.insert(
                id: id,
                kind: kind,
                expression: expression,
                source: source,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WordEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordEventsTable,
      WordEvent,
      $$WordEventsTableFilterComposer,
      $$WordEventsTableOrderingComposer,
      $$WordEventsTableAnnotationComposer,
      $$WordEventsTableCreateCompanionBuilder,
      $$WordEventsTableUpdateCompanionBuilder,
      (WordEvent, BaseReferences<_$AppDatabase, $WordEventsTable, WordEvent>),
      WordEvent,
      PrefetchHooks Function()
    >;
typedef $$CollectionsTableCreateCompanionBuilder =
    CollectionsCompanion Function({
      Value<int> id,
      required String name,
      Value<bool> isFavorite,
    });
typedef $$CollectionsTableUpdateCompanionBuilder =
    CollectionsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<bool> isFavorite,
    });

final class $$CollectionsTableReferences
    extends BaseReferences<_$AppDatabase, $CollectionsTable, Collection> {
  $$CollectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BookCollectionsTable, List<BookCollection>>
  _bookCollectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.bookCollections,
    aliasName: $_aliasNameGenerator(
      db.collections.id,
      db.bookCollections.collectionId,
    ),
  );

  $$BookCollectionsTableProcessedTableManager get bookCollectionsRefs {
    final manager = $$BookCollectionsTableTableManager(
      $_db,
      $_db.bookCollections,
    ).filter((f) => f.collectionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bookCollectionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CollectionsTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> bookCollectionsRefs(
    Expression<bool> Function($$BookCollectionsTableFilterComposer f) f,
  ) {
    final $$BookCollectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookCollections,
      getReferencedColumn: (t) => t.collectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookCollectionsTableFilterComposer(
            $db: $db,
            $table: $db.bookCollections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CollectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CollectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionsTable> {
  $$CollectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  Expression<T> bookCollectionsRefs<T extends Object>(
    Expression<T> Function($$BookCollectionsTableAnnotationComposer a) f,
  ) {
    final $$BookCollectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookCollections,
      getReferencedColumn: (t) => t.collectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookCollectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.bookCollections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CollectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CollectionsTable,
          Collection,
          $$CollectionsTableFilterComposer,
          $$CollectionsTableOrderingComposer,
          $$CollectionsTableAnnotationComposer,
          $$CollectionsTableCreateCompanionBuilder,
          $$CollectionsTableUpdateCompanionBuilder,
          (Collection, $$CollectionsTableReferences),
          Collection,
          PrefetchHooks Function({bool bookCollectionsRefs})
        > {
  $$CollectionsTableTableManager(_$AppDatabase db, $CollectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
              }) => CollectionsCompanion(
                id: id,
                name: name,
                isFavorite: isFavorite,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<bool> isFavorite = const Value.absent(),
              }) => CollectionsCompanion.insert(
                id: id,
                name: name,
                isFavorite: isFavorite,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CollectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookCollectionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (bookCollectionsRefs) db.bookCollections,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (bookCollectionsRefs)
                    await $_getPrefetchedData<
                      Collection,
                      $CollectionsTable,
                      BookCollection
                    >(
                      currentTable: table,
                      referencedTable: $$CollectionsTableReferences
                          ._bookCollectionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CollectionsTableReferences(
                            db,
                            table,
                            p0,
                          ).bookCollectionsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.collectionId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CollectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CollectionsTable,
      Collection,
      $$CollectionsTableFilterComposer,
      $$CollectionsTableOrderingComposer,
      $$CollectionsTableAnnotationComposer,
      $$CollectionsTableCreateCompanionBuilder,
      $$CollectionsTableUpdateCompanionBuilder,
      (Collection, $$CollectionsTableReferences),
      Collection,
      PrefetchHooks Function({bool bookCollectionsRefs})
    >;
typedef $$BookCollectionsTableCreateCompanionBuilder =
    BookCollectionsCompanion Function({
      required int bookId,
      required int collectionId,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$BookCollectionsTableUpdateCompanionBuilder =
    BookCollectionsCompanion Function({
      Value<int> bookId,
      Value<int> collectionId,
      Value<int> position,
      Value<int> rowid,
    });

final class $$BookCollectionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $BookCollectionsTable, BookCollection> {
  $$BookCollectionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BooksTable _bookIdTable(_$AppDatabase db) => db.books.createAlias(
    $_aliasNameGenerator(db.bookCollections.bookId, db.books.id),
  );

  $$BooksTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CollectionsTable _collectionIdTable(_$AppDatabase db) =>
      db.collections.createAlias(
        $_aliasNameGenerator(
          db.bookCollections.collectionId,
          db.collections.id,
        ),
      );

  $$CollectionsTableProcessedTableManager get collectionId {
    final $_column = $_itemColumn<int>('collection_id')!;

    final manager = $$CollectionsTableTableManager(
      $_db,
      $_db.collections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_collectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BookCollectionsTableFilterComposer
    extends Composer<_$AppDatabase, $BookCollectionsTable> {
  $$BookCollectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CollectionsTableFilterComposer get collectionId {
    final $$CollectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.collectionId,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableFilterComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookCollectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $BookCollectionsTable> {
  $$BookCollectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CollectionsTableOrderingComposer get collectionId {
    final $$CollectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.collectionId,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableOrderingComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookCollectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookCollectionsTable> {
  $$BookCollectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CollectionsTableAnnotationComposer get collectionId {
    final $$CollectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.collectionId,
      referencedTable: $db.collections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CollectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.collections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookCollectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookCollectionsTable,
          BookCollection,
          $$BookCollectionsTableFilterComposer,
          $$BookCollectionsTableOrderingComposer,
          $$BookCollectionsTableAnnotationComposer,
          $$BookCollectionsTableCreateCompanionBuilder,
          $$BookCollectionsTableUpdateCompanionBuilder,
          (BookCollection, $$BookCollectionsTableReferences),
          BookCollection,
          PrefetchHooks Function({bool bookId, bool collectionId})
        > {
  $$BookCollectionsTableTableManager(
    _$AppDatabase db,
    $BookCollectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookCollectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookCollectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookCollectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> bookId = const Value.absent(),
                Value<int> collectionId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookCollectionsCompanion(
                bookId: bookId,
                collectionId: collectionId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int bookId,
                required int collectionId,
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookCollectionsCompanion.insert(
                bookId: bookId,
                collectionId: collectionId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BookCollectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookId = false, collectionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (bookId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.bookId,
                                referencedTable:
                                    $$BookCollectionsTableReferences
                                        ._bookIdTable(db),
                                referencedColumn:
                                    $$BookCollectionsTableReferences
                                        ._bookIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (collectionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.collectionId,
                                referencedTable:
                                    $$BookCollectionsTableReferences
                                        ._collectionIdTable(db),
                                referencedColumn:
                                    $$BookCollectionsTableReferences
                                        ._collectionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BookCollectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookCollectionsTable,
      BookCollection,
      $$BookCollectionsTableFilterComposer,
      $$BookCollectionsTableOrderingComposer,
      $$BookCollectionsTableAnnotationComposer,
      $$BookCollectionsTableCreateCompanionBuilder,
      $$BookCollectionsTableUpdateCompanionBuilder,
      (BookCollection, $$BookCollectionsTableReferences),
      BookCollection,
      PrefetchHooks Function({bool bookId, bool collectionId})
    >;
typedef $$ServerConnectionsTableCreateCompanionBuilder =
    ServerConnectionsCompanion Function({
      Value<int> id,
      required String serverType,
      required String name,
      required String baseUrl,
      Value<bool> enabled,
      Value<bool> allowSelfSignedCert,
      Value<DateTime> createdAt,
    });
typedef $$ServerConnectionsTableUpdateCompanionBuilder =
    ServerConnectionsCompanion Function({
      Value<int> id,
      Value<String> serverType,
      Value<String> name,
      Value<String> baseUrl,
      Value<bool> enabled,
      Value<bool> allowSelfSignedCert,
      Value<DateTime> createdAt,
    });

class $$ServerConnectionsTableFilterComposer
    extends Composer<_$AppDatabase, $ServerConnectionsTable> {
  $$ServerConnectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverType => $composableBuilder(
    column: $table.serverType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowSelfSignedCert => $composableBuilder(
    column: $table.allowSelfSignedCert,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ServerConnectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ServerConnectionsTable> {
  $$ServerConnectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverType => $composableBuilder(
    column: $table.serverType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowSelfSignedCert => $composableBuilder(
    column: $table.allowSelfSignedCert,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ServerConnectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServerConnectionsTable> {
  $$ServerConnectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serverType => $composableBuilder(
    column: $table.serverType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get baseUrl =>
      $composableBuilder(column: $table.baseUrl, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<bool> get allowSelfSignedCert => $composableBuilder(
    column: $table.allowSelfSignedCert,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ServerConnectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServerConnectionsTable,
          ServerConnection,
          $$ServerConnectionsTableFilterComposer,
          $$ServerConnectionsTableOrderingComposer,
          $$ServerConnectionsTableAnnotationComposer,
          $$ServerConnectionsTableCreateCompanionBuilder,
          $$ServerConnectionsTableUpdateCompanionBuilder,
          (
            ServerConnection,
            BaseReferences<
              _$AppDatabase,
              $ServerConnectionsTable,
              ServerConnection
            >,
          ),
          ServerConnection,
          PrefetchHooks Function()
        > {
  $$ServerConnectionsTableTableManager(
    _$AppDatabase db,
    $ServerConnectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServerConnectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServerConnectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServerConnectionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> serverType = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> baseUrl = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> allowSelfSignedCert = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ServerConnectionsCompanion(
                id: id,
                serverType: serverType,
                name: name,
                baseUrl: baseUrl,
                enabled: enabled,
                allowSelfSignedCert: allowSelfSignedCert,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String serverType,
                required String name,
                required String baseUrl,
                Value<bool> enabled = const Value.absent(),
                Value<bool> allowSelfSignedCert = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ServerConnectionsCompanion.insert(
                id: id,
                serverType: serverType,
                name: name,
                baseUrl: baseUrl,
                enabled: enabled,
                allowSelfSignedCert: allowSelfSignedCert,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ServerConnectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServerConnectionsTable,
      ServerConnection,
      $$ServerConnectionsTableFilterComposer,
      $$ServerConnectionsTableOrderingComposer,
      $$ServerConnectionsTableAnnotationComposer,
      $$ServerConnectionsTableCreateCompanionBuilder,
      $$ServerConnectionsTableUpdateCompanionBuilder,
      (
        ServerConnection,
        BaseReferences<
          _$AppDatabase,
          $ServerConnectionsTable,
          ServerConnection
        >,
      ),
      ServerConnection,
      PrefetchHooks Function()
    >;
typedef $$DictionaryMediaTableCreateCompanionBuilder =
    DictionaryMediaCompanion Function({
      required int dictionaryId,
      required String path,
      required Uint8List bytes,
      Value<int> rowid,
    });
typedef $$DictionaryMediaTableUpdateCompanionBuilder =
    DictionaryMediaCompanion Function({
      Value<int> dictionaryId,
      Value<String> path,
      Value<Uint8List> bytes,
      Value<int> rowid,
    });

class $$DictionaryMediaTableFilterComposer
    extends Composer<_$AppDatabase, $DictionaryMediaTable> {
  $$DictionaryMediaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get dictionaryId => $composableBuilder(
    column: $table.dictionaryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DictionaryMediaTableOrderingComposer
    extends Composer<_$AppDatabase, $DictionaryMediaTable> {
  $$DictionaryMediaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get dictionaryId => $composableBuilder(
    column: $table.dictionaryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DictionaryMediaTableAnnotationComposer
    extends Composer<_$AppDatabase, $DictionaryMediaTable> {
  $$DictionaryMediaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get dictionaryId => $composableBuilder(
    column: $table.dictionaryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);
}

class $$DictionaryMediaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DictionaryMediaTable,
          DictionaryMediaFile,
          $$DictionaryMediaTableFilterComposer,
          $$DictionaryMediaTableOrderingComposer,
          $$DictionaryMediaTableAnnotationComposer,
          $$DictionaryMediaTableCreateCompanionBuilder,
          $$DictionaryMediaTableUpdateCompanionBuilder,
          (
            DictionaryMediaFile,
            BaseReferences<
              _$AppDatabase,
              $DictionaryMediaTable,
              DictionaryMediaFile
            >,
          ),
          DictionaryMediaFile,
          PrefetchHooks Function()
        > {
  $$DictionaryMediaTableTableManager(
    _$AppDatabase db,
    $DictionaryMediaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DictionaryMediaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DictionaryMediaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DictionaryMediaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> dictionaryId = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DictionaryMediaCompanion(
                dictionaryId: dictionaryId,
                path: path,
                bytes: bytes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int dictionaryId,
                required String path,
                required Uint8List bytes,
                Value<int> rowid = const Value.absent(),
              }) => DictionaryMediaCompanion.insert(
                dictionaryId: dictionaryId,
                path: path,
                bytes: bytes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DictionaryMediaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DictionaryMediaTable,
      DictionaryMediaFile,
      $$DictionaryMediaTableFilterComposer,
      $$DictionaryMediaTableOrderingComposer,
      $$DictionaryMediaTableAnnotationComposer,
      $$DictionaryMediaTableCreateCompanionBuilder,
      $$DictionaryMediaTableUpdateCompanionBuilder,
      (
        DictionaryMediaFile,
        BaseReferences<
          _$AppDatabase,
          $DictionaryMediaTable,
          DictionaryMediaFile
        >,
      ),
      DictionaryMediaFile,
      PrefetchHooks Function()
    >;
typedef $$LookedUpWordsTableCreateCompanionBuilder =
    LookedUpWordsCompanion Function({
      Value<int> id,
      required String expression,
      Value<String> reading,
      Value<String> definition,
      Value<String> sentenceContext,
      Value<String> source,
      Value<int> lookupCount,
      Value<DateTime> lastLookedUpAt,
    });
typedef $$LookedUpWordsTableUpdateCompanionBuilder =
    LookedUpWordsCompanion Function({
      Value<int> id,
      Value<String> expression,
      Value<String> reading,
      Value<String> definition,
      Value<String> sentenceContext,
      Value<String> source,
      Value<int> lookupCount,
      Value<DateTime> lastLookedUpAt,
    });

class $$LookedUpWordsTableFilterComposer
    extends Composer<_$AppDatabase, $LookedUpWordsTable> {
  $$LookedUpWordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sentenceContext => $composableBuilder(
    column: $table.sentenceContext,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lookupCount => $composableBuilder(
    column: $table.lookupCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastLookedUpAt => $composableBuilder(
    column: $table.lastLookedUpAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LookedUpWordsTableOrderingComposer
    extends Composer<_$AppDatabase, $LookedUpWordsTable> {
  $$LookedUpWordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sentenceContext => $composableBuilder(
    column: $table.sentenceContext,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lookupCount => $composableBuilder(
    column: $table.lookupCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastLookedUpAt => $composableBuilder(
    column: $table.lastLookedUpAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LookedUpWordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LookedUpWordsTable> {
  $$LookedUpWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get expression => $composableBuilder(
    column: $table.expression,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<String> get definition => $composableBuilder(
    column: $table.definition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sentenceContext => $composableBuilder(
    column: $table.sentenceContext,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get lookupCount => $composableBuilder(
    column: $table.lookupCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastLookedUpAt => $composableBuilder(
    column: $table.lastLookedUpAt,
    builder: (column) => column,
  );
}

class $$LookedUpWordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LookedUpWordsTable,
          LookedUpWord,
          $$LookedUpWordsTableFilterComposer,
          $$LookedUpWordsTableOrderingComposer,
          $$LookedUpWordsTableAnnotationComposer,
          $$LookedUpWordsTableCreateCompanionBuilder,
          $$LookedUpWordsTableUpdateCompanionBuilder,
          (
            LookedUpWord,
            BaseReferences<_$AppDatabase, $LookedUpWordsTable, LookedUpWord>,
          ),
          LookedUpWord,
          PrefetchHooks Function()
        > {
  $$LookedUpWordsTableTableManager(_$AppDatabase db, $LookedUpWordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LookedUpWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LookedUpWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LookedUpWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> expression = const Value.absent(),
                Value<String> reading = const Value.absent(),
                Value<String> definition = const Value.absent(),
                Value<String> sentenceContext = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> lookupCount = const Value.absent(),
                Value<DateTime> lastLookedUpAt = const Value.absent(),
              }) => LookedUpWordsCompanion(
                id: id,
                expression: expression,
                reading: reading,
                definition: definition,
                sentenceContext: sentenceContext,
                source: source,
                lookupCount: lookupCount,
                lastLookedUpAt: lastLookedUpAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String expression,
                Value<String> reading = const Value.absent(),
                Value<String> definition = const Value.absent(),
                Value<String> sentenceContext = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> lookupCount = const Value.absent(),
                Value<DateTime> lastLookedUpAt = const Value.absent(),
              }) => LookedUpWordsCompanion.insert(
                id: id,
                expression: expression,
                reading: reading,
                definition: definition,
                sentenceContext: sentenceContext,
                source: source,
                lookupCount: lookupCount,
                lastLookedUpAt: lastLookedUpAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LookedUpWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LookedUpWordsTable,
      LookedUpWord,
      $$LookedUpWordsTableFilterComposer,
      $$LookedUpWordsTableOrderingComposer,
      $$LookedUpWordsTableAnnotationComposer,
      $$LookedUpWordsTableCreateCompanionBuilder,
      $$LookedUpWordsTableUpdateCompanionBuilder,
      (
        LookedUpWord,
        BaseReferences<_$AppDatabase, $LookedUpWordsTable, LookedUpWord>,
      ),
      LookedUpWord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BooksTableTableManager get books =>
      $$BooksTableTableManager(_db, _db.books);
  $$SavedWordsTableTableManager get savedWords =>
      $$SavedWordsTableTableManager(_db, _db.savedWords);
  $$DictionaryMetasTableTableManager get dictionaryMetas =>
      $$DictionaryMetasTableTableManager(_db, _db.dictionaryMetas);
  $$DictionaryEntriesTableTableManager get dictionaryEntries =>
      $$DictionaryEntriesTableTableManager(_db, _db.dictionaryEntries);
  $$PitchAccentsTableTableManager get pitchAccents =>
      $$PitchAccentsTableTableManager(_db, _db.pitchAccents);
  $$FrequenciesTableTableManager get frequencies =>
      $$FrequenciesTableTableManager(_db, _db.frequencies);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$HighlightsTableTableManager get highlights =>
      $$HighlightsTableTableManager(_db, _db.highlights);
  $$PendingBookDatasTableTableManager get pendingBookDatas =>
      $$PendingBookDatasTableTableManager(_db, _db.pendingBookDatas);
  $$ReadingSessionsTableTableManager get readingSessions =>
      $$ReadingSessionsTableTableManager(_db, _db.readingSessions);
  $$WordEventsTableTableManager get wordEvents =>
      $$WordEventsTableTableManager(_db, _db.wordEvents);
  $$CollectionsTableTableManager get collections =>
      $$CollectionsTableTableManager(_db, _db.collections);
  $$BookCollectionsTableTableManager get bookCollections =>
      $$BookCollectionsTableTableManager(_db, _db.bookCollections);
  $$ServerConnectionsTableTableManager get serverConnections =>
      $$ServerConnectionsTableTableManager(_db, _db.serverConnections);
  $$DictionaryMediaTableTableManager get dictionaryMedia =>
      $$DictionaryMediaTableTableManager(_db, _db.dictionaryMedia);
  $$LookedUpWordsTableTableManager get lookedUpWords =>
      $$LookedUpWordsTableTableManager(_db, _db.lookedUpWords);
}
