import '../data/quran_hafs_metadata.dart';

/// نطاق الهدف المختار في الخطوة الأولى.
enum HifzTargetScope {
  fullQuran,
  surahRange,
  selectedSurahs,
  juzList,
  hizbList;

  String get labelAr => switch (this) {
        HifzTargetScope.fullQuran => 'القرآن كاملًا',
        HifzTargetScope.surahRange => 'من سورة إلى سورة',
        HifzTargetScope.selectedSurahs => 'سور محددة',
        HifzTargetScope.juzList => 'أجزاء محددة',
        HifzTargetScope.hizbList => 'أحزاب محددة',
      };
}

/// اتجاه الحفظ (عند العكس يُعكس ترتيب السور فقط دون عكس ترتيب الآيات داخل السورة).
enum HifzDirection {
  forward,
  reverse,
  custom;

  String get labelAr => switch (this) {
        HifzDirection.forward => 'من أول المصحف إلى آخره',
        HifzDirection.reverse => 'من آخر المصحف إلى أوله',
        HifzDirection.custom => 'ترتيب مخصص',
      };
}

enum HifzFrequency {
  daily,
  weekly;

  String get labelAr => switch (this) {
        HifzFrequency.daily => 'يوميًا',
        HifzFrequency.weekly => 'أسبوعيًا',
      };
}

/// وحدات الحفظ المتاحة — جميعها مرتبطة بالحدود الحقيقية الموثّقة.
enum HifzUnit {
  ayah,
  line,
  halfPage,
  page,
  thumun,
  rub,
  halfHizb,
  hizb,
  juz;

  String get labelAr => switch (this) {
        HifzUnit.ayah => 'آية',
        HifzUnit.line => 'سطر',
        HifzUnit.halfPage => 'نصف صفحة',
        HifzUnit.page => 'صفحة',
        HifzUnit.thumun => 'ثمن حزب',
        HifzUnit.rub => 'ربع حزب',
        HifzUnit.halfHizb => 'نصف حزب',
        HifzUnit.hizb => 'حزب',
        HifzUnit.juz => 'جزء',
      };

  String labelForCount(int count) {
    if (count == 2) {
      return switch (this) {
        HifzUnit.ayah => 'آيتان',
        HifzUnit.line => 'سطران',
        HifzUnit.halfPage => 'صفحة واحدة (نصفان)',
        HifzUnit.page => 'صفحتان',
        HifzUnit.thumun => 'ثُمنان',
        HifzUnit.rub => 'ربعان',
        HifzUnit.halfHizb => 'حزب واحد (نصفان)',
        HifzUnit.hizb => 'حزبان',
        HifzUnit.juz => 'جزءان',
      };
    }
    if (count >= 3 && count <= 10) {
      return switch (this) {
        HifzUnit.ayah => '$count آيات',
        HifzUnit.line => '$count أسطر',
        HifzUnit.halfPage => '$count أنصاف صفحات',
        HifzUnit.page => '$count صفحات',
        HifzUnit.thumun => '$count أثمان',
        HifzUnit.rub => '$count أرباع',
        HifzUnit.halfHizb => '$count أنصاف أحزاب',
        HifzUnit.hizb => '$count أحزاب',
        HifzUnit.juz => '$count أجزاء',
      };
    }
    return '$count $labelAr';
  }

  /// هل الوحدة تعتمد على بيانات أسطر المصحف التقريبية (15 سطرًا/صفحة في المدينة)؟
  bool get isLayoutEstimated =>
      this == HifzUnit.line || this == HifzUnit.halfPage;
}

/// دور كل يوم من أيام الأسبوع (1 = الإثنين .. 7 = الأحد وفق `DateTime.weekday`).
enum HifzDayRole {
  newHifz,
  reviewConsolidation,
  hifzAndReview,
  rest,
  catchUp;

  String get labelAr => switch (this) {
        HifzDayRole.newHifz => 'حفظ جديد',
        HifzDayRole.reviewConsolidation => 'مراجعة وتثبيت',
        HifzDayRole.hifzAndReview => 'حفظ ومراجعة',
        HifzDayRole.rest => 'راحة',
        HifzDayRole.catchUp => 'استدراك',
      };

  bool get hasNewHifz =>
      this == HifzDayRole.newHifz || this == HifzDayRole.hifzAndReview;

  bool get hasReview =>
      this == HifzDayRole.reviewConsolidation ||
      this == HifzDayRole.hifzAndReview;
}

enum HifzSessionStatus {
  pending,
  inProgress,
  notMemorized,
  memorized,
  needsReview,
  reviewing,
  mastered;

