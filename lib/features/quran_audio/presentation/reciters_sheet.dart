import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system.dart';
import '../../../core/theme_service.dart';
import '../../quran/domain/entities/quran_entities.dart';
import '../../quran/presentation/providers/quran_providers.dart';
import '../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../quran/presentation/widgets/quran_vintage_chrome.dart';

/// قائمة اختيار القرّاء للاستماع والتنزيل دون إنترنت (واجهة عربية كاملة RTL).
class QuranRecitersSheet extends ConsumerWidget {
  final QuranChapter chapter;
  final String? startVerseKey;

  const QuranRecitersSheet({
    super.key,
    required this.chapter,
    this.startVerseKey,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recitersAsync = ref.watch(quranChapterRecitersProvider);
    final settings = ref.watch(quranReadingSettingsProvider);
    final audioService = ref.read(quranAudioServiceProvider);

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);

        return DraggableScrollableSheet(
          initialChildSize: 0.62,
          minChildSize: 0.35,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                decoration: BoxDecoration(
                  color: palette.sheetBackground,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border.all(color: palette.goldBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: palette.goldBorder.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        QuranGoldMedallion(
                          palette: palette,
                          icon: Icons.headphones_rounded,
                          size: 40,
                          iconSize: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'استماع • سورة ${chapter.nameArabic}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.header(
                              fontSize: 20,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: palette.roseWash,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: palette.goldBorder.withValues(alpha: 0.6),
                            ),
                          ),
                          child: DropdownButton<double>(
                            value: settings.playbackSpeed,
                            underline: const SizedBox.shrink(),
                            dropdownColor: palette.sheetBackground,
                            style: AppTypography.uiBody(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: palette.deepGold,
                            ),
                            items: const [0.75, 1.0, 1.25, 1.5, 2.0]
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text('${s}x'),
                                  ),
                                )
                                .toList(growable: false),
                            onChanged: (v) {
                              if (v == null) return;
                              ref
                                  .read(quranReadingSettingsProvider.notifier)
                                  .setPlaybackSpeed(v);
                              audioService.setSpeed(v);
                            },
                          ),
                        ),
                        const SizedBox(width: 6),
                        QuranCircleIconButton(
                          palette: palette,
                          icon: Icons.close_rounded,
                          size: 34,
                          tooltip: 'إغلاق',
                          onTap: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: recitersAsync.when(
                        loading: () => Center(
                          child: CircularProgressIndicator(
                            color: palette.deepGold,
                          ),
                        ),
                        error: (_, _) => Center(
                          child: Text(
                            'قائمة القرّاء غير متاحة حالياً.',
                            style: AppTypography.uiBody(
                              fontSize: 13.5,
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                        data: (reciters) {
                          if (reciters.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  'لم تتم مزامنة قائمة القرّاء الرسمية بعد.\nتحققي من الاتصال بخادم القرآن الكريم.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.uiBody(
                                    fontSize: 13.5,
                                    color: palette.textSecondary,
                                  ).copyWith(height: 1.55),
                                ),
                              ),
                            );
                          }
                          return ListView.separated(
                            controller: scrollController,
                            itemCount: reciters.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 9),
                            itemBuilder: (context, index) {
                              final reciter = reciters[index];
                              final selected =
                                  settings.selectedReciterId == reciter.id;
                              return QuranDoubleGoldCard(
                                palette: palette,
                                highlighted: selected,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                onTap: () {
                                  ref
                                      .read(
                                        quranReadingSettingsProvider.notifier,
                                      )
                                      .selectReciter(reciter.id);
                                  audioService.playChapter(
                                    reciter: reciter,
                                    chapterId: chapter.id,
                                    startVerseKey: startVerseKey,
                                  );
                                  Navigator.pop(context);
                                },
                                child: Row(
                                  children: [
                                    QuranGoldMedallion(
                                      palette: palette,
                                      icon: Icons.mic_none_rounded,
                                      size: 38,
                                      iconSize: 18,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        reciter.displayName,
                                        style: AppTypography.uiBody(
                                          fontSize: 14,
                                          fontWeight: selected
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.download_for_offline_outlined,
                                        color: palette.textSecondary,
                                      ),
                                      tooltip: 'تنزيل للاستماع دون إنترنت',
                                      onPressed: () async {
                                        try {
                                          await audioService
                                              .downloadChapterAudio(
                                            reciter: reciter,
                                            chapterId: chapter.id,
                                          );
                                          ref.invalidate(
                                            quranDownloadsProvider,
                                          );
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'تم تنزيل التلاوة للاستماع دون إنترنت.',
                                                ),
                                              ),
                                            );
                                          }
                                        } catch (_) {
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'تعذّر التنزيل. تحققي من اتصال الإنترنت.',
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.play_circle_fill_rounded,
                                        color: palette.deepGold,
                                        size: 30,
                                      ),
                                      tooltip: 'استماع',
                                      onPressed: () {
                                        ref
                                            .read(
                                              quranReadingSettingsProvider
                                                  .notifier,
                                            )
                                            .selectReciter(reciter.id);
                                        audioService.playChapter(
                                          reciter: reciter,
                                          chapterId: chapter.id,
                                          startVerseKey: startVerseKey,
                                        );
                                        Navigator.pop(context);
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
