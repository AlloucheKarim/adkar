/// Entités métier du module Coran (indépendantes de Drift et Dio).
class QuranChapter {
  final int id;
  final String nameArabic;
  final String nameSimple;
  final String nameComplex;
  final String? nameFrench;
  final String revelationPlace;
  final int revelationOrder;
  final int versesCount;
  final int chapterOrder;
  final bool bismillahPre;

  const QuranChapter({
    required this.id,
    required this.nameArabic,
    required this.nameSimple,
    required this.nameComplex,
    this.nameFrench,
    required this.revelationPlace,
    required this.revelationOrder,
    required this.versesCount,
    required this.chapterOrder,
    this.bismillahPre = true,
  });

  bool get isMeccan => revelationPlace.toLowerCase() == 'makkah';

  String get revelationLabelAr => isMeccan ? 'مَكِّيَّةٌ' : 'مَدَنِيَّةٌ';

  String get revelationLabelFr => isMeccan ? 'Mecquoise' : 'Médinoise';
}

class QuranWordItem {
  final int wordId;
  final String verseKey;
  final int resourceId;
  final int position;
  final String textUthmani;
  final String? translationText;
  final String? transliteration;
  final String charTypeName;
  final String? audioUrl;

  const QuranWordItem({
    required this.wordId,
    required this.verseKey,
    required this.resourceId,
    required this.position,
    required this.textUthmani,
    this.translationText,
    this.transliteration,
    this.charTypeName = 'word',
    this.audioUrl,
  });

  bool get isEndMarker => charTypeName == 'end';
}

class QuranTranslation {
  final int resourceId;
  final String verseKey;
  final String language;
  final String text;
  final String? resourceName;

  const QuranTranslation({
    required this.resourceId,
    required this.verseKey,
    required this.language,
    required this.text,
    this.resourceName,
  });
}

class QuranTafsir {
  final int resourceId;
  final String verseKey;
  final String text;
  final String? authorName;
  final String? resourceName;
  final String language;

  const QuranTafsir({
    required this.resourceId,
    required this.verseKey,
    required this.text,
    this.authorName,
    this.resourceName,
    required this.language,
  });
}

class QuranVerse {
  final int id;
  final String verseKey;
  final int chapterId;
  final int verseNumber;
  final String textUthmani;
  final String? textTajweed;
  final int juzNumber;
  final int hizbNumber;
  final int rubElHizbNumber;
  final int pageNumber;
  final QuranTranslation? translation;
  final List<QuranWordItem> words;

  const QuranVerse({
    required this.id,
    required this.verseKey,
    required this.chapterId,
    required this.verseNumber,
    required this.textUthmani,
    this.textTajweed,
    required this.juzNumber,
    required this.hizbNumber,
    this.rubElHizbNumber = 0,
    required this.pageNumber,
    this.translation,
    this.words = const [],
  });
}

enum RecitationScope { ayah, chapter }

class QuranReciter {
  final int id;
  final String name;
  final String? arabicName;
  final String? style;
  final RecitationScope scope;
  final String? languageName;

  const QuranReciter({
    required this.id,
    required this.name,
    this.arabicName,
    this.style,
    required this.scope,
    this.languageName,
  });

  String get displayName =>
      (style != null && style!.trim().isNotEmpty) ? '$name ($style)' : name;
}

class QuranRecitationAudio {
  final int id;
  final int reciterId;
  final int chapterId;
  final String verseKey;
  final String audioUrl;
  final int durationMs;
  final bool isChapterLevel;
  final String? segmentsJson;

  const QuranRecitationAudio({
    required this.id,
    required this.reciterId,
    required this.chapterId,
    required this.verseKey,
    required this.audioUrl,
    this.durationMs = 0,
    this.isChapterLevel = false,
    this.segmentsJson,
  });
}

class QuranBookmark {
  final int id;
  final String verseKey;
  final DateTime createdAt;
  final String? note;
  final int? highlightColor;
  final String? versePreviewAr;
  final String? chapterNameAr;

