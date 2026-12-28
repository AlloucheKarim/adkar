import 'package:drift/drift.dart';

import '../../../../core/database/quran_database.dart';
import '../../../quran_search/domain/arabic_search_normalizer.dart';
import '../../domain/entities/quran_entities.dart';

/// Source de données locale SQLite (Drift) – Source de vérité Offline-First.
class QuranLocalDataSource {
  final QuranDatabase db;

  QuranLocalDataSource(this.db);

  // -------------------------------------------------------------------------
  // CHAPTERS
  // -------------------------------------------------------------------------

  Future<void> upsertChapters(List<QuranChapter> items) async {
    if (items.isEmpty) return;
    await db.batch((batch) {
      batch.insertAllOnConflictUpdate(
        db.chapters,
        items.map(
          (c) => ChaptersCompanion(
            id: Value(c.id),
            nameArabic: Value(c.nameArabic),
            nameSimple: Value(c.nameSimple),
            nameComplex: Value(c.nameComplex),
            nameFrench: Value(c.nameFrench),
            revelationPlace: Value(c.revelationPlace),
            revelationOrder: Value(c.revelationOrder),
            versesCount: Value(c.versesCount),
            chapterOrder: Value(c.chapterOrder),
            bismillahPre: Value(c.bismillahPre),
          ),
        ),
      );
    });
  }

