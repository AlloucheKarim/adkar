import 'dart:io';

import 'package:adhkars_app/core/theme_service.dart';
import 'package:adhkars_app/features/hifz/data/hifz_heart_drift_datasource.dart';
import 'package:adhkars_app/features/hifz/data/hifz_heart_layout_loader.dart';
import 'package:adhkars_app/features/hifz/data/quran_hafs_metadata.dart';
import 'package:adhkars_app/features/hifz/domain/hifz_heart_models.dart';
import 'package:adhkars_app/features/hifz/presentation/providers/hifz_heart_providers.dart';
import 'package:adhkars_app/features/hifz/presentation/screens/hifz_heart_tab.dart';
import 'package:adhkars_app/features/hifz/presentation/screens/hifz_home_screen.dart';
import 'package:adhkars_app/features/hifz/presentation/widgets/hifz_heart_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late String rawJson;
  late String rawSvg;
  late HeartLayoutData layout;

  setUpAll(() {
    ThemeService();
    rawJson = File('assets/data/quran/hifz_heart_layout.json')
        .readAsStringSync();
    rawSvg = File('assets/images/quran/hifz_heart.svg').readAsStringSync();
    layout = HifzHeartLayoutLoader.parseJson(rawJson);
  });

  group('Anatomical heart SVG & geometry integrity', () {
    test('SVG contains exactly 114 unique surah paths (surah_001..surah_114)', () {
      for (var i = 1; i <= 114; i++) {
        final id = 'surah_${i.toString().padLeft(3, '0')}';
        final matches = RegExp('id="$id"').allMatches(rawSvg).length;
        expect(matches, 1, reason: 'Expected exactly 1 SVG path for $id');
      }
      final allIds = RegExp(r'id="surah_\d{3}"').allMatches(rawSvg).length;
      expect(allIds, 114);
    });

    test('Layout has 114 unique surahs matching official Hafs names', () {
      expect(layout.surahs.length, 114);
      final nums = layout.surahs.map((s) => s.surahNumber).toList();
      expect(nums, List.generate(114, (i) => i + 1));

      expect(layout.byNumber(1)!.meta.nameAr, 'الفاتحة');
      expect(layout.byNumber(2)!.meta.nameAr, 'البقرة');
      expect(layout.byNumber(3)!.meta.nameAr, 'آل عمران');
      expect(layout.byNumber(67)!.meta.nameAr, 'الملك');
      expect(layout.byNumber(112)!.meta.nameAr, 'الإخلاص');
      expect(layout.byNumber(113)!.meta.nameAr, 'الفلق');
      expect(layout.byNumber(114)!.meta.nameAr, 'الناس');
      for (var i = 0; i < 114; i++) {
        expect(
          layout.surahs[i].meta.nameAr,
          QuranHafsMetadata.surahs[i].nameAr,
        );
      }
    });

    test('Every surah label point lies inside its path and is hit-testable', () {
      const widgetSize = Size(400, 460);
      final scale = widgetSize.width / layout.viewBoxWidth;
      for (final s in layout.surahs) {
        expect(
          s.path.contains(Offset(s.labelX, s.labelY)),
          isTrue,
          reason: 'Label point for surah ${s.surahNumber} must be inside path',
        );
        final hit = HifzHeartPainter.hitTestSurah(
          localPosition: Offset(s.labelX * scale, s.labelY * scale),
          widgetSize: widgetSize,
          layout: layout,
        );
        expect(
          hit,
          s.surahNumber,
          reason: 'Hit test at label center must resolve to surah ${s.surahNumber}',
        );
      }
    });
  });

  group('HifzHeartState statistics & color modes', () {
    test('Counts, percentages, and color mode switching preserve individual colors', () {
      final now = DateTime(2026, 12, 28);
      final records = <int, HeartSurahRecord>{
        for (var i = 1; i <= 32; i++)
          i: HeartSurahRecord(
            surahNumber: i,
            isMemorized: true,
            colorHex: i.isEven ? '#A8B9A2' : '#D8CCE6',
            memorizedAt: now,
            updatedAt: now,
          ),
      };
      final state = HifzHeartState(
        records: records,
        colorMode: HeartColorMode.unified,
        activeColorHex: '#F2C6D0',
        loaded: true,
      );
      expect(state.memorizedCount, 32);
      expect(state.remainingCount, 82);
      expect(state.memorizedSurahsPercent, 28);
      // Unified mode applies active color
      expect(state.displayColorFor(2), const Color(0xFFF2C6D0));
      expect(state.displayColorFor(3), const Color(0xFFF2C6D0));
      // Unmemorized remains ivory
      expect(state.displayColorFor(50), const Color(0xFFFFFDF8));

      // Switching to multi mode preserves individual saved colors
      final multi = state.copyWith(colorMode: HeartColorMode.multi);
      expect(multi.memorizedCount, 32);
      expect(multi.displayColorFor(2), const Color(0xFFA8B9A2));
      expect(multi.displayColorFor(3), const Color(0xFFD8CCE6));
    });

    test('completeSurahsInJuz returns exact full surahs per Juz', () {
      final juz30 = completeSurahsInJuz(30);
      expect(juz30.length, 37);
      expect(juz30.first, 78);
      expect(juz30.last, 114);

      final juz1 = completeSurahsInJuz(1);
      expect(juz1, [1]);
    });

    test('applyBatchSelection colors, updates, partially uncolors, and clears all', () async {
      final fakeDs = _InMemoryHeartDataSource();
      final container = ProviderContainer(
        overrides: [
          hifzHeartDataSourceProvider.overrideWithValue(fakeDs),
        ],
      );
      addTearDown(container.dispose);

      container.read(hifzHeartProvider);
      await Future<void>.delayed(Duration.zero);
      final notifier = container.read(hifzHeartProvider.notifier);

      // 1. Color 3 surahs
      final r1 = await notifier.applyBatchSelection(
        selectedSurahs: {1, 2, 3},
        colorHex: '#F2C6D0',
      );
      expect(r1.addedCount, 3);
      expect(r1.removedCount, 0);
      expect(container.read(hifzHeartProvider).memorizedCount, 3);

      // 2. Uncolor surah 2 and add surah 4 in one pass
      final r2 = await notifier.applyBatchSelection(
        selectedSurahs: {1, 3, 4},
        colorHex: '#A8B9A2',
      );
      expect(r2.addedCount, 1);
      expect(r2.removedCount, 1);
      final s2 = container.read(hifzHeartProvider);
      expect(s2.memorizedCount, 3);
      expect(s2.isMemorized(2), isFalse);
      expect(s2.isMemorized(4), isTrue);

      // 3. Uncolor ALL surahs
      final r3 = await notifier.applyBatchSelection(
        selectedSurahs: {},
        colorHex: '#F2C6D0',
      );
      expect(r3.addedCount, 0);
      expect(r3.removedCount, 3);
      expect(container.read(hifzHeartProvider).memorizedCount, 0);
    });
  });

  group('Heart UI & independent tab accessibility', () {
    testWidgets('4th tab قلبي is accessible even when user has zero active plans', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.binding.setSurfaceSize(const Size(360, 780));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hifzHeartLayoutProvider.overrideWith((_) async => layout),
            hifzHeartProvider.overrideWith(_FakeHeartNotifier.new),
          ],
          child: const MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: HifzHomeScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('اليوم'), findsOneWidget);
      expect(find.text('الخريطة'), findsOneWidget);
      expect(find.text('تقدّمي'), findsOneWidget);
      expect(find.text('قلبي'), findsOneWidget);

      await tester.tap(find.text('قلبي'));
      await tester.pumpAndSettle();

      expect(find.text('قَلْبِي بِالْقُرْآنِ يَحْيَا'), findsOneWidget);
      expect(find.text('مَا حَفِظْتُ مِنْ كِتَابِ اللَّهِ'), findsOneWidget);
      expect(find.text('نسبة السور المحفوظة'), findsOneWidget);
      expect(find.text('تحديد عدة سور'), findsOneWidget);
      expect(find.text('مشاركة قلبي'), findsOneWidget);
      expect(find.byType(HifzHeartTab), findsOneWidget);
    });
  });
}

