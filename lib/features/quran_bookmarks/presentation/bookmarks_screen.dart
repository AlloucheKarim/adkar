import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system.dart';
import '../../../core/theme_service.dart';
import '../../../core/transitions.dart';
import '../../../shared/scaffold_with_background.dart';
import '../../hifz/presentation/providers/hifz_providers.dart';
import '../../hifz/presentation/widgets/hifz_floral_widgets.dart';
import '../../quran/data/medina_pages.dart';
import '../../quran/domain/entities/quran_entities.dart';
import '../../quran/presentation/providers/quran_providers.dart';
import '../../quran/presentation/screens/quran_reader_screen.dart';
import '../../quran/presentation/widgets/quran_theme_palette.dart';
import '../../quran/presentation/widgets/quran_vintage_chrome.dart';
import '../domain/mushaf_ribbon_bookmark.dart';
import 'providers/mushaf_ribbon_bookmarks_provider.dart';
import 'widgets/mushaf_ribbons_sheet.dart';

/// شاشة الآيات المفضلة والملاحظات الشخصية (محفوظة محلياً).
class QuranBookmarksScreen extends ConsumerWidget {
  const QuranBookmarksScreen({super.key});

  String _formatVerseLabel(QuranBookmark b) {
    final parts = b.verseKey.split(':');
    final ayahNum = parts.length > 1 ? parts[1] : b.verseKey;
    final chapterName = (b.chapterNameAr ?? '').trim();
    if (chapterName.isEmpty) {
      return 'سورة ${parts.first} • الآية $ayahNum';
    }
    return 'سورة $chapterName • الآية $ayahNum';
  }

