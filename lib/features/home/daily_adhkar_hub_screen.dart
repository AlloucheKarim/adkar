import 'package:flutter/material.dart';
import '../../core/utils.dart';
import '../../core/design_system.dart';
import '../../core/models.dart';
import '../../core/repository.dart';
import '../../core/progress_service.dart';
import '../../shared/scaffold_with_background.dart';
import '../../core/transitions.dart';
import '../dhikr_list/dhikr_list_screen.dart';
import '../../core/theme_service.dart';
import 'dhikr_log_screen.dart';

class DailyAdhkarHubScreen extends StatefulWidget {
  const DailyAdhkarHubScreen({super.key});

  @override
  State<DailyAdhkarHubScreen> createState() => _DailyAdhkarHubScreenState();
}

class _DailyAdhkarHubScreenState extends State<DailyAdhkarHubScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  Widget _staggered(int index, Widget child) {
    final start = (index * 0.08).clamp(0.0, 0.50);
    final end = (start + 0.45).clamp(0.0, 1.0);
    final anim = CurvedAnimation(
      parent: _entryController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.05),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  void _openCategory(
    BuildContext context,
    DhikrCategory category,
    String title,
  ) {
    Navigator.push(
      context,
      BookPageRoute(
        page: DhikrListScreen(category: category, title: title),
      ),
    );
  }

  ({int done, int total}) _categoryProgress(DhikrCategory category) {
    final adhkars = DhikrRepository.getByCategory(category);
    final completed = ProgressService().getCompletedCountForCategory(
      adhkars.map((d) => d.id).toList(),
    );
    return (done: completed, total: adhkars.length);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;
        final primaryColor = isNightMode
            ? const Color(0xFFF5F5DC)
            : const Color(0xFF5D4037);
        final secondaryColor = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.90)
            : const Color(0xFF8D6E63);

