import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/theme_service.dart';
import '../../../../core/transitions.dart';
import '../../../quran_audio/presentation/downloads_screen.dart';
import '../../../quran_bookmarks/presentation/bookmarks_screen.dart';
import '../../../quran_radio/presentation/quran_radio_screen.dart';
import '../../../quran_search/presentation/quran_search_screen.dart';
import '../../../quran_sync/presentation/sync_status_screen.dart';
import '../../../quran_tafsir/presentation/tafsir_library_screen.dart';
import '../providers/quran_providers.dart';
import '../screens/quran_credits_screen.dart';
import '../screens/quran_editions_screen.dart';
import '../screens/quran_index_screen.dart';
import '../screens/tajweed_legend_screen.dart';
import 'quran_theme_palette.dart';
import 'quran_wird_sheet.dart';

/// قائمة جانبية أنثوية ناعمة مصمّمة خصيصاً لتطبيق أذكار المسلمة
/// (تدرّج وردي-كريمي، حلقة الورد اليومي، وبطاقات منظّمة بدلاً من الشبكة التقليدية).
class QuranMenuDrawer extends ConsumerWidget {
  final int? currentPageNumber;
  final String? currentChapterName;
  final String? currentVerseKey;
  final ValueChanged<({int chapterId, String? verseKey})> onNavigateTarget;
  final VoidCallback onOpenSettings;

