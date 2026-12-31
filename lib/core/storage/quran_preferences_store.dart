import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum MushafPageTheme { cream, sepia, softWhite, night, floral }

enum MushafRiwaya { hafs, warsh }

enum QuranAppLanguage { ar, fr }

enum QuranTranslationLang { fr, en, ru }

enum QuranWbwLang { fr, en }

/// أنواع الختمات الأساسية (تُحفَظ دائمًا إلى جانب الختمات المخصّصة التي تضيفها المستخدِمة).
enum KhatmaType {
  tilawa,
  hifz;

  String get titleAr => switch (this) {
        KhatmaType.tilawa => 'ختمة التلاوة',
        KhatmaType.hifz => 'ختمة الحفظ',
      };

  String get descriptionAr => switch (this) {
        KhatmaType.tilawa => 'قراءة القرآن كاملاً تعبّدًا لله وطلبًا للأجر.',
        KhatmaType.hifz => 'حفظ القرآن مع تحديد الهدف.',
      };
}

/// ختمة واحدة مستقلّة (تعمل كعلامة مرجعية محفوظة لصفحة معيّنة مع هدفها وتقدّمها).
class QuranKhatmaEntry {
  static const int totalPages = 604;

  final KhatmaType type;
  final bool active;
  final int targetDays;
  final int pagesPerDay;
  final String? startDateIso;
  final int currentPage; // 0..604 (0 = لم تبدأ القراءة بعد، يُفتح على ص 1)
  final String? goalNote;
  final String? customId;
  final String? customTitle;
  final String? customDescription;

  const QuranKhatmaEntry({
    required this.type,
    this.active = false,
    this.targetDays = 30,
    this.pagesPerDay = 21,
    this.startDateIso,
    this.currentPage = 0,
    this.goalNote,
    this.customId,
    this.customTitle,
    this.customDescription,
  });

  bool get isCustom => customId != null && customId!.isNotEmpty;

  String get displayTitle =>
      (customTitle != null && customTitle!.trim().isNotEmpty)
          ? customTitle!.trim()
          : type.titleAr;

  String get displayDescription =>
      (customDescription != null && customDescription!.trim().isNotEmpty)
          ? customDescription!.trim()
          : type.descriptionAr;

  /// الصفحة التي يُفتح عليها المصحف عند الضغط على الختمة.
  int get bookmarkPage => currentPage <= 0 ? 1 : currentPage.clamp(1, totalPages);

  int get remainingPages => (totalPages - currentPage).clamp(0, totalPages);

  double get progress => (currentPage / totalPages).clamp(0.0, 1.0);

  bool get isCompleted => active && currentPage >= totalPages;

  int get elapsedDays {
    final raw = startDateIso;
    if (raw == null || raw.isEmpty) return 0;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return 0;
    final now = DateTime.now();
    final startDay = DateTime(parsed.year, parsed.month, parsed.day);
    final today = DateTime(now.year, now.month, now.day);
    return today.difference(startDay).inDays.clamp(0, 3650);
  }

  int get expectedPageToday {
    if (!active) return 0;
    return ((elapsedDays + 1) * pagesPerDay).clamp(1, totalPages);
  }

  int get behindPages => (expectedPageToday - currentPage).clamp(0, totalPages);

  QuranKhatmaEntry copyWith({
    bool? active,
    int? targetDays,
    int? pagesPerDay,
    String? startDateIso,
    bool clearStartDate = false,
    int? currentPage,
    String? goalNote,
    bool clearGoalNote = false,
    String? customTitle,
    String? customDescription,
  }) {
    return QuranKhatmaEntry(
      type: type,
      active: active ?? this.active,
      targetDays: (targetDays ?? this.targetDays).clamp(1, totalPages),
      pagesPerDay: (pagesPerDay ?? this.pagesPerDay).clamp(1, totalPages),
      startDateIso: clearStartDate ? null : (startDateIso ?? this.startDateIso),
      currentPage: (currentPage ?? this.currentPage).clamp(0, totalPages),
      goalNote: clearGoalNote ? null : (goalNote ?? this.goalNote),
      customId: customId,
      customTitle: customTitle ?? this.customTitle,
      customDescription: customDescription ?? this.customDescription,
    );
  }

