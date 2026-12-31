import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/storage/quran_preferences_store.dart';
import '../../../../core/theme_service.dart';
import '../../../../core/transitions.dart';
import '../../../ayah_messages/presentation/screens/ayah_messages_screen.dart';
import '../../../hifz/presentation/screens/hifz_home_screen.dart';
import '../../../quran_audio/presentation/downloads_screen.dart';
import '../../../quran_bookmarks/presentation/bookmarks_screen.dart';
import '../../../quran_radio/presentation/quran_radio_screen.dart';
import '../../../quran_search/presentation/quran_search_screen.dart';
import '../../../quran_tafsir/presentation/tafsir_library_screen.dart';
import '../providers/quran_providers.dart';
import '../screens/quran_credits_screen.dart';
import '../screens/quran_editions_screen.dart';
import '../screens/quran_index_screen.dart';
import '../screens/tajweed_legend_screen.dart';
import 'quran_theme_palette.dart';
import 'quran_wird_sheet.dart';

/// قائمة جانبية أنثوية ناعمة على طراز «دفتر الحرير» متناغمة مع واجهة القرآن الرئيسية.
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
    final wird = wirdAsync.value;
    final read = wird?.pagesRead ?? 0;
    final goal = wird?.goalPages ?? 2;
    final wirdDone = read >= goal && goal > 0;

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNight = ThemeService().isNightMode;
        final palette = QuranThemePalette(isNight);
        final goldInk =
            isNight ? const Color(0xFFDAB47B) : const Color(0xFFB98B52);

        return Drawer(
          width: (MediaQuery.of(context).size.width * 0.84).clamp(284.0, 360.0),
          backgroundColor: palette.sheetBackground,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.horizontal(left: Radius.circular(32)),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // ترويسة «دفتر الحرير»: إطار ذهبي مزدوج وشريط حريري وردي
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  decoration: BoxDecoration(
                    gradient: palette.heroGradient,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: palette.goldBorder
                          .withValues(alpha: isNight ? 0.55 : 0.85),
                      width: 1.1,
                    ),
                    boxShadow: palette.softShadow,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(23),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: IgnorePointer(
                            child: Container(
                              margin: const EdgeInsets.all(3.5),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(19.5),
                                border: Border.all(
                                  color: palette.goldBorder.withValues(
                                    alpha: isNight ? 0.28 : 0.45,
                                  ),
                                  width: 0.85,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          left: 18,
                          child: IgnorePointer(
                            child: CustomPaint(
                              size: const Size(15, 26),
                              painter: _DrawerSilkRibbonPainter(isNight: isNight),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 11, 14, 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // زخرفة ذهبية علوية
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CustomPaint(
                                    size: const Size(10.5, 10.5),
                                    painter: _DrawerGoldRosettePainter(
                                      color: goldInk,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    width: 14,
                                    height: 0.85,
                                    color: goldInk.withValues(alpha: 0.6),
                                  ),
                                  const SizedBox(width: 5),
                                  Transform.rotate(
                                    angle: math.pi / 4,
                                    child: Container(
                                      width: 4.5,
                                      height: 4.5,
                                      color: goldInk,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Container(
                                    width: 14,
                                    height: 0.85,
                                    color: goldInk.withValues(alpha: 0.6),
                                  ),
                                  const SizedBox(width: 6),
                                  CustomPaint(
                                    size: const Size(10.5, 10.5),
                                    painter: _DrawerGoldRosettePainter(
                                      color: goldInk,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 11),
                              Text(
                                'الْقُرْآنُ الْكَرِيمُ',
                                textAlign: TextAlign.center,
                                style: AppTypography.thuluth(
                                  fontSize: 28,
                                  color: palette.textPrimary,
                                ).copyWith(height: 1.48),
                              ),
                              if (currentPageNumber != null)
                                Text(
                                  '${currentChapterName ?? ''} • صفحة $currentPageNumber',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.uiBody(
                                    fontSize: 11.2,
                                    fontWeight: FontWeight.w600,
                                    color: palette.deepGold,
                                  ),
                                ),
                              const SizedBox(height: 8),
                              // مبدّل سريع للرواية: حفص | ورش
                              Container(
                                padding: const EdgeInsets.all(2.5),
                                decoration: BoxDecoration(
                                  color: palette.cardBackground
                                      .withValues(alpha: isNight ? 0.62 : 0.8),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: palette.goldBorder
                                        .withValues(alpha: 0.48),
                                    width: 0.85,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _RiwayaChip(
                                      label: 'حفص',
                                      selected: !settings.isWarsh,
                                      palette: palette,
                                      onTap: () => ref
                                          .read(
                                            quranReadingSettingsProvider
                                                .notifier,
                                          )
                                          .setRiwaya(MushafRiwaya.hafs),
                                    ),
                                    _RiwayaChip(
                                      label: 'ورش',
                                      selected: settings.isWarsh,
                                      palette: palette,
                                      onTap: () => ref
                                          .read(
                                            quranReadingSettingsProvider
                                                .notifier,
                                          )
                                          .setRiwaya(MushafRiwaya.warsh),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 9),
                              // فاصل ذهبي رقيق يتوسطه معين
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: 0.8,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            goldInk.withValues(alpha: 0.0),
                                            goldInk.withValues(alpha: 0.55),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                    ),
                                    child: Transform.rotate(
                                      angle: math.pi / 4,
                                      child: Container(
                                        width: 4.5,
                                        height: 4.5,
                                        color: goldInk,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      height: 0.8,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            goldInk.withValues(alpha: 0.55),
                                            goldInk.withValues(alpha: 0.0),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 9),
                              // كبسولتا الورد اليومي والعلامات والملاحظات (موحدتان)
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  Material(
                                    color: wirdDone
                                        ? palette.sagePastel
                                        : palette.roseWash,
                                    shape: StadiumBorder(
                                      side: BorderSide(
                                        color: wirdDone
                                            ? palette.sageText
                                                .withValues(alpha: 0.2)
                                            : palette.goldBorder
                                                .withValues(alpha: 0.4),
                                        width: 0.85,
                                      ),
                                    ),
                                    child: InkWell(
                                      customBorder: const StadiumBorder(),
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
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 5.5,
                                        ),
                                        child: wirdDone
                                            ? Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    'وِردكِ مكتمل',
                                                    style: AppTypography.uiBody(
                                                      fontSize: 11.2,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: palette.sageText,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Icon(
                                                    Icons.check_rounded,
                                                    size: 13.5,
                                                    color: palette.sageText,
                                                  ),
                                                ],
                                              )
                                            : Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    'الوِرْدُ',
                                                    style: AppTypography.uiBody(
                                                      fontSize: 11.2,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: palette.deepGold,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Directionality(
                                                    textDirection:
                                                        TextDirection.ltr,
                                                    child: Text(
                                                      '$read/$goal',
                                                      style: AppTypography
                                                          .phonetic(
                                                        fontSize: 11.2,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color:
                                                            palette.textPrimary,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ),
                                    ),
                                  ),
                                  Material(
                                    color: palette.cardBackground
                                        .withValues(alpha: 0.88),
                                    shape: StadiumBorder(
                                      side: BorderSide(
                                        color: palette.goldBorder
                                            .withValues(alpha: 0.45),
                                        width: 0.85,
                                      ),
                                    ),
                                    child: InkWell(
                                      customBorder: const StadiumBorder(),
                                      onTap: () {
                                        Navigator.pop(context);
                                        Navigator.push(
                                          context,
                                          BookPageRoute(
                                            page: const QuranBookmarksScreen(),
                                          ),
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 5.5,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.bookmark_rounded,
                                              size: 13.5,
                                              color: palette.deepGold,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'العلامات والملاحظات',
                                              style: AppTypography.uiBody(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: palette.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              '${bookmarks.length}',
                                              style: AppTypography.phonetic(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: palette.deepGold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // محتوى القائمة المرتّب ضمن قسمين واضحين بدون تكرار
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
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
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: palette.cardBackground,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: palette.goldBorder.withValues(alpha: 0.42),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search_rounded,
                                color: palette.deepGold,
                                size: 19,
                              ),
                              const SizedBox(width: 9),
                              Text(
                                'ابحثي عن آية أو كلمة…',
                                style: AppTypography.uiBody(
                                  fontSize: 12.5,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 13),
                      _DrawerGroupLabel(
                        title: 'التصفح والمطالعة',
                        palette: palette,
                      ),
                      const SizedBox(height: 6),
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
                            icon: Icons.auto_stories_rounded,
                            title: 'المصاحف',
                            subtitle: 'حفص عن عاصم أو ورش عن نافع',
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
                            title: 'دليل ألوان التجويد',
                            subtitle: settings.isWarsh
                                ? 'معاني ألوان مصحف ورش'
                                : 'معاني ألوان مصحف حفص',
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
                      const SizedBox(height: 13),
                      _DrawerGroupLabel(
                        title: 'رفيقتكِ والتعلم',
                        palette: palette,
                      ),
                      const SizedBox(height: 6),
                      _DrawerGroupCard(
                        palette: palette,
                        children: [
                          _DrawerNavRow(
                            palette: palette,
                            icon: Icons.menu_book_rounded,
                            title: 'رِحْلَتِي مَعَ الْقُرْآنِ',
                            subtitle: 'خطة حفظ ومراجعة هادئة',
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                BookPageRoute(page: const HifzHomeScreen()),
                              );
                            },
                          ),
                          _DrawerNavRow(
                            palette: palette,
                            icon: Icons.mark_email_read_outlined,
                            title: 'آيَةٌ وَرِسَالَةٌ',
                            subtitle: 'رسالة قرآنية يومية لقلبكِ',
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                BookPageRoute(
                                  page: const AyahMessagesScreen(),
                                ),
                              );
                            },
                          ),
                          _DrawerNavRow(
                            palette: palette,
                            icon: Icons.library_books_rounded,
                            title: 'مكتبة التفاسير',
                            subtitle: 'تفسير ومعانٍ بلغات متعددة',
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
                            showDivider: false,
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
                        ],
                      ),
                    ],
                  ),
                ),
                // شريط سفلي هادئ: المصادر ومبدّل الوضع الليلي/النهاري
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: palette.cardBackground,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: palette.goldBorder.withValues(alpha: 0.45),
                      ),
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          Expanded(
                            child: TextButton.icon(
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
                                size: 17,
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
                          ),
                          VerticalDivider(
                            width: 1,
                            indent: 9,
                            endIndent: 9,
                            color: palette.goldBorder.withValues(alpha: 0.4),
                          ),
                          Expanded(
                            child: TextButton.icon(
                              onPressed: () => ThemeService().toggle(),
                              icon: Icon(
                                isNight
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                                size: 17,
                                color: palette.deepGold,
                              ),
                              label: Text(
                                isNight ? 'الوضع النهاري' : 'الوضع الليلي',
                                style: AppTypography.uiBody(
                                  fontSize: 11.8,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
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

class _RiwayaChip extends StatelessWidget {
  final String label;
  final bool selected;
  final QuranThemePalette palette;
  final VoidCallback onTap;

  const _RiwayaChip({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isNight = palette.isNightMode;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4.5),
          decoration: BoxDecoration(
            gradient: selected
                ? LinearGradient(
                    colors: isNight
                        ? const [Color(0xFFC2955B), Color(0xFF9A6E3C)]
                        : const [Color(0xFFC99C62), Color(0xFFAE804A)],
                  )
                : null,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            label,
            style: AppTypography.uiBody(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: selected
                  ? const Color(0xFFFFFAF3)
                  : palette.textSecondary,
            ),
          ),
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
      padding: const EdgeInsets.only(right: 6, left: 6),
      child: Row(
        children: [
          Container(
            width: 4.5,
            height: 4.5,
            decoration: BoxDecoration(
              color: palette.deepGold,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            title,
            style: AppTypography.uiBody(
              fontSize: 12,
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
                    palette.goldBorder.withValues(alpha: 0.55),
                    palette.goldBorder.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ],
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: palette.goldBorder.withValues(alpha: 0.42),
          width: 0.9,
        ),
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8.5),
            child: Row(
              children: [
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: palette.roseWash,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: palette.goldBorder.withValues(alpha: 0.35),
                      width: 0.8,
                    ),
                  ),
                  child: Icon(icon, size: 18, color: palette.deepGold),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.uiBody(
                          fontSize: 12.8,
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
            indent: 56,
            endIndent: 14,
            color: palette.goldBorder.withValues(alpha: 0.25),
          ),
      ],
    );
  }
}

class _DrawerSilkRibbonPainter extends CustomPainter {
  final bool isNight;

  const _DrawerSilkRibbonPainter({required this.isNight});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width / 2, size.height * 0.78)
      ..lineTo(0, size.height)
      ..close();

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: isNight ? 0.30 : 0.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawPath(path.shift(const Offset(0, 1.5)), shadowPaint);

    final rect = Offset.zero & size;
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isNight
            ? const [Color(0xFFC28296), Color(0xFF915468)]
            : const [Color(0xFFD99BAE), Color(0xFFB57288)],
      ).createShader(rect);
    canvas.drawPath(path, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _DrawerSilkRibbonPainter oldDelegate) =>
      oldDelegate.isNight != isNight;
}

class _DrawerGoldRosettePainter extends CustomPainter {
  final Color color;

  const _DrawerGoldRosettePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final petalR = size.width * 0.19;
    final orbit = size.width * 0.25;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    for (int i = 0; i < 6; i++) {
      final angle = (i * math.pi) / 3;
      final p = Offset(
        center.dx + orbit * math.cos(angle),
        center.dy + orbit * math.sin(angle),
      );
      canvas.drawCircle(p, petalR, stroke);
    }
    canvas.drawCircle(
      center,
      size.width * 0.11,
      Paint()..color = color.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant _DrawerGoldRosettePainter oldDelegate) =>
      oldDelegate.color != color;
}