  String get labelAr => switch (this) {
        HifzSessionStatus.pending => 'لم أبدأ بعد',
        HifzSessionStatus.inProgress => 'قيد الحفظ',
        HifzSessionStatus.notMemorized => 'لم أحفظ',
        HifzSessionStatus.memorized => 'تم الحفظ',
        HifzSessionStatus.needsReview => 'بحاجة إلى مراجعة',
        HifzSessionStatus.reviewing => 'قيد المراجعة',
        HifzSessionStatus.mastered => 'تم الإتقان',
      };

  bool get isSkipped => this == HifzSessionStatus.notMemorized;

  bool get isValidated =>
      this == HifzSessionStatus.memorized ||
      this == HifzSessionStatus.needsReview ||
      this == HifzSessionStatus.reviewing ||
      this == HifzSessionStatus.mastered;
}

enum HifzSessionKind {
  newHifz,
  repetition,
  review;

  String get labelAr => switch (this) {
        HifzSessionKind.newHifz => 'حفظ جديد',
        HifzSessionKind.repetition => 'تثبيت وتكرار',
        HifzSessionKind.review => 'مراجعة وتثبيت',
      };
}

enum HifzReviewRating {
  mastered,
  good,
  needsConsolidation,
  forgotten;

  String get labelAr => switch (this) {
        HifzReviewRating.mastered => 'متقنة',
        HifzReviewRating.good => 'جيدة',
        HifzReviewRating.needsConsolidation => 'تحتاج إلى تثبيت',
        HifzReviewRating.forgotten => 'نسيتُها',
      };
}

/// هدف الحفظ المختار.
class HifzTarget {
  final HifzTargetScope scope;
  final int startChapterId;
  final int startVerse;
  final int endChapterId;
  final int endVerse;
  final List<int> selectedSurahIds;
  final List<int> selectedJuzIds;
  final List<int> selectedHizbIds;
  final HifzDirection direction;
  final List<int> customSurahOrder;

  const HifzTarget({
    this.scope = HifzTargetScope.juzList,
    this.startChapterId = 78,
    this.startVerse = 1,
    this.endChapterId = 114,
    this.endVerse = 6,
    this.selectedSurahIds = const [],
    this.selectedJuzIds = const [30],
    this.selectedHizbIds = const [],
    this.direction = HifzDirection.forward,
    this.customSurahOrder = const [],
  });

  String get summaryAr {
    return switch (scope) {
      HifzTargetScope.fullQuran => 'القرآن الكريم كاملًا (114 سورة)',
      HifzTargetScope.surahRange => startChapterId == endChapterId
          ? 'سورة ${QuranHafsMetadata.surahById(startChapterId).nameAr} (الآية $startVerse – $endVerse)'
          : 'من ${QuranHafsMetadata.surahById(startChapterId).nameAr} ($startVerse) إلى ${QuranHafsMetadata.surahById(endChapterId).nameAr} ($endVerse)',
      HifzTargetScope.selectedSurahs => selectedSurahIds.isEmpty
          ? 'لم تُحدَّد سور'
          : selectedSurahIds.length <= 3
              ? selectedSurahIds
                  .map((id) => 'سورة ${QuranHafsMetadata.surahById(id).nameAr}')
                  .join(' • ')
              : '${selectedSurahIds.length} سور محددة',
      HifzTargetScope.juzList => selectedJuzIds.isEmpty
          ? 'لم تُحدَّد أجزاء'
          : selectedJuzIds.length == 1 && selectedJuzIds.first == 30
              ? 'جزء عمّ (الجزء 30)'
              : selectedJuzIds.length == 1 && selectedJuzIds.first == 29
                  ? 'جزء تبارك (الجزء 29)'
                  : selectedJuzIds.length <= 3
                      ? selectedJuzIds.map((j) => 'الجزء $j').join(' • ')
                      : '${selectedJuzIds.length} أجزاء محددة',
      HifzTargetScope.hizbList => selectedHizbIds.isEmpty
          ? 'لم تُحدَّد أحزاب'
          : selectedHizbIds.length <= 3
              ? selectedHizbIds.map((h) => 'الحزب $h').join(' • ')
              : '${selectedHizbIds.length} أحزاب محددة',
    };
  }

