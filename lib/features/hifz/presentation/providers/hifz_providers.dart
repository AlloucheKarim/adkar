import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/hifz_local_store.dart';
import '../../domain/hifz_models.dart';
import '../../services/hifz_notification_service.dart';
import '../../services/hifz_progress_service.dart';
import '../../services/hifz_review_scheduler.dart';
import '../../services/hifz_schedule_generator.dart';

class HifzState {
  final List<HifzPlan> plans;
  final String? selectedPlanId;
  final bool loaded;

  static final Expando<HifzStatistics> _statsCache =
      Expando<HifzStatistics>('hifzGlobalStats');

  const HifzState({
    this.plans = const [],
    this.selectedPlanId,
    this.loaded = false,
  });

  HifzPlan? get selectedPlan {
    if (plans.isEmpty) return null;
    if (selectedPlanId != null) {
      for (final p in plans) {
        if (p.id == selectedPlanId) return p;
      }
    }
    return plans.first;
  }

  /// إحصاءات مخزّنة مؤقتًا لكل نسخة حالة لتجنّب إعادة المسح عند كل إعادة بناء.
  HifzStatistics get globalStats =>
      _statsCache[this] ??= HifzProgressService.globalStatistics(plans);

  HifzState copyWith({
    List<HifzPlan>? plans,
    String? selectedPlanId,
    bool clearSelected = false,
    bool? loaded,
  }) {
    return HifzState(
      plans: plans ?? this.plans,
      selectedPlanId:
          clearSelected ? null : (selectedPlanId ?? this.selectedPlanId),
      loaded: loaded ?? this.loaded,
    );
  }
}

final hifzLocalStoreProvider = Provider<HifzLocalStore>((ref) {
  return HifzLocalStore();
});

class HifzPlansNotifier extends Notifier<HifzState> {
  @override
  HifzState build() {
    Future.microtask(_hydrate);
    return const HifzState();
  }

  Future<void> _hydrate() async {
    final loaded = await ref.read(hifzLocalStoreProvider).load();
    final today = todayIso();
    var anyChanged = false;
    final hydratedPlans = loaded.plans.map((plan) {
      final cleanedReviews = plan.reviews
          .where((r) => !r.sessionId.startsWith('prior_'))
          .toList(growable: false);
      var current = plan;
      if (cleanedReviews.length != plan.reviews.length) {
        anyChanged = true;
        current = current.copyWith(reviews: cleanedReviews);
      }
      final shifted = _autoShiftMissedSessions(current, today);
      if (!identical(shifted, current)) anyChanged = true;
      return shifted;
    }).toList(growable: false);

    state = HifzState(
      plans: hydratedPlans,
      selectedPlanId: loaded.selectedPlanId,
      loaded: true,
    );
    if (anyChanged) {
      await ref.read(hifzLocalStoreProvider).save(
            hydratedPlans,
            selectedPlanId: loaded.selectedPlanId,
          );
    }
  }

  /// يُستدعى عند عودة التطبيق للواجهة للتحقق من تجاوز منتصف الليل وترحيل المحطات الفائتة تلقائيًا.
  Future<void> refreshForNewDay() async {
    if (!state.loaded || state.plans.isEmpty) return;
    final today = todayIso();
    var anyAutoShifted = false;
    final shiftedPlans = state.plans.map((plan) {
      final shifted = _autoShiftMissedSessions(plan, today);
      if (!identical(shifted, plan)) anyAutoShifted = true;
      return shifted;
    }).toList(growable: false);

    if (anyAutoShifted) {
      await _persist(shiftedPlans, state.selectedPlanId);
    }
  }