  Future<List<QuranChapter>> getChapters() async {
    final rows = await (db.select(db.chapters)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    return rows.map(_mapChapter).toList(growable: false);
  }

  Future<QuranChapter?> getChapterById(int id) async {
    final row = await (db.select(db.chapters)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _mapChapter(row);
  }

  Future<int> countChapters() async {
    final countExp = db.chapters.id.count();
    final row = await (db.selectOnly(db.chapters)..addColumns([countExp]))
        .getSingle();
    return row.read(countExp) ?? 0;
  }

  // -------------------------------------------------------------------------
  // VERSES, TRANSLATIONS, WORDS
  // -------------------------------------------------------------------------

  Future<void> upsertVersesBundle(List<QuranVerse> verses) async {
    if (verses.isEmpty) return;
    await db.transaction(() async {
      await db.batch((batch) {
        batch.insertAllOnConflictUpdate(
          db.verses,
          verses.map(
            (v) => VersesCompanion(
              id: Value(v.id),
              verseKey: Value(v.verseKey),
              chapterId: Value(v.chapterId),
              verseNumber: Value(v.verseNumber),
              textUthmani: Value(v.textUthmani),
              textTajweed: Value(v.textTajweed),
              juzNumber: Value(v.juzNumber),
              hizbNumber: Value(v.hizbNumber),
              rubElHizbNumber: Value(v.rubElHizbNumber),
              pageNumber: Value(v.pageNumber),
              searchTextAr: Value(
                ArabicSearchNormalizer.normalize(v.textUthmani),
              ),
            ),
          ),
        );

        final translationRows = verses
            .where((v) => v.translation != null && v.translation!.resourceId > 0)
            .map(
              (v) => TranslationsCompanion.insert(
                verseKey: v.verseKey,
                resourceId: v.translation!.resourceId,
                language: v.translation!.language,
                content: v.translation!.text,
                resourceName: Value(v.translation!.resourceName),
                searchText: Value(
                  ArabicSearchNormalizer.normalize(v.translation!.text),
                ),
              ),
            )
            .toList(growable: false);

        if (translationRows.isNotEmpty) {
          batch.insertAll(
            db.translations,
            translationRows,
            mode: InsertMode.insertOrReplace,
          );
        }

        final wordRows = <WordTranslationsCompanion>[];
        for (final v in verses) {
          for (final w in v.words) {
            if (w.wordId <= 0) continue;
            wordRows.add(
              WordTranslationsCompanion.insert(
                verseKey: v.verseKey,
                wordId: w.wordId,
                resourceId: w.resourceId,
                position: w.position,
                textUthmani: w.textUthmani,
                translationText: Value(w.translationText),
                transliteration: Value(w.transliteration),
                charTypeName: Value(w.charTypeName),
                audioUrl: Value(w.audioUrl),
              ),
            );
          }
        }
        if (wordRows.isNotEmpty) {
          batch.insertAll(
            db.wordTranslations,
            wordRows,
            mode: InsertMode.insertOrReplace,
          );
        }
      });
    });
  }

  Future<void> deleteVerseByKey(String verseKey) async {
    await (db.delete(db.verses)..where((t) => t.verseKey.equals(verseKey))).go();
  }

  Future<void> upsertTranslation(QuranTranslation tr) async {
    await db.into(db.translations).insert(
          TranslationsCompanion.insert(
            verseKey: tr.verseKey,
            resourceId: tr.resourceId,
            language: tr.language,
            content: tr.text,
            resourceName: Value(tr.resourceName),
            searchText: Value(ArabicSearchNormalizer.normalize(tr.text)),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> deleteTranslation(String verseKey, int resourceId) async {
    await (db.delete(db.translations)
          ..where(
            (t) =>
                t.verseKey.equals(verseKey) & t.resourceId.equals(resourceId),
          ))
        .go();
  }

  Future<void> replaceTranslationsForResource(
    int resourceId,
    List<QuranTranslation> rows,
  ) async {
    await db.transaction(() async {
      await (db.delete(db.translations)
            ..where((t) => t.resourceId.equals(resourceId)))
          .go();
      if (rows.isEmpty) return;
      await db.batch((batch) {
        batch.insertAll(
          db.translations,
          rows.map(
            (tr) => TranslationsCompanion.insert(
              verseKey: tr.verseKey,
              resourceId: tr.resourceId,
              language: tr.language,
              content: tr.text,
              resourceName: Value(tr.resourceName),
              searchText: Value(ArabicSearchNormalizer.normalize(tr.text)),
            ),
          ),
          mode: InsertMode.insertOrReplace,
        );
      });
    });
  }

  Future<void> upsertWordTranslation(QuranWordItem w) async {
    await db.into(db.wordTranslations).insert(
          WordTranslationsCompanion.insert(
            verseKey: w.verseKey,
            wordId: w.wordId,
            resourceId: w.resourceId,
            position: w.position,
            textUthmani: w.textUthmani,
            translationText: Value(w.translationText),
            transliteration: Value(w.transliteration),
            charTypeName: Value(w.charTypeName),
            audioUrl: Value(w.audioUrl),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> replaceWordsForResource(
    int resourceId,
    List<QuranWordItem> rows,
  ) async {
    await db.transaction(() async {
      await (db.delete(db.wordTranslations)
            ..where((t) => t.resourceId.equals(resourceId)))
          .go();
      if (rows.isEmpty) return;
      await db.batch((batch) {
        batch.insertAll(
          db.wordTranslations,
          rows.map(
            (w) => WordTranslationsCompanion.insert(
              verseKey: w.verseKey,
              wordId: w.wordId,
              resourceId: w.resourceId,
              position: w.position,
              textUthmani: w.textUthmani,
              translationText: Value(w.translationText),
              transliteration: Value(w.transliteration),
              charTypeName: Value(w.charTypeName),
              audioUrl: Value(w.audioUrl),
            ),
          ),
          mode: InsertMode.insertOrReplace,
        );
      });
    });
  }

  Future<List<QuranVerse>> getVersesByChapter(
    int chapterId, {
    int? translationResourceId,
    int? wordByWordResourceId,
    bool includeWords = false,
    int limit = 50,
    int offset = 0,
  }) async {
    final verseRows = await (db.select(db.verses)
          ..where((t) => t.chapterId.equals(chapterId))
          ..orderBy([(t) => OrderingTerm.asc(t.verseNumber)])
          ..limit(limit, offset: offset))
        .get();

    if (verseRows.isEmpty) return const [];
    final keys = verseRows.map((v) => v.verseKey).toList(growable: false);

    final translationsByKey = <String, QuranTranslation>{};
    if (translationResourceId != null) {
      final trRows = await (db.select(db.translations)
            ..where(
              (t) =>
                  t.verseKey.isIn(keys) &
                  t.resourceId.equals(translationResourceId),
            ))
          .get();
      for (final row in trRows) {
        translationsByKey[row.verseKey] = QuranTranslation(
          resourceId: row.resourceId,
          verseKey: row.verseKey,
          language: row.language,
          text: row.content,
          resourceName: row.resourceName,
        );
      }
    }

    final wordsByKey = <String, List<QuranWordItem>>{};
    if (includeWords) {
      final query = db.select(db.wordTranslations)
        ..where((t) {
          final inKeys = t.verseKey.isIn(keys);
          if (wordByWordResourceId != null) {
            return inKeys & t.resourceId.equals(wordByWordResourceId);
          }
          return inKeys;
        })
        ..orderBy([(t) => OrderingTerm.asc(t.position)]);
      final wRows = await query.get();
      for (final row in wRows) {
        wordsByKey.putIfAbsent(row.verseKey, () => []).add(
              QuranWordItem(
                wordId: row.wordId,
                verseKey: row.verseKey,
                resourceId: row.resourceId,
                position: row.position,
                textUthmani: row.textUthmani,
                translationText: row.translationText,
                transliteration: row.transliteration,
                charTypeName: row.charTypeName,
                audioUrl: row.audioUrl,
              ),
            );
      }
    }

    return verseRows
        .map(
          (v) => QuranVerse(
            id: v.id,
            verseKey: v.verseKey,
            chapterId: v.chapterId,
            verseNumber: v.verseNumber,
            textUthmani: v.textUthmani,
            textTajweed: v.textTajweed,
            juzNumber: v.juzNumber,
            hizbNumber: v.hizbNumber,
            rubElHizbNumber: v.rubElHizbNumber,
            pageNumber: v.pageNumber,
            translation: translationsByKey[v.verseKey],
            words: wordsByKey[v.verseKey] ?? const [],
          ),
        )
        .toList(growable: false);
  }

  /// يجلب جميع آيات صفحة واحدة (1..604) من مصحف المدينة للتقليب السلس بين جميع الصفحات.
  Future<List<QuranVerse>> getVersesByPage(int pageNumber) async {
    final safePage = pageNumber.clamp(1, 604);
    final verseRows = await (db.select(db.verses)
          ..where((t) => t.pageNumber.equals(safePage))
          ..orderBy([
            (t) => OrderingTerm.asc(t.chapterId),
            (t) => OrderingTerm.asc(t.verseNumber),
          ]))
        .get();
    return verseRows
        .map(
          (v) => QuranVerse(
            id: v.id,
            verseKey: v.verseKey,
            chapterId: v.chapterId,
            verseNumber: v.verseNumber,
            textUthmani: v.textUthmani,
            textTajweed: v.textTajweed,
            juzNumber: v.juzNumber,
            hizbNumber: v.hizbNumber,
            rubElHizbNumber: v.rubElHizbNumber,
            pageNumber: v.pageNumber,
          ),
        )
        .toList(growable: false);
  }

  Future<QuranVerse?> getVerseByKey(
    String verseKey, {
    int? translationResourceId,
    int? wordByWordResourceId,
    bool includeWords = true,
  }) async {
    final row = await (db.select(db.verses)
          ..where((t) => t.verseKey.equals(verseKey)))
        .getSingleOrNull();
    if (row == null) return null;

    QuranTranslation? translation;
    if (translationResourceId != null) {
      final tr = await (db.select(db.translations)
            ..where(
              (t) =>
                  t.verseKey.equals(verseKey) &
                  t.resourceId.equals(translationResourceId),
            ))
          .getSingleOrNull();
      if (tr != null) {
        translation = QuranTranslation(
          resourceId: tr.resourceId,
          verseKey: tr.verseKey,
          language: tr.language,
          text: tr.content,
          resourceName: tr.resourceName,
        );
      }
    }

    final words = <QuranWordItem>[];
    if (includeWords) {
      final wQuery = db.select(db.wordTranslations)
        ..where((t) {
          if (wordByWordResourceId != null) {
            return t.verseKey.equals(verseKey) &
                t.resourceId.equals(wordByWordResourceId);
          }
          return t.verseKey.equals(verseKey);
        })
        ..orderBy([(t) => OrderingTerm.asc(t.position)]);
      for (final w in await wQuery.get()) {
        words.add(
          QuranWordItem(
            wordId: w.wordId,
            verseKey: w.verseKey,
            resourceId: w.resourceId,
            position: w.position,
            textUthmani: w.textUthmani,
            translationText: w.translationText,
            transliteration: w.transliteration,
            charTypeName: w.charTypeName,
            audioUrl: w.audioUrl,
          ),
        );
      }
    }

    return QuranVerse(
      id: row.id,
      verseKey: row.verseKey,
      chapterId: row.chapterId,
      verseNumber: row.verseNumber,
      textUthmani: row.textUthmani,
      textTajweed: row.textTajweed,
      juzNumber: row.juzNumber,
      hizbNumber: row.hizbNumber,
      rubElHizbNumber: row.rubElHizbNumber,
      pageNumber: row.pageNumber,
      translation: translation,
      words: words,
    );
  }

  Future<int> countVerses() async {
    final countExp = db.verses.id.count();
    final row = await (db.selectOnly(db.verses)..addColumns([countExp]))
        .getSingle();
    return row.read(countExp) ?? 0;
  }

  // -------------------------------------------------------------------------
  // TAFSIRS
  // -------------------------------------------------------------------------

  Future<void> upsertTafsir(QuranTafsir tafsir) async {
    await db.into(db.tafsirs).insert(
          TafsirsCompanion.insert(
            verseKey: tafsir.verseKey,
            resourceId: tafsir.resourceId,
            content: tafsir.text,
            authorName: Value(tafsir.authorName),
            resourceName: Value(tafsir.resourceName),
            language: tafsir.language,
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> deleteTafsir(String verseKey, int resourceId) async {
    await (db.delete(db.tafsirs)
          ..where(
            (t) =>
                t.verseKey.equals(verseKey) & t.resourceId.equals(resourceId),
          ))
        .go();
  }

  Future<void> replaceTafsirsForResource(
    int resourceId,
    List<QuranTafsir> rows,
  ) async {
    await db.transaction(() async {
      await (db.delete(db.tafsirs)
            ..where((t) => t.resourceId.equals(resourceId)))
          .go();
      if (rows.isEmpty) return;
      await db.batch((batch) {
        batch.insertAll(
          db.tafsirs,
          rows.map(
            (tf) => TafsirsCompanion.insert(
              verseKey: tf.verseKey,
              resourceId: tf.resourceId,
              content: tf.text,
              authorName: Value(tf.authorName),
              resourceName: Value(tf.resourceName),
              language: tf.language,
            ),
          ),
          mode: InsertMode.insertOrReplace,
        );
      });
    });
  }

  Future<QuranTafsir?> getTafsir(String verseKey, int resourceId) async {
    final row = await (db.select(db.tafsirs)
          ..where(
            (t) =>
                t.verseKey.equals(verseKey) & t.resourceId.equals(resourceId),
          ))
        .getSingleOrNull();
    if (row == null) return null;
    return QuranTafsir(
      resourceId: row.resourceId,
      verseKey: row.verseKey,
      text: row.content,
      authorName: row.authorName,
      resourceName: row.resourceName,
      language: row.language,
    );
  }

  // -------------------------------------------------------------------------
  // CATALOG, RECITERS & AUDIO
  // -------------------------------------------------------------------------

  Future<void> upsertResourcesCatalog(List<QuranResourceInfo> items) async {
    if (items.isEmpty) return;
    await db.batch((batch) {
      batch.insertAllOnConflictUpdate(
        db.quranResourcesCatalog,
        items.map(
          (r) => QuranResourcesCatalogCompanion(
            resourceType: Value(r.resourceType),
            resourceId: Value(r.resourceId),
            name: Value(r.name),
            authorName: Value(r.authorName),
            languageName: Value(r.languageName),
            slug: Value(r.slug),
          ),
        ),
      );
    });
  }

  Future<List<QuranResourceInfo>> getResourcesCatalog(
    String resourceType,
  ) async {
    final rows = await (db.select(db.quranResourcesCatalog)
          ..where((t) => t.resourceType.equals(resourceType))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    return rows
        .map(
          (r) => QuranResourceInfo(
            resourceType: r.resourceType,
            resourceId: r.resourceId,
            name: r.name,
            authorName: r.authorName,
            languageName: r.languageName,
            slug: r.slug,
          ),
        )
        .toList(growable: false);
  }

  Future<void> upsertReciters(List<QuranReciter> items) async {
    if (items.isEmpty) return;
    await db.batch((batch) {
      batch.insertAllOnConflictUpdate(
        db.reciters,
        items.map(
          (r) => RecitersCompanion(
            id: Value(r.id),
            recitationType: Value(
              r.scope == RecitationScope.chapter ? 'chapter' : 'ayah',
            ),
            name: Value(r.name),
            arabicName: Value(r.arabicName),
            style: Value(r.style),
            languageName: Value(r.languageName),
          ),
        ),
      );
    });
  }

  Future<List<QuranReciter>> getReciters(RecitationScope scope) async {
    final typeStr = scope == RecitationScope.chapter ? 'chapter' : 'ayah';
    final rows = await (db.select(db.reciters)
          ..where((t) => t.recitationType.equals(typeStr))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    return rows
        .map(
          (r) => QuranReciter(
            id: r.id,
            name: r.name,
            arabicName: r.arabicName,
            style: r.style,
            scope: scope,
            languageName: r.languageName,
          ),
        )
        .toList(growable: false);
  }

  Future<void> upsertRecitations(List<QuranRecitationAudio> items) async {
    if (items.isEmpty) return;
    await db.batch((batch) {
      batch.insertAll(
        db.recitations,
        items.map(
          (a) => RecitationsCompanion.insert(
            reciterId: a.reciterId,
            chapterId: a.chapterId,
            verseKey: a.verseKey,
            audioUrl: a.audioUrl,
            durationMs: Value(a.durationMs),
            isChapterLevel: Value(a.isChapterLevel),
            segmentsJson: Value(a.segmentsJson),
          ),
        ),
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  Future<List<QuranRecitationAudio>> getRecitationsForChapter(
    int reciterId,
    int chapterId, {
    required bool isChapterLevel,
  }) async {
    final rows = await (db.select(db.recitations)
          ..where(
            (t) =>
                t.reciterId.equals(reciterId) &
                t.chapterId.equals(chapterId) &
                t.isChapterLevel.equals(isChapterLevel),
          ))
        .get();
    final mapped = rows
        .map(
          (a) => QuranRecitationAudio(
            id: a.id,
            reciterId: a.reciterId,
            chapterId: a.chapterId,
            verseKey: a.verseKey,
            audioUrl: a.audioUrl,
            durationMs: a.durationMs,
            isChapterLevel: a.isChapterLevel,
            segmentsJson: a.segmentsJson,
          ),
        )
        .toList();
    // Tri numérique par numéro de verset (évite que 1:10 passe avant 1:2)
    mapped.sort((a, b) {
      final na = int.tryParse(a.verseKey.split(':').last) ?? 0;
      final nb = int.tryParse(b.verseKey.split(':').last) ?? 0;
      return na.compareTo(nb);
    });
    return mapped;
  }

  // -------------------------------------------------------------------------
  // BOOKMARKS & READING PROGRESS
  // -------------------------------------------------------------------------

  Future<void> saveBookmark(
    String verseKey, {
    String? note,
    int? highlightColor,
  }) async {
    await db.into(db.bookmarks).insert(
          BookmarksCompanion.insert(
            verseKey: verseKey,
            createdAt: DateTime.now(),
            note: Value(note),
            highlightColor: Value(highlightColor),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> deleteBookmark(String verseKey) async {
    await (db.delete(db.bookmarks)..where((t) => t.verseKey.equals(verseKey)))
        .go();
  }

  Future<bool> isBookmarked(String verseKey) async {
    final row = await (db.select(db.bookmarks)
          ..where((t) => t.verseKey.equals(verseKey)))
        .getSingleOrNull();
    return row != null;
  }

  Future<List<QuranBookmark>> getBookmarks() async {
    final rows = await (db.select(db.bookmarks)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    final results = <QuranBookmark>[];
    for (final b in rows) {
      final verse = await (db.select(db.verses)
            ..where((t) => t.verseKey.equals(b.verseKey)))
          .getSingleOrNull();
      final chapter = verse == null
          ? null
          : await (db.select(db.chapters)
                ..where((t) => t.id.equals(verse.chapterId)))
              .getSingleOrNull();
      results.add(
        QuranBookmark(
          id: b.id,
          verseKey: b.verseKey,
          createdAt: b.createdAt,
          note: b.note,
          highlightColor: b.highlightColor,
          versePreviewAr: verse?.textUthmani,
          chapterNameAr: chapter?.nameArabic,
        ),
      );
    }
    return results;
  }

  // -------------------------------------------------------------------------
  // WIRD (الورد اليومي)
  // -------------------------------------------------------------------------

  String _todayKey([DateTime? date]) {
    final d = date ?? DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<QuranWirdSummary> getTodayWird({int defaultGoalPages = 2}) async {
    final key = _todayKey();
    final row = await (db.select(db.wirdLogs)
          ..where((t) => t.dateKey.equals(key)))
        .getSingleOrNull();
    final streak = await _computeWirdStreak();
    if (row == null) {
      return QuranWirdSummary(
        dateKey: key,
        pagesRead: 0,
        goalPages: defaultGoalPages,
        streakDays: streak,
      );
    }
    return QuranWirdSummary(
      dateKey: row.dateKey,
      pagesRead: row.pagesRead,
      goalPages: row.goalPages,
      lastPageNumber: row.lastPageNumber,
      lastVerseKey: row.lastVerseKey,
      streakDays: streak,
    );
  }

  Future<void> recordWirdPageRead({
    required int pageNumber,
    String? verseKey,
    int defaultGoalPages = 2,
    bool increment = true,
  }) async {
    final key = _todayKey();
    final existing = await (db.select(db.wirdLogs)
          ..where((t) => t.dateKey.equals(key)))
        .getSingleOrNull();
    final nextPages = existing == null
        ? (increment ? 1 : 0)
        : (increment && existing.lastPageNumber != pageNumber
            ? existing.pagesRead + 1
            : existing.pagesRead);
    await db.into(db.wirdLogs).insertOnConflictUpdate(
          WirdLogsCompanion(
            dateKey: Value(key),
            pagesRead: Value(nextPages),
            goalPages: Value(existing?.goalPages ?? defaultGoalPages),
            lastPageNumber: Value(pageNumber),
            lastVerseKey: Value(verseKey ?? existing?.lastVerseKey),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  Future<void> setWirdGoal(int goalPages) async {
    final key = _todayKey();
    final safeGoal = goalPages.clamp(1, 30);
    final existing = await (db.select(db.wirdLogs)
          ..where((t) => t.dateKey.equals(key)))
        .getSingleOrNull();
    await db.into(db.wirdLogs).insertOnConflictUpdate(
          WirdLogsCompanion(
            dateKey: Value(key),
            pagesRead: Value(existing?.pagesRead ?? 0),
            goalPages: Value(safeGoal),
            lastPageNumber: Value(existing?.lastPageNumber ?? 1),
            lastVerseKey: Value(existing?.lastVerseKey),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  /// يُنهي ورد اليوم بالكامل بتحديد عدد الصفحات المقروءة = الهدف اليومي.
  Future<void> completeTodayWird({
    required int goalPages,
    int? pageNumber,
    String? verseKey,
  }) async {
    final key = _todayKey();
    final safeGoal = goalPages.clamp(1, 60);
    final existing = await (db.select(db.wirdLogs)
          ..where((t) => t.dateKey.equals(key)))
        .getSingleOrNull();
    await db.into(db.wirdLogs).insertOnConflictUpdate(
          WirdLogsCompanion(
            dateKey: Value(key),
            pagesRead: Value(safeGoal),
            goalPages: Value(safeGoal),
            lastPageNumber: Value(pageNumber ?? existing?.lastPageNumber ?? 1),
            lastVerseKey: Value(verseKey ?? existing?.lastVerseKey),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  /// يُعيد عدّاد ورد اليوم إلى الصفر مع الإبقاء على الهدف اليومي نفسه.
  Future<void> resetTodayWird({int defaultGoalPages = 2}) async {
    final key = _todayKey();
    final existing = await (db.select(db.wirdLogs)
          ..where((t) => t.dateKey.equals(key)))
        .getSingleOrNull();
    await db.into(db.wirdLogs).insertOnConflictUpdate(
          WirdLogsCompanion(
            dateKey: Value(key),
            pagesRead: const Value(0),
            goalPages: Value(existing?.goalPages ?? defaultGoalPages),
            lastPageNumber: Value(existing?.lastPageNumber ?? 0),
            lastVerseKey: Value(existing?.lastVerseKey),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  Future<int> _computeWirdStreak() async {
    final rows = await (db.select(db.wirdLogs)
          ..where((t) => t.pagesRead.isBiggerThanValue(0))
          ..orderBy([(t) => OrderingTerm.desc(t.dateKey)]))
        .get();
    if (rows.isEmpty) return 0;

    final keys = rows.map((r) => r.dateKey).toSet();
    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!keys.contains(_todayKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (keys.contains(_todayKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Future<void> saveReadingProgress({
    required int chapterId,
    required String verseKey,
    double scrollPosition = 0.0,
  }) async {
    await db.into(db.readingProgress).insertOnConflictUpdate(
          ReadingProgressCompanion(
            id: const Value(1),
            lastChapterId: Value(chapterId),
            lastVerseKey: Value(verseKey),
            scrollPosition: Value(scrollPosition),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  Future<QuranReadingProgress?> getReadingProgress() async {
    final row = await (db.select(db.readingProgress)
          ..where((t) => t.id.equals(1)))
        .getSingleOrNull();
    if (row == null) return null;
    final chapter = await getChapterById(row.lastChapterId);
    return QuranReadingProgress(
      lastVerseKey: row.lastVerseKey,
      lastChapterId: row.lastChapterId,
      scrollPosition: row.scrollPosition,
      updatedAt: row.updatedAt,
      chapterNameAr: chapter?.nameArabic,
      chapterNameFr: chapter?.nameFrench ?? chapter?.nameSimple,
    );
  }

  // -------------------------------------------------------------------------
  // DOWNLOADS
  // -------------------------------------------------------------------------

  Future<void> upsertDownload({
    required int reciterId,
    required int chapterId,
    required RecitationScope scope,
    required String filePath,
    required int fileSize,
    required int bytesDownloaded,
    required DownloadStatus status,
  }) async {
    final typeStr = scope == RecitationScope.chapter ? 'chapter' : 'ayah';
    await db.into(db.downloads).insert(
          DownloadsCompanion.insert(
            reciterId: reciterId,
            chapterId: chapterId,
            recitationType: typeStr,
            filePath: filePath,
            fileSize: Value(fileSize),
            bytesDownloaded: Value(bytesDownloaded),
            downloadStatus: status.name,
            updatedAt: DateTime.now(),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<QuranDownloadItem?> getDownload({
    required int reciterId,
    required int chapterId,
    RecitationScope scope = RecitationScope.chapter,
  }) async {
    final typeStr = scope == RecitationScope.chapter ? 'chapter' : 'ayah';
    final row = await (db.select(db.downloads)
          ..where(
            (t) =>
                t.reciterId.equals(reciterId) &
                t.chapterId.equals(chapterId) &
                t.recitationType.equals(typeStr),
          ))
        .getSingleOrNull();
    return row == null ? null : _mapDownload(row);
  }

  Future<List<QuranDownloadItem>> getAllDownloads() async {
    final rows = await (db.select(db.downloads)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
    return rows.map(_mapDownload).toList(growable: false);
  }

  Future<void> deleteDownloadRecord(int id) async {
    await (db.delete(db.downloads)..where((t) => t.id.equals(id))).go();
  }

  // -------------------------------------------------------------------------
  // SYNC STATE
  // -------------------------------------------------------------------------

  Future<QuranSyncState?> getSyncState(String canonicalFilter) async {
    final row = await (db.select(db.syncState)
          ..where((t) => t.resourceFilter.equals(canonicalFilter)))
        .getSingleOrNull();
    if (row == null) return null;
    return QuranSyncState(
      resourceFilter: row.resourceFilter,
      syncToken: row.syncToken,
      lastSuccessfulSync: row.lastSuccessfulSync,
      status: row.status,
      lastError: row.lastError,
    );
  }

  Future<List<QuranSyncState>> getAllSyncStates() async {
    final rows = await db.select(db.syncState).get();
    return rows
        .map(
          (r) => QuranSyncState(
            resourceFilter: r.resourceFilter,
            syncToken: r.syncToken,
            lastSuccessfulSync: r.lastSuccessfulSync,
            status: r.status,
            lastError: r.lastError,
          ),
        )
        .toList(growable: false);
  }

  Future<void> upsertSyncState({
    required String canonicalFilter,
    String? syncToken,
    DateTime? lastSuccessfulSync,
    required String status,
    String? lastError,
  }) async {
    final existing = await getSyncState(canonicalFilter);
    await db.into(db.syncState).insert(
          SyncStateCompanion.insert(
            resourceFilter: canonicalFilter,
            syncToken: Value(syncToken ?? existing?.syncToken),
            lastSuccessfulSync: Value(
              lastSuccessfulSync ?? existing?.lastSuccessfulSync,
            ),
            status: Value(status),
            lastError: Value(lastError),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  // -------------------------------------------------------------------------
  // LOCAL SEARCH (offline, Unicode safe)
  // -------------------------------------------------------------------------

  Future<List<QuranSearchResult>> searchLocal(
    String rawQuery, {
    int limit = 60,
  }) async {
    final query = rawQuery.trim();
    if (query.isEmpty) return const [];

    final results = <QuranSearchResult>[];

    // 1. Recherche directe par référence (ex. 2:255)
    final parsedKey = ArabicSearchNormalizer.parseVerseKeyQuery(query);
    if (parsedKey != null) {
      final verse = await getVerseByKey(parsedKey, includeWords: false);
      if (verse != null) {
        final chapter = await getChapterById(verse.chapterId);
        results.add(
          QuranSearchResult(
            type: QuranSearchResultType.reference,
            chapterId: verse.chapterId,
            verseKey: verse.verseKey,
            title: chapter?.nameArabic ?? 'سورة ${verse.chapterId}',
            subtitle: verse.verseKey,
            highlightSnippet: verse.textUthmani,
          ),
        );
      }
    }

    final normalized = ArabicSearchNormalizer.normalize(query);
    if (normalized.isEmpty) return results;

    // 2. Recherche sur les sourates
    final chapters = await getChapters();
    for (final c in chapters) {
      final arNorm = ArabicSearchNormalizer.normalize(c.nameArabic);
      final frNorm = ArabicSearchNormalizer.normalize(c.nameFrench ?? '');
      final simpleNorm = ArabicSearchNormalizer.normalize(c.nameSimple);
      if (arNorm.contains(normalized) ||
          frNorm.contains(normalized) ||
          simpleNorm.contains(normalized) ||
          '${c.id}' == query) {
        results.add(
          QuranSearchResult(
            type: QuranSearchResultType.chapter,
            chapterId: c.id,
            title: '${c.id}. ${c.nameArabic}',
            subtitle: c.nameFrench ?? c.nameSimple,
          ),
        );
      }
    }

    // 3. Recherche texte arabe (colonne dédiée searchTextAr, jamais le texte affiché)
    final remaining = (limit - results.length).clamp(0, limit);
    if (remaining > 0) {
      final verseMatches = await (db.select(db.verses)
            ..where((t) => t.searchTextAr.like('%$normalized%'))
            ..limit(remaining))
          .get();
      for (final v in verseMatches) {
        results.add(
          QuranSearchResult(
            type: QuranSearchResultType.verseArabic,
            chapterId: v.chapterId,
            verseKey: v.verseKey,
            title: v.verseKey,
            subtitle: v.textUthmani,
            highlightSnippet: v.textUthmani,
          ),
        );
      }
    }

    // 4. Recherche traduction française
    final remainingTr = (limit - results.length).clamp(0, limit);
    if (remainingTr > 0) {
      final trMatches = await (db.select(db.translations)
            ..where((t) => t.searchText.like('%$normalized%'))
            ..limit(remainingTr))
          .get();
      for (final tr in trMatches) {
        final chapterId = int.tryParse(tr.verseKey.split(':').first) ?? 1;
        results.add(
          QuranSearchResult(
            type: QuranSearchResultType.translation,
            chapterId: chapterId,
            verseKey: tr.verseKey,
            title: tr.verseKey,
            subtitle: tr.content,
            highlightSnippet: tr.content,
          ),
        );
      }
    }

    return results;
  }

  // -------------------------------------------------------------------------
  // DATA INTEGRITY CHECK (sacred text verification)
  // -------------------------------------------------------------------------

  Future<QuranIntegrityReport> verifyIntegrity() async {
    final issues = <String>[];
    final chapters = await getChapters();
    final verseCount = await countVerses();

    if (chapters.isNotEmpty && chapters.length != 114) {
      issues.add('Nombre de sourates incohérent : ${chapters.length}/114.');
    }

    // Vérification de l'ordre des sourates 1..114
    for (var i = 0; i < chapters.length; i++) {
      final c = chapters[i];
      if (c.id != i + 1) {
        issues.add('Ordre de sourate inattendu à la position ${i + 1} (id=${c.id}).');
        break;
      }
      if (c.nameArabic.trim().isEmpty) {
        issues.add('Nom arabe manquant pour la sourate ${c.id}.');
      }
    }

    // Vérification de la cohérence versets <-> chapitre
    for (final c in chapters) {
      final countExp = db.verses.id.count();
      final row = await (db.selectOnly(db.verses)
            ..addColumns([countExp])
            ..where(db.verses.chapterId.equals(c.id)))
          .getSingle();
      final localCount = row.read(countExp) ?? 0;
      if (localCount > 0 && localCount != c.versesCount) {
        issues.add(
          'Sourate ${c.id} (${c.nameSimple}) : $localCount versets locaux au lieu de ${c.versesCount}.',
        );
      }
    }

    // Vérification qu'aucun verset n'a de texte Uthmani vide
    final emptyCountExp = db.verses.id.count();
    final emptyRow = await (db.selectOnly(db.verses)
          ..addColumns([emptyCountExp])
          ..where(db.verses.textUthmani.equals('')))
        .getSingle();
    final emptyCount = emptyRow.read(emptyCountExp) ?? 0;
    if (emptyCount > 0) {
      issues.add('$emptyCount verset(s) possèdent un texte arabe vide.');
    }

    return QuranIntegrityReport(
      chapterCount: chapters.length,
      verseCount: verseCount,
      issues: issues,
    );
  }

  QuranChapter _mapChapter(Chapter r) => QuranChapter(
        id: r.id,
        nameArabic: r.nameArabic,
        nameSimple: r.nameSimple,
        nameComplex: r.nameComplex,
        nameFrench: r.nameFrench,
        revelationPlace: r.revelationPlace,
        revelationOrder: r.revelationOrder,
        versesCount: r.versesCount,
        chapterOrder: r.chapterOrder,
        bismillahPre: r.bismillahPre,
      );

  QuranDownloadItem _mapDownload(Download r) => QuranDownloadItem(
        id: r.id,
        reciterId: r.reciterId,
        chapterId: r.chapterId,
        scope: r.recitationType == 'chapter'
            ? RecitationScope.chapter
            : RecitationScope.ayah,
        filePath: r.filePath,
        fileSize: r.fileSize,
        bytesDownloaded: r.bytesDownloaded,
        status: DownloadStatus.values.firstWhere(
          (e) => e.name == r.downloadStatus,
          orElse: () => DownloadStatus.failed,
        ),
        updatedAt: r.updatedAt,
      );
}