class _FakeHeartNotifier extends HifzHeartNotifier {
  @override
  HifzHeartState build() => const HifzHeartState(loaded: true);
}

class _InMemoryHeartDataSource implements HifzHeartDriftDataSource {
  final Map<int, HeartSurahRecord> _store = {};
  HeartColorMode _mode = HeartColorMode.unified;
  String _activeColor = HeartPaletteColor.defaultHex;
  bool _celebrated = false;

  @override
  Future<Map<int, HeartSurahRecord>> loadAllRecords() async => Map.of(_store);

  @override
  Future<
      ({
        HeartColorMode colorMode,
        String activeColorHex,
        bool hasCelebrated114,
      })> loadPreferences() async => (
        colorMode: _mode,
        activeColorHex: _activeColor,
        hasCelebrated114: _celebrated,
      );

  @override
  Future<void> saveActiveColor(String colorHex) async => _activeColor = colorHex;

  @override
  Future<void> saveCelebrated114(bool value) async => _celebrated = value;

  @override
  Future<void> saveColorMode(HeartColorMode mode) async => _mode = mode;

  @override
  Future<void> upsertBatch(List<HeartSurahRecord> records) async {
    for (final r in records) {
      _store[r.surahNumber] = r;
    }
  }

  @override
  Future<void> upsertRecord(HeartSurahRecord record) async {
    _store[record.surahNumber] = record;
  }
}