  /// إذا مضى يوم جلسة حفظ جديدة دون إنجاز، تبقى المحطة في مكانها بحالة «لم أحفظ»
  /// ويُرحَّل ما تبقّى من الآيات تلقائيًا بدءًا من اليوم دون مضاعفة أو حذف أي آية.
  HifzPlan _autoShiftMissedSessions(HifzPlan plan, String today) {
    if (plan.paused || plan.schedule.hifzDaysPerWeek == 0) return plan;
    bool isMissed(HifzSession s) =>
        s.kind == HifzSessionKind.newHifz &&
        (s.status == HifzSessionStatus.pending ||
            (s.status == HifzSessionStatus.inProgress &&
                s.lastMemorizedGlobalAyah == null)) &&
        s.scheduledDateIso.compareTo(today) < 0;

    if (!plan.sessions.any(isMissed)) return plan;

    final marked = plan.sessions.map((s) {
      if (isMissed(s)) {
        return s.copyWith(status: HifzSessionStatus.notMemorized);
      }
      return s;
    }).toList(growable: false);

    return HifzScheduleGenerator.reorganizeRemaining(
      plan: plan.copyWith(sessions: marked, updatedAtIso: today),
      newSchedule: plan.schedule,
      resumeDateIso: today,
    );
  }

  Future<void> _persist(List<HifzPlan> plans, String? selectedId) async {
    state = HifzState(
      plans: plans,
      selectedPlanId: selectedId,
      loaded: true,
    );
    await ref
        .read(hifzLocalStoreProvider)
        .save(plans, selectedPlanId: selectedId);
  }

  Future<void> selectPlan(String planId) =>
      _persist(state.plans, planId);

  Future<HifzPlan> createPlan({
    required String name,
    String? intention,
    required HifzTarget target,
    required HifzSchedule schedule,
  }) async {
    final id = 'hifz_${DateTime.now().microsecondsSinceEpoch}';
    final preview = HifzScheduleGenerator.generate(
      planId: id,
      target: target,
      schedule: schedule,
    );
    final now = todayIso();
    final plan = HifzPlan(
      id: id,
      name: name.trim().isEmpty ? target.summaryAr : name.trim(),
      intention: intention?.trim().isEmpty == true ? null : intention?.trim(),
      target: target,
      schedule: schedule,
      sessions: preview.sessions,
      reviews: const [],
      createdAtIso: now,
      updatedAtIso: now,
      layoutNoteAr: preview.calculation.layoutNoteAr,
      totalWeeksCount: preview.totalWeeksCount,
    );
    final nextPlans = [...state.plans, plan];
    await _persist(nextPlans, plan.id);
    await HifzNotificationService.instance.syncPlanReminder(plan);
    return plan;
  }

  Future<void> deletePlan(String planId) async {
    await HifzNotificationService.instance.cancelPlanReminder(planId);
    final nextPlans =
        state.plans.where((p) => p.id != planId).toList(growable: false);
    final nextSelected = state.selectedPlanId == planId
        ? (nextPlans.isNotEmpty ? nextPlans.first.id : null)
        : state.selectedPlanId;
    await _persist(nextPlans, nextSelected);
  }

  Future<void> togglePause(String planId) async {
    HifzPlan? changed;
    final nextPlans = state.plans.map((p) {
      if (p.id != planId) return p;
      changed = p.copyWith(paused: !p.paused);
      return changed!;
    }).toList(growable: false);
    await _persist(nextPlans, state.selectedPlanId);
    if (changed != null) {
      await HifzNotificationService.instance.syncPlanReminder(changed!);
    }
  }

