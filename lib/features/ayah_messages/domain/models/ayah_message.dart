/// Modèles du module « آية ورسالة » (sans aucune dépendance UI).
///
/// IMPORTANT :
/// - Les statuts de validation (`reviewStatus`) ne sont JAMAIS modifiés automatiquement.
/// - Le texte coranique authentique n'est PAS stocké ici : il est chargé depuis
///   `QuranRepository.getVerseByKey('$surahNumber:$ayahNumber')`.
library;

enum AyahMessageReviewStatus {
  pendingReview,
  approved,
  rejected,
  unknown;

  static AyahMessageReviewStatus fromRaw(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'pending_review' => AyahMessageReviewStatus.pendingReview,
      'approved' => AyahMessageReviewStatus.approved,
      'rejected' => AyahMessageReviewStatus.rejected,
      _ => AyahMessageReviewStatus.unknown,
    };
  }

  String toRaw() {
    return switch (this) {
      AyahMessageReviewStatus.pendingReview => 'pending_review',
      AyahMessageReviewStatus.approved => 'approved',
      AyahMessageReviewStatus.rejected => 'rejected',
      AyahMessageReviewStatus.unknown => 'pending_review',
    };
  }
}

enum AyahMessageActionStatus {
  notStarted,
  committed,
  completed,
  postponed;

  String get labelAr => switch (this) {
        AyahMessageActionStatus.notStarted => 'لم أبدأ بعد',
        AyahMessageActionStatus.committed => 'سأعمل بها اليوم',
        AyahMessageActionStatus.completed => 'عملتُ بها، الحمد لله',
        AyahMessageActionStatus.postponed => 'سأحاول مرة أخرى',
      };

  static AyahMessageActionStatus fromName(String? raw) {
    return switch (raw?.trim()) {
      'committed' => AyahMessageActionStatus.committed,
      'completed' => AyahMessageActionStatus.completed,
      'postponed' => AyahMessageActionStatus.postponed,
      _ => AyahMessageActionStatus.notStarted,
    };
  }
}

class AyahMessage {
  final String id;
  final int surahNumber;
  final int ayahNumber;
  final bool isExcerpt;
  final int? excerptStartWord;
  final int? excerptEndWord;
  final List<String> categories;
  final String categoryLabelAr;
  final String tafsirSourceId;

  /// Reformulation simplifiée — NE PAS présenter comme citation officielle de Tafsir.
  final String simpleMeaning;

  /// Réflexion / message du cœur — NE PAS présenter comme citation officielle de Tafsir.
  final String heartMessage;
  final String reflectionQuestion;
  final String dailyAction;
  final String dua;
  final String duaType;
  final String? duaReference;
  final String reviewStatusRaw;

  const AyahMessage({
    required this.id,
    required this.surahNumber,
    required this.ayahNumber,
    required this.isExcerpt,
    this.excerptStartWord,
    this.excerptEndWord,
    required this.categories,
    required this.categoryLabelAr,
    required this.tafsirSourceId,
    required this.simpleMeaning,
    required this.heartMessage,
    required this.reflectionQuestion,
    required this.dailyAction,
    required this.dua,
    required this.duaType,
    this.duaReference,
    required this.reviewStatusRaw,
  });

  String get verseKey => '$surahNumber:$ayahNumber';

  String get primaryCategorySlug =>
      categories.isNotEmpty ? categories.first : '';

  AyahMessageReviewStatus get reviewStatus =>
      AyahMessageReviewStatus.fromRaw(reviewStatusRaw);

  bool get isApproved => reviewStatus == AyahMessageReviewStatus.approved;

  factory AyahMessage.fromJson(Map<String, dynamic> json) {
    final rawCategories = json['categories'];
    final parsedCategories = rawCategories is List
        ? rawCategories.map((e) => e.toString()).toList(growable: false)
        : const <String>[];

    return AyahMessage(
      id: (json['id'] ?? '').toString(),
      surahNumber: (json['surahNumber'] as num?)?.toInt() ?? 0,
      ayahNumber: (json['ayahNumber'] as num?)?.toInt() ?? 0,
      isExcerpt: json['isExcerpt'] == true,
      excerptStartWord: (json['excerptStartWord'] as num?)?.toInt(),
      excerptEndWord: (json['excerptEndWord'] as num?)?.toInt(),
      categories: parsedCategories,
      categoryLabelAr: (json['categoryLabelAr'] ?? '').toString(),
      tafsirSourceId: (json['tafsirSourceId'] ?? '').toString(),
      simpleMeaning: (json['simpleMeaning'] ?? '').toString(),
      heartMessage: (json['heartMessage'] ?? '').toString(),
      reflectionQuestion: (json['reflectionQuestion'] ?? '').toString(),
      dailyAction: (json['dailyAction'] ?? '').toString(),
      dua: (json['dua'] ?? '').toString(),
      duaType: (json['duaType'] ?? 'personal').toString(),
      duaReference: json['duaReference']?.toString(),
      reviewStatusRaw: (json['reviewStatus'] ?? 'pending_review').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'surahNumber': surahNumber,
        'ayahNumber': ayahNumber,
        'isExcerpt': isExcerpt,
        'excerptStartWord': excerptStartWord,
        'excerptEndWord': excerptEndWord,
        'categories': categories,
        'categoryLabelAr': categoryLabelAr,
        'tafsirSourceId': tafsirSourceId,
        'simpleMeaning': simpleMeaning,
        'heartMessage': heartMessage,
        'reflectionQuestion': reflectionQuestion,
        'dailyAction': dailyAction,
        'dua': dua,
        'duaType': duaType,
        'duaReference': duaReference,
        'reviewStatus': reviewStatusRaw,
      };
}

class AyahMessageTheme {
  final String slug;
  final String labelAr;
  final int count;

