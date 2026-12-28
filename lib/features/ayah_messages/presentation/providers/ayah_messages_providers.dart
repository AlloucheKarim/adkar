import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../quran/domain/entities/quran_entities.dart';
import '../../../quran/presentation/providers/quran_providers.dart';
import '../../data/datasources/ayah_messages_asset_datasource.dart';
import '../../data/datasources/ayah_messages_drift_datasource.dart';
import '../../data/datasources/ayah_messages_local_store.dart';
import '../../data/repositories/ayah_messages_repository.dart';
import '../../domain/models/ayah_message.dart';
import '../../domain/services/ayah_daily_cycle_service.dart';

// ---------------------------------------------------------------------------
// Injection de dépendances
// ---------------------------------------------------------------------------

final ayahDailyCycleServiceProvider = Provider<AyahDailyCycleService>(
  (ref) => const AyahDailyCycleService(),
);

final ayahMessagesAssetDataSourceProvider = Provider<AyahMessagesAssetDataSource>(
  (ref) => AyahMessagesAssetDataSource(),
);

final ayahMessagesLocalStoreProvider = Provider<AyahMessagesLocalStore>(
  (ref) => AyahMessagesLocalStore(),
);

final ayahMessagesDriftDataSourceProvider =
    Provider<AyahMessagesDriftDataSource>(
  (ref) => AyahMessagesDriftDataSource(ref.watch(quranDatabaseProvider)),
);

final ayahMessagesRepositoryProvider = Provider<AyahMessagesRepository>(
  (ref) => AyahMessagesRepository(
    assetDataSource: ref.watch(ayahMessagesAssetDataSourceProvider),
    quranRepository: ref.watch(quranRepositoryProvider),
  ),
);

// ---------------------------------------------------------------------------
// Horloge locale injectable (facilite le rafraîchissement à minuit et les tests)
// ---------------------------------------------------------------------------

final ayahMessagesClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Date calendaire locale courante (`yyyy-MM-dd`).
/// Se rafraîchit automatiquement à minuit et sur appel explicite lors du
/// retour au premier plan (`AppLifecycleState.resumed`).
class AyahTodayDateKeyNotifier extends Notifier<String> {
  Timer? _midnightTimer;

  @override
  String build() {
    ref.onDispose(() => _midnightTimer?.cancel());
    final now = ref.read(ayahMessagesClockProvider)();
    _scheduleMidnightRefresh(now);
    return AyahDailyCycleService.dateKeyFromLocal(now);
  }

  void _scheduleMidnightRefresh(DateTime now) {
    _midnightTimer?.cancel();
    final delay =
        ref.read(ayahDailyCycleServiceProvider).durationUntilNextMidnight(now);
    _midnightTimer = Timer(delay, refreshForDateChange);
  }

  void refreshForDateChange() {
    final now = ref.read(ayahMessagesClockProvider)();
    final nextKey = AyahDailyCycleService.dateKeyFromLocal(now);
    if (nextKey != state) {
      state = nextKey;
    }
    _scheduleMidnightRefresh(now);
  }
}

final ayahTodayDateKeyProvider =
    NotifierProvider<AyahTodayDateKeyNotifier, String>(
  AyahTodayDateKeyNotifier.new,
);

// ---------------------------------------------------------------------------
// Données principales (messages + 73 thématiques)
// ---------------------------------------------------------------------------

final ayahMessagesListProvider = FutureProvider<List<AyahMessage>>((ref) {
  return ref.watch(ayahMessagesRepositoryProvider).getAllMessages();
});

final ayahMessagesThemesProvider =
    FutureProvider<List<AyahMessageTheme>>((ref) {
  return ref.watch(ayahMessagesRepositoryProvider).getThemes();
});

/// Récupère le verset Uthmani authentique pour une clé `surah:ayah`.
/// 1. Priorité stricte au cache SQLite local (instantané hors ligne).
/// 2. Si absent localement et en ligne, charge la tranche de 50 versets via
///    `getVersesByChapter` (qui sauvegarde automatiquement dans SQLite).
/// 3. Retourne `null` si toujours indisponible hors ligne (aucun texte fictif).
final ayahMessageVerseProvider =
    FutureProvider.family<QuranVerse?, String>((ref, verseKey) async {
  final repo = ref.watch(quranRepositoryProvider);
  final cached = await repo.getVerseByKey(verseKey, includeWords: false);
  if (cached != null) return cached;

  final parts = verseKey.split(':');
  if (parts.length != 2) return null;
  final chapterId = int.tryParse(parts[0]);
  final ayahNumber = int.tryParse(parts[1]);
  if (chapterId == null || ayahNumber == null || chapterId < 1 || ayahNumber < 1) {
    return null;
  }

  final pageOffset = ((ayahNumber - 1) ~/ 50) * 50;
  try {
    final pageVerses = await repo.getVersesByChapter(
      chapterId,
      includeWords: false,
      limit: 50,
      offset: pageOffset,
    );
    for (final v in pageVerses) {
      if (v.verseKey == verseKey) return v;
    }
    return await repo.getVerseByKey(verseKey, includeWords: false);
  } catch (_) {
    return null;
  }
});