  Future<void> _editNote(
    BuildContext context,
    WidgetRef ref,
    QuranBookmark bookmark,
    QuranThemePalette palette,
  ) async {
    final controller = TextEditingController(text: bookmark.note ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22),
        child: QuranDoubleGoldCard(
          palette: palette,
          backgroundColor: palette.sheetBackground,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
          borderRadius: 24,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  QuranGoldMedallion(
                    palette: palette,
                    icon: Icons.edit_note_rounded,
                    size: 38,
                    iconSize: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'ملاحظة شخصية',
                      style: AppTypography.header(
                        fontSize: 20,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  QuranCircleIconButton(
                    palette: palette,
                    icon: Icons.close_rounded,
                    size: 34,
                    tooltip: 'إغلاق',
                    onTap: () => Navigator.pop(context, false),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                maxLines: 4,
                textDirection: TextDirection.rtl,
                style: AppTypography.uiBody(
                  fontSize: 14,
                  color: palette.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'أضيفي تأملكِ أو ملاحظتكِ…',
                  hintStyle: AppTypography.uiBody(
                    fontSize: 13,
                    color: palette.textSecondary,
                  ),
                  filled: true,
                  fillColor: palette.cardBackground,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: palette.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: palette.deepGold, width: 1.3),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(
                      'إلغاء',
                      style: AppTypography.uiBody(
                        fontSize: 13,
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context, true),
                    icon: const Icon(Icons.check_rounded, size: 17),
                    label: Text(
                      'حفظ',
                      style: AppTypography.uiBody(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: palette.deepGold,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (saved == true) {
      await ref.read(quranRepositoryProvider).saveBookmark(
            bookmark.verseKey,
            note: controller.text.trim().isEmpty ? null : controller.text.trim(),
          );
      ref.invalidate(quranBookmarksProvider);
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarksAsync = ref.watch(quranBookmarksProvider);
    final hasFlagged = ref.watch(hifzFlaggedVersesProvider).isNotEmpty;
    final placedRibbons =
        ref.watch(mushafRibbonBookmarksProvider).placedRibbons;

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);

        return ScaffoldWithBackground(
          body: SafeArea(
            child: Column(
              children: [
                QuranVintageHeader(
                  palette: palette,
                  title: 'الْفَوَاصِلُ وَالْمُفَضَّلَةُ',
                ),
                Expanded(
                  child: bookmarksAsync.when(
                    loading: () => Center(
                      child: CircularProgressIndicator(color: palette.deepGold),
                    ),
                    error: (_, _) => QuranEmptyStateCard(
                      palette: palette,
                      icon: Icons.error_outline_rounded,
                      title: 'تعذّر تحميل المفضلة',
                      subtitle: 'حاولي إعادة فتح الصفحة بعد قليل.',
                    ),
                    data: (bookmarks) {
                      if (bookmarks.isEmpty &&
                          !hasFlagged &&
                          placedRibbons.isEmpty) {
                        return QuranEmptyStateCard(
                          palette: palette,
                          icon: Icons.bookmark_border_rounded,
                          title: 'لم تُضف أي فاصلة أو آية بعد',
                          subtitle:
                              'افتحي المصحف واضغطي على أيقونة الفاصل أعلى الصفحة لوضع شريط حريري ملون، أو اضغطي مطوّلاً على أي آية لحفظها.',
                        );
                      }

                      final ribbonSectionCount =
                          placedRibbons.isNotEmpty ? 1 : 0;
                      final flaggedCount = hasFlagged ? 1 : 0;

                      if (bookmarks.isEmpty) {
                        return ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                          children: [
                            if (placedRibbons.isNotEmpty) ...[
                              _PlacedRibbonsSection(
                                ribbons: placedRibbons,
                                palette: palette,
                              ),
                              const SizedBox(height: 14),
                            ],
                            if (hasFlagged) ...[
                              HifzFlaggedVersesCard(palette: palette),
                              const SizedBox(height: 16),
                            ],
                            QuranEmptyStateCard(
                              palette: palette,
                              icon: Icons.bookmark_border_rounded,
                              title: 'لم تُحفظ أي آية في المفضلة بعد',
                              subtitle:
                                  'اضغطي مطوّلاً على أي آية أثناء القراءة لحفظها مع تأملكِ الخاص.',
                            ),
                          ],
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        itemCount:
                            bookmarks.length + ribbonSectionCount + flaggedCount,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          var offset = 0;
                          if (placedRibbons.isNotEmpty) {
                            if (index == 0) {
                              return _PlacedRibbonsSection(
                                ribbons: placedRibbons,
                                palette: palette,
                              );
                            }
                            offset++;
                          }
                          if (hasFlagged) {
                            if (index == offset) {
                              return HifzFlaggedVersesCard(palette: palette);
                            }
                            offset++;
                          }
                          final b = bookmarks[index - offset];
                          return QuranDoubleGoldCard(
                            palette: palette,
                            padding: const EdgeInsets.all(14),
                            onTap: () async {
                              final chapterId =
                                  int.tryParse(b.verseKey.split(':').first) ??
                                      1;
                              final chapter = await ref
                                  .read(quranRepositoryProvider)
                                  .getChapterById(chapterId);
                              if (chapter != null && context.mounted) {
                                Navigator.push(
                                  context,
                                  BookPageRoute(
                                    page: QuranReaderScreen(
                                      chapter: chapter,
                                      initialVerseKey: b.verseKey,
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.roseWash,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: palette.goldBorder
                                              .withValues(alpha: 0.65),
                                        ),
                                      ),
                                      child: Text(
                                        _formatVerseLabel(b),
                                        style: AppTypography.uiBody(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: palette.deepGold,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      tooltip: 'تعديل الملاحظة',
                                      icon: Icon(
                                        Icons.edit_note_rounded,
                                        color: palette.deepGold,
                                        size: 21,
                                      ),
                                      onPressed: () =>
                                          _editNote(context, ref, b, palette),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      tooltip: 'حذف من المفضلة',
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        color: palette.textSecondary,
                                        size: 20,
                                      ),
                                      onPressed: () async {
                                        await ref
                                            .read(quranRepositoryProvider)
                                            .deleteBookmark(b.verseKey);
                                        ref.invalidate(quranBookmarksProvider);
                                      },
                                    ),
                                  ],
                                ),
                                if (b.versePreviewAr != null &&
                                    b.versePreviewAr!.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    b.versePreviewAr!,
                                    textDirection: TextDirection.rtl,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.scheherazade(
                                      fontSize: 21,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                ],
                                if (b.note != null && b.note!.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: palette.softSurface,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: palette.cardBorder
                                            .withValues(alpha: 0.7),
                                      ),
                                    ),
                                    child: Text(
                                      b.note!,
                                      style: AppTypography.uiBody(
                                        fontSize: 13,
                                        color: palette.textSecondary,
                                      ).copyWith(height: 1.45),
                                    ),
                                  ),
                                ],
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
  }
}

class _PlacedRibbonsSection extends ConsumerWidget {
  final List<MushafRibbonBookmark> ribbons;
  final QuranThemePalette palette;

  const _PlacedRibbonsSection({
    required this.ribbons,
    required this.palette,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return QuranDoubleGoldCard(
      palette: palette,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.bookmark_rounded,
                size: 18,
                color: palette.deepGold,
              ),
              const SizedBox(width: 6),
              Text(
                'شرائط الفواصل الحريرية',
                style: AppTypography.uiBody(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...ribbons.map((r) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: r.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () async {
                    final targetPage = r.pageNumber!;
                    final startRef = MedinaPages.startOf(targetPage);
                    final targetVerseKey = r.verseKey ??
                        '${startRef.chapterId}:${startRef.verse}';
                    final chId = r.chapterId ?? startRef.chapterId;
                    final chapter = await ref
                        .read(quranRepositoryProvider)
                        .getChapterById(chId);
                    if (chapter != null && context.mounted) {
                      Navigator.push(
                        context,
                        BookPageRoute(
                          page: QuranReaderScreen(
                            chapter: chapter,
                            initialVerseKey: targetVerseKey,
                          ),
                        ),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: r.color.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Row(
                      children: [
                        ColoredSilkRibbonBadge(
                          color: r.color,
                          width: 16,
                          height: 30,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.name,
                                style: AppTypography.uiBody(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textPrimary,
                                ),
                              ),
                              Text(
                                formatRibbonLocation(r),
                                style: AppTypography.uiBody(
                                  fontSize: 11.5,
                                  color: palette.textSecondary,
                                ),
                              ),
                              if (r.note != null && r.note!.trim().isNotEmpty)
                                Text(
                                  r.note!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.uiBody(
                                    fontSize: 11,
                                    color: palette.deepGold,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'إزالة الشريط',
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: palette.textSecondary,
                          ),
                          onPressed: () => ref
                              .read(mushafRibbonBookmarksProvider.notifier)
                              .unplaceRibbon(r.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