  /// تثبيت تقييم جلسة حفظ جديد (`أتقنتُ الحفظ` / `حفظتُ وأحتاج إلى مراجعة` / `لم أُكمل بعد` / `لم أحفظ`).
  Future<void> validateSession({
    required String planId,
    required String sessionId,
    required HifzSessionStatus outcome,
    int? partialLastGlobalAyah,
    String? completedDateIso,
  }) async {
    final today = completedDateIso ?? todayIso();
    HifzPlan? changedPlan;
    final nextPlans = state.plans.map((plan) {
      if (plan.id != planId) return plan;
      final updatedReviews = [...plan.reviews];
      final updatedSessions = plan.sessions.map((s) {
        if (s.id != sessionId) return s;
        if (outcome == HifzSessionStatus.inProgress) {
          updatedReviews.removeWhere((r) => r.sessionId == s.id);
          return s.copyWith(
            status: HifzSessionStatus.inProgress,
            lastMemorizedGlobalAyah: partialLastGlobalAyah,
            completedAtIso: today,
          );
        }
        if (outcome == HifzSessionStatus.notMemorized) {
          // إزالة أي مراجعة يتيمة أُنشئت مسبقًا لهذه الجلسة
          updatedReviews.removeWhere((r) => r.sessionId == s.id);
          return s.copyWith(
            status: HifzSessionStatus.notMemorized,
            clearPartial: true,
          );
        }
        final updated = s.copyWith(
          status: outcome,
          lastMemorizedGlobalAyah: partialLastGlobalAyah,
          completedAtIso: today,
          lastRating: outcome == HifzSessionStatus.mastered
              ? HifzReviewRating.mastered
              : (outcome == HifzSessionStatus.needsReview
                  ? HifzReviewRating.needsConsolidation
                  : HifzReviewRating.good),
        );
        // إنشاء مراجعة متباعدة تلقائيًا عند تثبيت جلسة حفظ جديدة
        if (s.kind == HifzSessionKind.newHifz &&
            !updatedReviews.any((r) => r.sessionId == s.id)) {
          final rev = HifzReviewScheduler.createForMemorizedSession(
            plan: plan,
            session: updated,
            memorizedDateIso: today,
          );
          if (rev != null) updatedReviews.add(rev);
        }
        return updated;
      }).toList(growable: false);

      final updatedPlan = plan.copyWith(
        sessions: updatedSessions,
        reviews: updatedReviews,
        updatedAtIso: today,
      );

      // عند اختيار «لم أحفظ»، تبقى المحطة في مكانها ويُرحَّل ما تبقّى من الآيات للأيام القادمة تلقائيًا.
      if (outcome == HifzSessionStatus.notMemorized) {
        final targetSession = updatedSessions
            .where((s) => s.id == sessionId)
            .firstOrNull;
        if (targetSession != null &&
            targetSession.kind == HifzSessionKind.newHifz) {
          final resumeIso = targetSession.scheduledDateIso.compareTo(today) > 0
              ? addDaysIso(targetSession.scheduledDateIso, 1)
              : addDaysIso(today, 1);
          changedPlan = HifzScheduleGenerator.reorganizeRemaining(
            plan: updatedPlan,
            newSchedule: updatedPlan.schedule,
            resumeDateIso: resumeIso,
          );
          return changedPlan!;
        }
        changedPlan = updatedPlan;
        return updatedPlan;
      }

      // إذا حفظتِ جلسةً إضافية أو جلسةً مستقبلية قبل موعدها، نُعيد تقريب مواعيد الجلسات المتبقية
      // بدءًا من الغد ليُحدَّث تاريخ الإتمام المتوقع تلقائيًا دون ترك فراغات فارغة!
      if (outcome.isValidated) {
        final validatedSession = updatedSessions
            .where((s) => s.id == sessionId)
            .firstOrNull;
        final isNewHifz = validatedSession?.kind == HifzSessionKind.newHifz;
        final isAheadOfSchedule = isNewHifz &&
            validatedSession!.scheduledDateIso.compareTo(today) > 0;
        final doneTodayCount = updatedSessions
            .where(
              (s) =>
                  s.kind == HifzSessionKind.newHifz &&
                  s.status.isValidated &&
                  s.completedAtIso == today,
            )
            .length;
        final hasPendingNewHifz = updatedSessions.any(
          (s) =>
              s.kind == HifzSessionKind.newHifz &&
              !s.status.isValidated &&
              !s.status.isSkipped,
        );
        if (isNewHifz &&
            hasPendingNewHifz &&
            (isAheadOfSchedule || doneTodayCount >= 2)) {
          changedPlan = HifzScheduleGenerator.reorganizeRemaining(
            plan: updatedPlan,
            newSchedule: updatedPlan.schedule,
            resumeDateIso: addDaysIso(today, 1),
          );
          return changedPlan!;
        }
      }
      changedPlan = updatedPlan;
      return updatedPlan;
    }).toList(growable: false);
    await _persist(nextPlans, state.selectedPlanId);
    if (changedPlan != null) {
      await HifzNotificationService.instance.syncPlanReminder(changedPlan!);
    }
  }

