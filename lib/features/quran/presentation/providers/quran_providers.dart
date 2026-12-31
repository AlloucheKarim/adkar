import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/quran_database.dart';
import '../../../../core/network/connectivity_service.dart';
import '../../../../core/network/quran_api_client.dart';
import '../../../../core/storage/quran_audio_file_store.dart';
import '../../../../core/storage/quran_preferences_store.dart';
import '../../../quran_audio/data/everyayah_reciters.dart';
import '../../../quran_audio/services/quran_audio_service.dart';
import '../../../quran_sync/services/content_sync_service.dart';
import '../../data/datasources/quran_local_datasource.dart';
import '../../data/datasources/quran_remote_datasource.dart';
import '../../data/repositories/quran_repository_impl.dart';
import '../../domain/entities/quran_entities.dart';
import '../../domain/repositories/quran_repository.dart';

final quranDatabaseProvider = Provider<QuranDatabase>((ref) {
  final db = QuranDatabase();
  ref.onDispose(() {
    db.close();
  });
  return db;
});

final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => ConnectivityService(),
);

final isOnlineProvider = StreamProvider<bool>((ref) async* {
  final service = ref.watch(connectivityServiceProvider);
  yield await service.isOnline;
  yield* service.onConnectivityChanged;
});

final quranApiClientProvider = Provider<QuranApiClient>((ref) {
  return QuranApiClient();
});

final quranLocalDataSourceProvider = Provider<QuranLocalDataSource>((ref) {
  return QuranLocalDataSource(ref.watch(quranDatabaseProvider));
});

final quranRemoteDataSourceProvider = Provider<QuranRemoteDataSource>((ref) {
  return QuranRemoteDataSource(ref.watch(quranApiClientProvider));
});

