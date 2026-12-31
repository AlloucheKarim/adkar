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

/// شاشة العلامات والملاحظات الشخصية (محفوظة محلياً) مع تصنيف واضح لكل نوع.
class QuranBookmarksScreen extends ConsumerStatefulWidget {
  const QuranBookmarksScreen({super.key});

  @override
  ConsumerState<QuranBookmarksScreen> createState() =>
      _QuranBookmarksScreenState();
}

enum _BookmarksTab { all, bookmarks, notes, review }

class _QuranBookmarksScreenState extends ConsumerState<QuranBookmarksScreen> {
  _BookmarksTab _tab = _BookmarksTab.all;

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
  Widget build(BuildContext context) {
    final bookmarksAsync = ref.watch(quranBookmarksProvider);
    final flaggedSet = ref.watch(hifzFlaggedVersesProvider);
    final hasFlagged = flaggedSet.isNotEmpty;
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
                  title: 'الْعَلَامَاتُ وَالْمُلَاحَظَاتُ',
                ),
                Expanded(
                  child: bookmarksAsync.when(
                    loading: () => Center(
                      child: CircularProgressIndicator(color: palette.deepGold),
                    ),
                    error: (_, _) => QuranEmptyStateCard(
                      palette: palette,
                      icon: Icons.error_outline_rounded,
                      title: 'تعذّر تحميل العلامات',
                      subtitle: 'حاولي إعادة فتح الصفحة بعد قليل.',
                    ),
                    data: (bookmarks) {
                      final notesOnly = bookmarks
                          .where((b) => b.hasNote)
                          .toList(growable: false);
                      final bookmarksOnly = bookmarks
                          .where((b) => !b.hasNote)
                          .toList(growable: false);

                      if (bookmarks.isEmpty &&
                          !hasFlagged &&
                          placedRibbons.isEmpty) {
                        return QuranEmptyStateCard(
                          palette: palette,
                          icon: Icons.bookmark_border_rounded,
                          title: 'لم تُضف أي علامة أو ملاحظة بعد',
                          subtitle:
                              'افتحي المصحف واضغطي على أيقونة الفاصل أعلى الصفحة لوضع شريط حريري، أو اضغطي على أي آية لحفظها أو إضافة ملاحظتكِ.',
                        );
                      }

                      final counts = <_BookmarksTab, int>{
                        _BookmarksTab.all: bookmarks.length +
                            placedRibbons.length +
                            flaggedSet.length,
                        _BookmarksTab.bookmarks:
                            bookmarksOnly.length + placedRibbons.length,
                        _BookmarksTab.notes: notesOnly.length,
                        _BookmarksTab.review: flaggedSet.length,
                      };

                      final children = <Widget>[];

                      Widget sectionLabel(String title, IconData icon) =>
                          Padding(
                            padding: const EdgeInsets.only(
                              top: 4,
                              bottom: 8,
                              right: 4,
                              left: 4,
                            ),
                            child: Row(
                              children: [
                                Icon(icon, size: 15, color: palette.deepGold),
                                const SizedBox(width: 6),
                                Text(
                                  title,
                                  style: AppTypography.uiBody(
                                    fontSize: 12.2,
                                    fontWeight: FontWeight.w700,
                                    color: palette.deepGold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Container(
                                    height: 0.75,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          palette.goldBorder
                                              .withValues(alpha: 0.55),
                                          palette.goldBorder
                                              .withValues(alpha: 0.0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );

                      Widget buildBookmarkCard(QuranBookmark b) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: QuranDoubleGoldCard(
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
                                          fontSize: 12.2,
                                          fontWeight: FontWeight.w600,
                                          color: palette.deepGold,
                                        ),
                                      ),
                                    ),
                                    if (b.hasNote) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: palette.sagePastel,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          'ملاحظة',
                                          style: AppTypography.uiBody(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: palette.sageText,
                                          ),
                                        ),
                                      ),
                                    ],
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
                                      tooltip: 'حذف من العلامات',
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
                                if (b.hasNote) ...[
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
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.edit_note_rounded,
                                          size: 15,
                                          color: palette.deepGold,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            b.note!,
                                            style: AppTypography.uiBody(
                                              fontSize: 13,
                                              color: palette.textSecondary,
                                            ).copyWith(height: 1.45),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }

                      if (_tab == _BookmarksTab.all) {
                        if (placedRibbons.isNotEmpty) {
                          children
                            ..add(
                              _PlacedRibbonsSection(
                                ribbons: placedRibbons,
                                palette: palette,
                              ),
                            )
                            ..add(const SizedBox(height: 12));
                        }
                        if (hasFlagged) {
                          children
                            ..add(
                              sectionLabel(
                                'للمراجعة والتثبيت',
                                Icons.flag_rounded,
                              ),
                            )
                            ..add(HifzFlaggedVersesCard(palette: palette))
                            ..add(const SizedBox(height: 12));
                        }
                        if (notesOnly.isNotEmpty) {
                          children.add(
                            sectionLabel(
                              'ملاحظات وتأمّلات شخصية',
                              Icons.edit_note_rounded,
                            ),
                          );
                          for (final b in notesOnly) {
                            children.add(buildBookmarkCard(b));
                          }
                          children.add(const SizedBox(height: 6));
                        }
                        if (bookmarksOnly.isNotEmpty) {
                          children.add(
                            sectionLabel(
                              'آيات محفوظة',
                              Icons.bookmark_rounded,
                            ),
                          );
                          for (final b in bookmarksOnly) {
                            children.add(buildBookmarkCard(b));
                          }
                        }
                      } else if (_tab == _BookmarksTab.bookmarks) {
                        if (placedRibbons.isNotEmpty) {
                          children
                            ..add(
                              _PlacedRibbonsSection(
                                ribbons: placedRibbons,
                                palette: palette,
                              ),
                            )
                            ..add(const SizedBox(height: 12));
                        }
                        if (bookmarksOnly.isNotEmpty) {
                          for (final b in bookmarksOnly) {
                            children.add(buildBookmarkCard(b));
                          }
                        } else if (placedRibbons.isEmpty) {
                          children.add(
                            QuranEmptyStateCard(
                              palette: palette,
                              icon: Icons.bookmark_border_rounded,
                              title: 'لا توجد علامات محفوظة بعد',
                              subtitle:
                                  'احفظي آية أو ضعي شريط فاصل حريري لتظهر هنا.',
                            ),
                          );
                        }
                      } else if (_tab == _BookmarksTab.notes) {
                        if (notesOnly.isNotEmpty) {
                          for (final b in notesOnly) {
                            children.add(buildBookmarkCard(b));
                          }
                        } else {
                          children.add(
                            QuranEmptyStateCard(
                              palette: palette,
                              icon: Icons.edit_note_rounded,
                              title: 'لا توجد ملاحظات شخصية بعد',
                              subtitle:
                                  'اضغطي على أيقونة القلم بجانب أي آية محفوظة لكتابة تأملكِ.',
                            ),
                          );
                        }
                      } else if (_tab == _BookmarksTab.review) {
                        if (hasFlagged) {
                          children.add(HifzFlaggedVersesCard(palette: palette));
                        } else {
                          children.add(
                            QuranEmptyStateCard(
                              palette: palette,
                              icon: Icons.flag_outlined,
                              title: 'لا توجد آيات للمراجعة حالياً',
                              subtitle:
                                  'في وضع اختبار الحفظ، اضغطي مطوّلاً على أي آية لتعليم موضع الخطأ ومراجعته هنا.',
                            ),
                          );
                        }
                      }

                      return Column(
                        children: [
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                            child: Row(
                              children: [
                                for (final entry in const [
                                  (tab: _BookmarksTab.all, label: 'الكل'),
                                  (
                                    tab: _BookmarksTab.bookmarks,
                                    label: 'العلامات',
                                  ),
                                  (
                                    tab: _BookmarksTab.notes,
                                    label: 'الملاحظات',
                                  ),
                                  (
                                    tab: _BookmarksTab.review,
                                    label: 'للمراجعة',
                                  ),
                                ])
                                  Padding(
                                    padding: const EdgeInsets.only(left: 7),
                                    child: _FilterChipPill(
                                      label: entry.label,
                                      count: counts[entry.tab] ?? 0,
                                      selected: _tab == entry.tab,
                                      palette: palette,
                                      onTap: () =>
                                          setState(() => _tab = entry.tab),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(16, 2, 16, 28),
                              children: children,
                            ),
                          ),
                        ],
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

class _FilterChipPill extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final QuranThemePalette palette;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isNight = palette.isNightMode;
    return Material(
      color: Colors.transparent,
      shape: const StadiumBorder(),
      child: Ink(
        decoration: ShapeDecoration(
          gradient: selected
              ? LinearGradient(
                  colors: isNight
                      ? const [Color(0xFFC2955B), Color(0xFF9A6E3C)]
                      : const [Color(0xFFC99C62), Color(0xFFAE804A)],
                )
              : null,
          color: selected ? null : palette.cardBackground,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected
                  ? Colors.transparent
                  : palette.goldBorder.withValues(alpha: 0.45),
              width: 0.85,
            ),
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: AppTypography.uiBody(
                    fontSize: 11.8,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected
                        ? const Color(0xFFFFFAF3)
                        : palette.textPrimary,
                  ),
                ),
                const SizedBox(width: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5.5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.24)
                        : palette.roseWash,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: AppTypography.phonetic(
                      fontSize: 10.2,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? const Color(0xFFFFFAF3)
                          : palette.deepGold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
