import 'dart:convert';

import 'package:mekuru/core/database/database_provider.dart'
    show PendingBookData;

import '../models/backup_manifest.dart';

/// Exception thrown when a backup file has a version newer than supported.
class BackupVersionException implements Exception {
  final int fileVersion;
  final int maxSupported;
  BackupVersionException(this.fileVersion, this.maxSupported);

  @override
  String toString() =>
      'This backup was created with a newer version of Mekuru '
      '(backup v$fileVersion, supported v$maxSupported). '
      'Please update the app.';
}

/// Exception thrown when a backup file cannot be parsed.
class BackupFormatException implements Exception {
  final String detail;
  BackupFormatException(this.detail);

  @override
  String toString() => 'Not a valid Mekuru backup file: $detail';
}

/// Converts between [BackupManifest] and JSON strings.
class BackupSerializer {
  /// Encodes a [BackupManifest] to a JSON string.
  static String encode(BackupManifest manifest) {
    final map = <String, dynamic>{
      'version': manifest.version,
      'appName': 'mekuru',
      'createdAt': manifest.createdAt.toUtc().toIso8601String(),
      'settings': {
        'app': manifest.settings.app,
        'reader': manifest.settings.reader,
      },
      'dictionaryPreferences': manifest.dictionaryPreferences
          .map(
            (preference) => {
              'name': preference.name,
              'sortOrder': preference.sortOrder,
              'isEnabled': preference.isEnabled,
            },
          )
          .toList(growable: false),
      'savedWords': manifest.savedWords
          .map(
            (w) => {
              'expression': w.expression,
              'reading': w.reading,
              'glossaries': w.glossaries,
              'sentenceContext': w.sentenceContext,
              'dateAdded': w.dateAdded.toUtc().toIso8601String(),
            },
          )
          .toList(),
      'books': manifest.books.map(_encodeBookEntry).toList(),
      'collections': manifest.collections,
      'favoriteCollections': manifest.favoriteCollections,
      'readingSessions': manifest.readingSessions
          .map(
            (s) => {
              'bookId': s.bookId,
              'bookFormat': s.bookFormat,
              'startedAt': s.startedAt.toUtc().toIso8601String(),
              'durationMs': s.durationMs,
              'pagesTurned': s.pagesTurned,
              'charactersRead': s.charactersRead,
              'lookups': s.lookups,
              'wordsSaved': s.wordsSaved,
            },
          )
          .toList(),
      'wordEvents': manifest.wordEvents
          .map(
            (e) => {
              'kind': e.kind,
              'expression': e.expression,
              'source': e.source,
              'createdAt': e.createdAt.toUtc().toIso8601String(),
            },
          )
          .toList(),
      'serverConnections': manifest.serverConnections
          .map(
            (c) => {
              'id': c.id,
              'serverType': c.serverType,
              'name': c.name,
              'baseUrl': c.baseUrl,
              if (c.allowSelfSignedCert) 'allowSelfSignedCert': true,
            },
          )
          .toList(),
      'userDefinitions': manifest.userDefinitions
          .map(
            (d) => {
              'term': d.term,
              'reading': d.reading,
              'definition': d.definition,
            },
          )
          .toList(),
    };
    return jsonEncode(map);
  }