  /// تثبيت عدّة جلسات حفظ جديدة دفعة واحدة (عند حفظ ورد اليوم + الغد أو أكثر)
  /// مع إعادة تقريب الجدول بدءًا من الغد مرّة واحدة دون تكرار أو حذف آيات.
  Future<void> validateSessionsBatch({
    required String planId,
    required List<String> sessionIds,
    HifzSessionStatus outcome = HifzSessionStatus.memorized,
    String? completedDateIso,
  }) async {
    if (sessionIds.isEmpty) return;
    final idSet = sessionIds.toSet();
    final today = completedDateIso ?? todayIso();
    HifzPlan? changedPlan;
    final nextPlans = state.plans.map((plan) {
      if (plan.id != planId) return plan;
      final updatedReviews = [...plan.reviews];
      var touchedNewHifz = false;
      final updatedSessions = plan.sessions.map((s) {
        if (!idSet.contains(s.id)) return s;
        if (s.kind == HifzSessionKind.newHifz) touchedNewHifz = true;
        final updated = s.copyWith(
          status: outcome,
          completedAtIso: today,
          lastRating: outcome == HifzSessionStatus.mastered
              ? HifzReviewRating.mastered
              : HifzReviewRating.good,
        );
        if (s.kind == HifzSessionKind.newHifz &&
            outcome.isValidated &&
            !updatedReviews.any((r) => r.sessionId == s.id)) {
          final rev = HifzReviewScheduler.createForMemorizedSession(
            plan: plan,
            session: updated,
            memorizedDateIso: today,
          );
          if (rev != null) updatedReviews.add(rev);
        }
        return updated;
      }).toList(growable: false);

      final updatedPlan = plan.copyWith(
        sessions: updatedSessions,
        reviews: updatedReviews,
        updatedAtIso: today,
      );
      final hasPendingNewHifz = updatedSessions.any(
        (s) =>
            s.kind == HifzSessionKind.newHifz &&
            !s.status.isValidated &&
            !s.status.isSkipped,
      );
      if (touchedNewHifz && outcome.isValidated && hasPendingNewHifz) {
        changedPlan = HifzScheduleGenerator.reorganizeRemaining(
          plan: updatedPlan,
          newSchedule: updatedPlan.schedule,
          resumeDateIso: addDaysIso(today, 1),
        );
        return changedPlan!;
      }
      changedPlan = updatedPlan;
      return updatedPlan;
    }).toList(growable: false);
    await _persist(nextPlans, state.selectedPlanId);
    if (changedPlan != null) {
      await HifzNotificationService.instance.syncPlanReminder(changedPlan!);
    }
  }

  /// تطبيق تقييم مراجعة متباعدة (`متقنة` / `جيدة` / `تحتاج إلى تثبيت` / `نسيتُها`).
  Future<void> rateReview({
    required String planId,
    required String reviewId,
    required HifzReviewRating rating,
  }) async {
    final today = todayIso();
    final nextPlans = state.plans.map((plan) {
      if (plan.id != planId) return plan;
      final updatedReviews = plan.reviews.map((r) {
        if (r.id != reviewId) return r;
        return HifzReviewScheduler.applyRating(
          review: r,
          schedule: plan.schedule,
          rating: rating,
          reviewedDateIso: today,
        );
      }).toList(growable: false);

      // عكس حالة الإتقان على جلسة الخريطة المرتبطة (دون إنقاص مرتبة «متقن» عند تقييم «جيدة»)
      final matched = updatedReviews.where((r) => r.id == reviewId).firstOrNull;
      final updatedSessions = plan.sessions.map((s) {
        if (matched == null || s.id != matched.sessionId) return s;
        final nextStatus = switch (rating) {
          HifzReviewRating.mastered => matched.isConsolidated
              ? HifzSessionStatus.mastered
              : HifzSessionStatus.memorized,
          HifzReviewRating.good => s.status == HifzSessionStatus.mastered
              ? HifzSessionStatus.mastered
              : HifzSessionStatus.memorized,
          HifzReviewRating.needsConsolidation => HifzSessionStatus.reviewing,
          HifzReviewRating.forgotten => HifzSessionStatus.needsReview,
        };
        return s.copyWith(status: nextStatus, lastRating: rating);
      }).toList(growable: false);

      return plan.copyWith(
        sessions: updatedSessions,
        reviews: updatedReviews,
        updatedAtIso: today,
      );
    }).toList(growable: false);
    await _persist(nextPlans, state.selectedPlanId);
  }

