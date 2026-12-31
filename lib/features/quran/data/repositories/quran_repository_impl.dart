import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/connectivity_service.dart';
import '../../domain/entities/quran_entities.dart';
import '../../domain/repositories/quran_repository.dart';
import '../datasources/quran_local_datasource.dart';
import '../datasources/quran_remote_datasource.dart';

/// Implémentation Offline-First du repository Coran.
/// SQLite est TOUJOURS privilégié pour l'affichage.
/// L'API distante (proxy) sert à rafraîchir le cache et à récupérer les ressources
/// à la demande lorsque l'utilisatrice est connectée.
class QuranRepositoryImpl implements QuranRepository {
  final QuranLocalDataSource local;
  final QuranRemoteDataSource remote;
  final ConnectivityService connectivity;

  QuranRepositoryImpl({
    required this.local,
    required this.remote,
    required this.connectivity,
  });

  @override
  Future<List<QuranChapter>> getChapters({bool forceRefresh = false}) async {
    final cached = await local.getChapters();
    if (cached.isNotEmpty && !forceRefresh) {
      return cached;
    }

    if (remote.isConfigured && await connectivity.isOnline) {
      try {
        final fetched = await remote.fetchChapters(language: 'fr');
        if (fetched.isNotEmpty) {
          await local.upsertChapters(fetched);
          return local.getChapters();
        }
      } catch (_) {
        // Repli silencieux sur le cache local si disponible
      }
    }
    return cached;
  }

  @override
  Future<QuranChapter?> getChapterById(int chapterId) {
    return local.getChapterById(chapterId);
  }

  @override
  Future<List<QuranVerse>> getVersesByChapter(
    int chapterId, {
    int? translationResourceId,
    int? wordByWordResourceId,
    bool includeWords = false,
    int limit = 50,
    int offset = 0,
  }) async {
    final cached = await local.getVersesByChapter(
      chapterId,
      translationResourceId: translationResourceId,
      wordByWordResourceId: wordByWordResourceId,
      includeWords: includeWords,
      limit: limit,
      offset: offset,
    );

    final needsTranslationFetch = translationResourceId != null &&
        cached.isNotEmpty &&
        cached.every((v) => v.translation == null);
    final needsWordsFetch =
        includeWords && cached.isNotEmpty && cached.every((v) => v.words.isEmpty);
    final needsTajweedFetch =
        cached.isNotEmpty && cached.every((v) => v.textTajweed == null || v.textTajweed!.isEmpty);

    if ((cached.isEmpty ||
            needsTranslationFetch ||
            needsWordsFetch ||
            needsTajweedFetch) &&
        remote.isConfigured &&
        await connectivity.isOnline) {
      try {
        final page = (offset ~/ limit) + 1;
        final fetched = await remote.fetchVersesByChapter(
          chapterId,
          translationId: translationResourceId,
          includeWords: includeWords || wordByWordResourceId != null,
          wordByWordResourceId: wordByWordResourceId,
          page: page,
          perPage: limit,
        );
        if (fetched.isNotEmpty) {
          await local.upsertVersesBundle(fetched);
          return local.getVersesByChapter(
            chapterId,
            translationResourceId: translationResourceId,
            wordByWordResourceId: wordByWordResourceId,
            includeWords: includeWords,
            limit: limit,
            offset: offset,
          );
        }
      } catch (_) {
        // On conserve strictement ce qui est en local
      }
    }

    return cached;
  }

  @override
  Future<QuranVerse?> getVerseByKey(
    String verseKey, {
    int? translationResourceId,
    int? wordByWordResourceId,
    bool includeWords = true,
  }) {
    return local.getVerseByKey(
      verseKey,
      translationResourceId: translationResourceId,
      wordByWordResourceId: wordByWordResourceId,
      includeWords: includeWords,
    );
  }