  const QuranBookmark({
    required this.id,
    required this.verseKey,
    required this.createdAt,
    this.note,
    this.highlightColor,
    this.versePreviewAr,
    this.chapterNameAr,
  });

  bool get hasNote => note != null && note!.trim().isNotEmpty;
}

class QuranWirdSummary {
  final String dateKey;
  final int pagesRead;
  final int goalPages;
  final int lastPageNumber;
  final String? lastVerseKey;
  final int streakDays;

  const QuranWirdSummary({
    required this.dateKey,
    required this.pagesRead,
    required this.goalPages,
    this.lastPageNumber = 1,
    this.lastVerseKey,
    this.streakDays = 0,
  });

  double get progress =>
      goalPages <= 0 ? 0.0 : (pagesRead / goalPages).clamp(0.0, 1.0);

  bool get isCompleted => pagesRead >= goalPages && goalPages > 0;
}

class QuranRadioStation {
  final int id;
  final String name;
  final String url;

  const QuranRadioStation({
    required this.id,
    required this.name,
    required this.url,
  });
}

class QuranReadingProgress {
  final String lastVerseKey;
  final int lastChapterId;
  final double scrollPosition;
  final DateTime updatedAt;
  final String? chapterNameAr;
  final String? chapterNameFr;

  const QuranReadingProgress({
    required this.lastVerseKey,
    required this.lastChapterId,
    this.scrollPosition = 0.0,
    required this.updatedAt,
    this.chapterNameAr,
    this.chapterNameFr,
  });
}

enum DownloadStatus { pending, downloading, completed, failed, paused }

class QuranDownloadItem {
  final int id;
  final int reciterId;
  final int chapterId;
  final RecitationScope scope;
  final String filePath;
  final int fileSize;
  final int bytesDownloaded;
  final DownloadStatus status;
  final DateTime updatedAt;

  const QuranDownloadItem({
    required this.id,
    required this.reciterId,
    required this.chapterId,
    required this.scope,
    required this.filePath,
    this.fileSize = 0,
    this.bytesDownloaded = 0,
    required this.status,
    required this.updatedAt,
  });

  double get progress {
    if (status == DownloadStatus.completed) return 1.0;
    if (fileSize <= 0) return 0.0;
    return (bytesDownloaded / fileSize).clamp(0.0, 1.0);
  }
}

class QuranResourceInfo {
  final String resourceType; // translation | tafsir | word_by_word | ayah_reciter | chapter_reciter
  final int resourceId;
  final String name;
  final String? authorName;
  final String? languageName;
  final String? slug;

  const QuranResourceInfo({
    required this.resourceType,
    required this.resourceId,
    required this.name,
    this.authorName,
    this.languageName,
    this.slug,
  });
}

class QuranSyncState {
  final String resourceFilter;
  final String? syncToken;
  final DateTime? lastSuccessfulSync;
  final String status; // idle | syncing | ok | error
  final String? lastError;

  const QuranSyncState({
    required this.resourceFilter,
    this.syncToken,
    this.lastSuccessfulSync,
    required this.status,
    this.lastError,
  });

  bool get needsRefresh {
    if (lastSuccessfulSync == null) return true;
    return DateTime.now().difference(lastSuccessfulSync!).inDays >= 7;
  }
}

enum QuranSearchResultType { chapter, verseArabic, translation, reference }

class QuranSearchResult {
  final QuranSearchResultType type;
  final int chapterId;
  final String? verseKey;
  final String title;
  final String subtitle;
  final String? highlightSnippet;

  const QuranSearchResult({
    required this.type,
    required this.chapterId,
    this.verseKey,
    required this.title,
    required this.subtitle,
    this.highlightSnippet,
  });
}

class QuranIntegrityReport {
  final int chapterCount;
  final int verseCount;
  final List<String> issues;

  const QuranIntegrityReport({
    required this.chapterCount,
    required this.verseCount,
    required this.issues,
  });

  bool get isValid => issues.isEmpty;
}