  /// Decodes a JSON string into a [BackupManifest].
  ///
  /// Throws [BackupFormatException] if the JSON is malformed.
  /// Throws [BackupVersionException] if the version is unsupported.
  static BackupManifest decode(String jsonString) {
    final dynamic parsed;
    try {
      parsed = jsonDecode(jsonString);
    } catch (e) {
      throw BackupFormatException('invalid JSON');
    }

    if (parsed is! Map<String, dynamic>) {
      throw BackupFormatException('expected a JSON object');
    }

    final version = parsed['version'];
    if (version is! int) {
      throw BackupFormatException('missing or invalid "version" field');
    }
    if (version > BackupManifest.currentVersion) {
      throw BackupVersionException(version, BackupManifest.currentVersion);
    }

    final createdAtStr = parsed['createdAt'];
    if (createdAtStr is! String) {
      throw BackupFormatException('missing or invalid "createdAt" field');
    }
    final createdAt = DateTime.tryParse(createdAtStr);
    if (createdAt == null) {
      throw BackupFormatException('invalid "createdAt" timestamp');
    }

    final settingsMap = parsed['settings'];
    if (settingsMap is! Map<String, dynamic>) {
      throw BackupFormatException('missing or invalid "settings" field');
    }

    final settings = BackupSettings(
      app: Map<String, dynamic>.from(
        settingsMap['app'] as Map<String, dynamic>? ?? {},
      ),
      reader: Map<String, dynamic>.from(
        settingsMap['reader'] as Map<String, dynamic>? ?? {},
      ),
    );

    final dictionaryPreferences = _decodeList(
      parsed['dictionaryPreferences'],
      'dictionaryPreferences',
      _decodeDictionaryPreference,
    );

    final savedWordsList = parsed['savedWords'];
    if (savedWordsList is! List) {
      throw BackupFormatException('missing or invalid "savedWords" field');
    }
    final savedWords = savedWordsList.map(_decodeSavedWord).toList();

    final booksList = parsed['books'];
    if (booksList is! List) {
      throw BackupFormatException('missing or invalid "books" field');
    }
    final books = booksList.map(_decodeBookEntry).toList();

    return BackupManifest(
      version: version,
      createdAt: createdAt,
      settings: settings,
      dictionaryPreferences: dictionaryPreferences,
      savedWords: savedWords,
      books: books,
      readingSessions: _decodeList(
        parsed['readingSessions'],
        'readingSessions',
        _decodeReadingSession,
      ),
      wordEvents: _decodeList(
        parsed['wordEvents'],
        'wordEvents',
        _decodeWordEvent,
      ),
      collections: List<String>.from(
        parsed['collections'] as List? ?? const [],
      ),
      favoriteCollections: List<String>.from(
        parsed['favoriteCollections'] as List? ?? const [],
      ),
      serverConnections: _decodeList(
        parsed['serverConnections'],
        'serverConnections',
        _decodeServerConnection,
      ),
      userDefinitions: _decodeList(
        parsed['userDefinitions'],
        'userDefinitions',
        _decodeUserDefinition,
      ),
    );
  }

