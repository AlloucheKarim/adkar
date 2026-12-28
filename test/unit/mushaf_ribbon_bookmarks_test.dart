import 'package:adhkars_app/features/quran_bookmarks/presentation/providers/mushaf_ribbon_bookmarks_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('MushafRibbonBookmarksNotifier seeds defaults, places, moves, edits, creates, and persists', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(mushafRibbonBookmarksProvider);
    await Future<void>.delayed(Duration.zero);

    final notifier = container.read(mushafRibbonBookmarksProvider.notifier);
    final initial = container.read(mushafRibbonBookmarksProvider);
    expect(initial.ribbons.length, 3);
    expect(initial.placedRibbons, isEmpty);

    // Place default ribbon on page 42
    await notifier.placeRibbon(
      ribbonId: 'ribbon_daily',
      pageNumber: 42,
      chapterId: 2,
      verseKey: '2:255',
      note: 'آية الكرسي',
    );
    var state = container.read(mushafRibbonBookmarksProvider);
    expect(state.ribbonsForPage(42).length, 1);
    expect(state.ribbonsForPage(42).first.name, 'قراءة يومية');

    // Create custom ribbon on the same page 42
    final custom = await notifier.createRibbon(
      name: 'ورد الفجر',
      colorHex: '#A794BE',
      pageNumber: 42,
      chapterId: 2,
      verseKey: '2:255',
    );
    state = container.read(mushafRibbonBookmarksProvider);
    expect(state.ribbons.length, 4);
    expect(state.ribbonsForPage(42).length, 2);

    // Move daily ribbon to page 293 (Al-Kahf)
    await notifier.placeRibbon(
      ribbonId: 'ribbon_daily',
      pageNumber: 293,
      chapterId: 18,
      verseKey: '18:1',
    );
    state = container.read(mushafRibbonBookmarksProvider);
    expect(state.ribbonsForPage(42).length, 1);
    expect(state.ribbonsForPage(293).length, 1);

    // Unplace custom ribbon
    await notifier.unplaceRibbon(custom.id);
    expect(
      container.read(mushafRibbonBookmarksProvider).ribbonsForPage(42),
      isEmpty,
    );

    // Reload from SharedPreferences in a new container
    final container2 = ProviderContainer();
    addTearDown(container2.dispose);
    container2.read(mushafRibbonBookmarksProvider);
    await Future<void>.delayed(Duration.zero);
    final reloaded = container2.read(mushafRibbonBookmarksProvider);
    expect(reloaded.ribbons.length, 4);
    expect(reloaded.ribbonsForPage(293).first.verseKey, '18:1');
    expect(reloaded.ribbonsForPage(293).first.colorHex, '#D5A0AE');

    // Delete custom ribbon
    await container2
        .read(mushafRibbonBookmarksProvider.notifier)
        .deleteRibbon(custom.id);
    expect(container2.read(mushafRibbonBookmarksProvider).ribbons.length, 3);
  });
}
