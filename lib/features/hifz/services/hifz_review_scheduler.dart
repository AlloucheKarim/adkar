import '../domain/hifz_models.dart';

/// خدمة المراجعة المتباعدة الذكية: `J+1, J+3, J+7, J+14, J+30` ثم مراجعة دورية قابلة للتخصيص.
class HifzReviewScheduler {
  HifzReviewScheduler._();

  /// ينشئ عنصر مراجعة جديد عند تثبيت جلسة حفظ جديد.
  static HifzReview? createForMemorizedSession({
    required HifzPlan plan,
    required HifzSession session,
    required String memorizedDateIso,
  }) {
    if (!plan.schedule.autoReviewEnabled) return null;
    if (session.kind != HifzSessionKind.newHifz) return null;
    final intervals = plan.schedule.reviewIntervalsDays;
    if (intervals.isEmpty) return null;

    final firstDays = intervals.first;
    final dueDate = _skipRestDays(
      addDaysIso(memorizedDateIso, firstDays),
      plan.schedule,
    );

    return HifzReview(
      id: '${plan.id}_rev_${session.id}',
      planId: plan.id,
      sessionId: session.id,
      portions: session.portions,
      memorizedDateIso: memorizedDateIso,
      dueDateIso: dueDate,
      intervalStep: 0,
      intervalDays: firstDays,
      reviewCount: 0,
      isConsolidated: false,
    );
  }

  /// يحدّث موعد المراجعة القادمة حسب تقييم المستخدِمة.
  static HifzReview applyRating({
    required HifzReview review,
    required HifzSchedule schedule,
    required HifzReviewRating rating,
    String? reviewedDateIso,
  }) {
    final today = reviewedDateIso ?? todayIso();
    final intervals = schedule.reviewIntervalsDays.isEmpty
        ? const [1, 3, 7, 14, 30]
        : schedule.reviewIntervalsDays;

    int nextStep;
    int nextDays;
    bool consolidated = review.isConsolidated;

    switch (rating) {
      case HifzReviewRating.mastered:
        nextStep = (review.intervalStep + 1).clamp(0, intervals.length);
        nextDays = nextStep < intervals.length
            ? intervals[nextStep]
            : schedule.periodicReviewIntervalDays;
        consolidated = nextStep >= (intervals.length >= 4 ? 3 : intervals.length);
      case HifzReviewRating.good:
        nextStep = (review.intervalStep + 1).clamp(0, intervals.length);
        nextDays = nextStep < intervals.length
            ? intervals[nextStep]
            : schedule.periodicReviewIntervalDays;
        if (nextStep >= intervals.length) consolidated = true;
      case HifzReviewRating.needsConsolidation:
        nextStep = review.intervalStep;
        nextDays = intervals[review.intervalStep.clamp(0, intervals.length - 1)]
            .clamp(1, 7);
        consolidated = false;
      case HifzReviewRating.forgotten:
        nextStep = 0;
        nextDays = 1;
        consolidated = false;
    }

    final nextDue = _skipRestDays(addDaysIso(today, nextDays), schedule);

    return review.copyWith(
      dueDateIso: nextDue,
      intervalStep: nextStep,
      intervalDays: nextDays,
      reviewCount: review.reviewCount + 1,
      lastReviewedIso: today,
      lastRating: rating,
      isConsolidated: consolidated,
    );
  }

  /// يُرجع المراجعات المستحقة لليوم مع احترام:
  /// - أيام الراحة (لا تفرض مراجعات في يوم راحة)
  /// - سقف المراجعات اليومية `maxDailyReviews` (لا تراكم جميع المراجعات الفائتة في يوم واحد!)
  static List<HifzReview> dueForToday(
    HifzPlan plan, {
    String? dateIso,
  }) {
    final today = dateIso ?? todayIso();
    final dt = parseIsoDate(today);
    final role = plan.schedule.weekdayRoles[dt.weekday] ?? HifzDayRole.rest;
    if (role == HifzDayRole.rest) return const [];

    final due = plan.reviews
        .where((r) => r.dueDateIso.compareTo(today) <= 0)
        .toList()
      ..sort((a, b) {
        // الأولوية للمقاطع المنسية أو المحتاجة للتثبيت ثم الأقدم موعدًا
        final ap = a.lastRating == HifzReviewRating.forgotten
            ? 0
            : (a.lastRating == HifzReviewRating.needsConsolidation ? 1 : 2);
        final bp = b.lastRating == HifzReviewRating.forgotten
            ? 0
            : (b.lastRating == HifzReviewRating.needsConsolidation ? 1 : 2);
        if (ap != bp) return ap.compareTo(bp);
        return a.dueDateIso.compareTo(b.dueDateIso);
      });

    final cap = plan.schedule.maxDailyReviews.clamp(1, 20);
    return due.take(cap).toList(growable: false);
  }

  /// تصنيف المراجعات حسب القرب الزمني لعرض `ورد الحفظ اليومي`.
  static ({
    List<HifzReview> yesterday,
    List<HifzReview> recent,
    List<HifzReview> distant,
    List<HifzReview> consolidation,
  }) categorize(HifzPlan plan, {String? dateIso}) {
    final today = dateIso ?? todayIso();
    final due = dueForToday(plan, dateIso: today);
    final todayDt = parseIsoDate(today);

    final yesterday = <HifzReview>[];
    final recent = <HifzReview>[];
    final distant = <HifzReview>[];
    final consolidation = <HifzReview>[];

    for (final r in due) {
      if (r.isConsolidated || r.lastRating == HifzReviewRating.needsConsolidation) {
        consolidation.add(r);
        continue;
      }
      final age = todayDt.difference(parseIsoDate(r.memorizedDateIso)).inDays;
      if (age <= 2) {
        yesterday.add(r);
      } else if (age <= 14) {
        recent.add(r);
      } else {
        distant.add(r);
      }
    }

    return (
      yesterday: yesterday,
      recent: recent,
      distant: distant,
      consolidation: consolidation,
    );
  }

  static String _skipRestDays(String iso, HifzSchedule schedule) {
    var dt = parseIsoDate(iso);
    for (var i = 0; i < 6; i++) {
      final role = schedule.weekdayRoles[dt.weekday] ?? HifzDayRole.newHifz;
      if (role != HifzDayRole.rest) break;
      dt = dt.add(const Duration(days: 1));
    }
    return formatIsoDate(dt);
  }
}
