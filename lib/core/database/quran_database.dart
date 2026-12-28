import 'package:drift/drift.dart';

import 'quran_database_connection.dart';

part 'quran_database.g.dart';

// ---------------------------------------------------------------------------
// TABLES DRIFT – Module Coran (Adhkar Elmuslima)
// Toutes les clés primaires Quran Foundation d'origine sont conservées.
// Les migrations doivent rester strictement non destructives pour préserver
// `bookmarks`, `reading_progress` et `downloads`.
// ---------------------------------------------------------------------------

class Chapters extends Table {
  IntColumn get id => integer()();
  TextColumn get nameArabic => text()();
  TextColumn get nameSimple => text()();
  TextColumn get nameComplex => text()();
  TextColumn get nameFrench => text().nullable()();
  TextColumn get revelationPlace => text()();
  IntColumn get revelationOrder => integer().withDefault(const Constant(0))();
  IntColumn get versesCount => integer()();
  IntColumn get chapterOrder => integer()();
  BoolColumn get bismillahPre => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_verses_chapter', columns: {#chapterId, #verseNumber})
@TableIndex(name: 'idx_verses_page', columns: {#pageNumber})
@TableIndex(name: 'idx_verses_juz', columns: {#juzNumber})
@TableIndex(name: 'idx_verses_search_ar', columns: {#searchTextAr})
class Verses extends Table {
  IntColumn get id => integer()();
  TextColumn get verseKey => text().unique()();
  IntColumn get chapterId => integer()();
  IntColumn get verseNumber => integer()();

  /// Texte Uthmani intégral (NE JAMAIS normaliser ni altérer).
  TextColumn get textUthmani => text()();

  /// Texte Tajwid coloré officiel QF (`text_uthmani_tajweed`), nullable si non synchronisé.
  TextColumn get textTajweed => text().nullable()();
  IntColumn get juzNumber => integer().withDefault(const Constant(0))();
  IntColumn get hizbNumber => integer().withDefault(const Constant(0))();
  IntColumn get rubElHizbNumber => integer().withDefault(const Constant(0))();
  IntColumn get pageNumber => integer().withDefault(const Constant(0))();

  /// Colonne normalisée UNIQUEMENT utilisée pour les requêtes de recherche locales.
  TextColumn get searchTextAr => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(
  name: 'idx_translations_verse_resource',
  columns: {#verseKey, #resourceId},
)
@TableIndex(name: 'idx_translations_search', columns: {#searchText})
class Translations extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get verseKey => text()();
  IntColumn get resourceId => integer()();
  TextColumn get language => text()();
  TextColumn get content => text()();
  TextColumn get resourceName => text().nullable()();
  TextColumn get searchText => text().withDefault(const Constant(''))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {verseKey, resourceId},
  ];
}

@TableIndex(
  name: 'idx_word_translations_verse_resource',
  columns: {#verseKey, #resourceId, #position},
)
class WordTranslations extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get verseKey => text()();
  IntColumn get wordId => integer()();
  IntColumn get resourceId => integer()();
  IntColumn get position => integer()();
  TextColumn get textUthmani => text()();
  TextColumn get translationText => text().nullable()();
  TextColumn get transliteration => text().nullable()();
  TextColumn get charTypeName => text().withDefault(const Constant('word'))();
  TextColumn get audioUrl => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {verseKey, wordId, resourceId},
  ];
}

@TableIndex(
  name: 'idx_tafsirs_verse_resource',
  columns: {#verseKey, #resourceId},
)
class Tafsirs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get verseKey => text()();
  IntColumn get resourceId => integer()();
  TextColumn get content => text()();
  TextColumn get authorName => text().nullable()();
  TextColumn get resourceName => text().nullable()();
  TextColumn get language => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {verseKey, resourceId},
  ];
}

class Reciters extends Table {
  IntColumn get id => integer()();
  TextColumn get recitationType => text()(); // 'ayah' | 'chapter'
  TextColumn get name => text()();
  TextColumn get arabicName => text().nullable()();
  TextColumn get style => text().nullable()();
  TextColumn get languageName => text().nullable()();

  @override
  Set<Column> get primaryKey => {id, recitationType};
}

@TableIndex(
  name: 'idx_recitations_reciter_chapter',
  columns: {#reciterId, #chapterId, #isChapterLevel},
)
@TableIndex(
  name: 'idx_recitations_verse',
  columns: {#reciterId, #verseKey},
)
class Recitations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get reciterId => integer()();
  IntColumn get chapterId => integer()();
  TextColumn get verseKey => text()();
  TextColumn get audioUrl => text()();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  BoolColumn get isChapterLevel => boolean().withDefault(const Constant(false))();
  TextColumn get segmentsJson => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {reciterId, verseKey, isChapterLevel},
  ];
}

class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get verseKey => text().unique()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get note => text().nullable()();
  IntColumn get highlightColor => integer().nullable()();
}

/// Suivi local du `الورد اليومي` (pages lues par jour).
class WirdLogs extends Table {
  TextColumn get dateKey => text()(); // Format 'yyyy-MM-dd'
  IntColumn get pagesRead => integer().withDefault(const Constant(0))();
  IntColumn get goalPages => integer().withDefault(const Constant(2))();
  IntColumn get lastPageNumber => integer().withDefault(const Constant(1))();
  TextColumn get lastVerseKey => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {dateKey};
}

class ReadingProgress extends Table {
  IntColumn get id => integer()(); // Singleton id = 1
  TextColumn get lastVerseKey => text()();
  IntColumn get lastChapterId => integer()();
  RealColumn get scrollPosition => real().withDefault(const Constant(0.0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_downloads_lookup', columns: {#reciterId, #chapterId})
class Downloads extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get reciterId => integer()();
  IntColumn get chapterId => integer()();
  TextColumn get recitationType => text()(); // 'ayah' | 'chapter'
  TextColumn get filePath => text()();
  IntColumn get fileSize => integer().withDefault(const Constant(0))();
  IntColumn get bytesDownloaded => integer().withDefault(const Constant(0))();
  TextColumn get downloadStatus => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {reciterId, chapterId, recitationType},
  ];
}

class SyncState extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get resourceFilter => text().unique()();
  TextColumn get syncToken => text().nullable()();
  DateTimeColumn get lastSuccessfulSync => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('idle'))();
  TextColumn get lastError => text().nullable()();
}

class QuranResourcesCatalog extends Table {
  TextColumn get resourceType => text()();
  IntColumn get resourceId => integer()();
  TextColumn get name => text()();
  TextColumn get authorName => text().nullable()();
  TextColumn get languageName => text().nullable()();
  TextColumn get slug => text().nullable()();

  @override
  Set<Column> get primaryKey => {resourceType, resourceId};
}

// ---------------------------------------------------------------------------
// TABLES DRIFT – Module « آية ورسالة » (Strictement locales & personnelles)
// ---------------------------------------------------------------------------

@TableIndex(name: 'idx_ayah_reflections_message', columns: {#messageId})
@TableIndex(name: 'idx_ayah_reflections_updated', columns: {#updatedAt})
class AyahReflections extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get messageId => text()();
  IntColumn get surahNumber => integer()();
  IntColumn get ayahNumber => integer()();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

@TableIndex(name: 'idx_ayah_actions_date', columns: {#dateKey})
class AyahDailyActions extends Table {
  TextColumn get messageId => text()();
  TextColumn get dateKey => text()(); // 'yyyy-MM-dd' local
  TextColumn get status => text()(); // notStarted | committed | completed | postponed
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {messageId, dateKey};
}

@TableIndex(name: 'idx_ayah_history_message', columns: {#messageId})
@TableIndex(name: 'idx_ayah_history_viewed', columns: {#viewedAt})
class AyahViewHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get messageId => text()();
  IntColumn get surahNumber => integer()();
  IntColumn get ayahNumber => integer()();
  DateTimeColumn get viewedAt => dateTime()();
  TextColumn get source => text().withDefault(const Constant('daily'))();
}

// ---------------------------------------------------------------------------
// TABLE DRIFT – Module « قلبي » (Suivi visuel indépendant des 114 sourates)
// ---------------------------------------------------------------------------

class HifzHeartSurahs extends Table {
  IntColumn get surahNumber => integer()();
  BoolColumn get isMemorized => boolean().withDefault(const Constant(false))();
  TextColumn get colorHex => text().withDefault(const Constant('#F2C6D0'))();
  DateTimeColumn get memorizedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {surahNumber};
}

@DriftDatabase(
  tables: [
    Chapters,
    Verses,
    Translations,
    WordTranslations,
    Tafsirs,
    Reciters,
    Recitations,
    Bookmarks,
    WirdLogs,
    ReadingProgress,
    Downloads,
    SyncState,
    QuranResourcesCatalog,
    AyahReflections,
    AyahDailyActions,
    AyahViewHistory,
    HifzHeartSurahs,
  ],
)
class QuranDatabase extends _$QuranDatabase {
  QuranDatabase([QueryExecutor? executor])
    : super(executor ?? openQuranDatabaseConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Migrations STRICTEMENT additives : aucune donnée utilisatrice supprimée.
      if (from < 2) {
        await m.addColumn(verses, verses.textTajweed);
        await m.addColumn(bookmarks, bookmarks.highlightColor);
        await m.createTable(wirdLogs);
      }
      if (from < 3) {
        await m.createTable(ayahReflections);
        await m.createTable(ayahDailyActions);
        await m.createTable(ayahViewHistory);
      }
      if (from < 4) {
        await m.createTable(hifzHeartSurahs);
      }
    },
  );
}
