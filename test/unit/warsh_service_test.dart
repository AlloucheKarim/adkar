import 'dart:io';

import 'package:adhkars_app/core/storage/quran_preferences_store.dart';
import 'package:adhkars_app/features/quran/data/services/warsh_page_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WarshPageService full 604-page pack integrity', () {
    setUpAll(() async {
      final zipBytes =
          File('assets/data/quran/warsh_v30_604.zip').readAsBytesSync();
      await WarshPageService.instance
          .ensureInitialized(overrideZipBytes: zipBytes);
    });

    test('loads all 604 pages, 114 surahs, and exactly 6,214 ayats', () async {
      expect(WarshPageService.instance.isInitialized, isTrue);
      expect(WarshPageService.instance.ayahCountForSurah(1), 7);
      expect(WarshPageService.instance.ayahCountForSurah(2), 285);
      expect(WarshPageService.instance.ayahCountForSurah(114), 6);

      final lastHeaders = WarshPageService.instance
          .surahsStartingOnPage(604)
          .map((s) => s.surah)
          .toList();
      expect(lastHeaders, [112, 113, 114]);

      final totalVerses = <String>{};
      for (var p = 1; p <= WarshPageService.totalPages; p++) {
        final page = await WarshPageService.instance.loadPage(p);
        expect(page.pageNumber, p);
        expect(page.lines, isNotEmpty);
        totalVerses.addAll(page.verseKeys);

        for (final line in page.lines) {
          for (final w in line.words) {
            expect(w.text, isNotEmpty, reason: 'Empty word on page $p');
            if (w.charType != 'end' && w.tajweed.isNotEmpty) {
              final segs = WarshPageService.segmentWord(
                word: w,
                isDarkPage: false,
              );
              final reconstructed =
                  segs.map((s) => s.text.replaceAll('\u200D', '')).join();
              expect(
                reconstructed,
                w.text,
                reason: 'Text altered on page $p word ${w.verseKey}',
              );
            }
          }
        }
      }
      expect(totalVerses.length, WarshPageService.totalAyahs);
    });

    test('startOfPage, pageForVerse, and toQuranVerses stay consistent', () async {
      expect(WarshPageService.instance.pageForVerse('1:1'), 1);
      expect(WarshPageService.instance.pageForVerse('2:1'), 2);
      expect(WarshPageService.instance.pageForVerse('2:5'), 3);
      expect(WarshPageService.instance.pageForVerse('114:6'), 604);

      expect(WarshPageService.instance.startOfPage(1), (chapterId: 1, verse: 1));
      expect(WarshPageService.instance.startOfPage(2), (chapterId: 2, verse: 1));
      expect(WarshPageService.instance.startOfPage(3), (chapterId: 2, verse: 5));

      final baqara = await WarshPageService.instance.loadChapterVerses(2);
      expect(baqara.length, 285);
      expect(baqara.first.verseKey, '2:1');
      expect(baqara.last.verseKey, '2:285');
    });
  });

  test('QuranPreferencesStore persists MushafRiwaya.warsh', () async {
    SharedPreferences.setMockInitialValues({});
    final store = QuranPreferencesStore();
    await store.save(
      const QuranReadingSettings(
        riwaya: MushafRiwaya.warsh,
        showTajweed: true,
      ),
    );
    final loaded = await store.load();
    expect(loaded.riwaya, MushafRiwaya.warsh);
    expect(loaded.isWarsh, isTrue);
    expect(loaded.showTajweed, isTrue);
  });
}