  HifzTarget copyWith({
    HifzTargetScope? scope,
    int? startChapterId,
    int? startVerse,
    int? endChapterId,
    int? endVerse,
    List<int>? selectedSurahIds,
    List<int>? selectedJuzIds,
    List<int>? selectedHizbIds,
    HifzDirection? direction,
    List<int>? customSurahOrder,
  }) {
    return HifzTarget(
      scope: scope ?? this.scope,
      startChapterId: startChapterId ?? this.startChapterId,
      startVerse: startVerse ?? this.startVerse,
      endChapterId: endChapterId ?? this.endChapterId,
      endVerse: endVerse ?? this.endVerse,
      selectedSurahIds: selectedSurahIds ?? this.selectedSurahIds,
      selectedJuzIds: selectedJuzIds ?? this.selectedJuzIds,
      selectedHizbIds: selectedHizbIds ?? this.selectedHizbIds,
      direction: direction ?? this.direction,
      customSurahOrder: customSurahOrder ?? this.customSurahOrder,
    );
  }

  Map<String, dynamic> toJson() => {
        'scope': scope.name,
        'sc': startChapterId,
        'sv': startVerse,
        'ec': endChapterId,
        'ev': endVerse,
        'surahs': selectedSurahIds,
        'juzs': selectedJuzIds,
        'hizbs': selectedHizbIds,
        'dir': direction.name,
        'custom': customSurahOrder,
      };

  static HifzTarget fromJson(Map<String, dynamic> json) {
    return HifzTarget(
      scope: HifzTargetScope.values.firstWhere(
        (v) => v.name == json['scope'],
        orElse: () => HifzTargetScope.juzList,
      ),
      startChapterId: ((json['sc'] as num?)?.toInt() ?? 78).clamp(1, 114),
      startVerse: ((json['sv'] as num?)?.toInt() ?? 1).clamp(1, 286),
      endChapterId: ((json['ec'] as num?)?.toInt() ?? 114).clamp(1, 114),
      endVerse: ((json['ev'] as num?)?.toInt() ?? 6).clamp(1, 286),
      selectedSurahIds: (json['surahs'] as List?)
              ?.whereType<num>()
              .map((n) => n.toInt().clamp(1, 114))
              .toList(growable: false) ??
          const [],
      selectedJuzIds: (json['juzs'] as List?)
              ?.whereType<num>()
              .map((n) => n.toInt().clamp(1, 30))
              .toList(growable: false) ??
          const [],
      selectedHizbIds: (json['hizbs'] as List?)
              ?.whereType<num>()
              .map((n) => n.toInt().clamp(1, 60))
              .toList(growable: false) ??
          const [],
      direction: HifzDirection.values.firstWhere(
        (v) => v.name == json['dir'],
        orElse: () => HifzDirection.forward,
      ),
      customSurahOrder: (json['custom'] as List?)
              ?.whereType<num>()
              .map((n) => n.toInt().clamp(1, 114))
              .toList(growable: false) ??
          const [],
    );
  }
}

/// جدولة الأسبوع والوتيرة وإعدادات المراجعة والتذكير.
class HifzSchedule {
  final HifzFrequency frequency;
  final int quantity;
  final HifzUnit unit;
  final Map<int, HifzDayRole> weekdayRoles; // 1=Mon..7=Sun
  final String startDateIso;
  final int reminderHour;
  final int reminderMinute;
  final bool reminderEnabled;
  final bool autoReviewEnabled;
  final List<int> reviewIntervalsDays;
  final int periodicReviewIntervalDays;
  final int maxDailyReviews;

  const HifzSchedule({
    this.frequency = HifzFrequency.daily,
    this.quantity = 3,
    this.unit = HifzUnit.ayah,
    this.weekdayRoles = defaultWeekdayRoles,
    required this.startDateIso,
    this.reminderHour = 7,
    this.reminderMinute = 0,
    this.reminderEnabled = false,
    this.autoReviewEnabled = true,
    this.reviewIntervalsDays = const [1, 3, 7, 14, 30],
    this.periodicReviewIntervalDays = 30,
    this.maxDailyReviews = 4,
  });

  /// التنظيم الافتراضي: 5 أيام حفظ (السبت-الأربعاء أو الإثنين-الخميس+السبت)، يوم مراجعة، يوم راحة.
  static const Map<int, HifzDayRole> defaultWeekdayRoles = {
    DateTime.saturday: HifzDayRole.newHifz,
    DateTime.sunday: HifzDayRole.newHifz,
    DateTime.monday: HifzDayRole.newHifz,
    DateTime.tuesday: HifzDayRole.newHifz,
    DateTime.wednesday: HifzDayRole.newHifz,
    DateTime.thursday: HifzDayRole.reviewConsolidation,
    DateTime.friday: HifzDayRole.rest,
  };

  int get hifzDaysPerWeek =>
      weekdayRoles.values.where((r) => r.hasNewHifz).length;

