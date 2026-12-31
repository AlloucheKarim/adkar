import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme_service.dart';
import '../../../hifz/data/quran_hafs_metadata.dart';
import '../../../quran/domain/entities/quran_entities.dart';
import '../../../quran/presentation/providers/quran_providers.dart';
import '../../../quran/presentation/widgets/quran_reader_bars.dart';
import '../../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../services/quran_audio_service.dart';
import '../recitation_panel_sheet.dart';

/// شريط مشغّل القرآن العائم والمثبّت على كامل التطبيق أثناء التلاوة.
/// يُخفى تلقائيًا داخل `QuranReaderScreen` لأن الشاشة تعرض شريطها الخاص.
class GlobalStickyAudioPlayer extends ConsumerWidget {
  final GlobalKey<NavigatorState> navigatorKey;

  const GlobalStickyAudioPlayer({
    super.key,
    required this.navigatorKey,
  });

  static int _activeReaderCount = 0;
  static final ValueNotifier<bool> readerVisible = ValueNotifier<bool>(false);

  static void enterReader() {
    _activeReaderCount++;
    if (!readerVisible.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_activeReaderCount > 0 && !readerVisible.value) {
          readerVisible.value = true;
        }
      });
    }
  }

  static void exitReader() {
    _activeReaderCount = (_activeReaderCount - 1).clamp(0, 1 << 20);
    if (_activeReaderCount == 0 && readerVisible.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_activeReaderCount == 0 && readerVisible.value) {
          readerVisible.value = false;
        }
      });
    }
  }

  bool _shouldShow(QuranAudioPlaybackState? state) {
    if (state == null) return false;
    return state.verseKey != null ||
        state.isPlaying ||
        state.isLoading ||
        state.isPausingBetweenRepeats ||
        state.errorMessage != null;
  }

  void _openSettings(QuranAudioPlaybackState state) {
    final navContext = navigatorKey.currentContext;
    if (navContext == null) return;
    final chapterId = (state.chapterId ?? 1).clamp(1, 114);
    final meta = QuranHafsMetadata.surahById(chapterId);
    final chapter = QuranChapter(
      id: meta.id,
      nameArabic: meta.nameAr,
      nameSimple: meta.nameAr,
      nameComplex: meta.nameAr,
      revelationPlace: meta.isMeccan ? 'makkah' : 'madinah',
      revelationOrder: meta.id,
      versesCount: meta.versesCount,
      chapterOrder: meta.id,
      bismillahPre: meta.id != 1 && meta.id != 9,
    );
    final startVerse = state.verseKey != null
        ? QuranAudioService.verseNumberFromKey(state.verseKey!)
            .clamp(1, meta.versesCount)
        : 1;
    showModalBottomSheet<void>(
      context: navContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RecitationPanelSheet(
        chapter: chapter,
        initialStartVerse: startVerse,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(quranAudioStateProvider).value;
    if (!_shouldShow(audioState)) {
      return const SizedBox.shrink();
    }

    return ValueListenableBuilder<bool>(
      valueListenable: readerVisible,
      builder: (context, isInReader, _) {
        if (isInReader) return const SizedBox.shrink();
        return ListenableBuilder(
          listenable: ThemeService(),
          builder: (context, _) {
            final palette = QuranThemePalette(ThemeService().isNightMode);
            final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
            if (keyboardOpen) return const SizedBox.shrink();

            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
                child: Material(
                  type: MaterialType.transparency,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: MiniAudioBar(
                      state: audioState!,
                      palette: palette,
                      service: ref.read(quranAudioServiceProvider),
                      onOpenSettings: () => _openSettings(audioState),
                      showTooltips: false,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