  Map<String, dynamic> toJson() => {
        't': type.name,
        'a': active,
        'd': targetDays,
        'p': pagesPerDay,
        's': startDateIso,
        'c': currentPage,
        'n': goalNote,
        if (customId != null) 'cid': customId,
        if (customTitle != null) 'ct': customTitle,
        if (customDescription != null) 'cd': customDescription,
      };

  static QuranKhatmaEntry? fromJson(Map<String, dynamic> json) {
    final cid = json['cid']?.toString().trim();
    final isCustomEntry = cid != null && cid.isNotEmpty;
    final rawType = json['t']?.toString();
    final match = KhatmaType.values.where((t) => t.name == rawType);
    if (match.isEmpty && !isCustomEntry) return null;
    final type = match.isNotEmpty ? match.first : KhatmaType.tilawa;
    final note = json['n']?.toString().trim();
    final ct = json['ct']?.toString().trim();
    final cd = json['cd']?.toString().trim();
    return QuranKhatmaEntry(
      type: type,
      active: json['a'] == true,
      targetDays: ((json['d'] as num?)?.toInt() ?? 30).clamp(1, totalPages),
      pagesPerDay: ((json['p'] as num?)?.toInt() ?? 21).clamp(1, totalPages),
      startDateIso: json['s']?.toString(),
      currentPage: ((json['c'] as num?)?.toInt() ?? 0).clamp(0, totalPages),
      goalNote: (note == null || note.isEmpty) ? null : note,
      customId: isCustomEntry ? cid : null,
      customTitle: (ct == null || ct.isEmpty) ? null : ct,
      customDescription: (cd == null || cd.isEmpty) ? null : cd,
    );
  }

  static List<QuranKhatmaEntry> defaultList() => KhatmaType.values
      .map((t) => QuranKhatmaEntry(type: t))
      .toList(growable: false);
}

/// خطة الختمة القرآنية المحلية (`خُطَّةُ الْخَتْمَةِ` — 604 صفحة).
class QuranKhatmaPlan {
  static const int totalPages = 604;

  final bool active;
  final int targetDays;
  final int pagesPerDay;
  final String? startDateIso; // YYYY-MM-DD
  final int currentPage; // 0..604

  const QuranKhatmaPlan({
    this.active = false,
    this.targetDays = 30,
    this.pagesPerDay = 21,
    this.startDateIso,
    this.currentPage = 0,
  });

  int get remainingPages => (totalPages - currentPage).clamp(0, totalPages);

  double get progress => (currentPage / totalPages).clamp(0.0, 1.0);

  bool get isCompleted => active && currentPage >= totalPages;

  int get estimatedDaysRemaining =>
      pagesPerDay <= 0 ? 0 : (remainingPages / pagesPerDay).ceil();

  int get elapsedDays {
    final raw = startDateIso;
    if (raw == null || raw.isEmpty) return 0;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return 0;
    final now = DateTime.now();
    final startDay = DateTime(parsed.year, parsed.month, parsed.day);
    final today = DateTime(now.year, now.month, now.day);
    return today.difference(startDay).inDays.clamp(0, 3650);
  }

  int get expectedPageToday {
    if (!active) return 0;
    return ((elapsedDays + 1) * pagesPerDay).clamp(1, totalPages);
  }

  int get behindPages => (expectedPageToday - currentPage).clamp(0, totalPages);

  String get gentleReminderAr {
    if (!active) {
      return 'اختاري خطة تناسب يومكِ، ولو صفحةً واحدةً مباركةً كل يوم.';
    }
    if (isCompleted) {
      return 'ما شاء الله، أتممتِ الختمة بفضل الله! أسأل الله أن يتقبّلها ويجعلها نورًا لقلبكِ.';
    }
    final behind = behindPages;
    if (behind == 0) {
      return 'ما شاء الله، أنتِ على خطتكِ اليوم. ثبّتكِ الله وبارك في تلاوتكِ.';
    }
    return 'تبقّى لكِ $behind صفحة لبلوغ ورد اليوم بهدوء وطمأنينة.';
  }

  QuranKhatmaPlan copyWith({
    bool? active,
    int? targetDays,
    int? pagesPerDay,
    String? startDateIso,
    bool clearStartDate = false,
    int? currentPage,
  }) {
    return QuranKhatmaPlan(
      active: active ?? this.active,
      targetDays: (targetDays ?? this.targetDays).clamp(1, 604),
      pagesPerDay: (pagesPerDay ?? this.pagesPerDay).clamp(1, 604),
      startDateIso: clearStartDate ? null : (startDateIso ?? this.startDateIso),
      currentPage: (currentPage ?? this.currentPage).clamp(0, totalPages),
    );
  }