  const QuranMenuDrawer({
    super.key,
    this.currentPageNumber,
    this.currentChapterName,
    this.currentVerseKey,
    required this.onNavigateTarget,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wirdAsync = ref.watch(quranTodayWirdProvider);
    final bookmarksAsync = ref.watch(quranBookmarksProvider);
    final settings = ref.watch(quranReadingSettingsProvider);

    final bookmarks = bookmarksAsync.value ?? const [];
    final notesCount = bookmarks.where((b) => b.hasNote).length;
    final wird = wirdAsync.value;

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);

        return Drawer(
          width: (MediaQuery.of(context).size.width * 0.84).clamp(280.0, 360.0),
          backgroundColor: palette.sheetBackground,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.horizontal(left: Radius.circular(32)),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // ترويسة دافئة وأنثوية مع حلقة الورد اليومي
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: palette.heroGradient,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: palette.goldBorder),
                    boxShadow: palette.softShadow,
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'الْقُرْآنُ الْكَرِيمُ',
                                  style: AppTypography.thuluth(
                                    fontSize: 24,
                                    color: palette.textPrimary,
                                  ),
                                ),
                                Text(
                                  settings.showTajweed
                                      ? 'مصحف التجويد الملوّن'
                                      : 'المصحف العثماني الهادئ',
                                  style: AppTypography.uiBody(
                                    fontSize: 12,
                                    color: palette.textSecondary,
                                  ),
                                ),
                                if (currentPageNumber != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    '${currentChapterName ?? ''} • صفحة $currentPageNumber',
                                    style: AppTypography.uiBody(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: palette.deepGold,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(40),
                            onTap: () {
                              Navigator.pop(context);
                              showModalBottomSheet<void>(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => QuranWirdSheet(
                                  currentPage: currentPageNumber,
                                  currentVerseKey: currentVerseKey,
                                ),
                              );
                            },
                            child: SizedBox(
                              width: 64,
                              height: 64,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 62,
                                    height: 62,
                                    child: CircularProgressIndicator(
                                      value: (wird?.progress ?? 0.0)
                                          .clamp(0.0, 1.0),
                                      strokeWidth: 4.5,
                                      backgroundColor: palette.blushRose
                                          .withValues(alpha: 0.45),
                                      valueColor: AlwaysStoppedAnimation(
                                        palette.deepGold,
                                      ),
                                    ),
                                  ),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${wird?.pagesRead ?? 0}/${wird?.goalPages ?? 2}',
                                        style: AppTypography.phonetic(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        'الورد',
                                        style: AppTypography.uiBody(
                                          fontSize: 9,
                                          color: palette.deepGold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // كبسولتا العلامات والملاحظات
                      Row(
                        children: [
                          Expanded(
                            child: _MiniStatPill(
                              palette: palette,
                              icon: Icons.bookmark_rounded,
                              label: 'العلامات',
                              count: bookmarks.length,
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  BookPageRoute(
                                    page: const QuranBookmarksScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MiniStatPill(
                              palette: palette,
                              icon: Icons.edit_note_rounded,
                              label: 'الملاحظات',
                              count: notesCount,
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  BookPageRoute(
                                    page: const QuranBookmarksScreen(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // قائمة مرتّبة بأناقة ضمن قسمين واضحين
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
                    children: [
                      // زر البحث
                      InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            BookPageRoute(page: const QuranSearchScreen()),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: palette.cardBackground,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: palette.cardBorder),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search_rounded,
                                color: palette.deepGold,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'ابحثي عن آية أو كلمة…',
                                style: AppTypography.uiBody(
                                  fontSize: 13,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _DrawerGroupLabel(
                        title: 'التصفح والمطالعة',
                        palette: palette,
                      ),
                      const SizedBox(height: 8),
                      _DrawerGroupCard(
                        palette: palette,
                        children: [
                          _DrawerNavRow(
                            palette: palette,
                            icon: Icons.format_list_bulleted_rounded,
                            title: 'فهرس السور والأجزاء',
                            subtitle: 'السور والأجزاء والصفحات',
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                BookPageRoute(
                                  page: QuranIndexScreen(
                                    initialTabIndex: 0,
                                    onSelectTarget: onNavigateTarget,
                                  ),
                                ),
                              );
                            },
                          ),
                          _DrawerNavRow(
                            palette: palette,
                            icon: Icons.near_me_rounded,
                            title: 'انتقال سريع',
                            subtitle: 'اختاري رقم الصفحة مباشرة',
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                BookPageRoute(
                                  page: QuranIndexScreen(
                                    initialTabIndex: 3,
                                    onSelectTarget: onNavigateTarget,
                                  ),
                                ),
                              );
                            },
                          ),
                          _DrawerNavRow(
                            palette: palette,
                            icon: Icons.auto_stories_rounded,
                            title: 'المصاحف',
                            subtitle: 'التجويد أو العثماني الكلاسيكي',
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                BookPageRoute(
                                  page: const QuranEditionsScreen(),
                                ),
                              );
                            },
                          ),
                          _DrawerNavRow(
                            palette: palette,
                            icon: Icons.palette_outlined,
                            title: 'منهج التجويد ودليل الألوان',
                            subtitle: 'معاني ألوان القراءة',
                            showDivider: false,
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                BookPageRoute(
                                  page: const TajweedLegendScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _DrawerGroupLabel(
                        title: 'التعلم والاستماع',
                        palette: palette,
                      ),
                      const SizedBox(height: 8),
                      _DrawerGroupCard(
                        palette: palette,
                        children: [
                          _DrawerNavRow(
                            palette: palette,
                            icon: Icons.library_books_rounded,
                            title: 'مكتبة التفاسير',
                            subtitle: 'الإنجليزية • الفرنسية • الروسية • العربية',
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                BookPageRoute(
                                  page: const TafsirLibraryScreen(),
                                ),
                              );
                            },
                          ),
                          _DrawerNavRow(
                            palette: palette,
                            icon: Icons.radio_rounded,
                            title: 'إذاعات القرآن الكريم',
                            subtitle: 'بث مباشر متواصل',
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                BookPageRoute(
                                  page: const QuranRadioScreen(),
                                ),
                              );
                            },
                          ),
                          _DrawerNavRow(
                            palette: palette,
                            icon: Icons.download_done_rounded,
                            title: 'التنزيلات الصوتية',
                            subtitle: 'الاستماع دون إنترنت',
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                BookPageRoute(
                                  page: const QuranDownloadsScreen(),
                                ),
                              );
                            },
                          ),
                          _DrawerNavRow(
                            palette: palette,
                            icon: Icons.sync_rounded,
                            title: 'المزامنة والتحقق',
                            subtitle: 'تحديث المحتوى المحلي',
                            showDivider: false,
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                BookPageRoute(
                                  page: const QuranSyncStatusScreen(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // شريط سفلي عائم على شكل كبسولات ناعمة
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: palette.cardBackground,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: palette.cardBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            onOpenSettings();
                          },
                          icon: Icon(
                            Icons.tune_rounded,
                            size: 18,
                            color: palette.deepGold,
                          ),
                          label: Text(
                            'إعدادات العرض',
                            style: AppTypography.uiBody(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 22,
                          color: palette.cardBorder,
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              BookPageRoute(
                                page: const QuranCreditsScreen(),
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: palette.deepGold,
                          ),
                          label: Text(
                            'المصادر',
                            style: AppTypography.uiBody(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _MiniStatPill extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;

  const _MiniStatPill({
    required this.palette,
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: palette.cardBackground.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.cardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: palette.deepGold),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: AppTypography.uiBody(
                  fontSize: 12,
                  color: palette.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '$count',
              style: AppTypography.phonetic(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: palette.deepGold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerGroupLabel extends StatelessWidget {
  final String title;
  final QuranThemePalette palette;

  const _DrawerGroupLabel({required this.title, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Text(
        title,
        style: AppTypography.uiBody(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: palette.deepGold,
        ),
      ),
    );
  }
}

class _DrawerGroupCard extends StatelessWidget {
  final QuranThemePalette palette;
  final List<Widget> children;

  const _DrawerGroupCard({required this.palette, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: palette.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.cardBorder),
      ),
      child: Column(children: children),
    );
  }
}

class _DrawerNavRow extends StatelessWidget {
  final QuranThemePalette palette;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool showDivider;
  final VoidCallback onTap;

  const _DrawerNavRow({
    required this.palette,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.showDivider = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: palette.roseWash,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 19, color: palette.deepGold),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.uiBody(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: AppTypography.uiBody(
                          fontSize: 10,
                          color: palette.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 18,
                    color: palette.deepGold,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 60,
            endIndent: 14,
            color: palette.cardBorder.withValues(alpha: 0.6),
          ),
      ],
    );
  }
}