final quranRepositoryProvider = Provider<QuranRepository>((ref) {
  return QuranRepositoryImpl(
    local: ref.watch(quranLocalDataSourceProvider),
    remote: ref.watch(quranRemoteDataSourceProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
});

final quranPreferencesStoreProvider = Provider<QuranPreferencesStore>(
  (ref) => QuranPreferencesStore(),
);

final quranAudioFileStoreProvider = Provider<QuranAudioFileStore>(
  (ref) => QuranAudioFileStore(),
);

final contentSyncServiceProvider = Provider<ContentSyncService>((ref) {
  final service = ContentSyncService(
    remote: ref.watch(quranRemoteDataSourceProvider),
    local: ref.watch(quranLocalDataSourceProvider),
    connectivity: ref.watch(connectivityServiceProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

final syncProgressStreamProvider = StreamProvider<SyncProgressEvent>((ref) {
  return ref.watch(contentSyncServiceProvider).progressStream;
});

final quranAudioServiceProvider = Provider<QuranAudioService>((ref) {
  final service = QuranAudioService(
    repository: ref.watch(quranRepositoryProvider),
    local: ref.watch(quranLocalDataSourceProvider),
    apiClient: ref.watch(quranApiClientProvider),
    fileStore: ref.watch(quranAudioFileStoreProvider),
  );
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

final quranAudioStateProvider = StreamProvider<QuranAudioPlaybackState>((ref) async* {
  final service = ref.watch(quranAudioServiceProvider);
  yield service.state;
  yield* service.stateStream;
});

class QuranReadingSettingsNotifier extends Notifier<QuranReadingSettings> {
  @override
  QuranReadingSettings build() {
    Future.microtask(_hydrate);
    return const QuranReadingSettings();
  }

  Future<void> _hydrate() async {
    final loaded = await ref.read(quranPreferencesStoreProvider).load();
    state = loaded;
  }

  Future<void> update(QuranReadingSettings next) async {
    state = next;
    await ref.read(quranPreferencesStoreProvider).save(next);
  }

  Future<void> setArabicFontSize(double size) =>
      update(state.copyWith(arabicFontSize: size.clamp(18.0, 44.0)));

  Future<void> setVerseSpacing(double spacing) =>
      update(state.copyWith(verseSpacing: spacing.clamp(8.0, 40.0)));

  Future<void> toggleTranslation() =>
      update(state.copyWith(showTranslation: !state.showTranslation));

  Future<void> toggleWordByWord() =>
      update(state.copyWith(showWordByWord: !state.showWordByWord));

  Future<void> toggleImmersiveMode() =>
      update(state.copyWith(immersiveMode: !state.immersiveMode));

  Future<void> setMushafMode(bool value) =>
      update(state.copyWith(mushafMode: value));

  Future<void> setVerticalScroll(bool value) =>
      update(state.copyWith(verticalScroll: value));

  Future<void> toggleTajweed() =>
      update(state.copyWith(showTajweed: !state.showTajweed));

  Future<void> setTajweed(bool value) =>
      update(state.copyWith(showTajweed: value));

  Future<void> setHizbRubMarkers(bool value) =>
      update(state.copyWith(showHizbRubMarkers: value));

  Future<void> setThumunMarkers(bool value) =>
      update(state.copyWith(showThumunMarkers: value));

  Future<void> toggleHighlightPlayingVerse() =>
      update(state.copyWith(highlightPlayingVerse: !state.highlightPlayingVerse));

  Future<void> setHifzMode(bool value) =>
      update(state.copyWith(hifzMode: value));

  Future<void> setRiwaya(MushafRiwaya riwaya) =>
      update(state.copyWith(riwaya: riwaya));

  Future<void> setEdition({
    required MushafRiwaya riwaya,
    required bool showTajweed,
  }) =>
      update(state.copyWith(riwaya: riwaya, showTajweed: showTajweed));

  List<QuranKhatmaEntry> _normalizedKhatmas() {
    final map = <KhatmaType, QuranKhatmaEntry>{
      for (final t in KhatmaType.values) t: QuranKhatmaEntry(type: t),
    };
    for (final e in state.khatmas) {
      map[e.type] = e;
    }
    return KhatmaType.values.map((t) => map[t]!).toList(growable: false);
  }

  QuranKhatmaPlan _planFromEntry(QuranKhatmaEntry? entry) {
    if (entry == null || !entry.active) return const QuranKhatmaPlan();
    return QuranKhatmaPlan(
      active: true,
      targetDays: entry.targetDays,
      pagesPerDay: entry.pagesPerDay,
      startDateIso: entry.startDateIso,
      currentPage: entry.currentPage,
    );
  }

  Future<void> _saveKhatmas(
    List<QuranKhatmaEntry> updated, {
    KhatmaType? primaryType,
    bool keepPrimary = true,
    bool syncDailyGoal = false,
  }) async {
    KhatmaType? resolvedPrimary =
        keepPrimary ? (primaryType ?? state.primaryKhatmaType) : primaryType;
    if (resolvedPrimary != null &&
        !updated.any((e) => e.type == resolvedPrimary && e.active)) {
      resolvedPrimary = updated
          .where((e) => e.active)
          .map((e) => e.type)
          .firstOrNull;
    }
    final primaryEntry = resolvedPrimary == null
        ? null
        : updated.firstWhere((e) => e.type == resolvedPrimary);
    final nextGoal = (syncDailyGoal && primaryEntry != null && primaryEntry.active)
        ? primaryEntry.pagesPerDay.clamp(1, 30)
        : state.dailyWirdGoalPages;

    if (nextGoal != state.dailyWirdGoalPages) {
      await ref.read(quranRepositoryProvider).setWirdGoal(nextGoal);
      ref.invalidate(quranTodayWirdProvider);
    }

    await update(
      state.copyWith(
        khatmas: updated,
        primaryKhatmaType: resolvedPrimary,
        clearPrimaryKhatma: resolvedPrimary == null,
        clearPrimaryCustomKhatma: !keepPrimary && resolvedPrimary != null,
        khatmaPlan: _planFromEntry(primaryEntry),
        dailyWirdGoalPages: nextGoal,
      ),
    );
  }

  Future<void> startOrUpdateKhatma(
    KhatmaType type, {
    int? targetDays,
    int? pagesPerDay,
    int? currentPage,
    String? goalNote,
    bool clearGoalNote = false,
    bool makePrimary = false,
  }) {
    final list = _normalizedKhatmas();
    final updated = list.map((entry) {
      if (entry.type != type) return entry;
      int nextDays = entry.targetDays;
      int nextPages = entry.pagesPerDay;
      if (targetDays != null) {
        nextDays = targetDays.clamp(1, QuranKhatmaEntry.totalPages);
        nextPages = (QuranKhatmaEntry.totalPages / nextDays).ceil();
      } else if (pagesPerDay != null) {
        nextPages = pagesPerDay.clamp(1, 60);
        nextDays = (QuranKhatmaEntry.totalPages / nextPages).ceil();
      }
      return entry.copyWith(
        active: true,
        targetDays: nextDays,
        pagesPerDay: nextPages,
        startDateIso: entry.startDateIso ?? QuranKhatmaPlan.todayIso(),
        currentPage: currentPage ?? entry.currentPage,
        goalNote: goalNote,
        clearGoalNote: clearGoalNote,
      );
    }).toList(growable: false);

    final shouldBePrimary = makePrimary || state.primaryKhatmaType == null || state.primaryKhatmaType == type;
    return _saveKhatmas(
      updated,
      primaryType: shouldBePrimary ? type : state.primaryKhatmaType,
      keepPrimary: !shouldBePrimary,
      syncDailyGoal: shouldBePrimary,
    );
  }

  Future<void> updateKhatmaBookmark(KhatmaType type, int page) {
    final list = _normalizedKhatmas();
    final safePage = page.clamp(0, QuranKhatmaEntry.totalPages);
    final updated = list.map((entry) {
      if (entry.type != type) return entry;
      return entry.copyWith(
        active: true,
        startDateIso: entry.startDateIso ?? QuranKhatmaPlan.todayIso(),
        currentPage: safePage,
      );
    }).toList(growable: false);
    return _saveKhatmas(
      updated,
      primaryType: state.primaryKhatmaType ?? type,
      keepPrimary: state.primaryKhatmaType != null,
    );
  }

  Future<void> setPrimaryKhatma(KhatmaType type) {
    final list = _normalizedKhatmas();
    final existsActive = list.any((e) => e.type == type && e.active);
    if (!existsActive) return Future.value();
    return _saveKhatmas(
      list,
      primaryType: type,
      keepPrimary: false,
      syncDailyGoal: true,
    );
  }

  Future<void> resetKhatma(KhatmaType type) {
    final list = _normalizedKhatmas();
    final updated = list.map((entry) {
      if (entry.type != type) return entry;
      return QuranKhatmaEntry(type: type);
    }).toList(growable: false);
    return _saveKhatmas(
      updated,
      primaryType: state.primaryKhatmaType == type ? null : state.primaryKhatmaType,
      keepPrimary: state.primaryKhatmaType != type,
      syncDailyGoal: true,
    );
  }

  Future<void> startKhatmaByDays(int days, {int startPage = 0}) =>
      startOrUpdateKhatma(
        state.primaryKhatmaType ?? KhatmaType.tilawa,
        targetDays: days,
        currentPage: startPage,
        makePrimary: true,
      );

  Future<void> startKhatmaByPagesPerDay(int pagesPerDay, {int startPage = 0}) =>
      startOrUpdateKhatma(
        state.primaryKhatmaType ?? KhatmaType.tilawa,
        pagesPerDay: pagesPerDay,
        currentPage: startPage,
        makePrimary: true,
      );

  Future<void> updateKhatmaPage(int page) => updateKhatmaBookmark(
        state.primaryKhatmaType ?? KhatmaType.tilawa,
        page,
      );

  Future<void> clearKhatmaPlan() =>
      resetKhatma(state.primaryKhatmaType ?? KhatmaType.tilawa);

  Future<void> addCustomKhatma({
    required String title,
    String? description,
    int pagesPerDay = 10,
    int currentPage = 0,
    String? goalNote,
    bool makePrimary = false,
  }) async {
    final safePages = pagesPerDay.clamp(1, 60);
    final days = (QuranKhatmaEntry.totalPages / safePages).ceil();
    final id = 'ck_${DateTime.now().microsecondsSinceEpoch}';
    final entry = QuranKhatmaEntry(
      type: KhatmaType.tilawa,
      active: true,
      targetDays: days,
      pagesPerDay: safePages,
      startDateIso: QuranKhatmaPlan.todayIso(),
      currentPage: currentPage.clamp(0, QuranKhatmaEntry.totalPages),
      goalNote: goalNote?.trim().isEmpty == true ? null : goalNote?.trim(),
      customId: id,
      customTitle: title.trim(),
      customDescription:
          description?.trim().isEmpty == true ? null : description?.trim(),
    );
    final updatedCustom = [...state.customKhatmas, entry];
    final nextGoal =
        makePrimary ? safePages.clamp(1, 30) : state.dailyWirdGoalPages;
    if (nextGoal != state.dailyWirdGoalPages) {
      await ref.read(quranRepositoryProvider).setWirdGoal(nextGoal);
      ref.invalidate(quranTodayWirdProvider);
    }
    await update(
      state.copyWith(
        customKhatmas: updatedCustom,
        primaryCustomKhatmaId: makePrimary ? id : state.primaryCustomKhatmaId,
        clearPrimaryKhatma: makePrimary,
        khatmaPlan: makePrimary ? _planFromEntry(entry) : state.khatmaPlan,
        dailyWirdGoalPages: nextGoal,
      ),
    );
  }

  Future<void> updateCustomKhatma(
    String customId, {
    String? title,
    String? description,
    int? pagesPerDay,
    int? currentPage,
    String? goalNote,
    bool clearGoalNote = false,
    bool makePrimary = false,
  }) async {
    QuranKhatmaEntry? edited;
    final updatedCustom = state.customKhatmas.map((e) {
      if (e.customId != customId) return e;
      final nextPages = (pagesPerDay ?? e.pagesPerDay).clamp(1, 60);
      final nextDays = (QuranKhatmaEntry.totalPages / nextPages).ceil();
      edited = e.copyWith(
        active: true,
        targetDays: nextDays,
        pagesPerDay: nextPages,
        currentPage: currentPage ?? e.currentPage,
        goalNote: goalNote,
        clearGoalNote: clearGoalNote,
        customTitle: title?.trim().isNotEmpty == true ? title!.trim() : e.customTitle,
        customDescription: description?.trim(),
      );
      return edited!;
    }).toList(growable: false);

    final isPrimary = makePrimary || state.primaryCustomKhatmaId == customId;
    final nextGoal = (isPrimary && edited != null)
        ? edited!.pagesPerDay.clamp(1, 30)
        : state.dailyWirdGoalPages;
    if (nextGoal != state.dailyWirdGoalPages) {
      await ref.read(quranRepositoryProvider).setWirdGoal(nextGoal);
      ref.invalidate(quranTodayWirdProvider);
    }
    await update(
      state.copyWith(
        customKhatmas: updatedCustom,
        primaryCustomKhatmaId: isPrimary ? customId : state.primaryCustomKhatmaId,
        clearPrimaryKhatma: isPrimary,
        khatmaPlan: (isPrimary && edited != null)
            ? _planFromEntry(edited)
            : state.khatmaPlan,
        dailyWirdGoalPages: nextGoal,
      ),
    );
  }

  Future<void> updateCustomKhatmaBookmark(String customId, int page) {
    final safePage = page.clamp(0, QuranKhatmaEntry.totalPages);
    QuranKhatmaEntry? edited;
    final updatedCustom = state.customKhatmas.map((e) {
      if (e.customId != customId) return e;
      edited = e.copyWith(active: true, currentPage: safePage);
      return edited!;
    }).toList(growable: false);
    final isPrimary = state.primaryCustomKhatmaId == customId;
    return update(
      state.copyWith(
        customKhatmas: updatedCustom,
        khatmaPlan: (isPrimary && edited != null)
            ? _planFromEntry(edited)
            : state.khatmaPlan,
      ),
    );
  }

  Future<void> deleteCustomKhatma(String customId) async {
    final updatedCustom = state.customKhatmas
        .where((e) => e.customId != customId)
        .toList(growable: false);
    final wasPrimary = state.primaryCustomKhatmaId == customId;
    await update(
      state.copyWith(
        customKhatmas: updatedCustom,
        clearPrimaryCustomKhatma: wasPrimary,
        primaryKhatmaType: wasPrimary &&
                state.khatmas
                    .any((e) => e.type == KhatmaType.tilawa && e.active)
            ? KhatmaType.tilawa
            : state.primaryKhatmaType,
        khatmaPlan: wasPrimary ? const QuranKhatmaPlan() : state.khatmaPlan,
      ),
    );
  }

  Future<void> setPageTheme(MushafPageTheme theme) => update(
        state.copyWith(pageTheme: theme, pageThemeIsExplicit: true),
      );

  Future<void> toggleLanguage() => update(
        state.copyWith(
          language: state.language == QuranAppLanguage.ar
              ? QuranAppLanguage.fr
              : QuranAppLanguage.ar,
        ),
      );

  Future<void> setDailyWirdGoal(int pages) =>
      update(state.copyWith(dailyWirdGoalPages: pages.clamp(1, 30)));

  Future<void> selectTranslation(int id) =>
      update(state.copyWith(selectedTranslationId: id));

  Future<void> setTranslationLang(QuranTranslationLang lang) =>
      update(state.copyWith(translationLang: lang));

  Future<void> setWbwLang(QuranWbwLang lang) =>
      update(state.copyWith(wbwLang: lang));

  Future<void> selectTafsir(int id) =>
      update(state.copyWith(selectedTafsirId: id));

  Future<void> selectReciter(int id) =>
      update(state.copyWith(selectedReciterId: id));

  Future<void> setPlaybackSpeed(double speed) =>
      update(state.copyWith(playbackSpeed: speed.clamp(0.5, 2.0)));

  Future<void> setAudioRepeatPreferences({
    int? repeatPerVerse,
    int? pausePerVerseSec,
    int? repeatRange,
    int? pauseRangeSec,
    RecitationEndMode? endMode,
  }) =>
      update(
        state.copyWith(
          repeatPerVerse: repeatPerVerse,
          pausePerVerseSec: pausePerVerseSec,
          repeatRange: repeatRange,
          pauseRangeSec: pauseRangeSec,
          recitationEndMode: endMode,
        ),
      );
}

final quranReadingSettingsProvider =
    NotifierProvider<QuranReadingSettingsNotifier, QuranReadingSettings>(
      QuranReadingSettingsNotifier.new,
    );

final quranChaptersProvider = FutureProvider<List<QuranChapter>>((ref) {
  return ref.watch(quranRepositoryProvider).getChapters();
});

final quranReadingProgressProvider =
    FutureProvider<QuranReadingProgress?>((ref) {
  return ref.watch(quranRepositoryProvider).getReadingProgress();
});

final quranBookmarksProvider = FutureProvider<List<QuranBookmark>>((ref) {
  return ref.watch(quranRepositoryProvider).getBookmarks();
});

final quranTodayWirdProvider = FutureProvider<QuranWirdSummary>((ref) {
  final goal = ref.watch(
    quranReadingSettingsProvider.select((s) => s.dailyWirdGoalPages),
  );
  return ref
      .watch(quranRepositoryProvider)
      .getTodayWird(defaultGoalPages: goal);
});

final quranTranslationResourcesProvider =
    FutureProvider<List<QuranResourceInfo>>((ref) {
  return ref
      .watch(quranRepositoryProvider)
      .getAvailableResources('translation', language: 'fr');
});

final quranTafsirResourcesProvider =
    FutureProvider<List<QuranResourceInfo>>((ref) {
  return ref.watch(quranRepositoryProvider).getAvailableResources('tafsir');
});

final quranChapterRecitersProvider =
    FutureProvider<List<QuranReciter>>((ref) {
  return ref
      .watch(quranRepositoryProvider)
      .getReciters(scope: RecitationScope.chapter);
});

final quranAyahRecitersProvider = FutureProvider<List<QuranReciter>>((ref) async {
  return EveryAyahReciters.all;
});

final quranSyncStatesProvider = FutureProvider<List<QuranSyncState>>((ref) {
  return ref.watch(quranLocalDataSourceProvider).getAllSyncStates();
});

final quranDownloadsProvider = FutureProvider<List<QuranDownloadItem>>((ref) {
  return ref.watch(quranAudioServiceProvider).getAllDownloads();
});

final quranCachedStatsProvider =
    FutureProvider<({int chapters, int verses})>((ref) async {
  final repo = ref.watch(quranRepositoryProvider);
  final chapters = await repo.getCachedChapterCount();
  final verses = await repo.getCachedVerseCount();
  return (chapters: chapters, verses: verses);
});