  static String todayIso() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }
}

/// Mode de fin du passage pour la récitation audio (`إلى`).
enum RecitationEndMode {
  singleVerse,
  customVerse,
  endOfSurah,
  endOfPage,
  endOfJuz,
  endOfQuran,
}

/// Préférences locales légères du lecteur Coran et de la récitation (sans données sensibles).
class QuranReadingSettings {
  final double arabicFontSize;
  final double verseSpacing;
  final bool showTranslation;
  final bool showWordByWord;
  final bool immersiveMode;
  final bool mushafMode;
  final bool verticalScroll;
  final bool showTajweed;
  final bool showHizbRubMarkers;
  final bool showThumunMarkers;
  final bool highlightPlayingVerse;
  final bool hifzMode;
  final MushafRiwaya riwaya;
  final MushafPageTheme pageTheme;
  final bool pageThemeIsExplicit;

  bool get isWarsh => riwaya == MushafRiwaya.warsh;
  final QuranAppLanguage language;
  final int dailyWirdGoalPages;
  final QuranKhatmaPlan khatmaPlan;
  final List<QuranKhatmaEntry> khatmas;
  final List<QuranKhatmaEntry> customKhatmas;
  final KhatmaType? primaryKhatmaType;
  final String? primaryCustomKhatmaId;
  final int? selectedTranslationId;
  final QuranTranslationLang translationLang;
  final int? selectedTafsirId;
  final int? selectedWordByWordId;
  final QuranWbwLang wbwLang;
  final int? selectedReciterId;
  final double playbackSpeed;
  final int repeatPerVerse; // 1,2,3,5,7,10,20 ou 0 (infini)
  final int pausePerVerseSec; // 0,2,5,10,15,30 ou -1 (durée du verset)
  final int repeatRange; // 1,2,3,5,7,10,20 ou 0 (infini)
  final int pauseRangeSec; // 0,2,5,10,15,30 ou -1 (durée du verset)
  final RecitationEndMode recitationEndMode;

  /// ID officiel Quran Foundation confirmé pour le mot-à-mot français (`806`).
  static const int defaultFrenchWordByWordId = 806;

  /// Valeur sentinelle pour un silence égal à la durée du verset récité.
  static const int pauseEqualToVerseDuration = -1;

  const QuranReadingSettings({
    this.arabicFontSize = 24.0,
    this.verseSpacing = 18.0,
    this.showTranslation = true,
    this.showWordByWord = false,
    this.immersiveMode = false,
    this.mushafMode = true,
    this.verticalScroll = false,
    this.showTajweed = true,
    this.showHizbRubMarkers = true,
    this.showThumunMarkers = true,
    this.highlightPlayingVerse = true,
    this.hifzMode = false,
    this.riwaya = MushafRiwaya.hafs,
    this.pageTheme = MushafPageTheme.cream,
    this.pageThemeIsExplicit = false,
    this.language = QuranAppLanguage.ar,
    this.dailyWirdGoalPages = 2,
    this.khatmaPlan = const QuranKhatmaPlan(),
    this.khatmas = const [],
    this.customKhatmas = const [],
    this.primaryKhatmaType,
    this.primaryCustomKhatmaId,
    this.selectedTranslationId,
    this.translationLang = QuranTranslationLang.fr,
    this.selectedTafsirId,
    this.selectedWordByWordId = defaultFrenchWordByWordId,
    this.wbwLang = QuranWbwLang.fr,
    this.selectedReciterId,
    this.playbackSpeed = 1.0,
    this.repeatPerVerse = 1,
    this.pausePerVerseSec = 0,
    this.repeatRange = 1,
    this.pauseRangeSec = 0,
    this.recitationEndMode = RecitationEndMode.endOfSurah,
  });

