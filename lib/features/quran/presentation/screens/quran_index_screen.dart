import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/theme_service.dart';
import '../../../../shared/scaffold_with_background.dart';
import '../../data/medina_pages.dart';
import '../../data/services/warsh_page_service.dart';
import '../../domain/entities/quran_entities.dart';
import '../providers/quran_providers.dart';
import '../widgets/quran_theme_palette.dart';

/// Index rapide à 4 onglets séparés (`فهرس القرآن الكريم`) :
/// Sourates (114 avec numéro de page) / Juz (30) / Hizb (60) / Saut rapide page `1..604`.
class QuranIndexScreen extends ConsumerStatefulWidget {
  final ValueChanged<({int chapterId, String? verseKey})> onSelectTarget;
  final int initialTabIndex;

  const QuranIndexScreen({
    super.key,
    required this.onSelectTarget,
    this.initialTabIndex = 0,
  });

  @override
  ConsumerState<QuranIndexScreen> createState() => _QuranIndexScreenState();
}

class _QuranIndexScreenState extends ConsumerState<QuranIndexScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _pageJumpController = TextEditingController();

  // Correspondance canonique début de chaque Juz (sourate, verset, page Médine)
  static const List<({int juz, int chapterId, int verse, int page})> _juzStarts = [
    (juz: 1, chapterId: 1, verse: 1, page: 1),
    (juz: 2, chapterId: 2, verse: 142, page: 22),
    (juz: 3, chapterId: 2, verse: 253, page: 42),
    (juz: 4, chapterId: 3, verse: 93, page: 62),
    (juz: 5, chapterId: 4, verse: 24, page: 82),
    (juz: 6, chapterId: 4, verse: 148, page: 102),
    (juz: 7, chapterId: 5, verse: 82, page: 121),
    (juz: 8, chapterId: 6, verse: 111, page: 142),
    (juz: 9, chapterId: 7, verse: 88, page: 162),
    (juz: 10, chapterId: 8, verse: 41, page: 182),
    (juz: 11, chapterId: 9, verse: 93, page: 201),
    (juz: 12, chapterId: 11, verse: 6, page: 222),
    (juz: 13, chapterId: 12, verse: 53, page: 242),
    (juz: 14, chapterId: 15, verse: 1, page: 262),
    (juz: 15, chapterId: 17, verse: 1, page: 282),
    (juz: 16, chapterId: 18, verse: 75, page: 302),
    (juz: 17, chapterId: 21, verse: 1, page: 322),
    (juz: 18, chapterId: 23, verse: 1, page: 342),
    (juz: 19, chapterId: 25, verse: 21, page: 362),
    (juz: 20, chapterId: 27, verse: 56, page: 382),
    (juz: 21, chapterId: 29, verse: 46, page: 402),
    (juz: 22, chapterId: 33, verse: 31, page: 422),
    (juz: 23, chapterId: 36, verse: 28, page: 442),
    (juz: 24, chapterId: 39, verse: 32, page: 462),
    (juz: 25, chapterId: 41, verse: 47, page: 482),
    (juz: 26, chapterId: 46, verse: 1, page: 502),
    (juz: 27, chapterId: 51, verse: 31, page: 522),
    (juz: 28, chapterId: 58, verse: 1, page: 542),
    (juz: 29, chapterId: 67, verse: 1, page: 562),
    (juz: 30, chapterId: 78, verse: 1, page: 582),
  ];

  // Pages de début canoniques des 114 sourates (Mushaf de Médine, source alquran.cloud/v1/meta)
  static const List<int> _surahStartPages = [
    1, 2, 50, 77, 106, 128, 151, 177, 187, 208,
    221, 235, 249, 255, 262, 267, 282, 293, 305, 312,
    322, 332, 342, 350, 359, 367, 377, 385, 396, 404,
    411, 415, 418, 428, 434, 440, 446, 453, 458, 467,
    477, 483, 489, 496, 499, 502, 507, 511, 515, 518,
    520, 523, 526, 528, 531, 534, 537, 542, 545, 549,
    551, 553, 554, 556, 558, 560, 562, 564, 566, 568,
    570, 572, 574, 575, 577, 578, 580, 582, 583, 585,
    586, 587, 587, 589, 590, 591, 591, 592, 593, 594,
    595, 595, 596, 596, 597, 597, 598, 598, 599, 599,
    600, 600, 601, 601, 601, 602, 602, 602, 603, 603,
    603, 604, 604, 604,
  ];

  // Débuts canoniques des 60 Ahzab (Mushaf de Médine, source alquran.cloud/v1/meta)
  static const List<({int hizb, int juz, int chapterId, int verse, int page})>
      _hizbStarts = [
    (hizb: 1, juz: 1, chapterId: 1, verse: 1, page: 1),
    (hizb: 2, juz: 1, chapterId: 2, verse: 75, page: 11),
    (hizb: 3, juz: 2, chapterId: 2, verse: 142, page: 22),
    (hizb: 4, juz: 2, chapterId: 2, verse: 203, page: 32),
    (hizb: 5, juz: 3, chapterId: 2, verse: 253, page: 42),
    (hizb: 6, juz: 3, chapterId: 3, verse: 15, page: 51),
    (hizb: 7, juz: 4, chapterId: 3, verse: 93, page: 62),
    (hizb: 8, juz: 4, chapterId: 3, verse: 171, page: 72),
    (hizb: 9, juz: 5, chapterId: 4, verse: 24, page: 82),
    (hizb: 10, juz: 5, chapterId: 4, verse: 88, page: 92),
    (hizb: 11, juz: 6, chapterId: 4, verse: 148, page: 102),
    (hizb: 12, juz: 6, chapterId: 5, verse: 27, page: 112),
    (hizb: 13, juz: 7, chapterId: 5, verse: 82, page: 121),
    (hizb: 14, juz: 7, chapterId: 6, verse: 36, page: 132),
    (hizb: 15, juz: 8, chapterId: 6, verse: 111, page: 142),
    (hizb: 16, juz: 8, chapterId: 7, verse: 1, page: 151),
    (hizb: 17, juz: 9, chapterId: 7, verse: 88, page: 162),
    (hizb: 18, juz: 9, chapterId: 7, verse: 171, page: 173),
    (hizb: 19, juz: 10, chapterId: 8, verse: 41, page: 182),
    (hizb: 20, juz: 10, chapterId: 9, verse: 34, page: 192),
    (hizb: 21, juz: 11, chapterId: 9, verse: 93, page: 201),
    (hizb: 22, juz: 11, chapterId: 10, verse: 26, page: 212),
    (hizb: 23, juz: 12, chapterId: 11, verse: 6, page: 222),
    (hizb: 24, juz: 12, chapterId: 11, verse: 84, page: 231),
    (hizb: 25, juz: 13, chapterId: 12, verse: 53, page: 242),
    (hizb: 26, juz: 13, chapterId: 13, verse: 19, page: 252),
    (hizb: 27, juz: 14, chapterId: 15, verse: 1, page: 262),
    (hizb: 28, juz: 14, chapterId: 16, verse: 51, page: 272),
    (hizb: 29, juz: 15, chapterId: 17, verse: 1, page: 282),
    (hizb: 30, juz: 15, chapterId: 17, verse: 99, page: 292),
    (hizb: 31, juz: 16, chapterId: 18, verse: 75, page: 302),
    (hizb: 32, juz: 16, chapterId: 20, verse: 1, page: 312),
    (hizb: 33, juz: 17, chapterId: 21, verse: 1, page: 322),
    (hizb: 34, juz: 17, chapterId: 22, verse: 1, page: 332),
    (hizb: 35, juz: 18, chapterId: 23, verse: 1, page: 342),
    (hizb: 36, juz: 18, chapterId: 24, verse: 21, page: 352),
    (hizb: 37, juz: 19, chapterId: 25, verse: 21, page: 362),
    (hizb: 38, juz: 19, chapterId: 26, verse: 111, page: 371),
    (hizb: 39, juz: 20, chapterId: 27, verse: 56, page: 382),
    (hizb: 40, juz: 20, chapterId: 28, verse: 51, page: 392),
    (hizb: 41, juz: 21, chapterId: 29, verse: 46, page: 402),
    (hizb: 42, juz: 21, chapterId: 31, verse: 22, page: 413),
    (hizb: 43, juz: 22, chapterId: 33, verse: 31, page: 422),
    (hizb: 44, juz: 22, chapterId: 34, verse: 24, page: 431),
    (hizb: 45, juz: 23, chapterId: 36, verse: 28, page: 442),
    (hizb: 46, juz: 23, chapterId: 37, verse: 145, page: 451),
    (hizb: 47, juz: 24, chapterId: 39, verse: 32, page: 462),
    (hizb: 48, juz: 24, chapterId: 40, verse: 41, page: 472),
    (hizb: 49, juz: 25, chapterId: 41, verse: 47, page: 482),
    (hizb: 50, juz: 25, chapterId: 43, verse: 24, page: 491),
    (hizb: 51, juz: 26, chapterId: 46, verse: 1, page: 502),
    (hizb: 52, juz: 26, chapterId: 48, verse: 18, page: 513),
    (hizb: 53, juz: 27, chapterId: 51, verse: 31, page: 522),
    (hizb: 54, juz: 27, chapterId: 55, verse: 1, page: 531),
    (hizb: 55, juz: 28, chapterId: 58, verse: 1, page: 542),
    (hizb: 56, juz: 28, chapterId: 62, verse: 1, page: 553),
    (hizb: 57, juz: 29, chapterId: 67, verse: 1, page: 562),
    (hizb: 58, juz: 29, chapterId: 72, verse: 1, page: 572),
    (hizb: 59, juz: 30, chapterId: 78, verse: 1, page: 582),
    (hizb: 60, juz: 30, chapterId: 87, verse: 1, page: 591),
  ];

  // أسماء السور العربية الواضحة لعرض بداية الأجزاء والأحزاب بصراحة دون رموز
  static const List<String> _surahNamesAr = [
    'الفاتحة', 'البقرة', 'آل عمران', 'النساء', 'المائدة', 'الأنعام',
    'الأعراف', 'الأنفال', 'التوبة', 'يونس', 'هود', 'يوسف',
    'الرعد', 'إبراهيم', 'الحجر', 'النحل', 'الإسراء', 'الكهف',
    'مريم', 'طه', 'الأنبياء', 'الحج', 'المؤمنون', 'النور',
    'الفرقان', 'الشعراء', 'النمل', 'القصص', 'العنكبوت', 'الروم',
    'لقمان', 'السجدة', 'الأحزاب', 'سبأ', 'فاطر', 'يس',
    'الصافات', 'ص', 'الزمر', 'غافر', 'فصلت', 'الشورى',
    'الزخرف', 'الدخان', 'الجاثية', 'الأحقاف', 'محمد', 'الفتح',
    'الحجرات', 'ق', 'الذاريات', 'الطور', 'النجم', 'القمر',
    'الرحمن', 'الواقعة', 'الحديد', 'المجادلة', 'الحشر', 'الممتحنة',
    'الصف', 'الجمعة', 'المنافقون', 'التغابن', 'الطلاق', 'التحريم',
    'الملك', 'القلم', 'الحاقة', 'المعارج', 'نوح', 'الجن',
    'المزمل', 'المدثر', 'القيامة', 'الإنسان', 'المرسلات', 'النبأ',
    'النازعات', 'عبس', 'التكوير', 'الانفطار', 'المطففين', 'الانشقاق',
    'البروج', 'الطارق', 'الأعلى', 'الغاشية', 'الفجر', 'البلد',
    'الشمس', 'الليل', 'الضحى', 'الشرح', 'التين', 'العلق',
    'القدر', 'البينة', 'الزلزلة', 'العاديات', 'القارعة', 'التكاثر',
    'العصر', 'الهمزة', 'الفيل', 'قريش', 'الماعون', 'الكوثر',
    'الكافرون', 'النصر', 'المسد', 'الإخلاص', 'الفلق', 'الناس',
  ];

  String _surahName(int chapterId) {
    if (chapterId >= 1 && chapterId <= _surahNamesAr.length) {
      return _surahNamesAr[chapterId - 1];
    }
    return 'سورة $chapterId';
  }

  int? _startPageForChapter(int chapterId) {
    final isWarsh = ref.read(quranReadingSettingsProvider).isWarsh;
    if (isWarsh && WarshPageService.instance.isInitialized) {
      return WarshPageService.instance.startPageForSurah(chapterId);
    }
    if (chapterId < 1 || chapterId > _surahStartPages.length) return null;
    return _surahStartPages[chapterId - 1];
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 3),
    );
    Future.microtask(() async {
      if (ref.read(quranReadingSettingsProvider).isWarsh) {
        await WarshPageService.instance.ensureInitialized();
        if (mounted) setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageJumpController.dispose();
    super.dispose();
  }

  void _selectAndClose(int chapterId, String? verseKey) {
    Navigator.pop(context);
    widget.onSelectTarget((chapterId: chapterId, verseKey: verseKey));
  }

  void _jumpToPageNumber() {
    final page = int.tryParse(_pageJumpController.text.trim());
    if (page == null || page < 1 || page > MedinaPages.totalPages) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخلي رقم صفحة بين 1 و 604')),
      );
      return;
    }
    final isWarsh = ref.read(quranReadingSettingsProvider).isWarsh;
    if (isWarsh && WarshPageService.instance.isInitialized) {
      final wTarget = WarshPageService.instance.startOfPage(page);
      _selectAndClose(wTarget.chapterId, '${wTarget.chapterId}:${wTarget.verse}');
      return;
    }
    final target = MedinaPages.startOf(page);
    _selectAndClose(target.chapterId, '${target.chapterId}:${target.verse}');
  }

  String _versesCountLabel(int count) {
    if (count >= 3 && count <= 10) return '$count آيات';
    return '$count آية';
  }

  @override
  Widget build(BuildContext context) {
    final chaptersAsync = ref.watch(quranChaptersProvider);
    final isWarsh = ref.watch(
      quranReadingSettingsProvider.select((s) => s.isWarsh),
    );

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);

        return ScaffoldWithBackground(
          body: SafeArea(
            child: Column(
              children: [
                // رأس الصفحة المتناسق مع هوية أذكار المسلمة
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      Material(
                        color: palette.cardBackground.withValues(alpha: 0.92),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color:
                                    palette.goldBorder.withValues(alpha: 0.72),
                              ),
                              boxShadow: palette.softShadow,
                            ),
                            child: Directionality(
                              textDirection: TextDirection.ltr,
                              child: Icon(
                                Icons.arrow_forward_rounded,
                                size: 19,
                                color: palette.deepGold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'فِهْرِسُ السُّوَرِ وَالْأَجْزَاءِ',
                          textAlign: TextAlign.center,
                          style: AppTypography.thuluth(
                            fontSize: 27,
                            color: palette.textPrimary,
                          ).copyWith(height: 1.25),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 10),
                  child: Opacity(
                    opacity: palette.isNightMode ? 0.72 : 0.82,
                    child: Image.asset(
                      'assets/images/divider.png',
                      width: 150,
                      height: 16,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                // شريط تبويبات ناعم على شكل كبسولة مزدوجة الإطار
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: palette.cardBackground.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: palette.goldBorder.withValues(alpha: 0.6),
                      ),
                      boxShadow: palette.softShadow,
                    ),
                    child: TabBar(
                      controller: _tabController,
                      dividerHeight: 0,
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color: palette.deepGold,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      labelColor: const Color(0xFFFFFCF5),
                      unselectedLabelColor: palette.textSecondary,
                      labelStyle: AppTypography.uiBody(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                      unselectedLabelStyle: AppTypography.uiBody(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                      tabs: const [
                        Tab(
                          height: 36,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('السور'),
                          ),
                        ),
                        Tab(
                          height: 36,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('الأجزاء'),
                          ),
                        ),
                        Tab(
                          height: 36,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('الأحزاب'),
                          ),
                        ),
                        Tab(
                          height: 36,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('صفحة'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // محتوى التبويبات
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // التبويب 1: السور (بالعربية فقط وببطاقات مزدوجة الإطار الذهبي)
                      chaptersAsync.when(
                        loading: () => Center(
                          child: CircularProgressIndicator(
                            color: palette.deepGold,
                          ),
                        ),
                        error: (_, _) => Center(
                          child: Text(
                            'تعذّر تحميل السور',
                            style: AppTypography.uiBody(
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                        data: (chapters) => ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: chapters.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, index) {
                            final QuranChapter c = chapters[index];
                            final isMeccan = c.revelationPlace
                                .toLowerCase()
                                .contains('makk');
                            return _IndexDoubleGoldCard(
                              palette: palette,
                              onTap: () => _selectAndClose(c.id, '${c.id}:1'),
                              child: Row(
                                children: [
                                  _IndexGoldMedallion(
                                    palette: palette,
                                    number: c.id,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          c.nameArabic,
                                          style: AppTypography.arabic(
                                            fontSize: 21,
                                            color: palette.textPrimary,
                                          ).copyWith(height: 1.25),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isMeccan
                                                    ? palette.roseWash
                                                    : palette.sagePastel,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                c.revelationLabelAr,
                                                style: AppTypography.uiBody(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w600,
                                                  color: isMeccan
                                                      ? palette.deepGold
                                                      : palette.sageText,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              _versesCountLabel(
                                                isWarsh &&
                                                        WarshPageService
                                                            .instance
                                                            .isInitialized
                                                    ? WarshPageService.instance
                                                        .ayahCountForSurah(c.id)
                                                    : c.versesCount,
                                              ),
                                              style: AppTypography.uiBody(
                                                fontSize: 12,
                                                color: palette.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (_startPageForChapter(c.id) != null) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.roseWash,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: palette.goldBorder
                                              .withValues(alpha: 0.55),
                                        ),
                                      ),
                                      child: Text(
                                        'ص ${_startPageForChapter(c.id)}',
                                        style: AppTypography.uiBody(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: palette.deepGold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: palette.roseWash
                                          .withValues(alpha: 0.8),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Icon(
                                        Icons.chevron_left_rounded,
                                        color: palette.deepGold,
                                        size: 19,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),

                      // التبويب 2: الأجزاء (30 جزءاً مستقلة)
                      ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: _juzStarts.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          final j = _juzStarts[index];
                          final hizb1 = (j.juz - 1) * 2 + 1;
                          final hizb2 = hizb1 + 1;
                          final displayPage = isWarsh &&
                                  WarshPageService.instance.isInitialized
                              ? WarshPageService.instance
                                  .pageForSurahAndVerse(j.chapterId, j.verse)
                              : j.page;
                          return _IndexDoubleGoldCard(
                            palette: palette,
                            onTap: () => _selectAndClose(
                              j.chapterId,
                              '${j.chapterId}:${j.verse}',
                            ),
                            child: Row(
                              children: [
                                _IndexGoldMedallion(
                                  palette: palette,
                                  number: j.juz,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'الجزء ${j.juz}',
                                        style: AppTypography.uiBody(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        'الحزب $hizb1 – $hizb2 • سورة ${_surahName(j.chapterId)}، الآية ${j.verse}',
                                        style: AppTypography.uiBody(
                                          fontSize: 12,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.roseWash,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: palette.goldBorder
                                          .withValues(alpha: 0.55),
                                    ),
                                  ),
                                  child: Text(
                                    'ص $displayPage',
                                    style: AppTypography.uiBody(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: palette.deepGold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      // التبويب 3: الأحزاب (60 حزباً مستقلة)
                      ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: _hizbStarts.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          final h = _hizbStarts[index];
                          final displayPage = isWarsh &&
                                  WarshPageService.instance.isInitialized
                              ? WarshPageService.instance
                                  .pageForSurahAndVerse(h.chapterId, h.verse)
                              : h.page;
                          return _IndexDoubleGoldCard(
                            palette: palette,
                            onTap: () => _selectAndClose(
                              h.chapterId,
                              '${h.chapterId}:${h.verse}',
                            ),
                            child: Row(
                              children: [
                                _IndexGoldMedallion(
                                  palette: palette,
                                  number: h.hizb,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'الحزب ${h.hizb}',
                                        style: AppTypography.uiBody(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        'الجزء ${h.juz} • سورة ${_surahName(h.chapterId)}، الآية ${h.verse}',
                                        style: AppTypography.uiBody(
                                          fontSize: 12,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.roseWash,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: palette.goldBorder
                                          .withValues(alpha: 0.55),
                                    ),
                                  ),
                                  child: Text(
                                    'ص $displayPage',
                                    style: AppTypography.uiBody(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: palette.deepGold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      // التبويب 4: انتقال سريع إلى صفحة
                      SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        child: _IndexDoubleGoldCard(
                          palette: palette,
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.menu_book_rounded,
                                    color: palette.deepGold,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'انتقال سريع إلى صفحة (1 – 604)',
                                    style: AppTypography.uiBody(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _pageJumpController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: AppTypography.phonetic(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'مثال: 544',
                                  hintStyle: AppTypography.uiBody(
                                    fontSize: 14,
                                    color: palette.textSecondary,
                                  ),
                                  filled: true,
                                  fillColor: palette.softSurface,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: palette.goldBorder
                                          .withValues(alpha: 0.55),
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: palette.goldBorder
                                          .withValues(alpha: 0.45),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(
                                      color: palette.deepGold,
                                      width: 1.4,
                                    ),
                                  ),
                                ),
                                onSubmitted: (_) => _jumpToPageNumber(),
                              ),
                              const SizedBox(height: 14),
                              ElevatedButton.icon(
                                onPressed: _jumpToPageNumber,
                                icon: Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: const Icon(
                                    Icons.arrow_back_rounded,
                                    size: 18,
                                  ),
                                ),
                                label: Text(
                                  'انتقال إلى الصفحة',
                                  style: AppTypography.uiBody(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFFFFCF5),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: palette.deepGold,
                                  foregroundColor: const Color(0xFFFFFCF5),
                                  elevation: 0,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                'اختصارات شائعة',
                                style: AppTypography.uiBody(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final item in const [
                                    (label: 'الفاتحة • ص 1', ch: 1, v: '1:1'),
                                    (label: 'البقرة • ص 2', ch: 2, v: '2:1'),
                                    (label: 'الكهف • ص 293', ch: 18, v: '18:1'),
                                    (label: 'يس • ص 440', ch: 36, v: '36:1'),
                                    (label: 'الملك • ص 562', ch: 67, v: '67:1'),
                                    (
                                      label: 'جزء عمّ • ص 582',
                                      ch: 78,
                                      v: '78:1',
                                    ),
                                  ])
                                    ActionChip(
                                      label: Text(
                                        item.label,
                                        style: AppTypography.uiBody(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                      backgroundColor: palette.roseWash,
                                      side: BorderSide(
                                        color: palette.goldBorder
                                            .withValues(alpha: 0.45),
                                      ),
                                      shape: const StadiumBorder(),
                                      onPressed: () =>
                                          _selectAndClose(item.ch, item.v),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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

class _IndexDoubleGoldCard extends StatelessWidget {
  final QuranThemePalette palette;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const _IndexDoubleGoldCard({
    required this.palette,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
  });

  @override
  Widget build(BuildContext context) {
    final inner = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.cardBackground.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: palette.goldBorder.withValues(alpha: 0.58),
          width: 1.0,
        ),
        boxShadow: palette.isNightMode
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFFC98FA2).withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: palette.goldBorder.withValues(alpha: 0.22),
            width: 0.75,
          ),
        ),
        child: child,
      ),
    );

    if (onTap == null) return inner;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: inner,
      ),
    );
  }
}

class _IndexGoldMedallion extends StatelessWidget {
  final QuranThemePalette palette;
  final int number;

  const _IndexGoldMedallion({
    required this.palette,
    required this.number,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: palette.goldBorder.withValues(alpha: 0.78),
          width: 1.1,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              palette.roseWash,
              palette.accentGold.withValues(alpha: 0.28),
            ],
          ),
          border: Border.all(
            color: palette.goldBorder.withValues(alpha: 0.45),
            width: 0.7,
          ),
        ),
        child: Center(
          child: Text(
            '$number',
            style: AppTypography.phonetic(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: palette.deepGold,
            ),
          ),
        ),
      ),
    );
  }
}