// ---------------------------------------------------------------------------
// Préférences & Favoris (SharedPreferences)
// ---------------------------------------------------------------------------

class AyahMessagesPrefsNotifier extends AsyncNotifier<AyahMessagePrefs> {
  @override
  Future<AyahMessagePrefs> build() async {
    return ref.watch(ayahMessagesLocalStoreProvider).load();
  }

  Future<void> _commit(AyahMessagePrefs next) async {
    state = AsyncData(next);
    await ref.read(ayahMessagesLocalStoreProvider).save(next);
  }

  Future<String> ensureStartDateInitialized() async {
    final todayKey = ref.read(ayahTodayDateKeyProvider);
    final current = await future;
    if (current.startDateKey != null && current.startDateKey!.isNotEmpty) {
      return current.startDateKey!;
    }
    final saved = await ref
        .read(ayahMessagesLocalStoreProvider)
        .ensureStartDateKey(todayKey);
    state = AsyncData(current.copyWith(startDateKey: saved));
    return saved;
  }

  Future<void> toggleFavorite(String messageId) async {
    final current = await future;
    final list = List<String>.from(current.favoriteIds);
    if (list.contains(messageId)) {
      list.remove(messageId);
    } else {
      list.insert(0, messageId);
    }
    await _commit(current.copyWith(favoriteIds: List.unmodifiable(list)));
  }

  Future<void> setLastViewed(String messageId) async {
    final current = await future;
    await _commit(current.copyWith(lastViewedMessageId: messageId));
  }

  Future<void> updateNotifications({
    required bool enabled,
    int? hour,
    int? minute,
  }) async {
    final current = await future;
    await _commit(
      current.copyWith(
        notificationsEnabled: enabled,
        notificationHour: hour ?? current.notificationHour,
        notificationMinute: minute ?? current.notificationMinute,
      ),
    );
  }

  Future<void> updateDisplaySettings({
    bool? showSimpleMeaning,
    bool? showReflectionQuestion,
  }) async {
    final current = await future;
    await _commit(
      current.copyWith(
        showSimpleMeaning: showSimpleMeaning ?? current.showSimpleMeaning,
        showReflectionQuestion:
            showReflectionQuestion ?? current.showReflectionQuestion,
      ),
    );
  }
}

final ayahMessagesPrefsProvider =
    AsyncNotifierProvider<AyahMessagesPrefsNotifier, AyahMessagePrefs>(
  AyahMessagesPrefsNotifier.new,
);

// ---------------------------------------------------------------------------
// Onglet 1 : « رسالة اليوم » (cycle personnalisé 365 jours, date locale)
// ---------------------------------------------------------------------------

final todayAyahMessageProvider =
    FutureProvider<AyahMessageCycleResult?>((ref) async {
  // Dépend de la clé du jour pour se mettre à jour automatiquement à minuit.
  final todayKey = ref.watch(ayahTodayDateKeyProvider);
  final messages = await ref.watch(ayahMessagesListProvider.future);
  if (messages.isEmpty) return null;

  // Lit/initialise la date de début directement dans SharedPreferences pour ne
  // jamais déclencher de mutation/rebuild sur `ayahMessagesPrefsProvider`
  // pendant la phase de build d'un autre onglet (`_FavoritesTab`, etc.).
  final startDateKey = await ref
      .read(ayahMessagesLocalStoreProvider)
      .ensureStartDateKey(todayKey);
  final now = ref.read(ayahMessagesClockProvider)();
  return ref.read(ayahDailyCycleServiceProvider).resolveDailyMessage(
        messages: messages,
        startDateKey: startDateKey,
        now: now,
      );
});

// ---------------------------------------------------------------------------
// Onglet 2 : « المواضيع » + Recherche multi-critères & filtres
// ---------------------------------------------------------------------------

class AyahMessagesFilterNotifier extends Notifier<AyahMessageFilter> {
  @override
  AyahMessageFilter build() => const AyahMessageFilter();

  void setQuery(String query) => state = state.copyWith(query: query);

  void setTheme(String? slug) =>
      state = slug == null
          ? state.copyWith(clearTheme: true)
          : state.copyWith(themeSlug: slug);

  void setSurah(int? surahNumber) =>
      state = surahNumber == null
          ? state.copyWith(clearSurah: true)
          : state.copyWith(surahNumber: surahNumber);

  void setReadFilter(bool? isRead) =>
      state = isRead == null
          ? state.copyWith(clearIsRead: true)
          : state.copyWith(isRead: isRead);

  void reset() => state = const AyahMessageFilter();
}

final ayahMessagesFilterProvider =
    NotifierProvider<AyahMessagesFilterNotifier, AyahMessageFilter>(
  AyahMessagesFilterNotifier.new,
);

final readAyahMessageIdsProvider = FutureProvider<Set<String>>((ref) {
  return ref.watch(ayahMessagesDriftDataSourceProvider).getReadMessageIds();
});