  int get reviewDaysPerWeek =>
      weekdayRoles.values.where((r) => r.hasReview).length;

  int get restDaysPerWeek =>
      weekdayRoles.values.where((r) => r == HifzDayRole.rest).length;

  String get paceSummaryAr =>
      '${unit.labelForCount(quantity)} ${frequency.labelAr}';

  HifzSchedule copyWith({
    HifzFrequency? frequency,
    int? quantity,
    HifzUnit? unit,
    Map<int, HifzDayRole>? weekdayRoles,
    String? startDateIso,
    int? reminderHour,
    int? reminderMinute,
    bool? reminderEnabled,
    bool? autoReviewEnabled,
    List<int>? reviewIntervalsDays,
    int? periodicReviewIntervalDays,
    int? maxDailyReviews,
  }) {
    return HifzSchedule(
      frequency: frequency ?? this.frequency,
      quantity: (quantity ?? this.quantity).clamp(1, 300),
      unit: unit ?? this.unit,
      weekdayRoles: weekdayRoles ?? this.weekdayRoles,
      startDateIso: startDateIso ?? this.startDateIso,
      reminderHour: (reminderHour ?? this.reminderHour).clamp(0, 23),
      reminderMinute: (reminderMinute ?? this.reminderMinute).clamp(0, 59),
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      autoReviewEnabled: autoReviewEnabled ?? this.autoReviewEnabled,
      reviewIntervalsDays: reviewIntervalsDays ?? this.reviewIntervalsDays,
      periodicReviewIntervalDays:
          (periodicReviewIntervalDays ?? this.periodicReviewIntervalDays)
              .clamp(7, 180),
      maxDailyReviews: (maxDailyReviews ?? this.maxDailyReviews).clamp(1, 20),
    );
  }

  Map<String, dynamic> toJson() => {
        'freq': frequency.name,
        'qty': quantity,
        'unit': unit.name,
        'days': {
          for (final e in weekdayRoles.entries) '${e.key}': e.value.name,
        },
        'start': startDateIso,
        'rh': reminderHour,
        'rm': reminderMinute,
        're': reminderEnabled,
        'autoRev': autoReviewEnabled,
        'intervals': reviewIntervalsDays,
        'periodic': periodicReviewIntervalDays,
        'maxRev': maxDailyReviews,
      };

  static HifzSchedule fromJson(Map<String, dynamic> json) {
    final daysMap = <int, HifzDayRole>{...defaultWeekdayRoles};
    final rawDays = json['days'];
    if (rawDays is Map) {
      for (final e in rawDays.entries) {
        final wd = int.tryParse(e.key.toString());
        if (wd != null && wd >= 1 && wd <= 7) {
          daysMap[wd] = HifzDayRole.values.firstWhere(
            (r) => r.name == e.value.toString(),
            orElse: () => HifzDayRole.newHifz,
          );
        }
      }
    }
    return HifzSchedule(
      frequency: HifzFrequency.values.firstWhere(
        (v) => v.name == json['freq'],
        orElse: () => HifzFrequency.daily,
      ),
      quantity: ((json['qty'] as num?)?.toInt() ?? 3).clamp(1, 300),
      unit: HifzUnit.values.firstWhere(
        (v) => v.name == json['unit'],
        orElse: () => HifzUnit.ayah,
      ),
      weekdayRoles: daysMap,
      startDateIso: json['start']?.toString() ?? todayIso(),
      reminderHour: ((json['rh'] as num?)?.toInt() ?? 7).clamp(0, 23),
      reminderMinute: ((json['rm'] as num?)?.toInt() ?? 0).clamp(0, 59),
      reminderEnabled: json['re'] == true,
      autoReviewEnabled: json['autoRev'] != false,
      reviewIntervalsDays: (json['intervals'] as List?)
              ?.whereType<num>()
              .map((n) => n.toInt().clamp(1, 365))
              .toList(growable: false) ??
          const [1, 3, 7, 14, 30],
      periodicReviewIntervalDays:
          ((json['periodic'] as num?)?.toInt() ?? 30).clamp(7, 180),
      maxDailyReviews: ((json['maxRev'] as num?)?.toInt() ?? 4).clamp(1, 20),
    );
  }
}

/// مقطع قرآني واحد داخل سورة واحدة (يحافظ على ترتيب الآيات الداخلي دائمًا).
class HifzPortion {
  final int chapterId;
  final int startVerse;
  final int endVerse;
  final int startGlobal;
  final int endGlobal;
  final int startPage;
  final int endPage;
  final int wordCount;
  final bool isFragment;
  final String? unitLabelAr;

