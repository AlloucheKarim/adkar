import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../quran/presentation/providers/quran_providers.dart';
import '../../data/hifz_heart_drift_datasource.dart';
import '../../data/hifz_heart_layout_loader.dart';
import '../../domain/hifz_heart_models.dart';

final hifzHeartLayoutProvider = FutureProvider<HeartLayoutData>((ref) async {
  return HifzHeartLayoutLoader.load();
});

final hifzHeartDataSourceProvider = Provider<HifzHeartDriftDataSource>((ref) {
  return HifzHeartDriftDataSource(ref.watch(quranDatabaseProvider));
});

class HifzHeartNotifier extends Notifier<HifzHeartState> {
  @override
  HifzHeartState build() {
    Future.microtask(_hydrate);
    return const HifzHeartState();
  }

  Future<void> _hydrate() async {
    try {
      final ds = ref.read(hifzHeartDataSourceProvider);
      final records = await ds.loadAllRecords();
      final prefs = await ds.loadPreferences();
      state = HifzHeartState(
        records: records,
        colorMode: prefs.colorMode,
        activeColorHex: prefs.activeColorHex,
        hasCelebrated114: prefs.hasCelebrated114,
        loaded: true,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('HifzHeart hydrate error: $e');
      state = state.copyWith(loaded: true);
    }
  }

  /// تلوين سورة بعد إتمام حفظها.
  /// يُرجع `true` إذا وصلت المستخدِمة الآن إلى 114/114 لأول مرّة.
  Future<bool> markMemorized({
    required int surahNumber,
    required String colorHex,
    DateTime? memorizedAt,
  }) async {
    final now = DateTime.now();
    final record = HeartSurahRecord(
      surahNumber: surahNumber,
      isMemorized: true,
      colorHex: colorHex,
      memorizedAt: memorizedAt ?? now,
      updatedAt: now,
    );
    final nextRecords = Map<int, HeartSurahRecord>.from(state.records)
      ..[surahNumber] = record;
    final justCompletedAll = !state.hasCelebrated114 &&
        nextRecords.values.where((r) => r.isMemorized).length == 114;

    state = state.copyWith(
      records: nextRecords,
      hasCelebrated114: state.hasCelebrated114 || justCompletedAll,
    );
    final ds = ref.read(hifzHeartDataSourceProvider);
    await ds.upsertRecord(record);
    if (justCompletedAll) {
      await ds.saveCelebrated114(true);
    }
    return justCompletedAll;
  }

  /// تطبيق التحديد المتعدد بالكامل: يلوّن السور الجديدة ويزيل التلوين عن السور غير المحدّدة.
  /// يُرجع `({bool justCompletedAll, int addedCount, int removedCount})`.
  Future<({bool justCompletedAll, int addedCount, int removedCount})>
      applyBatchSelection({
    required Set<int> selectedSurahs,
    required String colorHex,
    bool recolorExisting = false,
  }) async {
    final targetIds =
        selectedSurahs.where((n) => n >= 1 && n <= 114).toSet();
    final now = DateTime.now();
    final nextRecords = Map<int, HeartSurahRecord>.from(state.records);
    final batch = <HeartSurahRecord>[];
    var addedCount = 0;
    var removedCount = 0;

    for (var n = 1; n <= 114; n++) {
      final existing = nextRecords[n];
      final wasMemorized = existing?.isMemorized == true;
      final shouldBeMemorized = targetIds.contains(n);

      if (shouldBeMemorized && !wasMemorized) {
        final rec = HeartSurahRecord(
          surahNumber: n,
          isMemorized: true,
          colorHex: colorHex,
          memorizedAt: now,
          updatedAt: now,
        );
        nextRecords[n] = rec;
        batch.add(rec);
        addedCount++;
      } else if (!shouldBeMemorized && wasMemorized) {
        final rec = HeartSurahRecord(
          surahNumber: n,
          isMemorized: false,
          colorHex: existing!.colorHex,
          memorizedAt: null,
          updatedAt: now,
        );
        nextRecords[n] = rec;
        batch.add(rec);
        removedCount++;
      } else if (shouldBeMemorized &&
          wasMemorized &&
          recolorExisting &&
          existing!.colorHex.toUpperCase() != colorHex.toUpperCase()) {
        final rec = existing.copyWith(colorHex: colorHex, updatedAt: now);
        nextRecords[n] = rec;
        batch.add(rec);
      }
    }

    if (batch.isEmpty) {
      return (justCompletedAll: false, addedCount: 0, removedCount: 0);
    }

    final justCompletedAll = !state.hasCelebrated114 &&
        nextRecords.values.where((r) => r.isMemorized).length == 114;

    state = state.copyWith(
      records: nextRecords,
      hasCelebrated114: state.hasCelebrated114 || justCompletedAll,
    );
    final ds = ref.read(hifzHeartDataSourceProvider);
    await ds.upsertBatch(batch);
    if (justCompletedAll) {
      await ds.saveCelebrated114(true);
    }
    return (
      justCompletedAll: justCompletedAll,
      addedCount: addedCount,
      removedCount: removedCount,
    );
  }

  /// تغيير لون سورة محفوظة دون المساس بتاريخ حفظها.
  Future<void> updateSurahColor({
    required int surahNumber,
    required String colorHex,
  }) async {
    final existing = state.records[surahNumber];
    if (existing == null) return;
    final updated = existing.copyWith(
      colorHex: colorHex,
      updatedAt: DateTime.now(),
    );
    final nextRecords = Map<int, HeartSurahRecord>.from(state.records)
      ..[surahNumber] = updated;
    state = state.copyWith(records: nextRecords);
    await ref.read(hifzHeartDataSourceProvider).upsertRecord(updated);
  }

  /// تعديل تاريخ حفظ سورة.
  Future<void> updateMemorizedDate({
    required int surahNumber,
    required DateTime memorizedAt,
  }) async {
    final existing = state.records[surahNumber];
    if (existing == null) return;
    final updated = existing.copyWith(
      memorizedAt: memorizedAt,
      updatedAt: DateTime.now(),
    );
    final nextRecords = Map<int, HeartSurahRecord>.from(state.records)
      ..[surahNumber] = updated;
    state = state.copyWith(records: nextRecords);
    await ref.read(hifzHeartDataSourceProvider).upsertRecord(updated);
  }

  /// إزالة علامة الحفظ عن سورة واحدة (تعود عاجية/بيضاء).
  Future<void> unmarkSurah(int surahNumber) async {
    final existing = state.records[surahNumber];
    final updated = HeartSurahRecord(
      surahNumber: surahNumber,
      isMemorized: false,
      colorHex: existing?.colorHex ?? state.activeColorHex,
      memorizedAt: null,
      updatedAt: DateTime.now(),
    );
    final nextRecords = Map<int, HeartSurahRecord>.from(state.records)
      ..[surahNumber] = updated;
    state = state.copyWith(records: nextRecords);
    await ref.read(hifzHeartDataSourceProvider).upsertRecord(updated);
  }

  /// تبديل نمط الألوان (`لون موحّد` / `ألوان متنوّعة`) دون حذف الألوان الفردية.
  Future<void> setColorMode(HeartColorMode mode) async {
    if (state.colorMode == mode) return;
    state = state.copyWith(colorMode: mode);
    await ref.read(hifzHeartDataSourceProvider).saveColorMode(mode);
  }

  /// تغيير اللون النشط للوحة (وفي نمط «لون موحّد» يلوّن جميع السور المحفوظة معًا).
  Future<void> setActiveColor(String colorHex) async {
    if (state.activeColorHex == colorHex) return;
    state = state.copyWith(activeColorHex: colorHex);
    await ref.read(hifzHeartDataSourceProvider).saveActiveColor(colorHex);
  }
}

final hifzHeartProvider =
    NotifierProvider<HifzHeartNotifier, HifzHeartState>(
  HifzHeartNotifier.new,
);