  static BackupUserDefinition _decodeUserDefinition(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw BackupFormatException('invalid user definition entry');
    }
    return BackupUserDefinition(
      term: item['term'] as String? ?? '',
      reading: item['reading'] as String? ?? '',
      definition: item['definition'] as String? ?? '',
    );
  }

  static BackupServerConnection _decodeServerConnection(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw BackupFormatException('invalid server connection entry');
    }
    return BackupServerConnection(
      id: item['id'] as int? ?? 0,
      serverType: item['serverType'] as String? ?? 'komga',
      name: item['name'] as String? ?? '',
      baseUrl: item['baseUrl'] as String? ?? '',
      allowSelfSignedCert: item['allowSelfSignedCert'] as bool? ?? false,
    );
  }

  /// The entry waiting in [row], or null when it cannot be read.
  static BackupBookEntry? tryDecodeBookEntry(PendingBookData row) {
    try {
      return decodeBookEntry(row.dataJson);
    } on BackupFormatException {
      return null;
    }
  }

  /// Decodes a single book entry JSON map into a [BackupBookEntry].
  /// Useful for decoding pending book data stored as JSON.
  static BackupBookEntry decodeBookEntry(String jsonString) {
    final dynamic parsed;
    try {
      parsed = jsonDecode(jsonString);
    } catch (e) {
      throw BackupFormatException('invalid book entry JSON');
    }
    if (parsed is! Map<String, dynamic>) {
      throw BackupFormatException('expected a JSON object for book entry');
    }
    return _decodeBookEntry(parsed);
  }

  static Map<String, dynamic> _encodeBookEntry(BackupBookEntry entry) {
    return {
      'bookKey': entry.bookKey,
      'title': entry.title,
      'bookType': entry.bookType,
      'language': entry.language,
      'pageProgressionDirection': entry.pageProgressionDirection,
      'primaryWritingMode': entry.primaryWritingMode,
      'lastReadCfi': entry.lastReadCfi,
      'readProgress': entry.readProgress,
      'lastReadAt': entry.lastReadAt?.toUtc().toIso8601String(),
      'overrideVerticalText': entry.overrideVerticalText,
      'overrideReadingDirection': entry.overrideReadingDirection,
      'mangaSpreadShift': entry.mangaSpreadShift,
      'mangaViewMode': entry.mangaViewMode,
      'favorite': entry.favorite,
      'collections': entry.collections
          .map((c) => {'name': c.name, 'position': c.position})
          .toList(),
      if (entry.sourceFingerprint != null)
        'sourceFingerprint': entry.sourceFingerprint,
      if (entry.lookupCorrections.isNotEmpty)
        'lookupCorrections': entry.lookupCorrections,
      if (entry.serverLink != null)
        'serverLink': {
          'connectionId': entry.serverLink!.connectionId,
          'remoteIds': entry.serverLink!.remoteIds,
        },
      'bookmarks': entry.bookmarks
          .map(
            (b) => {
              'cfi': b.cfi,
              'progress': b.progress,
              'chapterTitle': b.chapterTitle,
              'userNote': b.userNote,
              'dateAdded': b.dateAdded.toUtc().toIso8601String(),
            },
          )
          .toList(),
      'highlights': entry.highlights
          .map(
            (h) => {
              'cfiRange': h.cfiRange,
              'selectedText': h.selectedText,
              'color': h.color,
              'userNote': h.userNote,
              'dateAdded': h.dateAdded.toUtc().toIso8601String(),
            },
          )
          .toList(),
    };
  }

  /// Encodes a single [BackupBookEntry] to a JSON string.
  /// Used for storing pending book data.
  static String encodeBookEntry(BackupBookEntry entry) {
    return jsonEncode(_encodeBookEntry(entry));
  }

  static BackupSavedWordEntry _decodeSavedWord(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw BackupFormatException('invalid saved word entry');
    }
    return BackupSavedWordEntry(
      expression: item['expression'] as String? ?? '',
      reading: item['reading'] as String? ?? '',
      glossaries: item['glossaries'] as String? ?? '[]',
      sentenceContext: item['sentenceContext'] as String? ?? '',
      dateAdded:
          DateTime.tryParse(item['dateAdded'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  /// Decodes an optional top-level array; a missing key means "no rows".
  /// Used for fields added after a backup version shipped.
  static List<T> _decodeList<T>(
    dynamic rawList,
    String fieldName,
    T Function(dynamic) decodeItem,
  ) {
    if (rawList == null) return const [];
    if (rawList is! List) {
      throw BackupFormatException('invalid "$fieldName" field');
    }
    return rawList.map(decodeItem).toList();
  }

  static BackupReadingSessionEntry _decodeReadingSession(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw BackupFormatException('invalid reading session entry');
    }
    return BackupReadingSessionEntry(
      bookId: item['bookId'] as int?,
      bookFormat: item['bookFormat'] as String? ?? 'epub',
      startedAt:
          DateTime.tryParse(item['startedAt'] as String? ?? '') ??
          DateTime.now(),
      durationMs: item['durationMs'] as int? ?? 0,
      pagesTurned: item['pagesTurned'] as int? ?? 0,
      charactersRead: item['charactersRead'] as int? ?? 0,
      lookups: item['lookups'] as int? ?? 0,
      wordsSaved: item['wordsSaved'] as int? ?? 0,
    );
  }

  static BackupWordEventEntry _decodeWordEvent(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw BackupFormatException('invalid word event entry');
    }
    return BackupWordEventEntry(
      kind: item['kind'] as String? ?? 'saved',
      expression: item['expression'] as String? ?? '',
      source: item['source'] as String? ?? 'other',
      createdAt:
          DateTime.tryParse(item['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static BackupDictionaryPreference _decodeDictionaryPreference(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw BackupFormatException('invalid dictionary preference entry');
    }
    return BackupDictionaryPreference(
      name: item['name'] as String? ?? '',
      sortOrder: item['sortOrder'] as int? ?? 0,
      isEnabled: item['isEnabled'] as bool? ?? true,
    );
  }

  /// Accepts both membership shapes: pre-v22 backups store bare names,
  /// current ones {"name":…,"position":…}.
  static BackupCollectionRef _decodeCollectionRef(dynamic item) {
    if (item is String) return BackupCollectionRef(name: item);
    if (item is Map<String, dynamic>) {
      return BackupCollectionRef(
        name: item['name'] as String? ?? '',
        position: item['position'] as int? ?? 0,
      );
    }
    throw BackupFormatException('invalid collection membership');
  }

  static BackupBookEntry _decodeBookEntry(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw BackupFormatException('invalid book entry');
    }

    final bookmarksList = item['bookmarks'] as List? ?? [];
    final highlightsList = item['highlights'] as List? ?? [];

    return BackupBookEntry(
      bookKey: item['bookKey'] as String? ?? '',
      title: item['title'] as String? ?? '',
      bookType: item['bookType'] as String? ?? 'epub',
      language: item['language'] as String?,
      pageProgressionDirection: item['pageProgressionDirection'] as String?,
      primaryWritingMode: item['primaryWritingMode'] as String?,
      lastReadCfi: item['lastReadCfi'] as String?,
      readProgress: (item['readProgress'] as num?)?.toDouble() ?? 0.0,
      lastReadAt: item['lastReadAt'] != null
          ? DateTime.tryParse(item['lastReadAt'] as String)
          : null,
      overrideVerticalText: item['overrideVerticalText'] as bool?,
      overrideReadingDirection: item['overrideReadingDirection'] as String?,
      mangaSpreadShift: item['mangaSpreadShift'] as bool?,
      mangaViewMode: item['mangaViewMode'] as String?,
      favorite: item['favorite'] as bool?,
      collections: [
        for (final c in item['collections'] as List? ?? const [])
          _decodeCollectionRef(c),
      ],
      serverLink: _decodeServerLink(item['serverLink']),
      sourceFingerprint: item['sourceFingerprint'] as String?,
      lookupCorrections: {
        if (item['lookupCorrections'] case final Map corrections)
          for (final MapEntry(:key, :value) in corrections.entries)
            if (key is String && value is String) key: value,
      },
      bookmarks: bookmarksList.map(_decodeBookmark).toList(),
      highlights: highlightsList.map(_decodeHighlight).toList(),
    );
  }

  static BackupServerLink? _decodeServerLink(dynamic item) {
    if (item is! Map<String, dynamic>) return null;
    final connectionId = item['connectionId'] as int?;
    final remoteIds = item['remoteIds'] as String?;
    if (connectionId == null || remoteIds == null) return null;
    return BackupServerLink(connectionId: connectionId, remoteIds: remoteIds);
  }

  static BackupBookmarkEntry _decodeBookmark(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw BackupFormatException('invalid bookmark entry');
    }
    return BackupBookmarkEntry(
      cfi: item['cfi'] as String? ?? '',
      progress: (item['progress'] as num?)?.toDouble() ?? 0.0,
      chapterTitle: item['chapterTitle'] as String? ?? '',
      userNote: item['userNote'] as String? ?? '',
      dateAdded:
          DateTime.tryParse(item['dateAdded'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  static BackupHighlightEntry _decodeHighlight(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw BackupFormatException('invalid highlight entry');
    }
    return BackupHighlightEntry(
      cfiRange: item['cfiRange'] as String? ?? '',
      selectedText: item['selectedText'] as String? ?? '',
      color: item['color'] as String? ?? 'yellow',
      userNote: item['userNote'] as String? ?? '',
      dateAdded:
          DateTime.tryParse(item['dateAdded'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