  /// تحديث إعدادات المراجعة المتباعدة فقط دون المساس بجلسات الحفظ على الخريطة.
  Future<void> updateReviewSettings({
    required String planId,
    List<int>? reviewIntervalsDays,
    int? periodicReviewIntervalDays,
    int? maxDailyReviews,
  }) async {
    final today = todayIso();
    final nextPlans = state.plans.map((plan) {
      if (plan.id != planId) return plan;
      return plan.copyWith(
        schedule: plan.schedule.copyWith(
          reviewIntervalsDays: reviewIntervalsDays,
          periodicReviewIntervalDays: periodicReviewIntervalDays,
          maxDailyReviews: maxDailyReviews,
        ),
        updatedAtIso: today,
      );
    }).toList(growable: false);
    await _persist(nextPlans, state.selectedPlanId);
  }

  /// إعادة تنظيم الجلسات المتبقية (عند تعديل الهدف / الوتيرة / أيام الأسبوع / أو بعد غياب).
  Future<void> reorganizePlan({
    required String planId,
    HifzTarget? newTarget,
    HifzSchedule? newSchedule,
    String? resumeDateIso,
    String? newName,
    String? newIntention,
  }) async {
    final today = todayIso();
    HifzPlan? changed;
    final nextPlans = state.plans.map((plan) {
      if (plan.id != planId) return plan;
      final sched = newSchedule ?? plan.schedule;
      final rawResume = resumeDateIso ?? today;
      // عند تعديل خطة قائمة، لا نُعيد جدولة الجلسات المتبقية في تاريخ مضى
      final safeResume =
          rawResume.compareTo(today) < 0 ? today : rawResume;
      final rebuilt = HifzScheduleGenerator.reorganizeRemaining(
        plan: plan,
        newTarget: newTarget,
        newSchedule: sched,
        resumeDateIso: safeResume,
      );
      changed = rebuilt.copyWith(
        name: newName?.trim().isNotEmpty == true ? newName!.trim() : rebuilt.name,
        intention: newIntention ?? rebuilt.intention,
      );
      return changed!;
    }).toList(growable: false);
    await _persist(nextPlans, state.selectedPlanId);
    if (changed != null) {
      await HifzNotificationService.instance.syncPlanReminder(changed!);
    }
  }

  /// تخصيص اليوم للمراجعة فقط (ترحيل الجلسة غير المنجزة اليوم ليوم الحفظ القادم دون مضاعفة).
  Future<void> dedicateTodayToReview(String planId) async {
    final tomorrow = addDaysIso(todayIso(), 1);
    await reorganizePlan(planId: planId, resumeDateIso: tomorrow);
  }
}

final hifzPlansProvider = NotifierProvider<HifzPlansNotifier, HifzState>(
  HifzPlansNotifier.new,
);

/// مزوّد مشترك للآيات التي علّمتها المستخدِمة للمراجعة أثناء اختبار الحفظ (`أخطأتُ هنا`).
/// متزامن بين صفحة المصحف و«رحلتي مع القرآن» و«المفضلة» ومحفوظ محليًا.
class HifzFlaggedVersesNotifier extends Notifier<Set<String>> {
  static const String prefKey = 'hifz_flagged_verses_v1';

  @override
  Set<String> build() {
    Future.microtask(_load);
    return const {};
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(prefKey);
      if (saved != null) {
        state = saved.toSet();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('HifzFlaggedVerses load error: $e');
    }
  }

  Future<void> _save(Set<String> next) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(prefKey, next.toList(growable: false));
    } catch (e) {
      if (kDebugMode) debugPrint('HifzFlaggedVerses save error: $e');
    }
  }

  Future<void> toggle(String verseKey) async {
    final next = {...state};
    if (!next.add(verseKey)) {
      next.remove(verseKey);
    }
    state = next;
    await _save(next);
  }

  Future<void> remove(String verseKey) async {
    if (!state.contains(verseKey)) return;
    final next = {...state}..remove(verseKey);
    state = next;
    await _save(next);
  }

  Future<void> clear() async {
    state = const {};
    await _save(const {});
  }
}

final hifzFlaggedVersesProvider =
    NotifierProvider<HifzFlaggedVersesNotifier, Set<String>>(
  HifzFlaggedVersesNotifier.new,
);