  const HifzPortion({
    required this.chapterId,
    required this.startVerse,
    required this.endVerse,
    required this.startGlobal,
    required this.endGlobal,
    required this.startPage,
    required this.endPage,
    required this.wordCount,
    this.isFragment = false,
    this.unitLabelAr,
  });

  String get portionKey => '$chapterId:$startVerse-$endVerse';

  int get verseCount => (endGlobal - startGlobal + 1).clamp(0, 6236);

  String get surahNameAr => QuranHafsMetadata.surahById(chapterId).nameAr;

  String get labelAr {
    if (startVerse == endVerse) {
      return 'سورة $surahNameAr • الآية $startVerse';
    }
    return 'سورة $surahNameAr • الآيات $startVerse–$endVerse';
  }

  Map<String, dynamic> toJson() => {
        'c': chapterId,
        'sv': startVerse,
        'ev': endVerse,
        'sg': startGlobal,
        'eg': endGlobal,
        'sp': startPage,
        'ep': endPage,
        'wc': wordCount,
        'f': isFragment,
        'u': unitLabelAr,
      };

  static HifzPortion fromJson(Map<String, dynamic> json) => HifzPortion(
        chapterId: ((json['c'] as num?)?.toInt() ?? 1).clamp(1, 114),
        startVerse: (json['sv'] as num?)?.toInt() ?? 1,
        endVerse: (json['ev'] as num?)?.toInt() ?? 1,
        startGlobal: (json['sg'] as num?)?.toInt() ?? 1,
        endGlobal: (json['eg'] as num?)?.toInt() ?? 1,
        startPage: (json['sp'] as num?)?.toInt() ?? 1,
        endPage: (json['ep'] as num?)?.toInt() ?? 1,
        wordCount: (json['wc'] as num?)?.toInt() ?? 1,
        isFragment: json['f'] == true,
        unitLabelAr: json['u']?.toString(),
      );
}

/// جلسة واحدة على خريطة الحفظ والبرنامج اليومي.
class HifzSession {
  final String id;
  final int index;
  final String scheduledDateIso;
  final HifzSessionKind kind;
  final List<HifzPortion> portions;
  final HifzSessionStatus status;
  final int? lastMemorizedGlobalAyah;
  final String? completedAtIso;
  final HifzReviewRating? lastRating;
  final String? titleOverrideAr;

  const HifzSession({
    required this.id,
    required this.index,
    required this.scheduledDateIso,
    required this.kind,
    required this.portions,
    this.status = HifzSessionStatus.pending,
    this.lastMemorizedGlobalAyah,
    this.completedAtIso,
    this.lastRating,
    this.titleOverrideAr,
  });

  int get totalVerses =>
      portions.fold(0, (acc, p) => acc + p.verseCount);

  int get totalWords =>
      portions.fold(0, (acc, p) => acc + p.wordCount);

  int get firstPage => portions.isEmpty ? 1 : portions.first.startPage;

  int get firstChapterId => portions.isEmpty ? 1 : portions.first.chapterId;

  int get firstVerse => portions.isEmpty ? 1 : portions.first.startVerse;

  String get titleAr {
    if (titleOverrideAr != null && titleOverrideAr!.isNotEmpty) {
      return titleOverrideAr!;
    }
    if (portions.isEmpty) return kind.labelAr;
    if (portions.length == 1) return portions.first.labelAr;
    final first = portions.first;
    final last = portions.last;
    if (first.chapterId == last.chapterId) {
      return 'سورة ${first.surahNameAr} • الآيات ${first.startVerse}–${last.endVerse}';
    }
    return '${first.surahNameAr} (${first.startVerse}) — ${last.surahNameAr} (${last.endVerse})';
  }

  /// كل أرقام الآيات العالمية المحفوظة فعليًا في هذه الجلسة (مع احترام التقدّم الجزئي).
  Iterable<int> validatedGlobalAyahs() sync* {
    if (kind != HifzSessionKind.newHifz) return;
    if (status.isValidated) {
      for (final p in portions) {
        for (var g = p.startGlobal; g <= p.endGlobal; g++) {
          yield g;
        }
      }
      return;
    }
    final partialEnd = lastMemorizedGlobalAyah;
    if (partialEnd != null) {
      for (final p in portions) {
        if (p.startGlobal > partialEnd) break;
        final stop = p.endGlobal < partialEnd ? p.endGlobal : partialEnd;
        for (var g = p.startGlobal; g <= stop; g++) {
          yield g;
        }
      }
    }
  }