final ayahViewHistoryProvider =
    FutureProvider<List<AyahMessageViewHistoryEntry>>((ref) {
  return ref.watch(ayahMessagesDriftDataSourceProvider).getViewHistory();
});

final filteredAyahMessagesProvider =
    FutureProvider<List<AyahMessage>>((ref) async {
  final all = await ref.watch(ayahMessagesListProvider.future);
  final filter = ref.watch(ayahMessagesFilterProvider);
  final readIds = await ref.watch(readAyahMessageIdsProvider.future);
  return ref.read(ayahMessagesRepositoryProvider).filterMessages(
        messages: all,
        filter: filter,
        readIds: readIds,
      );
});

// ---------------------------------------------------------------------------
// Onglet 3 : « المفضلة »
// ---------------------------------------------------------------------------

final favoriteAyahMessagesProvider =
    FutureProvider<List<AyahMessage>>((ref) async {
  final all = await ref.watch(ayahMessagesListProvider.future);
  final prefs = await ref.watch(ayahMessagesPrefsProvider.future);
  final byId = {for (final m in all) m.id: m};
  return prefs.favoriteIds
      .map((id) => byId[id])
      .whereType<AyahMessage>()
      .toList(growable: false);
});

// ---------------------------------------------------------------------------
// Onglet 4 : « تدبّراتي » (Journal personnel local Drift)
// ---------------------------------------------------------------------------

class AyahReflectionsNotifier
    extends AsyncNotifier<List<PersonalReflection>> {
  @override
  Future<List<PersonalReflection>> build() {
    return ref.watch(ayahMessagesDriftDataSourceProvider).getAllReflections();
  }

  Future<PersonalReflection> createReflection({
    required AyahMessage message,
    required String content,
  }) async {
    final created = await ref
        .read(ayahMessagesDriftDataSourceProvider)
        .createReflection(
          messageId: message.id,
          surahNumber: message.surahNumber,
          ayahNumber: message.ayahNumber,
          content: content,
        );
    ref.invalidateSelf();
    ref.invalidate(ayahReflectionsByMessageProvider(message.id));
    return created;
  }

  Future<PersonalReflection?> updateReflection({
    required int id,
    required String messageId,
    required String content,
  }) async {
    final updated = await ref
        .read(ayahMessagesDriftDataSourceProvider)
        .updateReflection(id: id, content: content);
    ref.invalidateSelf();
    ref.invalidate(ayahReflectionsByMessageProvider(messageId));
    return updated;
  }

  Future<bool> deleteReflection({
    required int id,
    required String messageId,
  }) async {
    final deleted = await ref
        .read(ayahMessagesDriftDataSourceProvider)
        .deleteReflection(id);
    ref.invalidateSelf();
    ref.invalidate(ayahReflectionsByMessageProvider(messageId));
    return deleted;
  }

  Future<List<PersonalReflection>> searchReflections(String query) {
    return ref
        .read(ayahMessagesDriftDataSourceProvider)
        .searchReflections(query);
  }
}

final ayahReflectionsProvider =
    AsyncNotifierProvider<AyahReflectionsNotifier, List<PersonalReflection>>(
  AyahReflectionsNotifier.new,
);

final ayahReflectionsByMessageProvider =
    FutureProvider.family<List<PersonalReflection>, String>((ref, messageId) {
  return ref
      .watch(ayahMessagesDriftDataSourceProvider)
      .getReflectionsByMessage(messageId);
});

// ---------------------------------------------------------------------------
// Action quotidienne « أطبّقها اليوم » (par message & date locale)
// ---------------------------------------------------------------------------

class AyahDailyActionsNotifier
    extends AsyncNotifier<List<AyahDailyActionEntry>> {
  @override
  Future<List<AyahDailyActionEntry>> build() {
    final todayKey = ref.watch(ayahTodayDateKeyProvider);
    return ref
        .watch(ayahMessagesDriftDataSourceProvider)
        .getActionsByDate(todayKey);
  }

  Future<AyahDailyActionEntry> setStatus({
    required String messageId,
    required AyahMessageActionStatus status,
    String? dateKey,
  }) async {
    final String effectiveDateKey =
        dateKey ?? ref.read(ayahTodayDateKeyProvider);
    final saved = await ref
        .read(ayahMessagesDriftDataSourceProvider)
        .setActionStatus(
          messageId: messageId,
          dateKey: effectiveDateKey,
          status: status,
        );
    ref.invalidateSelf();
    ref.invalidate(ayahActionStatusProvider((messageId, effectiveDateKey)));
    return saved;
  }
}

final ayahDailyActionsProvider =
    AsyncNotifierProvider<AyahDailyActionsNotifier, List<AyahDailyActionEntry>>(
  AyahDailyActionsNotifier.new,
);

final ayahActionStatusProvider =
    FutureProvider.family<AyahMessageActionStatus, (String, String)>(
        (ref, args) {
  return ref
      .watch(ayahMessagesDriftDataSourceProvider)
      .getActionStatus(messageId: args.$1, dateKey: args.$2);
});
