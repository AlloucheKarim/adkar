import 'package:adhkars_app/core/storage/quran_preferences_store.dart';
import 'package:adhkars_app/features/quran/data/services/warsh_page_service.dart';
import 'package:adhkars_app/features/quran/presentation/widgets/quran_theme_palette.dart';
import 'package:adhkars_app/features/quran/presentation/widgets/warsh_mushaf_page_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await WarshPageService.instance.ensureInitialized();
  });

  test('Data audit across all 604 Warsh pages', () async {
    final issues = <String>[];
    for (var p = 1; p <= 604; p++) {
      final page = await WarshPageService.instance.loadPage(p);
      if (page.lines.isEmpty) {
        issues.add('p.$p: empty lines');
        continue;
      }
      for (var li = 0; li < page.lines.length; li++) {
        final line = page.lines[li];
        if (line.lineType == 'header') {
          final s = line.surahNumber ?? line.chapterId ?? 0;
          if (s < 1 || s > 114) {
            issues.add('p.$p line $li: invalid header surah=$s');
          }
          final name = WarshPageService.surahNameWithTashkil(s);
          if (name.trim().isEmpty) {
            issues.add('p.$p line $li: empty surah name for $s');
          }
        } else if (line.lineType == 'text') {
          if (line.words.isEmpty) {
            issues.add('p.$p line $li: empty text line');
          }
          for (final w in line.words) {
            if (w.text.trim().isEmpty) {
              issues.add('p.$p line $li: blank word ${w.verseKey}#${w.position}');
            }
          }
        } else if (line.lineType != 'bismillah') {
          issues.add('p.$p line $li: unknown lineType=${line.lineType}');
        }
      }
    }
    expect(issues, isEmpty, reason: issues.take(30).join('\n'));
  });

  testWidgets('Render audit: all 604 Warsh pages have zero layout overflows',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    const settings = QuranReadingSettings(
      riwaya: MushafRiwaya.warsh,
      showTajweed: true,
    );
    const palette = QuranThemePalette(false);

    // Preload all 604 pages so build renders synchronously with zero spinner.
    for (var p = 1; p <= 604; p++) {
      await WarshPageService.instance.loadPage(p);
    }

    final badPages = <String>[];
    final currentErrors = <String>[];
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      currentErrors.add(details.exceptionAsString());
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    for (var p = 1; p <= 604; p++) {
      currentErrors.clear();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 620,
              child: WarshMushafPageCard(
                key: ValueKey('audit_warsh_$p'),
                pageNumber: p,
                palette: palette,
                settings: settings,
                selectedVerseKey: null,
                activeAudioVerseKey: null,
                bookmarkedKeys: const {},
                onVerseTap: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      if (currentErrors.isNotEmpty) {
        badPages.add('p.$p: ${currentErrors.join(' | ')}');
      }
    }
    expect(
      badPages,
      isEmpty,
      reason: '${badPages.length} pages failed:\n${badPages.take(25).join('\n')}',
    );
  });
}
