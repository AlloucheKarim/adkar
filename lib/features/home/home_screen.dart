import 'package:flutter/material.dart';
import '../../core/utils.dart';

import '../../core/design_system.dart';
import '../../core/progress_service.dart';
import '../../shared/scaffold_with_background.dart';
import '../tasbih/tasbih_screen.dart';
import '../feelings/feelings_screen.dart';
import '../../core/transitions.dart';
import 'daily_adhkar_hub_screen.dart';
import '../quran/presentation/screens/quran_home_screen.dart';
import '../../core/intention_service.dart';
import '../../core/theme_service.dart';
import '../../core/prayer_service.dart';
import '../../core/notification_service.dart';
import 'notifications_settings_screen.dart';
import 'widgets/prayer_indicator.dart';
import 'widgets/gratitude_corner.dart';
import 'widgets/share_sheet.dart';
import 'widgets/contact_sheet.dart';
import 'widgets/home_widgets_utils.dart';
import 'widgets/vintage_floral_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _entryController;

  final List<Map<String, String>> inspirations = [
    {
      'text': 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
      'source': 'سُورَةُ الرَّعْدِ • ٢٨',
      'type': 'quran',
    },
    {
      'text': 'فَاذْكُرُونِي أَذْكُرْكُمْ',
      'source': 'سُورَةُ الْبَقَرَةِ • ١٥٢',
      'type': 'quran',
    },
    {
      'text': 'وَالذَّاكِرِينَ اللَّهَ كَثِيرًا وَالذَّاكِرَاتِ',
      'source': 'سُورَةُ الْأَحْزَابِ • ٣٥',
      'type': 'quran',
    },
    {
      'text':
          'مَنْ لَزِمَ الِاسْتِغْفَارَ جَعَلَ اللَّهُ لَهُ مِنْ كُلِّ ضِيقٍ مَخْرَجًا',
      'source': 'حَدِيثٌ شَرِيفٌ',
      'type': 'hadith',
    },
    {
      'text':
          'كَلِمَتَانِ خَفِيفَتَانِ عَلَى اللِّسَانِ ثَقِيلَتَانِ فِي الْمِيزَانِ',
      'source': 'حَدِيثٌ شَرِيفٌ',
      'type': 'hadith',
    },
  ];

  late Map<String, String> dailyInspiration;

  @override
  void initState() {
    super.initState();
    dailyInspiration = inspirations[DateTime.now().day % inspirations.length];

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
    _entryController.forward();

    ProgressService().addListener(_updateUI);
    PrayerService().initialize();
  }

  @override
  void dispose() {
    _entryController.dispose();
    ProgressService().removeListener(_updateUI);
    super.dispose();
  }

  void _updateUI() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ThemeService().checkSystemTime();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'صَبَاح الْخَيْر وَالذّكْر';
    if (hour >= 12 && hour < 17) return 'طَابَ يَوْمُك بِذِكْر اللَّه';
    if (hour >= 17 && hour < 22) return 'مَسَاء السَّكِينَة وَالطُّمَأْنِينَة';
    return 'لَيْلَة هَادِئَة فِي حِفْظ اللَّه';
  }

  Color _getThemeTint() {
    final isNightMode = ThemeService().isNightMode;
    return isNightMode
        ? Colors.transparent
        : const Color(0xFFFFF6EC).withValues(alpha: 0.15);
  }

  /// Animation d'entrée douce et successive (fondu + léger glissement vertical).
  Widget _staggered(int index, Widget child) {
    final start = (index * 0.10).clamp(0.0, 0.55);
    final end = (start + 0.45).clamp(0.0, 1.0);
    final animation = CurvedAnimation(
      parent: _entryController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.06),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  void _openIntentionDialog(BuildContext context, bool isNightMode) {
    final intention = IntentionService().dailyIntention;
    final bgColor = isNightMode
        ? const Color(0xFF2B1A19)
        : const Color(0xFFFFF9F7);
    final primaryColor = isNightMode
        ? const Color(0xFFF6EFE6)
        : const Color(0xFF4D342E);
    final deepGold = isNightMode
        ? const Color(0xFFE6C98A)
        : const Color(0xFF9B7438);
    final goldBorder = isNightMode
        ? const Color(0xFFE6C98A).withValues(alpha: 0.62)
        : const Color(0xFFC9A66B).withValues(alpha: 0.80);
    final innerBorder = isNightMode
        ? const Color(0xFFE6C98A).withValues(alpha: 0.22)
        : const Color(0xFFE6C98A).withValues(alpha: 0.45);
    final roseWash = isNightMode
        ? const Color(0xFF3C2524)
        : const Color(0xFFFDF0F2);

    showDialog(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: goldBorder, width: 1.3),
              boxShadow: [
                BoxShadow(
                  color: isNightMode
                      ? Colors.black.withValues(alpha: 0.42)
                      : const Color(0xFFC09D63).withValues(alpha: 0.22),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(23),
                        border: Border.all(color: innerBorder, width: 0.85),
                      ),
                    ),
                  ),
                  if (!isNightMode)
                    Positioned(
                      top: -10,
                      left: -12,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 0.26,
                          child: Image.asset(
                            'assets/images/day_rose_corner.png',
                            width: 82,
                            height: 66,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Material(
                      color: roseWash,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => Navigator.pop(dialogContext),
                        child: SizedBox(
                          width: 30,
                          height: 30,
                          child: Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: deepGold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: roseWash,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: goldBorder.withValues(alpha: 0.65),
                            ),
                          ),
                          child: Icon(
                            Icons.favorite_border_rounded,
                            size: 21,
                            color: deepGold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'تَذَكَّرِي يَا غَالِيَتِي أَنَّ النِّيَّةَ مَحَلُّهَا الْقَلْبُ'
                              .stripKasraFromShadda(),
                          textAlign: TextAlign.center,
                          style: AppTypography.thuluth(
                            fontSize: 23,
                            color: deepGold,
                          ).copyWith(height: 1.4),
                        ),
                        const SizedBox(height: 4),
                        Opacity(
                          opacity: isNightMode ? 0.72 : 0.85,
                          child: Image.asset(
                            'assets/images/divider.png',
                            width: 130,
                            height: 14,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          intention.description,
                          textAlign: TextAlign.center,
                          style: AppTypography.scheherazade(
                            fontSize: 21,
                            color: primaryColor,
                          ).copyWith(height: 1.85),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: deepGold,
                              foregroundColor: const Color(0xFFFFFCF5),
                              elevation: 0,
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              'اللَّهُمَّ آمِينَ',
                              style: AppTypography.uiBody(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: isNightMode
                                    ? const Color(0xFF2B1A19)
                                    : const Color(0xFFFFFCF5),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prayerService = PrayerService();
    final now = prayerService.currentDate;
    final dayName = _getArabicDayName(now.weekday);
    final gregorianDay = now.day;
    final gregorianMonth = _getArabicGregorianMonth(now.month);
    final gregorianYear = now.year;

    final hijriDate = prayerService.currentHijriDate;
    final hijriMonth = _getArabicHijriMonth(hijriDate.hMonth);

    final gregorianDate =
        '$dayName $gregorianDay $gregorianMonth $gregorianYear';
    final hijriDateStr = '${hijriDate.hDay} $hijriMonth ${hijriDate.hYear} هـ';

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;
        final primaryTextColor = isNightMode
            ? const Color(0xFFF5F5DC)
            : const Color(0xFF5D4037);
        final dateTextColor = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.92)
            : const Color(0xFF8D6E63);

        return ScaffoldWithBackground(
          backgroundColor: _getThemeTint(),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            toolbarHeight: kToolbarHeight,
            centerTitle: true,
            title: null,
            leading: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Center(
                child: ListenableBuilder(
                  listenable: NotificationService(),
                  builder: (context, _) {
                    final hasActive = NotificationService().hasAnyEnabled;
                    return Tooltip(
                      message: 'تَنْبِيهَاتِي اللَّطِيفَةُ',
                      child: Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.push(
                            context,
                            BookPageRoute(
                              page: const NotificationsSettingsScreen(),
                            ),
                          ),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 280),
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isNightMode
                                      ? const Color(0xFF2B1A19)
                                          .withValues(alpha: 0.55)
                                      : const Color(0xFFFFFCF7)
                                          .withValues(alpha: 0.72),
                                  border: Border.all(
                                    color: const Color(0xFFE6C98A)
                                        .withValues(alpha: 0.65),
                                    width: 1.1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFC09D63)
                                          .withValues(alpha: 0.16),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  hasActive
                                      ? Icons.notifications_active_outlined
                                      : Icons.notifications_none_rounded,
                                  color: const Color(0xFFE6C98A),
                                  size: 20,
                                ),
                              ),
                              if (hasActive)
                                Positioned(
                                  top: 3,
                                  right: 3,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFFE6A3B8),
                                      border: Border.all(
                                        color: isNightMode
                                            ? const Color(0xFF2B1A19)
                                            : const Color(0xFFFFFCF7),
                                        width: 1.2,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            actions: [
              // Médaillon doré raffiné autour de l'icône soleil/lune
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Tooltip(
                  message: isNightMode
                      ? 'الْوَضْع النَّهَارِي'
                      : 'الْوَضْع اللَّيْلِي',
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => ThemeService().toggle(),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 280),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isNightMode
                              ? const Color(0xFF2B1A19).withValues(alpha: 0.55)
                              : const Color(0xFFFFFCF7).withValues(alpha: 0.72),
                          border: Border.all(
                            color: const Color(0xFFE6C98A)
                                .withValues(alpha: 0.65),
                            width: 1.1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFC09D63)
                                  .withValues(alpha: 0.16),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Icon(
                          isNightMode
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          color: const Color(0xFFE6C98A),
                          size: 21,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          extendBodyBehindAppBar: true,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // En-tête poétique avec respiration autour du séparateur
                      _staggered(
                        0,
                        Column(
                          children: [
                            Text(
                              _getGreeting()
                                  .preventOrphan()
                                  .stripKasraFromShadda(),
                              textAlign: TextAlign.center,
                              style: AppTypography.thuluth(
                                fontSize: 31,
                              ).copyWith(color: primaryTextColor),
                            ),
                            const SizedBox(height: 10),
                            Image.asset(
                              'assets/images/divider.png',
                              width: 245,
                              height: 30,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 8),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(text: gregorianDate),
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Icon(
                                        Icons.auto_awesome,
                                        size: 13,
                                        color: const Color(0xFFE6C98A)
                                            .withValues(alpha: 0.9),
                                      ),
                                    ),
                                  ),
                                  TextSpan(text: hijriDateStr),
                                ],
                              ),
                              textAlign: TextAlign.center,
                              style: AppTypography.arabic(fontSize: 15.5)
                                  .copyWith(
                                color: dateTextColor.withValues(alpha: 0.85),
                                height: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _staggered(1, PrayerIndicator(isNightMode: isNightMode)),
                      const SizedBox(height: 14),

                      // Carte vedette pleine largeur : أذكاري اليومية (identité Adhkar Elmuslima)
                      _staggered(
                        2,
                        _FeatureSection(
                          title: 'أَذْكَارِي الْيَوْمِيَّة',
                          isNightMode: isNightMode,
                          featured: true,
                          height: 106,
                          roseScale: 0.185,
                          onTap: () => Navigator.push(
                            context,
                            BookPageRoute(
                              page: const DailyAdhkarHubScreen(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Grille 2×2 allégée : 4 coins fleuris uniquement sur l'extérieur du bloc
                      _staggered(
                        3,
                        Row(
                          children: [
                            Expanded(
                              child: _FeatureSection(
                                title: 'الْقُرْآنُ الْكَرِيمُ',
                                isNightMode: isNightMode,
                                height: 104,
                                roseScale: 0.155,
                                fontSize: 22,
                                mirrorHorizontal: true,
                                showTopCorner: true,
                                showBottomCorner: false,
                                onTap: () => Navigator.push(
                                  context,
                                  BookPageRoute(page: const QuranHomeScreen()),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: _FeatureSection(
                                title: 'رُكْن تَجْدِيد النّيَّة',
                                isNightMode: isNightMode,
                                height: 104,
                                roseScale: 0.155,
                                fontSize: 21,
                                mirrorHorizontal: false,
                                showTopCorner: true,
                                showBottomCorner: false,
                                onTap: () =>
                                    _openIntentionDialog(context, isNightMode),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      _staggered(
                        4,
                        Row(
                          children: [
                            Expanded(
                              child: _FeatureSection(
                                title: 'سَبْحَتِي',
                                isNightMode: isNightMode,
                                height: 104,
                                roseScale: 0.155,
                                fontSize: 23,
                                mirrorHorizontal: false,
                                showTopCorner: false,
                                showBottomCorner: true,
                                onTap: () => Navigator.push(
                                  context,
                                  BookPageRoute(page: const TasbihScreen()),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: _FeatureSection(
                                title: 'كَيْفَ حَالُك؟',
                                isNightMode: isNightMode,
                                height: 104,
                                roseScale: 0.155,
                                fontSize: 22,
                                mirrorHorizontal: true,
                                showTopCorner: false,
                                showBottomCorner: true,
                                onTap: () => Navigator.push(
                                  context,
                                  BookPageRoute(page: const FeelingsScreen()),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // ركن الامتنان harmonisé, désormais visible sans trop défiler
                      _staggered(
                        5,
                        GratitudeCorner(isNightMode: isNightMode),
                      ),
                      const SizedBox(height: 14),

                      _InspirationCard(
                        text: dailyInspiration['text']!,
                        source: dailyInspiration['source']!,
                        isQuran: dailyInspiration['type'] == 'quran',
                        isNightMode: isNightMode,
                      ),
                      const SizedBox(height: 12),
                      const _ContactSection(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _getArabicDayName(int weekday) {
    const days = [
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    return days[weekday - 1];
  }

  String _getArabicGregorianMonth(int month) {
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return months[month - 1];
  }

  String _getArabicHijriMonth(int month) {
    const months = [
      'محرم',
      'صفر',
      'ربيع الأول',
      'ربيع الثاني',
      'جمادى الأولى',
      'جمادى الآخرة',
      'رجب',
      'شعبان',
      'رمضان',
      'شوال',
      'ذو القعدة',
      'ذو الحجة',
    ];
    return months[month - 1];
  }
}

class _FeatureSection extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final bool isNightMode;
  final bool featured;
  final bool mirrorHorizontal;
  final bool showTopCorner;
  final bool showBottomCorner;
  final double height;
  final double roseScale;
  final double fontSize;

  const _FeatureSection({
    required this.title,
    required this.onTap,
    this.isNightMode = false,
    this.featured = false,
    this.mirrorHorizontal = false,
    this.showTopCorner = true,
    this.showBottomCorner = true,
    this.height = 106,
    this.roseScale = 0.19,
    this.fontSize = 26,
  });

  @override
  Widget build(BuildContext context) {
    return VintageFloralCard(
      isNightMode: isNightMode,
      height: height,
      featured: featured,
      mirrorHorizontal: mirrorHorizontal,
      showTopCorner: showTopCorner,
      showBottomCorner: showBottomCorner,
      roseScale: roseScale,
      onTap: onTap,
      child: Text(
        title.stripKasraFromShadda(),
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.thuluth(
          fontSize: featured ? 28 : fontSize,
        ).copyWith(
          color: isNightMode
              ? const Color(0xFFF5F5DC)
              : const Color(0xFF5D4037),
          height: 1.35,
        ),
      ),
    );
  }
}

class _InspirationCard extends StatelessWidget {
  final String text;
  final String source;
  final bool isQuran;
  final bool isNightMode;

  const _InspirationCard({
    required this.text,
    required this.source,
    required this.isQuran,
    required this.isNightMode,
  });

  @override
  Widget build(BuildContext context) {
    final displayText = isQuran ? '﴿ $text ﴾' : text;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      child: Column(
        children: [
          Opacity(
            opacity: isNightMode ? 0.65 : 0.78,
            child: Image.asset(
              'assets/images/divider.png',
              width: 120,
              height: 15,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            displayText,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTypography.thuluth(fontSize: 24).copyWith(
              color: isNightMode
                  ? const Color(0xFFF5F5DC)
                  : const Color(0xFF5D4037),
              height: 1.55,
            ),
          ),
          const SizedBox(height: 10),
          if (source.contains('•')) ...[
            Builder(
              builder: (_) {
                final parts = source.split('•').map((e) => e.trim()).toList();
                final refColor = isNightMode
                    ? const Color(0xFFE6C98A).withValues(alpha: 0.85)
                    : const Color(0xFF8D6E63);
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      parts.first,
                      style: AppTypography.arabic(fontSize: 13.5).copyWith(
                        color: refColor,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: refColor.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                    Text(
                      parts.last,
                      style: AppTypography.arabic(fontSize: 13.5).copyWith(
                        color: refColor,
                      ),
                    ),
                  ],
                );
              },
            ),
          ] else
            Text(
              source,
              textAlign: TextAlign.center,
              style: AppTypography.arabic(fontSize: 13.5).copyWith(
                color: isNightMode
                    ? const Color(0xFFE6C98A).withValues(alpha: 0.85)
                    : const Color(0xFF8D6E63),
              ),
            ),
        ],
      ),
    );
  }
}

class _ContactSection extends StatelessWidget {
  const _ContactSection();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ContactIconButton(
          icon: Icons.email_outlined,
          label: 'تواصلي معنا',
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              builder: (context) => const ContactSheet(),
            );
          },
        ),
        const SizedBox(width: 32),
        ContactIconButton(
          icon: Icons.share_outlined,
          label: 'مشاركة التطبيق',
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              builder: (context) => const ShareSheet(),
            );
          },
        ),
      ],
    );
  }
}
