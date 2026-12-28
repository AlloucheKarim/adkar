import '../entities/quran_entities.dart';

/// Interface du repository Coran (Offline-First : SQLite prioritaire).
abstract class QuranRepository {
  Future<List<QuranChapter>> getChapters({bool forceRefresh = false});

  Future<QuranChapter?> getChapterById(int chapterId);

  Future<List<QuranVerse>> getVersesByChapter(
    int chapterId, {
    int? translationResourceId,
    int? wordByWordResourceId,
    bool includeWords = false,
    int limit = 50,
    int offset = 0,
  });

  Future<QuranVerse?> getVerseByKey(
    String verseKey, {
    int? translationResourceId,
    int? wordByWordResourceId,
    bool includeWords = true,
  });

  Future<QuranTafsir?> getTafsirForVerse(
    String verseKey, {
    required int resourceId,
    bool allowRemoteFallback = true,
  });

  Future<List<QuranResourceInfo>> getAvailableResources(
    String resourceType, {
    String? language,
    bool forceRefresh = false,
  });

  Future<List<QuranReciter>> getReciters({
    RecitationScope scope = RecitationScope.chapter,
    bool forceRefresh = false,
  });

  Future<List<QuranRecitationAudio>> getAudioForChapter(
    int reciterId,
    int chapterId, {
    RecitationScope scope = RecitationScope.chapter,
  });

  Future<List<QuranBookmark>> getBookmarks();

  Future<bool> isBookmarked(String verseKey);

  Future<void> saveBookmark(
    String verseKey, {
    String? note,
    int? highlightColor,
  });

  Future<void> deleteBookmark(String verseKey);

  Future<QuranWirdSummary> getTodayWird({int defaultGoalPages = 2});

  Future<void> recordWirdPageRead({
    required int pageNumber,
    String? verseKey,
    int defaultGoalPages = 2,
    bool increment = true,
  });

  Future<void> setWirdGoal(int goalPages);

  Future<void> completeTodayWird({
    required int goalPages,
    int? pageNumber,
    String? verseKey,
  });

  Future<void> resetTodayWird({int defaultGoalPages = 2});

  Future<QuranReadingProgress?> getReadingProgress();

  Future<void> saveReadingProgress({
    required int chapterId,
    required String verseKey,
    double scrollPosition = 0.0,
  });

  Future<List<QuranSearchResult>> searchLocal(String query, {int limit = 60});

  Future<int> getCachedChapterCount();

  Future<int> getCachedVerseCount();

  Future<QuranIntegrityReport> verifyLocalIntegrity();
}