  HifzSession copyWith({
    String? scheduledDateIso,
    HifzSessionStatus? status,
    int? lastMemorizedGlobalAyah,
    bool clearPartial = false,
    String? completedAtIso,
    HifzReviewRating? lastRating,
    String? titleOverrideAr,
  }) {
    return HifzSession(
      id: id,
      index: index,
      scheduledDateIso: scheduledDateIso ?? this.scheduledDateIso,
      kind: kind,
      portions: portions,
      status: status ?? this.status,
      lastMemorizedGlobalAyah: clearPartial
          ? null
          : (lastMemorizedGlobalAyah ?? this.lastMemorizedGlobalAyah),
      completedAtIso: completedAtIso ?? this.completedAtIso,
      lastRating: lastRating ?? this.lastRating,
      titleOverrideAr: titleOverrideAr ?? this.titleOverrideAr,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'i': index,
        'd': scheduledDateIso,
        'k': kind.name,
        'p': portions.map((p) => p.toJson()).toList(),
        'st': status.name,
        'lm': lastMemorizedGlobalAyah,
        'ca': completedAtIso,
        'lr': lastRating?.name,
        'to': titleOverrideAr,
      };

  static HifzSession fromJson(Map<String, dynamic> json) => HifzSession(
        id: json['id']?.toString() ?? '',
        index: (json['i'] as num?)?.toInt() ?? 0,
        scheduledDateIso: json['d']?.toString() ?? todayIso(),
        kind: HifzSessionKind.values.firstWhere(
          (k) => k.name == json['k'],
          orElse: () => HifzSessionKind.newHifz,
        ),
        portions: (json['p'] as List?)
                ?.whereType<Map>()
                .map((m) => HifzPortion.fromJson(Map<String, dynamic>.from(m)))
                .toList(growable: false) ??
            const [],
        status: HifzSessionStatus.values.firstWhere(
          (s) => s.name == json['st'],
          orElse: () => HifzSessionStatus.pending,
        ),
        lastMemorizedGlobalAyah: (json['lm'] as num?)?.toInt(),
        completedAtIso: json['ca']?.toString(),
        lastRating: json['lr'] == null
            ? null
            : HifzReviewRating.values.firstWhere(
                (r) => r.name == json['lr'],
                orElse: () => HifzReviewRating.good,
              ),
        titleOverrideAr: json['to']?.toString(),
      );
}

/// عنصر مراجعة متباعدة (`J+1`, `J+3`, `J+7`, `J+14`, `J+30`, ثم دوري).
class HifzReview {
  final String id;
  final String planId;
  final String sessionId;
  final List<HifzPortion> portions;
  final String memorizedDateIso;
  final String dueDateIso;
  final int intervalStep;
  final int intervalDays;
  final int reviewCount;
  final String? lastReviewedIso;
  final HifzReviewRating? lastRating;
  final bool isConsolidated;

  const HifzReview({
    required this.id,
    required this.planId,
    required this.sessionId,
    required this.portions,
    required this.memorizedDateIso,
    required this.dueDateIso,
    this.intervalStep = 0,
    this.intervalDays = 1,
    this.reviewCount = 0,
    this.lastReviewedIso,
    this.lastRating,
    this.isConsolidated = false,
  });

  String get titleAr {
    if (portions.isEmpty) return 'مراجعة';
    if (portions.length == 1) return portions.first.labelAr;
    final first = portions.first;
    final last = portions.last;
    if (first.chapterId == last.chapterId) {
      return 'سورة ${first.surahNameAr} • الآيات ${first.startVerse}–${last.endVerse}';
    }
    return '${first.surahNameAr} (${first.startVerse}) — ${last.surahNameAr} (${last.endVerse})';
  }

  bool get isDueTodayOrEarlier => dueDateIso.compareTo(todayIso()) <= 0;

  bool get isReviewedToday => lastReviewedIso == todayIso();

