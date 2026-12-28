import '../domain/hifz_models.dart';
import 'hifz_plan_calculator.dart';

class HifzGeneratedPlanPreview {
  final HifzCalculationResult calculation;
  final List<HifzSession> sessions;
  final int totalWeeksCount;
  final int newHifzDaysCount;
  final int reviewDaysCount;
  final String? estimatedFinishDateIso;

  const HifzGeneratedPlanPreview({
    required this.calculation,
    required this.sessions,
    required this.totalWeeksCount,
    required this.newHifzDaysCount,
    required this.reviewDaysCount,
    this.estimatedFinishDateIso,
  });
}

/// مولّد الجدول الزمني الكامل لخطة الحفظ (يومي / أسبوعي) مع احترام أيام الراحة والمراجعة.
class HifzScheduleGenerator {
  HifzScheduleGenerator._();

  static HifzGeneratedPlanPreview generate({
    required String planId,
    required HifzTarget target,
    required HifzSchedule schedule,
    Set<int> alreadyValidatedGlobalAyahs = const {},
  }) {
    final calc = HifzPlanCalculator.calculate(
      target: target,
      schedule: schedule,
    );

    if (calc.chunks.isEmpty || schedule.hifzDaysPerWeek == 0) {
      return HifzGeneratedPlanPreview(
        calculation: calc,
        sessions: const [],
        totalWeeksCount: 0,
        newHifzDaysCount: 0,
        reviewDaysCount: 0,
      );
    }

    // في حالة إعادة التنظيم بعد تقدّم سابق، نزيل الآيات المكتملة فعليًا من كل مقطع
    // حتى لا تتكرّر آيات مُنجزة (بما في ذلك عند إكمال جزء من حصة أسبوعية).
    final activeChunks = <HifzCalculatedChunk>[];
    for (final chunk in calc.chunks) {
      if (alreadyValidatedGlobalAyahs.isEmpty) {
        activeChunks.add(chunk);
        continue;
      }
      final trimmedPortions = <HifzPortion>[];
      var trimmedAny = false;
      for (final p in chunk.portions) {
        int? segStart;
        for (var g = p.startGlobal; g <= p.endGlobal; g++) {
          final done = alreadyValidatedGlobalAyahs.contains(g);
          if (done) trimmedAny = true;
          if (!done && segStart == null) {
            segStart = g;
          } else if (done && segStart != null) {
            trimmedPortions.addAll(
              HifzPlanCalculator.portionsFromRange(
                segStart,
                g - 1,
                isFragment: true,
                unitLabelAr: p.unitLabelAr,
              ),
            );
            segStart = null;
          }
        }
        if (segStart != null) {
          final isFullOriginal = segStart == p.startGlobal && !p.isFragment;
          trimmedPortions.addAll(
            HifzPlanCalculator.portionsFromRange(
              segStart,
              p.endGlobal,
              isFragment: !isFullOriginal,
              unitLabelAr: p.unitLabelAr,
            ),
          );
        }
      }
      if (trimmedPortions.isNotEmpty) {
        activeChunks.add(
          HifzCalculatedChunk(
            portions: trimmedPortions,
            hasFragment: trimmedAny || chunk.hasFragment,
          ),
        );
      }
    }

    if (activeChunks.isEmpty) {
      return HifzGeneratedPlanPreview(
        calculation: calc,
        sessions: const [],
        totalWeeksCount: 0,
        newHifzDaysCount: 0,
        reviewDaysCount: 0,
        estimatedFinishDateIso: schedule.startDateIso,
      );
    }

    final sessions = <HifzSession>[];
    var date = parseIsoDate(schedule.startDateIso);
    var sessionIndex = 0;
    var reviewDaysCount = 0;
    var newHifzDaysCount = 0;
    var lastNewHifzDate = schedule.startDateIso;

    if (schedule.frequency == HifzFrequency.weekly) {
      // توزيع كل حصة أسبوعية واحدة على أيام الحفظ المتاحة في ذلك الأسبوع (دون تكرارها كل يوم!)
      final hifzDaysPerWeek = schedule.hifzDaysPerWeek;
      var weekCount = 0;

      for (final chunk in activeChunks) {
        final daySlices =
            HifzPlanCalculator.splitChunkAcrossDays(chunk, hifzDaysPerWeek);
        var sliceCursor = 0;
        var daysConsumedInWeek = 0;
        var weekStarted = false;
        // نتقدّم عبر أيام الأسبوع السبعة على الأقل لضمان انتظام جدول الأسبوع
        while (daysConsumedInWeek < 7) {
          final iso = formatIsoDate(date);
          final role = schedule.weekdayRoles[date.weekday] ?? HifzDayRole.rest;

          if (role.hasNewHifz) {
            weekStarted = true;
            if (sliceCursor < daySlices.length) {
              sessions.add(
                HifzSession(
                  id: '${planId}_s$sessionIndex',
                  index: sessionIndex,
                  scheduledDateIso: iso,
                  kind: HifzSessionKind.newHifz,
                  portions: daySlices[sliceCursor],
                ),
              );
              sessionIndex++;
              newHifzDaysCount++;
              lastNewHifzDate = iso;
              sliceCursor++;
            } else if (daySlices.isNotEmpty) {
              // أقل عدد آيات من أيام الحفظ: يتحوّل اليوم المتبقي إلى تثبيت وتكرار
              sessions.add(
                HifzSession(
                  id: '${planId}_s$sessionIndex',
                  index: sessionIndex,
                  scheduledDateIso: iso,
                  kind: HifzSessionKind.repetition,
                  portions: daySlices.last,
                  titleOverrideAr: 'تثبيت وتكرار • ${daySlices.last.first.surahNameAr}',
                ),
              );
              sessionIndex++;
            }
          } else if (role.hasReview && sessions.isNotEmpty) {
            sessions.add(
              HifzSession(
                id: '${planId}_s$sessionIndex',
                index: sessionIndex,
                scheduledDateIso: iso,
                kind: HifzSessionKind.review,
                portions: chunk.portions,
                titleOverrideAr: 'مراجعة وتثبيت الأسبوع ${weekCount + 1}',
              ),
            );
            sessionIndex++;
            reviewDaysCount++;
          }

          date = date.add(const Duration(days: 1));
          if (weekStarted || daysConsumedInWeek > 0) {
            daysConsumedInWeek++;
          }
          // حماية من الحلقات
          if (!weekStarted && sessionIndex > 5000) break;
        }
        weekCount++;
      }

      return HifzGeneratedPlanPreview(
        calculation: calc,
        sessions: sessions,
        totalWeeksCount: weekCount,
        newHifzDaysCount: newHifzDaysCount,
        reviewDaysCount: reviewDaysCount,
        estimatedFinishDateIso: lastNewHifzDate,
      );
    }

    // الوتيرة اليومية: تُطبّق الكمية فقط على أيام الحفظ الجديد
    var chunkCursor = 0;
    final startDt = parseIsoDate(schedule.startDateIso);
    var safetyDays = 0;

    while (chunkCursor < activeChunks.length && safetyDays < 4000) {
      final iso = formatIsoDate(date);
      final role = schedule.weekdayRoles[date.weekday] ?? HifzDayRole.rest;

      if (role.hasNewHifz) {
        final chunk = activeChunks[chunkCursor];
        sessions.add(
          HifzSession(
            id: '${planId}_s$sessionIndex',
            index: sessionIndex,
            scheduledDateIso: iso,
            kind: HifzSessionKind.newHifz,
            portions: chunk.portions,
          ),
        );
        sessionIndex++;
        newHifzDaysCount++;
        lastNewHifzDate = iso;
        chunkCursor++;
      } else if (role.hasReview && chunkCursor > 0) {
        final recent = activeChunks[chunkCursor - 1];
        sessions.add(
          HifzSession(
            id: '${planId}_s$sessionIndex',
            index: sessionIndex,
            scheduledDateIso: iso,
            kind: HifzSessionKind.review,
            portions: recent.portions,
            titleOverrideAr: 'مراجعة وتثبيت المحفوظ',
          ),
        );
        sessionIndex++;
        reviewDaysCount++;
      }

      date = date.add(const Duration(days: 1));
      safetyDays++;
    }

    final spanDays = parseIsoDate(lastNewHifzDate).difference(startDt).inDays + 1;
    final totalWeeks = (spanDays / 7.0).ceil().clamp(1, 999);

    return HifzGeneratedPlanPreview(
      calculation: calc,
      sessions: sessions,
      totalWeeksCount: totalWeeks,
      newHifzDaysCount: newHifzDaysCount,
      reviewDaysCount: reviewDaysCount,
      estimatedFinishDateIso: lastNewHifzDate,
    );
  }

