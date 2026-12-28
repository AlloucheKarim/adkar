import 'package:adhkars_app/core/storage/quran_preferences_store.dart';
import 'package:adhkars_app/features/quran/data/medina_pages.dart';
import 'package:adhkars_app/features/quran/data/services/qcf_page_service.dart';
import 'package:adhkars_app/features/quran_audio/services/quran_audio_service.dart';
import 'package:adhkars_app/features/quran_radio/services/quran_radio_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MedinaPages canonical 604-page map', () {
    test('has 604 entries and exact canonical landmarks', () {
      expect(MedinaPages.starts.length, 604);
      expect(MedinaPages.startOf(1), (chapterId: 1, verse: 1));
      expect(MedinaPages.startOf(2), (chapterId: 2, verse: 1));
      expect(MedinaPages.startOf(293), (chapterId: 17, verse: 105));
      expect(MedinaPages.startOf(562), (chapterId: 67, verse: 1));
      expect(MedinaPages.startOf(604), (chapterId: 112, verse: 1));
    });

    test('clamps out-of-range page numbers safely', () {
      expect(MedinaPages.startOf(0), (chapterId: 1, verse: 1));
      expect(MedinaPages.startOf(999), (chapterId: 112, verse: 1));
    });
  });

  group('QcfPageService Juz ranges', () {
    test('covers pages 1..604 contiguously without gaps', () {
      var expectedStart = 1;
      for (var juz = 1; juz <= 30; juz++) {
        final range = QcfPageService.pageRangeForJuz(juz);
        expect(range.startPage, expectedStart);
        expect(range.endPage, greaterThanOrEqualTo(range.startPage));
        expectedStart = range.endPage + 1;
      }
      expect(expectedStart, 605);
    });
  });

  group('QuranKhatmaPlan', () {
    test('computes progress, remaining pages, and completion', () {
      final plan = QuranKhatmaPlan(
        active: true,
        targetDays: 30,
        pagesPerDay: 21,
        startDateIso: QuranKhatmaPlan.todayIso(),
        currentPage: 302,
      );
      expect(plan.remainingPages, 302);
      expect(plan.progress, closeTo(0.5, 0.001));
      expect(plan.isCompleted, isFalse);
      expect(plan.behindPages, 0);

      final done = plan.copyWith(currentPage: 604);
      expect(done.isCompleted, isTrue);
      expect(done.remainingPages, 0);
      expect(done.progress, 1.0);
    });
  });

  group('QuranKhatmaEntry core & custom khatmas JSON persistence', () {
    test('keeps tilawa and hifz as built-in types', () {
      expect(KhatmaType.values.length, 2);
      expect(KhatmaType.tilawa.titleAr, 'ختمة التلاوة');
      expect(KhatmaType.hifz.titleAr, 'ختمة الحفظ');
    });

    test('round-trips custom named khatma JSON cleanly', () {
      const custom = QuranKhatmaEntry(
        type: KhatmaType.tilawa,
        active: true,
        targetDays: 30,
        pagesPerDay: 21,
        currentPage: 15,
        customId: 'ck_1',
        customTitle: 'ختمة رمضان',
        customDescription: 'تلاوة يومية بتأنٍّ',
      );
      final restored = QuranKhatmaEntry.fromJson(custom.toJson())!;
      expect(restored.isCustom, isTrue);
      expect(restored.customId, 'ck_1');
      expect(restored.displayTitle, 'ختمة رمضان');
      expect(restored.displayDescription, 'تلاوة يومية بتأنٍّ');
      expect(restored.bookmarkPage, 15);
    });

    test('round-trips JSON and resolves bookmarkPage safely', () {
      const fresh = QuranKhatmaEntry(type: KhatmaType.hifz);
      expect(fresh.bookmarkPage, 1);

      const active = QuranKhatmaEntry(
        type: KhatmaType.hifz,
        active: true,
        targetDays: 60,
        pagesPerDay: 11,
        startDateIso: '2026-12-26',
        currentPage: 46,
        goalNote: 'حفظ نصف صفحة يوميًا',
      );
      final restored = QuranKhatmaEntry.fromJson(active.toJson())!;
      expect(restored.type, KhatmaType.hifz);
      expect(restored.active, isTrue);
      expect(restored.currentPage, 46);
      expect(restored.bookmarkPage, 46);
      expect(restored.goalNote, 'حفظ نصف صفحة يوميًا');
      expect(restored.remainingPages, 558);
    });
  });

  group('Sleep timer formatting', () {
    test('formats remaining seconds as mm:ss', () {
      expect(QuranAudioService.formatSleepRemaining(0), '00:00');
      expect(QuranAudioService.formatSleepRemaining(75), '01:15');
      expect(QuranAudioService.formatSleepRemaining(3600), '60:00');
      expect(QuranRadioService.formatSleepRemaining(905), '15:05');
      expect(QuranRadioService.formatSleepRemaining(-10), '00:00');
    });
  });
}