  @override
  Future<QuranTafsir?> getTafsirForVerse(
    String verseKey, {
    required int resourceId,
    bool allowRemoteFallback = true,
  }) async {
    final cached = await local.getTafsir(verseKey, resourceId);
    if (cached != null) return cached;

    if (allowRemoteFallback &&
        remote.isConfigured &&
        await connectivity.isOnline) {
      try {
        final fetched = await remote.fetchTafsirByAyah(resourceId, verseKey);
        if (fetched != null && fetched.text.isNotEmpty) {
          await local.upsertTafsir(fetched);
          return fetched;
        }
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  @override
  Future<List<QuranResourceInfo>> getAvailableResources(
    String resourceType, {
    String? language,
    bool forceRefresh = false,
  }) async {
    final cached = await local.getResourcesCatalog(resourceType);
    if (cached.isNotEmpty && !forceRefresh) {
      return _filterByLanguage(cached, language);
    }

    if (remote.isConfigured && await connectivity.isOnline) {
      try {
        final fetched = switch (resourceType) {
          'translation' =>
            await remote.fetchTranslationResources(language: language ?? 'fr'),
          'tafsir' =>
            await remote.fetchTafsirResources(language: language ?? 'fr'),
          _ => const <QuranResourceInfo>[],
        };
        if (fetched.isNotEmpty) {
          await local.upsertResourcesCatalog(fetched);
          return _filterByLanguage(
            await local.getResourcesCatalog(resourceType),
            language,
          );
        }
      } catch (_) {
        // Fallback sur cache
      }
    }

    return _filterByLanguage(cached, language);
  }

  List<QuranResourceInfo> _filterByLanguage(
    List<QuranResourceInfo> items,
    String? language,
  ) {
    if (language == null || language.isEmpty) return items;
    final target = language.toLowerCase();
    final filtered = items.where((r) {
      final lang = r.languageName?.toLowerCase() ?? '';
      return lang.startsWith(target) ||
          (target == 'fr' && lang.contains('french')) ||
          (target == 'fr' && lang.contains('français'));
    }).toList(growable: false);
    return filtered.isNotEmpty ? filtered : items;
  }

  @override
  Future<List<QuranReciter>> getReciters({
    RecitationScope scope = RecitationScope.chapter,
    bool forceRefresh = false,
  }) async {
    final cached = await local.getReciters(scope);
    if (cached.isNotEmpty && !forceRefresh) return cached;

    if (remote.isConfigured && await connectivity.isOnline) {
      try {
        final fetched = await remote.fetchReciters(scope: scope);
        if (fetched.isNotEmpty) {
          await local.upsertReciters(fetched);
          return local.getReciters(scope);
        }
      } catch (_) {
        // Repli cache
      }
    }
    return cached;
  }

  @override
  Future<List<QuranRecitationAudio>> getAudioForChapter(
    int reciterId,
    int chapterId, {
    RecitationScope scope = RecitationScope.chapter,
  }) async {
    final isChapterLevel = scope == RecitationScope.chapter;
    final cached = await local.getRecitationsForChapter(
      reciterId,
      chapterId,
      isChapterLevel: isChapterLevel,
    );
    if (cached.isNotEmpty) return cached;

    if (remote.isConfigured && await connectivity.isOnline) {
      try {
        if (isChapterLevel) {
          final fetched = await remote.fetchChapterAudio(reciterId, chapterId);
          if (fetched != null) {
            await local.upsertRecitations([fetched]);
            return [fetched];
          }
        } else {
          final fetched =
              await remote.fetchAyahAudioByChapter(reciterId, chapterId);
          if (fetched.isNotEmpty) {
            await local.upsertRecitations(fetched);
            return local.getRecitationsForChapter(
              reciterId,
              chapterId,
              isChapterLevel: false,
            );
          }
        }
      } catch (_) {
        return const [];
      }
    }

    return const [];
  }

  @override
  Future<List<QuranBookmark>> getBookmarks() => local.getBookmarks();

  @override
  Future<bool> isBookmarked(String verseKey) => local.isBookmarked(verseKey);

  @override
  Future<void> saveBookmark(
    String verseKey, {
    String? note,
    int? highlightColor,
  }) =>
      local.saveBookmark(
        verseKey,
        note: note,
        highlightColor: highlightColor,
      );

  @override
  Future<void> deleteBookmark(String verseKey) => local.deleteBookmark(verseKey);

  @override
  Future<QuranWirdSummary> getTodayWird({int defaultGoalPages = 2}) =>
      local.getTodayWird(defaultGoalPages: defaultGoalPages);

  static const String _kWirdVisitedDate = 'quran_wird_visited_date';
  static const String _kWirdVisitedPages = 'quran_wird_visited_pages';

  String _todayKey() {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  @override
  Future<void> recordWirdPageRead({
    required int pageNumber,
    String? verseKey,
    int defaultGoalPages = 2,
    bool increment = true,
  }) async {
    var shouldIncrement = increment;
    if (shouldIncrement) {
      final prefs = await SharedPreferences.getInstance();
      final today = _todayKey();
      final savedDate = prefs.getString(_kWirdVisitedDate);
      final visited = savedDate == today
          ? (prefs.getStringList(_kWirdVisitedPages) ?? const <String>[])
              .toSet()
          : <String>{};
      final pageKey = '$pageNumber';
      if (visited.contains(pageKey)) {
        shouldIncrement = false;
      } else {
        visited.add(pageKey);
        await prefs.setString(_kWirdVisitedDate, today);
        await prefs.setStringList(_kWirdVisitedPages, visited.toList());
      }
    }
    await local.recordWirdPageRead(
      pageNumber: pageNumber,
      verseKey: verseKey,
      defaultGoalPages: defaultGoalPages,
      increment: shouldIncrement,
    );
  }

  @override
  Future<void> setWirdGoal(int goalPages) => local.setWirdGoal(goalPages);

  @override
  Future<void> completeTodayWird({
    required int goalPages,
    int? pageNumber,
    String? verseKey,
  }) =>
      local.completeTodayWird(
        goalPages: goalPages,
        pageNumber: pageNumber,
        verseKey: verseKey,
      );

  @override
  Future<void> resetTodayWird({int defaultGoalPages = 2}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kWirdVisitedDate, _todayKey());
    await prefs.setStringList(_kWirdVisitedPages, const <String>[]);
    await local.resetTodayWird(defaultGoalPages: defaultGoalPages);
  }

  @override
  Future<QuranReadingProgress?> getReadingProgress() =>
      local.getReadingProgress();

  @override
  Future<void> saveReadingProgress({
    required int chapterId,
    required String verseKey,
    double scrollPosition = 0.0,
  }) =>
      local.saveReadingProgress(
        chapterId: chapterId,
        verseKey: verseKey,
        scrollPosition: scrollPosition,
      );

  @override
  Future<List<QuranSearchResult>> searchLocal(
    String query, {
    int limit = 60,
  }) =>
      local.searchLocal(query, limit: limit);

  @override
  Future<int> getCachedChapterCount() => local.countChapters();

  @override
  Future<int> getCachedVerseCount() => local.countVerses();

  @override
  Future<QuranIntegrityReport> verifyLocalIntegrity() =>
      local.verifyIntegrity();
}
