import '../data/quran_hafs_metadata.dart';
import '../domain/hifz_models.dart';
import 'hifz_plan_calculator.dart';

/// خدمة حساب التقدّم والإحصاءات الحقيقية منزوعة التكرار عبر جميع خطط الحفظ.
class HifzProgressService {
  HifzProgressService._();

  static HifzProgress progressForPlan(HifzPlan plan) {
    final targetRanges = HifzPlanCalculator.resolveScopeRanges(plan.target);
    final totalAyahs = targetRanges.fold<int>(
      0,
      (acc, r) => acc + (r.endGlobal - r.startGlobal + 1),
    );

    final memorizedSet = <int>{};
    final masteredSet = <int>{};
    final activeDates = <String>{};
    var completedSessions = 0;
    var totalNewHifzSessions = 0;

    for (final s in plan.sessions) {
      if (s.kind == HifzSessionKind.newHifz && !s.status.isSkipped) {
        totalNewHifzSessions++;
        if (s.status.isValidated) completedSessions++;
        for (final g in s.validatedGlobalAyahs()) {
          memorizedSet.add(g);
          if (s.status == HifzSessionStatus.mastered) {
            masteredSet.add(g);
          }
        }
      }
      if (!s.status.isSkipped &&
          s.completedAtIso != null &&
          s.completedAtIso!.isNotEmpty) {
        activeDates.add(s.completedAtIso!);
      }
    }

    for (final r in plan.reviews) {
      if (r.isConsolidated) {
        for (final p in r.portions) {
          for (var g = p.startGlobal; g <= p.endGlobal; g++) {
            if (memorizedSet.contains(g)) masteredSet.add(g);
          }
        }
      }
      if (r.lastReviewedIso != null && r.lastReviewedIso!.isNotEmpty) {
        activeDates.add(r.lastReviewedIso!);
      }
    }

    String? estimatedFinish;
    for (final s in plan.sessions) {
      if (s.kind == HifzSessionKind.newHifz &&
          !s.status.isValidated &&
          !s.status.isSkipped) {
        if (estimatedFinish == null ||
            s.scheduledDateIso.compareTo(estimatedFinish) > 0) {
          estimatedFinish = s.scheduledDateIso;
        }
      }
    }

    return HifzProgress(
      totalAyahs: totalAyahs,
      memorizedAyahs: memorizedSet.length,
      masteredAyahs: masteredSet.length,
      completedSessions: completedSessions,
      totalNewHifzSessions: totalNewHifzSessions,
      activeDays: activeDates.length,
      estimatedFinishDateIso: estimatedFinish,
    );
  }

  /// إحصاءات شاملة منزوعة التكرار عبر كل الخطط — لا يُحسب المقطع الجزئي كوحدة كاملة أبدًا.
  static HifzStatistics globalStatistics(List<HifzPlan> plans) {
    final targetUnion = <int>{};
    final memorizedUnion = <int>{};
    final masteredUnion = <int>{};
    final activeDates = <String>{};
    var pendingReviews = 0;
    var remainingSessions = 0;
    final today = todayIso();
    String? latestFinish;

    for (final plan in plans) {
      for (final r in HifzPlanCalculator.resolveScopeRanges(plan.target)) {
        for (var g = r.startGlobal; g <= r.endGlobal; g++) {
          targetUnion.add(g);
        }
      }

      for (final s in plan.sessions) {
        if (s.kind == HifzSessionKind.newHifz) {
          for (final g in s.validatedGlobalAyahs()) {
            memorizedUnion.add(g);
            if (s.status == HifzSessionStatus.mastered) {
              masteredUnion.add(g);
            }
          }
          if (!s.status.isValidated && !s.status.isSkipped) {
            remainingSessions++;
            if (latestFinish == null ||
                s.scheduledDateIso.compareTo(latestFinish) > 0) {
              latestFinish = s.scheduledDateIso;
            }
          }
        }
        if (!s.status.isSkipped &&
            s.completedAtIso != null &&
            s.completedAtIso!.isNotEmpty) {
          activeDates.add(s.completedAtIso!);
        }
      }

      for (final rev in plan.reviews) {
        if (rev.dueDateIso.compareTo(today) <= 0) {
          pendingReviews++;
        }
        if (rev.isConsolidated) {
          for (final p in rev.portions) {
            for (var g = p.startGlobal; g <= p.endGlobal; g++) {
              if (memorizedUnion.contains(g)) masteredUnion.add(g);
            }
          }
        }
        if (rev.lastReviewedIso != null && rev.lastReviewedIso!.isNotEmpty) {
          activeDates.add(rev.lastReviewedIso!);
        }
      }
    }

    int countFullyMemorized(int total, ({int startGlobal, int endGlobal}) Function(int) rangeFn) {
      var done = 0;
      for (var i = 1; i <= total; i++) {
        final r = rangeFn(i);
        var full = true;
        for (var g = r.startGlobal; g <= r.endGlobal; g++) {
          if (!memorizedUnion.contains(g)) {
            full = false;
            break;
          }
        }
        if (full) done++;
      }
      return done;
    }

    final completedSurahs = countFullyMemorized(
      QuranHafsMetadata.totalSurahs,
      QuranHafsMetadata.globalRangeForSurah,
    );
    final memorizedAthman = countFullyMemorized(
      QuranHafsMetadata.totalThumun,
      QuranHafsMetadata.globalRangeForThumun,
    );
    final memorizedAhzab = countFullyMemorized(
      QuranHafsMetadata.totalHizb,
      QuranHafsMetadata.globalRangeForHizb,
    );
    final memorizedJuz = countFullyMemorized(
      QuranHafsMetadata.totalJuz,
      QuranHafsMetadata.globalRangeForJuz,
    );

    final totalTarget = targetUnion.length;
    final remainingAyahs =
        (totalTarget - memorizedUnion.length).clamp(0, totalTarget);
    final memorizedPagesSet = <int>{};
    final remainingPagesSet = <int>{};
    for (final g in targetUnion) {
      final p = HifzPlanCalculator.pageForGlobalAyah(g);
      if (memorizedUnion.contains(g)) {
        memorizedPagesSet.add(p);
      } else {
        remainingPagesSet.add(p);
      }
    }
    final completionRatio = totalTarget <= 0
        ? 0.0
        : (memorizedUnion.length / totalTarget).clamp(0.0, 1.0);
    final masteryRatio = memorizedUnion.isEmpty
        ? 0.0
        : (masteredUnion.length / memorizedUnion.length).clamp(0.0, 1.0);

    var remainingDays = 0;
    if (latestFinish != null) {
      remainingDays = parseIsoDate(latestFinish)
          .difference(parseIsoDate(today))
          .inDays
          .clamp(0, 9999);
    }

    return HifzStatistics(
      completionRatio: completionRatio,
      memorizedAyahs: memorizedUnion.length,
      totalTargetAyahs: totalTarget,
      masteredAyahs: masteredUnion.length,
      completedSurahs: completedSurahs,
      memorizedAthman: memorizedAthman,
      memorizedAhzab: memorizedAhzab,
      memorizedJuz: memorizedJuz,
      activeDays: activeDates.length,
      pendingReviews: pendingReviews,
      masteryRatio: masteryRatio,
      remainingDays: remainingDays,
      remainingAyahs: remainingAyahs,
      remainingPages: remainingPagesSet.length,
      memorizedPages: memorizedPagesSet.length,
      remainingSessions: remainingSessions,
      estimatedFinishDateIso: latestFinish,
    );
  }
}