  QuranReadingSettings copyWith({
    double? arabicFontSize,
    double? verseSpacing,
    bool? showTranslation,
    bool? showWordByWord,
    bool? immersiveMode,
    bool? mushafMode,
    bool? verticalScroll,
    bool? showTajweed,
    bool? showHizbRubMarkers,
    bool? showThumunMarkers,
    bool? highlightPlayingVerse,
    bool? hifzMode,
    MushafRiwaya? riwaya,
    MushafPageTheme? pageTheme,
    bool? pageThemeIsExplicit,
    QuranAppLanguage? language,
    int? dailyWirdGoalPages,
    QuranKhatmaPlan? khatmaPlan,
    List<QuranKhatmaEntry>? khatmas,
    List<QuranKhatmaEntry>? customKhatmas,
    KhatmaType? primaryKhatmaType,
    bool clearPrimaryKhatma = false,
    String? primaryCustomKhatmaId,
    bool clearPrimaryCustomKhatma = false,
    int? selectedTranslationId,
    QuranTranslationLang? translationLang,
    int? selectedTafsirId,
    int? selectedWordByWordId,
    QuranWbwLang? wbwLang,
    int? selectedReciterId,
    double? playbackSpeed,
    int? repeatPerVerse,
    int? pausePerVerseSec,
    int? repeatRange,
    int? pauseRangeSec,
    RecitationEndMode? recitationEndMode,
  }) {
    return QuranReadingSettings(
      arabicFontSize: arabicFontSize ?? this.arabicFontSize,
      verseSpacing: verseSpacing ?? this.verseSpacing,
      showTranslation: showTranslation ?? this.showTranslation,
      showWordByWord: showWordByWord ?? this.showWordByWord,
      immersiveMode: immersiveMode ?? this.immersiveMode,
      mushafMode: mushafMode ?? this.mushafMode,
      verticalScroll: verticalScroll ?? this.verticalScroll,
      showTajweed: showTajweed ?? this.showTajweed,
      showHizbRubMarkers: showHizbRubMarkers ?? this.showHizbRubMarkers,
      showThumunMarkers: showThumunMarkers ?? this.showThumunMarkers,
      highlightPlayingVerse:
          highlightPlayingVerse ?? this.highlightPlayingVerse,
      hifzMode: hifzMode ?? this.hifzMode,
      riwaya: riwaya ?? this.riwaya,
      pageTheme: pageTheme ?? this.pageTheme,
      pageThemeIsExplicit: pageThemeIsExplicit ?? this.pageThemeIsExplicit,
      language: language ?? this.language,
      dailyWirdGoalPages: dailyWirdGoalPages ?? this.dailyWirdGoalPages,
      khatmaPlan: khatmaPlan ?? this.khatmaPlan,
      khatmas: khatmas ?? this.khatmas,
      customKhatmas: customKhatmas ?? this.customKhatmas,
      primaryKhatmaType: clearPrimaryKhatma
          ? null
          : (primaryKhatmaType ?? this.primaryKhatmaType),
      primaryCustomKhatmaId: clearPrimaryCustomKhatma
          ? null
          : (primaryCustomKhatmaId ?? this.primaryCustomKhatmaId),
      selectedTranslationId:
          selectedTranslationId ?? this.selectedTranslationId,
      translationLang: translationLang ?? this.translationLang,
      selectedTafsirId: selectedTafsirId ?? this.selectedTafsirId,
      selectedWordByWordId: selectedWordByWordId ?? this.selectedWordByWordId,
      wbwLang: wbwLang ?? this.wbwLang,
      selectedReciterId: selectedReciterId ?? this.selectedReciterId,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      repeatPerVerse: repeatPerVerse ?? this.repeatPerVerse,
      pausePerVerseSec: pausePerVerseSec ?? this.pausePerVerseSec,
      repeatRange: repeatRange ?? this.repeatRange,
      pauseRangeSec: pauseRangeSec ?? this.pauseRangeSec,
      recitationEndMode: recitationEndMode ?? this.recitationEndMode,
    );
  }
}

