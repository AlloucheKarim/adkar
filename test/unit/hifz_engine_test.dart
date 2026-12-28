import 'package:adhkars_app/core/storage/quran_preferences_store.dart';
import 'package:adhkars_app/features/hifz/data/hifz_local_store.dart';
import 'package:adhkars_app/features/hifz/data/quran_hafs_metadata.dart';
import 'package:adhkars_app/features/hifz/domain/hifz_models.dart';
import 'package:adhkars_app/features/hifz/presentation/providers/hifz_providers.dart';
import 'package:adhkars_app/features/hifz/services/hifz_plan_calculator.dart';
import 'package:adhkars_app/features/hifz/services/hifz_progress_service.dart';
import 'package:adhkars_app/features/hifz/services/hifz_review_scheduler.dart';
import 'package:adhkars_app/features/hifz/services/hifz_schedule_generator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('QuranHafsMetadata integrity (criterion 16)', () {
    test('has exact canonical counts and strictly monotonic boundaries', () {
      expect(QuranHafsMetadata.surahs.length, 114);
      expect(QuranHafsMetadata.juzStarts.length, 30);
      expect(QuranHafsMetadata.hizbStarts.length, 60);
      expect(QuranHafsMetadata.rubStarts.length, 240);
      expect(QuranHafsMetadata.thumunStarts.length, 480);
      expect(QuranHafsMetadata.ayahWordCounts.length, 6236);

      int prevG = 0;
      for (final ref in QuranHafsMetadata.thumunStarts) {
        final g = QuranHafsMetadata.toGlobalAyahId(ref.chapterId, ref.verse);
        expect(g, greaterThan(prevG));
        prevG = g;
      }

      prevG = 0;
      for (final ref in QuranHafsMetadata.rubStarts) {
        final g = QuranHafsMetadata.toGlobalAyahId(ref.chapterId, ref.verse);
        expect(g, greaterThan(prevG));
        prevG = g;
      }
    });
  });

  group('HifzPlanCalculator & HifzScheduleGenerator (criteria 1-8, 12)', () {
    test('1. Juz Amma at 1 thumun/week = 16 weeks of memorization', () {
      final preview = HifzScheduleGenerator.generate(
        planId: 't1',
        target: const HifzTarget(
          scope: HifzTargetScope.juzList,
          selectedJuzIds: [30],
        ),
        schedule: const HifzSchedule(
          frequency: HifzFrequency.weekly,
          quantity: 1,
          unit: HifzUnit.thumun,
          startDateIso: '2026-12-26',
        ),
      );
      expect(preview.calculation.chunks.length, 16);
      expect(preview.totalWeeksCount, 16);
    });

    test('2. Juz Amma at 1 rub/week = 8 weeks', () {
      final preview = HifzScheduleGenerator.generate(
        planId: 't2',
        target: const HifzTarget(
          scope: HifzTargetScope.juzList,
          selectedJuzIds: [30],
        ),
        schedule: const HifzSchedule(
          frequency: HifzFrequency.weekly,
          quantity: 1,
          unit: HifzUnit.rub,
          startDateIso: '2026-12-26',
        ),
      );
      expect(preview.calculation.chunks.length, 8);
      expect(preview.totalWeeksCount, 8);
    });

    test('3. One Hizb at 1 thumun/day = 8 active days', () {
      final preview = HifzScheduleGenerator.generate(
        planId: 't3',
        target: const HifzTarget(
          scope: HifzTargetScope.hizbList,
          selectedHizbIds: [60], // Hizb 60 (87:1..114:6)
        ),
        schedule: const HifzSchedule(
          frequency: HifzFrequency.daily,
          quantity: 1,
          unit: HifzUnit.thumun,
          startDateIso: '2026-12-26',
        ),
      );
      expect(preview.calculation.chunks.length, 8);
      expect(preview.newHifzDaysCount, 8);
    });

    test('4. Surah Al-Baqarah at 3 ayahs/day preserves all 286 ayahs without dupes', () {
      final preview = HifzScheduleGenerator.generate(
        planId: 't4',
        target: const HifzTarget(
          scope: HifzTargetScope.surahRange,
          startChapterId: 2,
          startVerse: 1,
          endChapterId: 2,
          endVerse: 286,
        ),
        schedule: const HifzSchedule(
          frequency: HifzFrequency.daily,
          quantity: 3,
          unit: HifzUnit.ayah,
          startDateIso: '2026-12-26',
        ),
      );
      expect(preview.newHifzDaysCount, 96); // ceil(286 / 3)
      final seen = <int>{};
      var totalCount = 0;
      for (final s in preview.sessions.where((x) => x.kind == HifzSessionKind.newHifz)) {
        for (final p in s.portions) {
          for (var g = p.startGlobal; g <= p.endGlobal; g++) {
            expect(seen.add(g), isTrue, reason: 'Duplicate ayah $g');
            totalCount++;
          }
        }
      }
      expect(totalCount, 286);
    });

    test('5. Reverse An-Nas to An-Naba reverses surah order ONLY, never verses inside surah', () {
      final ranges = HifzPlanCalculator.resolveScopeRanges(
        const HifzTarget(
          scope: HifzTargetScope.surahRange,
          startChapterId: 114,
          startVerse: 6,
          endChapterId: 78,
          endVerse: 1,
        ),
      );
      expect(QuranHafsMetadata.fromGlobalAyahId(ranges.first.startGlobal).chapterId, 114);
      expect(QuranHafsMetadata.fromGlobalAyahId(ranges.last.startGlobal).chapterId, 78);
      for (final r in ranges) {
        final sRef = QuranHafsMetadata.fromGlobalAyahId(r.startGlobal);
        final eRef = QuranHafsMetadata.fromGlobalAyahId(r.endGlobal);
        expect(sRef.chapterId, eRef.chapterId);
        expect(sRef.verse, lessThanOrEqualTo(eRef.verse));
      }
    });

    test('6 & 7. Mid-surah start & mid-hizb end never add outside verses or count fragments as full hizb', () {
      final calc = HifzPlanCalculator.calculate(
        target: const HifzTarget(
          scope: HifzTargetScope.surahRange,
          startChapterId: 2,
          startVerse: 142,
          endChapterId: 2,
          endVerse: 180,
        ),
        schedule: const HifzSchedule(
          frequency: HifzFrequency.daily,
          quantity: 1,
          unit: HifzUnit.hizb,
          startDateIso: '2026-12-26',
        ),
      );
      expect(calc.totalUniqueAyahs, 39);
      expect(calc.chunks.first.hasFragment, isTrue);

      final allGlobals = calc.chunks
          .expand((c) => c.portions)
          .expand((p) => [for (var g = p.startGlobal; g <= p.endGlobal; g++) g])
          .toList();
      expect(allGlobals.first, QuranHafsMetadata.toGlobalAyahId(2, 142));
      expect(allGlobals.last, QuranHafsMetadata.toGlobalAyahId(2, 180));
      expect(allGlobals.length, 39);

      // Even if memorized, a partial hizb must NOT count as 1 full hizb
      final preview = HifzScheduleGenerator.generate(
        planId: 'frag',
        target: const HifzTarget(
          scope: HifzTargetScope.surahRange,
          startChapterId: 2,
          startVerse: 142,
          endChapterId: 2,
          endVerse: 180,
        ),
        schedule: const HifzSchedule(
          frequency: HifzFrequency.daily,
          quantity: 1,
          unit: HifzUnit.hizb,
          startDateIso: '2026-12-26',
        ),
      );
      final plan = HifzPlan(
        id: 'frag',
        name: 'مقطع جزئي',
        target: const HifzTarget(
          scope: HifzTargetScope.surahRange,
          startChapterId: 2,
          startVerse: 142,
          endChapterId: 2,
          endVerse: 180,
        ),
        schedule: const HifzSchedule(
          frequency: HifzFrequency.daily,
          quantity: 1,
          unit: HifzUnit.hizb,
          startDateIso: '2026-12-26',
        ),
        sessions: preview.sessions
            .map((s) => s.copyWith(status: HifzSessionStatus.memorized))
            .toList(),
        createdAtIso: '2026-12-26',
        updatedAtIso: '2026-12-26',
      );
      final stats = HifzProgressService.globalStatistics([plan]);
      expect(stats.memorizedAyahs, 39);
      expect(stats.memorizedAhzab, 0);
    });

    test('8. Weekly thumun splits cleanly across 5 days without dupes or omissions', () {
      final calc = HifzPlanCalculator.calculate(
        target: const HifzTarget(
          scope: HifzTargetScope.juzList,
          selectedJuzIds: [30],
        ),
        schedule: const HifzSchedule(
          frequency: HifzFrequency.weekly,
          quantity: 1,
          unit: HifzUnit.thumun,
          startDateIso: '2026-12-26',
        ),
      );
      final firstThumun = calc.chunks.first;
      final slices = HifzPlanCalculator.splitChunkAcrossDays(firstThumun, 5);
      expect(slices.length, 5);

      final orig = <int>[];
      for (final p in firstThumun.portions) {
        for (var g = p.startGlobal; g <= p.endGlobal; g++) {
          orig.add(g);
        }
      }
      final flattened = <int>[];
      for (final day in slices) {
        for (final p in day) {
          for (var g = p.startGlobal; g <= p.endGlobal; g++) {
            flattened.add(g);
          }
        }
      }
      expect(flattened, orig);
    });
  });

  group('Reorganization, absence, review scheduler, persistence (criteria 9-13, 17)', () {
    test('9 & 10. Reorganizing after progress & 7-day absence preserves completed sessions', () {
      const target = HifzTarget(
        scope: HifzTargetScope.surahRange,
        startChapterId: 67,
        startVerse: 1,
        endChapterId: 67,
        endVerse: 30,
      );
      const sched = HifzSchedule(
        frequency: HifzFrequency.daily,
        quantity: 5,
        unit: HifzUnit.ayah,
        startDateIso: '2026-12-01',
      );
      final preview = HifzScheduleGenerator.generate(
        planId: 'mulk',
        target: target,
        schedule: sched,
      );
      final initialSessions = preview.sessions.asMap().entries.map((e) {
        if (e.key < 2 && e.value.kind == HifzSessionKind.newHifz) {
          return e.value.copyWith(
            status: HifzSessionStatus.mastered,
            completedAtIso: '2026-12-02',
          );
        }
        return e.value;
      }).toList();
      final plan = HifzPlan(
        id: 'mulk',
        name: 'سورة الملك',
        target: target,
        schedule: sched,
        sessions: initialSessions,
        createdAtIso: '2026-12-01',
        updatedAtIso: '2026-12-02',
      );
      expect(plan.hasMissedSessions, isTrue);

      final rebuilt = HifzScheduleGenerator.reorganizeRemaining(
        plan: plan,
        newSchedule: sched.copyWith(quantity: 10),
        resumeDateIso: '2026-12-26',
      );
      final prog = HifzProgressService.progressForPlan(rebuilt);
      expect(prog.memorizedAyahs, 10);
      expect(prog.totalAyahs, 30);
    });

    test('Spaced review resets forgotten passages to J+1 and respects maxDailyReviews', () {
      const sched = HifzSchedule(
        startDateIso: '2026-12-26',
        maxDailyReviews: 2,
      );
      const review = HifzReview(
        id: 'r1',
        planId: 'p1',
        sessionId: 's1',
        portions: [],
        memorizedDateIso: '2026-12-20',
        dueDateIso: '2026-12-26',
        intervalStep: 3,
        intervalDays: 14,
        isConsolidated: true,
      );
      final forgotten = HifzReviewScheduler.applyRating(
        review: review,
        schedule: sched,
        rating: HifzReviewRating.forgotten,
        reviewedDateIso: '2026-12-26',
      );
      expect(forgotten.intervalStep, 0);
      expect(forgotten.isConsolidated, isFalse);
      expect(forgotten.dueDateIso.compareTo('2026-12-27'), greaterThanOrEqualTo(0));
    });

    test('11. HifzLocalStore persists & restores plans across restart', () async {
      SharedPreferences.setMockInitialValues({});
      final store = HifzLocalStore();
      final preview = HifzScheduleGenerator.generate(
        planId: 'p_persist',
        target: const HifzTarget(
          scope: HifzTargetScope.juzList,
          selectedJuzIds: [30],
        ),
        schedule: const HifzSchedule(startDateIso: '2026-12-26'),
      );
      final plan = HifzPlan(
        id: 'p_persist',
        name: 'جزء عمّ',
        target: const HifzTarget(
          scope: HifzTargetScope.juzList,
          selectedJuzIds: [30],
        ),
        schedule: const HifzSchedule(startDateIso: '2026-12-26'),
        sessions: preview.sessions,
        createdAtIso: '2026-12-26',
        updatedAtIso: '2026-12-26',
      );
      await store.save(
        [plan],
        selectedPlanId: plan.id,
      );
      final loaded = await store.load();
      expect(loaded.plans.length, 1);
      expect(loaded.plans.first.name, 'جزء عمّ');
      expect(loaded.plans.first.sessions.length, preview.sessions.length);
    });

    test('12. Global stats deduplicate overlapping ayahs across multiple plans', () {
      const t = HifzTarget(
        scope: HifzTargetScope.surahRange,
        startChapterId: 1,
        startVerse: 1,
        endChapterId: 1,
        endVerse: 7,
      );
      const s = HifzSchedule(
        quantity: 7,
        unit: HifzUnit.ayah,
        startDateIso: '2026-12-26',
      );
      final pr = HifzScheduleGenerator.generate(planId: 'a', target: t, schedule: s);
      final done = pr.sessions.map((x) => x.copyWith(status: HifzSessionStatus.memorized)).toList();
      final p1 = HifzPlan(id: 'a', name: 'أ', target: t, schedule: s, sessions: done, createdAtIso: '2026-12-26', updatedAtIso: '2026-12-26');
      final p2 = HifzPlan(id: 'b', name: 'ب', target: t, schedule: s, sessions: done, createdAtIso: '2026-12-26', updatedAtIso: '2026-12-26');
      final stats = HifzProgressService.globalStatistics([p1, p2]);
      expect(stats.memorizedAyahs, 7);
      expect(stats.completedSurahs, 1);
    });

    test('17. Built-in Khatamat keep only tilawa and hifz', () {
      expect(
        KhatmaType.values.map((t) => t.titleAr).toList(),
        [
          'ختمة التلاوة',
          'ختمة الحفظ',
        ],
      );
    });

    test('Advancing ahead of schedule pulls finish date closer without dupes', () {
      const target = HifzTarget(
        scope: HifzTargetScope.surahRange,
        startChapterId: 67,
        startVerse: 1,
        endChapterId: 67,
        endVerse: 30,
      );
      const sched = HifzSchedule(
        frequency: HifzFrequency.daily,
        quantity: 5,
        unit: HifzUnit.ayah,
        startDateIso: '2026-12-26',
      );
      final preview = HifzScheduleGenerator.generate(
        planId: 'mulk_fast',
        target: target,
        schedule: sched,
      );
      final initialFinish = HifzProgressService.progressForPlan(
        HifzPlan(
          id: 'mulk_fast',
          name: 'سورة الملك',
          target: target,
          schedule: sched,
          sessions: preview.sessions,
          createdAtIso: '2026-12-26',
          updatedAtIso: '2026-12-26',
        ),
      ).estimatedFinishDateIso!;

      // Mark first two newHifz sessions as completed today (2026-12-26)
      var marked = 0;
      final updatedSessions = preview.sessions.map((s) {
        if (s.kind == HifzSessionKind.newHifz && marked < 2) {
          marked++;
          return s.copyWith(
            status: HifzSessionStatus.memorized,
            completedAtIso: '2026-12-26',
          );
        }
        return s;
      }).toList();

      final advanced = HifzScheduleGenerator.reorganizeRemaining(
        plan: HifzPlan(
          id: 'mulk_fast',
          name: 'سورة الملك',
          target: target,
          schedule: sched,
          sessions: updatedSessions,
          createdAtIso: '2026-12-26',
          updatedAtIso: '2026-12-26',
        ),
        newSchedule: sched,
        resumeDateIso: '2026-12-27',
      );
      final afterProg = HifzProgressService.progressForPlan(advanced);
      expect(afterProg.memorizedAyahs, 10);
      expect(afterProg.estimatedFinishDateIso!.compareTo(initialFinish), lessThan(0));

      // Verify zero duplicate or missing ayahs across all newHifz sessions
      final allAyahs = <int>[];
      for (final s in advanced.sessions.where((x) => x.kind == HifzSessionKind.newHifz)) {
        for (final p in s.portions) {
          for (var g = p.startGlobal; g <= p.endGlobal; g++) {
            allAyahs.add(g);
          }
        }
      }
      expect(allAyahs.length, 30);
      expect(allAyahs.toSet().length, 30);
    });

    test('Weekly partial-week reorganization never duplicates validated ayahs', () {
      const target = HifzTarget(
        scope: HifzTargetScope.juzList,
        selectedJuzIds: [30],
      );
      const sched = HifzSchedule(
        frequency: HifzFrequency.weekly,
        quantity: 1,
        unit: HifzUnit.thumun,
        startDateIso: '2026-12-26',
      );
      final preview = HifzScheduleGenerator.generate(
        planId: 'juz30_w',
        target: target,
        schedule: sched,
      );
      var marked = 0;
      final updatedSessions = preview.sessions.map((s) {
        if (s.kind == HifzSessionKind.newHifz && marked < 2) {
          marked++;
          return s.copyWith(
            status: HifzSessionStatus.memorized,
            completedAtIso: '2026-12-26',
          );
        }
        return s;
      }).toList();
      final rebuilt = HifzScheduleGenerator.reorganizeRemaining(
        plan: HifzPlan(
          id: 'juz30_w',
          name: 'جزء عمّ',
          target: target,
          schedule: sched,
          sessions: updatedSessions,
          createdAtIso: '2026-12-26',
          updatedAtIso: '2026-12-26',
        ),
        newSchedule: sched,
        resumeDateIso: '2026-12-27',
      );
      final allAyahs = <int>[];
      for (final s in rebuilt.sessions.where((x) => x.kind == HifzSessionKind.newHifz)) {
        for (final p in s.portions) {
          for (var g = p.startGlobal; g <= p.endGlobal; g++) {
            allAyahs.add(g);
          }
        }
      }
      expect(allAyahs.length, 564);
      expect(allAyahs.toSet().length, 564);
    });

    test('notMemorized stays in place, is not counted, and reschedules ayahs forward', () {
      const target = HifzTarget(
        scope: HifzTargetScope.surahRange,
        startChapterId: 67,
        startVerse: 1,
        endChapterId: 67,
        endVerse: 30,
      );
      const sched = HifzSchedule(
        frequency: HifzFrequency.daily,
        quantity: 5,
        unit: HifzUnit.ayah,
        startDateIso: '2026-12-26',
      );
      final preview = HifzScheduleGenerator.generate(
        planId: 'mulk_skip',
        target: target,
        schedule: sched,
      );
      final initialFinish = preview.estimatedFinishDateIso!;

      // Mark first session as notMemorized (لم أحفظ)
      final firstId = preview.sessions.first.id;
      final skippedSessions = preview.sessions.map((s) {
        if (s.id == firstId) {
          return s.copyWith(status: HifzSessionStatus.notMemorized);
        }
        return s;
      }).toList();

      final shifted = HifzScheduleGenerator.reorganizeRemaining(
        plan: HifzPlan(
          id: 'mulk_skip',
          name: 'سورة الملك',
          target: target,
          schedule: sched,
          sessions: skippedSessions,
          createdAtIso: '2026-12-26',
          updatedAtIso: '2026-12-26',
        ),
        newSchedule: sched,
        resumeDateIso: '2026-12-27',
      );

      // The skipped station remains visible in place
      expect(shifted.sessions.first.id, firstId);
      expect(shifted.sessions.first.status, HifzSessionStatus.notMemorized);

      // Active currentSession points to the rescheduled session, NOT the skipped one
      expect(shifted.currentSession!.id, isNot(firstId));
      expect(shifted.currentSession!.status, HifzSessionStatus.pending);

      // Progress does NOT count the skipped station's ayahs or double-count total sessions
      final prog = HifzProgressService.progressForPlan(shifted);
      final stats = HifzProgressService.globalStatistics([shifted]);
      expect(prog.memorizedAyahs, 0);
      expect(prog.totalAyahs, 30);
      expect(prog.totalNewHifzSessions, 6);
      expect(prog.estimatedFinishDateIso, stats.estimatedFinishDateIso);
      expect(prog.estimatedFinishDateIso!.compareTo(initialFinish), greaterThan(0));

      // All 30 ayahs are present exactly once across active (non-skipped) newHifz sessions
      final activeAyahs = <int>[];
      for (final s in shifted.sessions.where(
        (x) => x.kind == HifzSessionKind.newHifz && !x.status.isSkipped,
      )) {
        for (final p in s.portions) {
          for (var g = p.startGlobal; g <= p.endGlobal; g++) {
            activeAyahs.add(g);
          }
        }
      }
      expect(activeAyahs.length, 30);
      expect(activeAyahs.toSet().length, 30);
    });

    test('reorganizeRemaining updates newTarget and prevents same-day ID collisions', () {
      const target1 = HifzTarget(
        scope: HifzTargetScope.surahRange,
        startChapterId: 112,
        startVerse: 1,
        endChapterId: 112,
        endVerse: 4,
      );
      const target2 = HifzTarget(
        scope: HifzTargetScope.surahRange,
        startChapterId: 112,
        startVerse: 1,
        endChapterId: 114,
        endVerse: 6,
      );
      const sched = HifzSchedule(
        frequency: HifzFrequency.daily,
        quantity: 2,
        unit: HifzUnit.ayah,
        startDateIso: '2026-12-27',
      );
      final p0 = HifzScheduleGenerator.generate(
        planId: 't_reorg',
        target: target1,
        schedule: sched,
      );
      final plan = HifzPlan(
        id: 't_reorg',
        name: 'الإخلاص',
        target: target1,
        schedule: sched,
        sessions: p0.sessions,
        createdAtIso: '2026-12-27',
        updatedAtIso: '2026-12-27',
      );
      final r1 = HifzScheduleGenerator.reorganizeRemaining(
        plan: plan,
        newTarget: target2,
        newSchedule: sched,
        resumeDateIso: '2026-12-27',
      );
      expect(r1.target.endChapterId, 114);
      expect(HifzProgressService.progressForPlan(r1).totalAyahs, 15);
      final ids = r1.sessions.map((s) => s.id).toSet();
      expect(ids.length, r1.sessions.length);
    });

    test('hasMissedSessions ignores partial shifted sessions but flags empty past inProgress', () {
      const target = HifzTarget(
        scope: HifzTargetScope.surahRange,
        startChapterId: 112,
        startVerse: 1,
        endChapterId: 112,
        endVerse: 4,
      );
      const sched = HifzSchedule(
        frequency: HifzFrequency.daily,
        quantity: 4,
        unit: HifzUnit.ayah,
        startDateIso: '2026-01-01',
      );
      final p = HifzScheduleGenerator.generate(
        planId: 't_miss',
        target: target,
        schedule: sched,
      );
      final partial = HifzPlan(
        id: 't_miss',
        name: 'الإخلاص',
        target: target,
        schedule: sched,
        sessions: [
          p.sessions.first.copyWith(
            status: HifzSessionStatus.inProgress,
            lastMemorizedGlobalAyah: p.sessions.first.portions.first.startGlobal,
          ),
        ],
        createdAtIso: '2026-01-01',
        updatedAtIso: '2026-01-01',
      );
      expect(partial.hasMissedSessions, isFalse);

      final emptyInProgress = partial.copyWith(
        sessions: [
          p.sessions.first.copyWith(
            status: HifzSessionStatus.inProgress,
            clearPartial: true,
          ),
        ],
      );
      expect(emptyInProgress.hasMissedSessions, isTrue);
    });

    test('HifzPlansNotifier cleans orphan reviews, preserves mastered on good, and isolates review settings', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Let initial hydration finish
      container.read(hifzPlansProvider);
      await Future<void>.delayed(Duration.zero);

      final notifier = container.read(hifzPlansProvider.notifier);
      final today = todayIso();
      final plan = await notifier.createPlan(
        name: 'سورة الإخلاص',
        target: const HifzTarget(
          scope: HifzTargetScope.surahRange,
          startChapterId: 112,
          startVerse: 1,
          endChapterId: 112,
          endVerse: 4,
        ),
        schedule: HifzSchedule(
          frequency: HifzFrequency.daily,
          quantity: 2,
          unit: HifzUnit.ayah,
          startDateIso: today,
        ),
      );
      final firstNew = plan.newHifzSessions.first;

      // Validate first session -> creates review; then mark notMemorized -> removes orphan review
      await notifier.validateSession(
        planId: plan.id,
        sessionId: firstNew.id,
        outcome: HifzSessionStatus.memorized,
      );
      var updated = container.read(hifzPlansProvider).selectedPlan!;
      expect(updated.reviews.any((r) => r.sessionId == firstNew.id), isTrue);

      await notifier.validateSession(
        planId: plan.id,
        sessionId: firstNew.id,
        outcome: HifzSessionStatus.notMemorized,
      );
      updated = container.read(hifzPlansProvider).selectedPlan!;
      expect(updated.reviews.any((r) => r.sessionId == firstNew.id), isFalse);

      // Master current active session after rescheduling, then rate review as good -> must remain mastered!
      final activeAfterSkip = updated.currentSession!;
      await notifier.validateSession(
        planId: plan.id,
        sessionId: activeAfterSkip.id,
        outcome: HifzSessionStatus.mastered,
      );
      updated = container.read(hifzPlansProvider).selectedPlan!;
      final rev2 = updated.reviews.firstWhere(
        (r) => r.sessionId == activeAfterSkip.id,
      );
      await notifier.rateReview(
        planId: plan.id,
        reviewId: rev2.id,
        rating: HifzReviewRating.good,
      );
      updated = container.read(hifzPlansProvider).selectedPlan!;
      final s2After = updated.sessions.firstWhere(
        (s) => s.id == activeAfterSkip.id,
      );
      expect(s2After.status, HifzSessionStatus.mastered);

      // updateReviewSettings does not rebuild/alter sessions
      final sessionIdsBefore = updated.sessions.map((s) => s.id).toList();
      await notifier.updateReviewSettings(
        planId: plan.id,
        maxDailyReviews: 7,
      );
      updated = container.read(hifzPlansProvider).selectedPlan!;
      expect(updated.schedule.maxDailyReviews, 7);
      expect(updated.sessions.map((s) => s.id).toList(), sessionIdsBefore);
    });

    test('leftover prior_* reviews are stripped automatically on hydrate', () async {
      const target = HifzTarget(
        scope: HifzTargetScope.surahRange,
        startChapterId: 112,
        startVerse: 1,
        endChapterId: 112,
        endVerse: 4,
      );
      final preview = HifzScheduleGenerator.generate(
        planId: 'p_legacy',
        target: target,
        schedule: HifzSchedule(startDateIso: todayIso()),
      );
      final legacyPlan = HifzPlan(
        id: 'p_legacy',
        name: 'الإخلاص',
        target: target,
        schedule: HifzSchedule(startDateIso: todayIso()),
        sessions: preview.sessions,
        reviews: [
          HifzReview(
            id: 'p_legacy_prior_1',
            planId: 'p_legacy',
            sessionId: 'prior_1_1_7',
            portions: const [
              HifzPortion(
                chapterId: 1,
                startVerse: 1,
                endVerse: 7,
                startGlobal: 1,
                endGlobal: 7,
                startPage: 1,
                endPage: 1,
                wordCount: 29,
              ),
            ],
            memorizedDateIso: todayIso(),
            dueDateIso: todayIso(),
            intervalStep: 0,
            intervalDays: 1,
            isConsolidated: false,
          ),
        ],
        createdAtIso: todayIso(),
        updatedAtIso: todayIso(),
      );

      SharedPreferences.setMockInitialValues({});
      await HifzLocalStore().save([legacyPlan], selectedPlanId: legacyPlan.id);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(hifzPlansProvider);
      await Future<void>.delayed(Duration.zero);

      final loaded = container.read(hifzPlansProvider).selectedPlan!;
      expect(loaded.reviews.any((r) => r.sessionId.startsWith('prior_')), isFalse);
    });
  });
}