        return ScaffoldWithBackground(
          appBar: AppBar(
            title: Text(
              'أَذْكَارِي الْيَوْمِيَّةُ',
              style: AppTypography.thuluth(
                fontSize: 27,
              ).copyWith(color: primaryColor),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: BackButton(color: primaryColor),
          ),
          body: ListenableBuilder(
            listenable: ProgressService(),
            builder: (context, _) {
              final allCategories = [
                DhikrCategory.wakingUp,
                DhikrCategory.morning,
                DhikrCategory.afterPrayer,
                DhikrCategory.leavingHome,
                DhikrCategory.enteringHome,
                DhikrCategory.evening,
                DhikrCategory.sleep,
              ];
              final completedCategories = allCategories.where((cat) {
                final p = _categoryProgress(cat);
                return p.total > 0 && p.done >= p.total;
              }).length;

              return SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 500),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _staggered(
                            0,
                            Column(
                              children: [
                                Image.asset(
                                  'assets/images/divider.png',
                                  width: 220,
                                  height: 28,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'حِصْنٌ يُرَافِقُكِ طَوَالَ يَوْمِكِ'
                                      .preventOrphan(),
                                  style: AppTypography.arabic(fontSize: 15.5)
                                      .copyWith(color: secondaryColor),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          _staggered(
                            1,
                            _StreakHeroCard(
                              isNightMode: isNightMode,
                              streak: ProgressService().getStreak(),
                              completedCategories: completedCategories,
                              totalCategories: allCategories.length,
                              onOpenLog: () => Navigator.push(
                                context,
                                BookPageRoute(page: const DhikrLogScreen()),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 1. الصباح والمساء (بطاقتان بارزتان)
                          _staggered(
                            2,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SectionTitle(
                                  title: 'الْوِرْدُ الرَّئِيسِيُّ',
                                  isNightMode: isNightMode,
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _FeaturedMomentCard(
                                        title: 'أَذْكَار الصَّبَاح',
                                        icon: Icons.wb_sunny_outlined,
                                        tint: const Color(0xFFF3D7A8),
                                        progress: _categoryProgress(
                                          DhikrCategory.morning,
                                        ),
                                        isNightMode: isNightMode,
                                        onTap: () => _openCategory(
                                          context,
                                          DhikrCategory.morning,
                                          'أَذْكَار الصَّبَاح',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _FeaturedMomentCard(
                                        title: 'أَذْكَار الْمَسَاء',
                                        icon: Icons.nights_stay_outlined,
                                        tint: const Color(0xFFE7BFCF),
                                        progress: _categoryProgress(
                                          DhikrCategory.evening,
                                        ),
                                        isNightMode: isNightMode,
                                        onTap: () => _openCategory(
                                          context,
                                          DhikrCategory.evening,
                                          'أَذْكَار الْمَسَاء',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // 2. الاستيقاظ والنوم
                          _staggered(
                            3,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SectionTitle(
                                  title: 'عِنْدَ الِاسْتِيقَاظِ وَالنَّوْمِ',
                                  isNightMode: isNightMode,
                                ),
                                const SizedBox(height: 10),
                                _GroupedCard(
                                  isNightMode: isNightMode,
                                  children: [
                                    _DhikrRowTile(
                                      title: 'أَذْكَار الِاسْتِيقَاظ',
                                      icon: Icons.wb_twilight_rounded,
                                      tint: const Color(0xFFF1D6AE),
                                      progress: _categoryProgress(
                                        DhikrCategory.wakingUp,
                                      ),
                                      isNightMode: isNightMode,
                                      onTap: () => _openCategory(
                                        context,
                                        DhikrCategory.wakingUp,
                                        'أَذْكَار الِاسْتِيقَاظ',
                                      ),
                                    ),
                                    _DhikrRowTile(
                                      title: 'أَذْكَار قَبْلَ النَّوْم',
                                      icon: Icons.bedtime_outlined,
                                      tint: const Color(0xFFD5C4DF),
                                      progress: _categoryProgress(
                                        DhikrCategory.sleep,
                                      ),
                                      isNightMode: isNightMode,
                                      showDivider: false,
                                      onTap: () => _openCategory(
                                        context,
                                        DhikrCategory.sleep,
                                        'أَذْكَار قَبْلَ النَّوْم',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // 3. أذكار اليوم والبيت
                          _staggered(
                            4,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SectionTitle(
                                  title: 'أَذْكَارُ يَوْمِكِ',
                                  isNightMode: isNightMode,
                                ),
                                const SizedBox(height: 10),
                                _GroupedCard(
                                  isNightMode: isNightMode,
                                  children: [
                                    _DhikrRowTile(
                                      title: 'أَذْكَار بَعْدَ الصَّلَاة',
                                      icon: Icons.volunteer_activism_outlined,
                                      tint: const Color(0xFFEFC6D5),
                                      progress: _categoryProgress(
                                        DhikrCategory.afterPrayer,
                                      ),
                                      isNightMode: isNightMode,
                                      onTap: () => _openCategory(
                                        context,
                                        DhikrCategory.afterPrayer,
                                        'أَذْكَار بَعْدَ الصَّلَاة',
                                      ),
                                    ),
                                    _DhikrRowTile(
                                      title: 'أَذْكَار الْخُرُوج مِنَ الْمَنْزِل',
                                      icon: Icons.logout_rounded,
                                      tint: const Color(0xFFCCE0D1),
                                      progress: _categoryProgress(
                                        DhikrCategory.leavingHome,
                                      ),
                                      isNightMode: isNightMode,
                                      onTap: () => _openCategory(
                                        context,
                                        DhikrCategory.leavingHome,
                                        'أَذْكَار الْخُرُوج مِنَ الْمَنْزِل',
                                      ),
                                    ),
                                    _DhikrRowTile(
                                      title: 'أَذْكَار الدُّخُول إِلَى الْمَنْزِل',
                                      icon: Icons.home_outlined,
                                      tint: const Color(0xFFC5DCE6),
                                      progress: _categoryProgress(
                                        DhikrCategory.enteringHome,
                                      ),
                                      isNightMode: isNightMode,
                                      showDivider: false,
                                      onTap: () => _openCategory(
                                        context,
                                        DhikrCategory.enteringHome,
                                        'أَذْكَار الدُّخُول إِلَى الْمَنْزِل',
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
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final bool isNightMode;

  const _SectionTitle({required this.title, required this.isNightMode});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Row(
        children: [
          Icon(
            Icons.auto_awesome,
            size: 13,
            color: const Color(0xFFE6C98A).withValues(alpha: 0.9),
          ),
          const SizedBox(width: 6),
          Text(
            title,
            style: AppTypography.arabic(fontSize: 14).copyWith(
              fontWeight: FontWeight.w700,
              color: isNightMode
                  ? const Color(0xFFE6C98A)
                  : const Color(0xFF9C7644),
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakHeroCard extends StatelessWidget {
  final bool isNightMode;
  final int streak;
  final int completedCategories;
  final int totalCategories;
  final VoidCallback onOpenLog;

  const _StreakHeroCard({
    required this.isNightMode,
    required this.streak,
    required this.completedCategories,
    required this.totalCategories,
    required this.onOpenLog,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = isNightMode
        ? const Color(0xFFF5F5DC)
        : const Color(0xFF5D4037);
    final mutedColor = isNightMode
        ? const Color(0xFFE6C98A).withValues(alpha: 0.85)
        : const Color(0xFF8D6E63);
    final ratio = totalCategories > 0
        ? (completedCategories / totalCategories).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      decoration: BoxDecoration(
        gradient: isNightMode
            ? const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF472C2B), Color(0xFF2E1B1A)],
              )
            : const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFFFBE9EF), Color(0xFFFFFCF7)],
              ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE6C98A).withValues(
            alpha: isNightMode ? 0.50 : 0.72,
          ),
          width: 1.2,
        ),
        boxShadow: isNightMode
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : AppColors.premiumShadow,
      ),
      child: Container(
        margin: const EdgeInsets.all(3),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFE6C98A).withValues(alpha: 0.25),
            width: 0.7,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // حلقة الإنجاز اليومي
                SizedBox(
                  width: 66,
                  height: 66,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 62,
                        height: 62,
                        child: CircularProgressIndicator(
                          value: ratio,
                          strokeWidth: 4.5,
                          backgroundColor: const Color(0xFFEFC6D5)
                              .withValues(alpha: isNightMode ? 0.22 : 0.55),
                          valueColor: const AlwaysStoppedAnimation(
                            Color(0xFFC99D62),
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$completedCategories/$totalCategories',
                            style: AppTypography.phonetic(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                          Text(
                            'اليوم',
                            style: AppTypography.arabic(fontSize: 9.5)
                                .copyWith(color: const Color(0xFFC09D63)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الِاسْتِمْرَارِيَّةُ',
                        style: AppTypography.arabic(fontSize: 16).copyWith(
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$streak يَوْمًا مُتَتَالِيًا',
                        style: AppTypography.arabic(fontSize: 14).copyWith(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFC09D63),
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: onOpenLog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isNightMode
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.white.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFE6C98A).withValues(alpha: 0.7),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.history_rounded,
                          size: 16,
                          color: Color(0xFFC09D63),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'السِّجِلُّ',
                          style: AppTypography.arabic(fontSize: 12.5).copyWith(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFC09D63),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(
              height: 1,
              color: const Color(0xFFE6C98A).withValues(alpha: 0.30),
            ),
            const SizedBox(height: 10),
            Text(
              '« أَحَبُّ الْأَعْمَالِ إِلَى اللَّهِ أَدْوَمُهَا وَإِنْ قَلَّ »'
                  .preventOrphan(),
              textAlign: TextAlign.center,
              style: AppTypography.arabic(fontSize: 13).copyWith(
                color: mutedColor,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedMomentCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color tint;
  final ({int done, int total}) progress;
  final bool isNightMode;
  final VoidCallback onTap;

  const _FeaturedMomentCard({
    required this.title,
    required this.icon,
    required this.tint,
    required this.progress,
    required this.isNightMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ratio =
        progress.total > 0 ? (progress.done / progress.total).clamp(0.0, 1.0) : 0.0;
    final isComplete = progress.total > 0 && progress.done >= progress.total;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        splashColor: const Color(0xFFE6C98A).withValues(alpha: 0.18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isNightMode
                  ? [
                      const Color(0xFF3A2423).withValues(alpha: 0.72),
                      tint.withValues(alpha: 0.16),
                    ]
                  : [
                      const Color(0xFFFFFCF8).withValues(alpha: 0.90),
                      tint.withValues(alpha: 0.30),
                    ],
            ),
            border: Border.all(
              color: const Color(0xFFE6C98A).withValues(
                alpha: isNightMode ? 0.52 : 0.68,
              ),
              width: 1.15,
            ),
            boxShadow: isNightMode
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFFC9A66B).withValues(alpha: 0.12),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
          ),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(
                      value: ratio,
                      strokeWidth: 2.8,
                      backgroundColor:
                          tint.withValues(alpha: isNightMode ? 0.25 : 0.45),
                      valueColor: AlwaysStoppedAnimation(
                        isComplete
                            ? const Color(0xFF6FA37A)
                            : const Color(0xFFC09D63),
                      ),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tint.withValues(alpha: isNightMode ? 0.22 : 0.45),
                    ),
                    child: Icon(
                      isComplete ? Icons.check_rounded : icon,
                      size: 21,
                      color: isNightMode
                          ? const Color(0xFFF5F5DC)
                          : const Color(0xFF5D4037),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title.preventOrphan(),
                textAlign: TextAlign.center,
                style: AppTypography.header(fontSize: 17).copyWith(
                  color: isNightMode
                      ? const Color(0xFFF5F5DC)
                      : const Color(0xFF5D4037),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${progress.done}/${progress.total}',
                style: AppTypography.phonetic(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFC09D63),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupedCard extends StatelessWidget {
  final bool isNightMode;
  final List<Widget> children;

  const _GroupedCard({required this.isNightMode, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isNightMode
            ? const Color(0xFF2B1A19).withValues(alpha: 0.56)
            : const Color(0xFFFFFCF8).withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE6C98A).withValues(
            alpha: isNightMode ? 0.45 : 0.62,
          ),
          width: 1.1,
        ),
        boxShadow: isNightMode
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFFC9A66B).withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Column(children: children),
    );
  }
}

class _DhikrRowTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color tint;
  final ({int done, int total}) progress;
  final bool isNightMode;
  final bool showDivider;
  final VoidCallback onTap;

  const _DhikrRowTile({
    required this.title,
    required this.icon,
    required this.tint,
    required this.progress,
    required this.isNightMode,
    this.showDivider = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ratio =
        progress.total > 0 ? (progress.done / progress.total).clamp(0.0, 1.0) : 0.0;
    final isComplete = progress.total > 0 && progress.done >= progress.total;

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          splashColor: const Color(0xFFE6C98A).withValues(alpha: 0.16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tint.withValues(alpha: isNightMode ? 0.20 : 0.42),
                    border: Border.all(
                      color: const Color(0xFFE6C98A).withValues(alpha: 0.45),
                      width: 0.8,
                    ),
                  ),
                  child: Icon(
                    isComplete ? Icons.check_rounded : icon,
                    size: 20,
                    color: isComplete
                        ? const Color(0xFF6FA37A)
                        : (isNightMode
                            ? const Color(0xFFF5F5DC)
                            : const Color(0xFF5D4037)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title.preventOrphan(),
                        style: AppTypography.header(fontSize: 17).copyWith(
                          color: isNightMode
                              ? const Color(0xFFF5F5DC)
                              : const Color(0xFF5D4037),
                        ),
                      ),
                      if (ratio > 0) ...[
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 3.5,
                            backgroundColor:
                                const Color(0xFFE6C98A).withValues(alpha: 0.20),
                            valueColor: AlwaysStoppedAnimation(
                              isComplete
                                  ? const Color(0xFF6FA37A)
                                  : const Color(0xFFC09D63),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: tint.withValues(alpha: isNightMode ? 0.16 : 0.30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${progress.done}/${progress.total}',
                    style: AppTypography.phonetic(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFC09D63),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Directionality(
                  textDirection: TextDirection.ltr,
                  child: Icon(
                    Icons.chevron_left_rounded,
                    size: 20,
                    color: Color(0xFFC09D63),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 66,
            endIndent: 16,
            color: const Color(0xFFE6C98A).withValues(alpha: 0.25),
          ),
      ],
    );
  }
}