class QuranPreferencesStore {
  static const _kFontSize = 'quran_arabic_font_size';
  static const _kSpacing = 'quran_verse_spacing';
  static const _kShowTranslation = 'quran_show_translation';
  static const _kShowWordByWord = 'quran_show_wbw';
  static const _kImmersive = 'quran_immersive_mode';
  static const _kMushafMode = 'quran_mushaf_mode';
  static const _kVerticalScroll = 'quran_vertical_scroll';
  static const _kShowTajweed = 'quran_show_tajweed';
  static const _kShowHizbRubMarkers = 'quran_show_hizb_rub_markers';
  static const _kShowThumunMarkers = 'quran_show_thumun_markers';
  static const _kHighlightAudio = 'quran_highlight_playing_verse';
  static const _kHifzMode = 'quran_hifz_mode';
  static const _kRiwaya = 'quran_mushaf_riwaya';
  static const _kPageTheme = 'quran_page_theme';
  static const _kPageThemeExplicit = 'quran_page_theme_explicit';
  static const _kLanguage = 'quran_ui_language';
  static const _kDailyWirdGoal = 'quran_daily_wird_goal_pages';
  static const _kKhatmaActive = 'quran_khatma_active';
  static const _kKhatmaTargetDays = 'quran_khatma_target_days';
  static const _kKhatmaPagesPerDay = 'quran_khatma_pages_per_day';
  static const _kKhatmaStartDate = 'quran_khatma_start_date';
  static const _kKhatmaCurrentPage = 'quran_khatma_current_page';
  static const _kKhatmaEntriesV2 = 'quran_khatma_entries_v2';
  static const _kCustomKhatmasV1 = 'quran_custom_khatmas_v1';
  static const _kPrimaryKhatmaType = 'quran_primary_khatma_type';
  static const _kPrimaryCustomKhatmaId = 'quran_primary_custom_khatma_id';
  static const _kTranslationId = 'quran_selected_translation_id';
  static const _kTranslationLang = 'quran_inline_translation_lang';
  static const _kTafsirId = 'quran_selected_tafsir_id';
  static const _kWbwId = 'quran_selected_wbw_id';
  static const _kWbwLang = 'quran_inline_wbw_lang';
  static const _kReciterId = 'quran_selected_reciter_id';
  static const _kPlaybackSpeed = 'quran_playback_speed';
  static const _kRepeatPerVerse = 'quran_repeat_per_verse';
  static const _kPausePerVerse = 'quran_pause_per_verse_sec';
  static const _kRepeatRange = 'quran_repeat_range';
  static const _kPauseRange = 'quran_pause_range_sec';
  static const _kEndMode = 'quran_recitation_end_mode';

  Future<QuranReadingSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final pageThemeName = prefs.getString(_kPageTheme);
    final riwayaName = prefs.getString(_kRiwaya);
    final languageName = prefs.getString(_kLanguage);
    final endModeName = prefs.getString(_kEndMode);
    final trLangName = prefs.getString(_kTranslationLang);
    final wbwLangName = prefs.getString(_kWbwLang);
    final legacyActive = prefs.getBool(_kKhatmaActive) ?? false;
    final legacyTargetDays = (prefs.getInt(_kKhatmaTargetDays) ?? 30).clamp(1, 604);
    final legacyPagesPerDay = (prefs.getInt(_kKhatmaPagesPerDay) ?? 21).clamp(1, 604);
    final legacyStartDate = prefs.getString(_kKhatmaStartDate);
    final legacyCurrentPage = (prefs.getInt(_kKhatmaCurrentPage) ?? 0).clamp(0, 604);