  const AyahMessageTheme({
    required this.slug,
    required this.labelAr,
    required this.count,
  });
}

/// Note strictement personnelle et locale du journal « تدبّراتي ».
/// Ne doit JAMAIS être envoyée à un serveur ni incluse automatiquement dans un partage.
class PersonalReflection {
  final int id;
  final String messageId;
  final int surahNumber;
  final int ayahNumber;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PersonalReflection({
    required this.id,
    required this.messageId,
    required this.surahNumber,
    required this.ayahNumber,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  String get verseKey => '$surahNumber:$ayahNumber';
}

class AyahDailyActionEntry {
  final String messageId;
  final String dateKey; // 'yyyy-MM-dd' local
  final AyahMessageActionStatus status;
  final DateTime updatedAt;

  const AyahDailyActionEntry({
    required this.messageId,
    required this.dateKey,
    required this.status,
    required this.updatedAt,
  });
}

class AyahMessageViewHistoryEntry {
  final int id;
  final String messageId;
  final int surahNumber;
  final int ayahNumber;
  final DateTime viewedAt;
  final String source; // 'daily' | 'theme' | 'favorite' | 'random' | 'search' | 'history'

  const AyahMessageViewHistoryEntry({
    required this.id,
    required this.messageId,
    required this.surahNumber,
    required this.ayahNumber,
    required this.viewedAt,
    required this.source,
  });
}

class AyahMessagePrefs {
  final String? startDateKey; // 'yyyy-MM-dd' local
  final List<String> favoriteIds;
  final String? lastViewedMessageId;
  final bool notificationsEnabled;
  final int notificationHour;
  final int notificationMinute;
  final bool showSimpleMeaning;
  final bool showReflectionQuestion;

  const AyahMessagePrefs({
    this.startDateKey,
    this.favoriteIds = const [],
    this.lastViewedMessageId,
    this.notificationsEnabled = false,
    this.notificationHour = 8,
    this.notificationMinute = 0,
    this.showSimpleMeaning = true,
    this.showReflectionQuestion = true,
  });

  bool isFavorite(String messageId) => favoriteIds.contains(messageId);

  AyahMessagePrefs copyWith({
    String? startDateKey,
    bool clearStartDateKey = false,
    List<String>? favoriteIds,
    String? lastViewedMessageId,
    bool clearLastViewed = false,
    bool? notificationsEnabled,
    int? notificationHour,
    int? notificationMinute,
    bool? showSimpleMeaning,
    bool? showReflectionQuestion,
  }) {
    return AyahMessagePrefs(
      startDateKey:
          clearStartDateKey ? null : (startDateKey ?? this.startDateKey),
      favoriteIds: favoriteIds ?? this.favoriteIds,
      lastViewedMessageId: clearLastViewed
          ? null
          : (lastViewedMessageId ?? this.lastViewedMessageId),
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notificationHour: notificationHour ?? this.notificationHour,
      notificationMinute: notificationMinute ?? this.notificationMinute,
      showSimpleMeaning: showSimpleMeaning ?? this.showSimpleMeaning,
      showReflectionQuestion:
          showReflectionQuestion ?? this.showReflectionQuestion,
    );
  }
}

class AyahMessageFilter {
  final String query;
  final int? surahNumber;
  final String? themeSlug;
  final bool? isRead; // null = all, true = read only, false = unread only

  const AyahMessageFilter({
    this.query = '',
    this.surahNumber,
    this.themeSlug,
    this.isRead,
  });

  AyahMessageFilter copyWith({
    String? query,
    int? surahNumber,
    bool clearSurah = false,
    String? themeSlug,
    bool clearTheme = false,
    bool? isRead,
    bool clearIsRead = false,
  }) {
    return AyahMessageFilter(
      query: query ?? this.query,
      surahNumber: clearSurah ? null : (surahNumber ?? this.surahNumber),
      themeSlug: clearTheme ? null : (themeSlug ?? this.themeSlug),
      isRead: clearIsRead ? null : (isRead ?? this.isRead),
    );
  }
}

class AyahMessageCycleResult {
  final AyahMessage message;
  final int cycleDayNumber; // 1..totalMessages
  final int totalMessages;
  final int daysSinceStart; // >= 0
  final String todayDateKey;
  final String startDateKey;

  const AyahMessageCycleResult({
    required this.message,
    required this.cycleDayNumber,
    required this.totalMessages,
    required this.daysSinceStart,
    required this.todayDateKey,
    required this.startDateKey,
  });
}