  HifzReview copyWith({
    String? dueDateIso,
    int? intervalStep,
    int? intervalDays,
    int? reviewCount,
    String? lastReviewedIso,
    HifzReviewRating? lastRating,
    bool? isConsolidated,
  }) {
    return HifzReview(
      id: id,
      planId: planId,
      sessionId: sessionId,
      portions: portions,
      memorizedDateIso: memorizedDateIso,
      dueDateIso: dueDateIso ?? this.dueDateIso,
      intervalStep: intervalStep ?? this.intervalStep,
      intervalDays: intervalDays ?? this.intervalDays,
      reviewCount: reviewCount ?? this.reviewCount,
      lastReviewedIso: lastReviewedIso ?? this.lastReviewedIso,
      lastRating: lastRating ?? this.lastRating,
      isConsolidated: isConsolidated ?? this.isConsolidated,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'pid': planId,
        'sid': sessionId,
        'p': portions.map((p) => p.toJson()).toList(),
        'md': memorizedDateIso,
        'dd': dueDateIso,
        'is': intervalStep,
        'idys': intervalDays,
        'rc': reviewCount,
        'lrd': lastReviewedIso,
        'lr': lastRating?.name,
        'con': isConsolidated,
      };

  static HifzReview fromJson(Map<String, dynamic> json) => HifzReview(
        id: json['id']?.toString() ?? '',
        planId: json['pid']?.toString() ?? '',
        sessionId: json['sid']?.toString() ?? '',
        portions: (json['p'] as List?)
                ?.whereType<Map>()
                .map((m) => HifzPortion.fromJson(Map<String, dynamic>.from(m)))
                .toList(growable: false) ??
            const [],
        memorizedDateIso: json['md']?.toString() ?? todayIso(),
        dueDateIso: json['dd']?.toString() ?? todayIso(),
        intervalStep: (json['is'] as num?)?.toInt() ?? 0,
        intervalDays: (json['idys'] as num?)?.toInt() ?? 1,
        reviewCount: (json['rc'] as num?)?.toInt() ?? 0,
        lastReviewedIso: json['lrd']?.toString(),
        lastRating: json['lr'] == null
            ? null
            : HifzReviewRating.values.firstWhere(
                (r) => r.name == json['lr'],
                orElse: () => HifzReviewRating.good,
              ),
        isConsolidated: json['con'] == true,
      );
}

/// التقدّم المشتق من الآيات المُثبّتة فعليًا لخطة واحدة.
class HifzProgress {
  final int totalAyahs;
  final int memorizedAyahs;
  final int masteredAyahs;
  final int completedSessions;
  final int totalNewHifzSessions;
  final int activeDays;
  final String? estimatedFinishDateIso;

  const HifzProgress({
    required this.totalAyahs,
    required this.memorizedAyahs,
    required this.masteredAyahs,
    required this.completedSessions,
    required this.totalNewHifzSessions,
    required this.activeDays,
    this.estimatedFinishDateIso,
  });

  double get completionRatio =>
      totalAyahs <= 0 ? 0.0 : (memorizedAyahs / totalAyahs).clamp(0.0, 1.0);

  double get masteryRatio => memorizedAyahs <= 0
      ? 0.0
      : (masteredAyahs / memorizedAyahs).clamp(0.0, 1.0);

  bool get isCompleted => totalAyahs > 0 && memorizedAyahs >= totalAyahs;
}

/// إحصاءات شاملة منزوعة التكرار عبر جميع خطط الحفظ.
class HifzStatistics {
  final double completionRatio;
  final int memorizedAyahs;
  final int totalTargetAyahs;
  final int masteredAyahs;
  final int completedSurahs;
  final int memorizedAthman;
  final int memorizedAhzab;
  final int memorizedJuz;
  final int activeDays;
  final int pendingReviews;
  final double masteryRatio;
  final int remainingDays;
  final int remainingAyahs;
  final int remainingPages;
  final int memorizedPages;
  final int remainingSessions;
  final String? estimatedFinishDateIso;

  const HifzStatistics({
    required this.completionRatio,
    required this.memorizedAyahs,
    required this.totalTargetAyahs,
    required this.masteredAyahs,
    required this.completedSurahs,
    required this.memorizedAthman,
    required this.memorizedAhzab,
    required this.memorizedJuz,
    required this.activeDays,
    required this.pendingReviews,
    required this.masteryRatio,
    required this.remainingDays,
    this.remainingAyahs = 0,
    this.remainingPages = 0,
    this.memorizedPages = 0,
    this.remainingSessions = 0,
    this.estimatedFinishDateIso,
  });
}

/// خطة حفظ متكاملة ومستقلة.
class HifzPlan {
  final String id;
  final String name;
  final String? intention;
  final HifzTarget target;
  final HifzSchedule schedule;
  final List<HifzSession> sessions;
  final List<HifzReview> reviews;
  final String createdAtIso;
  final String updatedAtIso;
  final bool paused;
  final String? layoutNoteAr;
  final int? totalWeeksCount;

  const HifzPlan({
    required this.id,
    required this.name,
    this.intention,
    required this.target,
    required this.schedule,
    required this.sessions,
    this.reviews = const [],
    required this.createdAtIso,
    required this.updatedAtIso,
    this.paused = false,
    this.layoutNoteAr,
    this.totalWeeksCount,
  });

  List<HifzSession> get newHifzSessions => sessions
      .where((s) => s.kind == HifzSessionKind.newHifz)
      .toList(growable: false);