    final byType = <KhatmaType, QuranKhatmaEntry>{
      for (final t in KhatmaType.values) t: QuranKhatmaEntry(type: t),
    };
    final rawEntries = prefs.getString(_kKhatmaEntriesV2);
    var loadedV2 = false;
    if (rawEntries != null && rawEntries.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawEntries);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map) {
              final entry = QuranKhatmaEntry.fromJson(
                Map<String, dynamic>.from(item),
              );
              if (entry != null) {
                byType[entry.type] = entry;
                loadedV2 = true;
              }
            }
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('QuranPreferencesStore error: $e');
      }
    }
    if (!loadedV2 && legacyActive) {
      byType[KhatmaType.tilawa] = QuranKhatmaEntry(
        type: KhatmaType.tilawa,
        active: true,
        targetDays: legacyTargetDays,
        pagesPerDay: legacyPagesPerDay,
        startDateIso: legacyStartDate,
        currentPage: legacyCurrentPage,
      );
    }

    final customList = <QuranKhatmaEntry>[];
    final rawCustom = prefs.getString(_kCustomKhatmasV1);
    if (rawCustom != null && rawCustom.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawCustom);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map) {
              final entry = QuranKhatmaEntry.fromJson(
                Map<String, dynamic>.from(item),
              );
              if (entry != null && entry.isCustom) customList.add(entry);
            }
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('QuranPreferencesStore error: $e');
      }
    }

    final rawPrimaryCustom = prefs.getString(_kPrimaryCustomKhatmaId);
    final primaryCustomId = (rawPrimaryCustom != null &&
            customList.any((e) => e.customId == rawPrimaryCustom))
        ? rawPrimaryCustom
        : null;

    final rawPrimary = prefs.getString(_kPrimaryKhatmaType);
    KhatmaType? primaryType;
    if (primaryCustomId == null && rawPrimary != null && rawPrimary.isNotEmpty) {
      for (final t in KhatmaType.values) {
        if (t.name == rawPrimary && byType[t]!.active) {
          primaryType = t;
          break;
        }
      }
    }
    if (primaryCustomId == null && primaryType == null) {
      if (byType[KhatmaType.tilawa]!.active) {
        primaryType = KhatmaType.tilawa;
      }
    }

    final primaryEntry = primaryCustomId != null
        ? customList.firstWhere((e) => e.customId == primaryCustomId)
        : (primaryType != null ? byType[primaryType] : null);
    final syncedPlan = primaryEntry != null && primaryEntry.active
        ? QuranKhatmaPlan(
            active: true,
            targetDays: primaryEntry.targetDays,
            pagesPerDay: primaryEntry.pagesPerDay,
            startDateIso: primaryEntry.startDateIso,
            currentPage: primaryEntry.currentPage,
          )
        : const QuranKhatmaPlan();

    final entriesList = KhatmaType.values
        .map((t) => byType[t]!)
        .toList(growable: false);

    return QuranReadingSettings(
      arabicFontSize: (prefs.getDouble(_kFontSize) ?? 24.0).clamp(18.0, 44.0),
      verseSpacing: (prefs.getDouble(_kSpacing) ?? 18.0).clamp(8.0, 40.0),
      showTranslation: prefs.getBool(_kShowTranslation) ?? true,
      showWordByWord: prefs.getBool(_kShowWordByWord) ?? false,
      immersiveMode: prefs.getBool(_kImmersive) ?? false,
      mushafMode: prefs.getBool(_kMushafMode) ?? true,
      verticalScroll: prefs.getBool(_kVerticalScroll) ?? false,
      showTajweed: prefs.getBool(_kShowTajweed) ?? true,
      showHizbRubMarkers: prefs.getBool(_kShowHizbRubMarkers) ?? true,
      showThumunMarkers: prefs.getBool(_kShowThumunMarkers) ?? true,
      highlightPlayingVerse: prefs.getBool(_kHighlightAudio) ?? true,
      hifzMode: prefs.getBool(_kHifzMode) ?? false,
      riwaya: MushafRiwaya.values.firstWhere(
        (r) => r.name == riwayaName,
        orElse: () => MushafRiwaya.hafs,
      ),
      pageTheme: MushafPageTheme.values.firstWhere(
        (t) => t.name == pageThemeName,
        orElse: () => MushafPageTheme.cream,
      ),
      pageThemeIsExplicit: prefs.getBool(_kPageThemeExplicit) ?? false,
      language: QuranAppLanguage.values.firstWhere(
        (l) => l.name == languageName,
        orElse: () => QuranAppLanguage.ar,
      ),
      dailyWirdGoalPages: (prefs.getInt(_kDailyWirdGoal) ?? 2).clamp(1, 30),
      khatmaPlan: syncedPlan,
      khatmas: entriesList,
      customKhatmas: customList,
      primaryKhatmaType: primaryType,
      primaryCustomKhatmaId: primaryCustomId,
      selectedTranslationId: prefs.getInt(_kTranslationId),
      translationLang: QuranTranslationLang.values.firstWhere(
        (l) => l.name == trLangName,
        orElse: () => QuranTranslationLang.fr,
      ),
      selectedTafsirId: prefs.getInt(_kTafsirId),
      selectedWordByWordId:
          prefs.getInt(_kWbwId) ?? QuranReadingSettings.defaultFrenchWordByWordId,
      wbwLang: QuranWbwLang.values.firstWhere(
        (l) => l.name == wbwLangName,
        orElse: () => QuranWbwLang.fr,
      ),
      selectedReciterId: prefs.getInt(_kReciterId),
      playbackSpeed: (prefs.getDouble(_kPlaybackSpeed) ?? 1.0).clamp(0.5, 2.0),
      repeatPerVerse: prefs.getInt(_kRepeatPerVerse) ?? 1,
      pausePerVerseSec: prefs.getInt(_kPausePerVerse) ?? 0,
      repeatRange: prefs.getInt(_kRepeatRange) ?? 1,
      pauseRangeSec: prefs.getInt(_kPauseRange) ?? 0,
      recitationEndMode: RecitationEndMode.values.firstWhere(
        (m) => m.name == endModeName,
        orElse: () => RecitationEndMode.endOfSurah,
      ),
    );
  }

  Future<void> save(QuranReadingSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kFontSize, settings.arabicFontSize);
    await prefs.setDouble(_kSpacing, settings.verseSpacing);
    await prefs.setBool(_kShowTranslation, settings.showTranslation);
    await prefs.setBool(_kShowWordByWord, settings.showWordByWord);
    await prefs.setBool(_kImmersive, settings.immersiveMode);
    await prefs.setBool(_kMushafMode, settings.mushafMode);
    await prefs.setBool(_kVerticalScroll, settings.verticalScroll);
    await prefs.setBool(_kShowTajweed, settings.showTajweed);
    await prefs.setBool(_kShowHizbRubMarkers, settings.showHizbRubMarkers);
    await prefs.setBool(_kShowThumunMarkers, settings.showThumunMarkers);
    await prefs.setBool(_kHighlightAudio, settings.highlightPlayingVerse);
    await prefs.setBool(_kHifzMode, settings.hifzMode);
    await prefs.setString(_kRiwaya, settings.riwaya.name);
    await prefs.setString(_kPageTheme, settings.pageTheme.name);
    await prefs.setBool(_kPageThemeExplicit, settings.pageThemeIsExplicit);
    await prefs.setString(_kLanguage, settings.language.name);
    await prefs.setInt(_kDailyWirdGoal, settings.dailyWirdGoalPages);
    await prefs.setBool(_kKhatmaActive, settings.khatmaPlan.active);
    await prefs.setInt(_kKhatmaTargetDays, settings.khatmaPlan.targetDays);
    await prefs.setInt(_kKhatmaPagesPerDay, settings.khatmaPlan.pagesPerDay);
    if (settings.khatmaPlan.startDateIso != null) {
      await prefs.setString(
        _kKhatmaStartDate,
        settings.khatmaPlan.startDateIso!,
      );
    } else {
      await prefs.remove(_kKhatmaStartDate);
    }
    await prefs.setInt(_kKhatmaCurrentPage, settings.khatmaPlan.currentPage);
    if (settings.khatmas.isNotEmpty) {
      await prefs.setString(
        _kKhatmaEntriesV2,
        jsonEncode(settings.khatmas.map((e) => e.toJson()).toList()),
      );
    }
    if (settings.primaryKhatmaType != null) {
      await prefs.setString(
        _kPrimaryKhatmaType,
        settings.primaryKhatmaType!.name,
      );
    } else {
      await prefs.remove(_kPrimaryKhatmaType);
    }
    await prefs.setString(
      _kCustomKhatmasV1,
      jsonEncode(settings.customKhatmas.map((e) => e.toJson()).toList()),
    );
    if (settings.primaryCustomKhatmaId != null) {
      await prefs.setString(
        _kPrimaryCustomKhatmaId,
        settings.primaryCustomKhatmaId!,
      );
    } else {
      await prefs.remove(_kPrimaryCustomKhatmaId);
    }
    if (settings.selectedTranslationId != null) {
      await prefs.setInt(_kTranslationId, settings.selectedTranslationId!);
    }
    await prefs.setString(_kTranslationLang, settings.translationLang.name);
    if (settings.selectedTafsirId != null) {
      await prefs.setInt(_kTafsirId, settings.selectedTafsirId!);
    }
    if (settings.selectedWordByWordId != null) {
      await prefs.setInt(_kWbwId, settings.selectedWordByWordId!);
    }
    await prefs.setString(_kWbwLang, settings.wbwLang.name);
    if (settings.selectedReciterId != null) {
      await prefs.setInt(_kReciterId, settings.selectedReciterId!);
    }
    await prefs.setDouble(_kPlaybackSpeed, settings.playbackSpeed);
    await prefs.setInt(_kRepeatPerVerse, settings.repeatPerVerse);
    await prefs.setInt(_kPausePerVerse, settings.pausePerVerseSec);
    await prefs.setInt(_kRepeatRange, settings.repeatRange);
    await prefs.setInt(_kPauseRange, settings.pauseRangeSec);
    await prefs.setString(_kEndMode, settings.recitationEndMode.name);
  }
}