  /// يعيد جدولة الجلسات المتبقية بدءًا من `resumeDateIso` مع الحفاظ التام على ما تم تثبيته
  /// وكذلك إبقاء محطات «لم أحفظ» في مكانها على الخريطة مع ترحيل آياتها للأيام القادمة.
  static HifzPlan reorganizeRemaining({
    required HifzPlan plan,
    required HifzSchedule newSchedule,
    required String resumeDateIso,
    HifzTarget? newTarget,
  }) {
    final effectiveTarget = newTarget ?? plan.target;
    final preserved = plan.sessions
        .where(
          (s) =>
              s.status.isValidated ||
              s.status.isSkipped ||
              s.lastMemorizedGlobalAyah != null,
        )
        .toList(growable: false);

    final validatedAyahs = <int>{};
    for (final s in preserved) {
      validatedAyahs.addAll(s.validatedGlobalAyahs());
    }

    final preview = generate(
      planId: plan.id,
      target: effectiveTarget,
      schedule: newSchedule.copyWith(startDateIso: resumeDateIso),
      alreadyValidatedGlobalAyahs: validatedAyahs,
    );

    final nonce = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final reindexedRemaining = <HifzSession>[];
    for (var i = 0; i < preview.sessions.length; i++) {
      final s = preview.sessions[i];
      reindexedRemaining.add(
        HifzSession(
          id: '${plan.id}_r${preserved.length + i}_${resumeDateIso.replaceAll('-', '')}_$nonce',
          index: preserved.length + i,
          scheduledDateIso: s.scheduledDateIso,
          kind: s.kind,
          portions: s.portions,
          titleOverrideAr: s.titleOverrideAr,
        ),
      );
    }

    return plan.copyWith(
      target: effectiveTarget,
      schedule: newSchedule,
      sessions: [...preserved, ...reindexedRemaining],
      paused: false,
      totalWeeksCount: preview.totalWeeksCount,
      layoutNoteAr: preview.calculation.layoutNoteAr,
      updatedAtIso: todayIso(),
    );
  }
}