  HifzSession? get currentSession {
    for (final s in sessions) {
      if (s.kind == HifzSessionKind.newHifz &&
          !s.status.isValidated &&
          !s.status.isSkipped) {
        return s;
      }
    }
    for (final s in sessions.reversed) {
      if (!s.status.isSkipped) return s;
    }
    return sessions.isNotEmpty ? sessions.last : null;
  }

  /// هل توجد جلسات حفظ جديدة فائتة (دون احتساب جلسات التقدّم الجزئي المرحَّل ما بقي منها).
  bool get hasMissedSessions {
    if (paused) return false;
    final today = todayIso();
    return sessions.any(
      (s) =>
          s.kind == HifzSessionKind.newHifz &&
          !s.status.isValidated &&
          !s.status.isSkipped &&
          s.lastMemorizedGlobalAyah == null &&
          s.scheduledDateIso.compareTo(today) < 0,
    );
  }

  bool get isCompleted {
    final active = newHifzSessions.where((s) => !s.status.isSkipped);
    return active.isNotEmpty && active.every((s) => s.status.isValidated);
  }

  HifzPlan copyWith({
    String? name,
    String? intention,
    HifzTarget? target,
    HifzSchedule? schedule,
    List<HifzSession>? sessions,
    List<HifzReview>? reviews,
    String? updatedAtIso,
    bool? paused,
    String? layoutNoteAr,
    int? totalWeeksCount,
  }) {
    return HifzPlan(
      id: id,
      name: name ?? this.name,
      intention: intention ?? this.intention,
      target: target ?? this.target,
      schedule: schedule ?? this.schedule,
      sessions: sessions ?? this.sessions,
      reviews: reviews ?? this.reviews,
      createdAtIso: createdAtIso,
      updatedAtIso: updatedAtIso ?? todayIso(),
      paused: paused ?? this.paused,
      layoutNoteAr: layoutNoteAr ?? this.layoutNoteAr,
      totalWeeksCount: totalWeeksCount ?? this.totalWeeksCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'int': intention,
        'target': target.toJson(),
        'sched': schedule.toJson(),
        'sessions': sessions.map((s) => s.toJson()).toList(),
        'reviews': reviews.map((r) => r.toJson()).toList(),
        'ca': createdAtIso,
        'ua': updatedAtIso,
        'paused': paused,
        'note': layoutNoteAr,
        'weeks': totalWeeksCount,
      };

  static HifzPlan fromJson(Map<String, dynamic> json) => HifzPlan(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'خطة حفظ',
        intention: json['int']?.toString(),
        target: HifzTarget.fromJson(
          Map<String, dynamic>.from(json['target'] as Map? ?? const {}),
        ),
        schedule: HifzSchedule.fromJson(
          Map<String, dynamic>.from(json['sched'] as Map? ?? const {}),
        ),
        sessions: (json['sessions'] as List?)
                ?.whereType<Map>()
                .map((m) => HifzSession.fromJson(Map<String, dynamic>.from(m)))
                .toList(growable: false) ??
            const [],
        reviews: (json['reviews'] as List?)
                ?.whereType<Map>()
                .map((m) => HifzReview.fromJson(Map<String, dynamic>.from(m)))
                .toList(growable: false) ??
            const [],
        createdAtIso: json['ca']?.toString() ?? todayIso(),
        updatedAtIso: json['ua']?.toString() ?? todayIso(),
        paused: json['paused'] == true,
        layoutNoteAr: json['note']?.toString(),
        totalWeeksCount: (json['weeks'] as num?)?.toInt(),
      );
}

String todayIso() {
  final now = DateTime.now();
  return formatIsoDate(now);
}

String formatIsoDate(DateTime dt) {
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '${dt.year}-$m-$d';
}

DateTime parseIsoDate(String iso) {
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }
  return DateTime(parsed.year, parsed.month, parsed.day);
}

String addDaysIso(String iso, int days) {
  return formatIsoDate(parseIsoDate(iso).add(Duration(days: days)));
}

String formatShortArabicDate(String iso) {
  const months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  final dt = parseIsoDate(iso);
  return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
}

String arabicWeekdayName(int weekday) => switch (weekday) {
      DateTime.saturday => 'السبت',
      DateTime.sunday => 'الأحد',
      DateTime.monday => 'الإثنين',
      DateTime.tuesday => 'الثلاثاء',
      DateTime.wednesday => 'الأربعاء',
      DateTime.thursday => 'الخميس',
      DateTime.friday => 'الجمعة',
      _ => '',
    };
