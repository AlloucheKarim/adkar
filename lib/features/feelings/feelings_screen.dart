import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/theme_service.dart';
import '../../core/transitions.dart';
import '../../shared/scaffold_with_background.dart';
import 'dua_collection_screen.dart';
import 'emotion_detail_screen.dart';
import 'personal_duas_screen.dart';

enum _MoodMotif {
  cozyCandle,
  cozyUmbrella,
  cozyPillow,
  cozyTeacup,
  cozyFan,
  cozyLantern,
  cozyCloudStar,
  cozyLetter,
}

class _EmotionItem {
  final String tag;
  final String label;
  final String subtitle;
  final _MoodMotif motif;
  final Color topTint;
  final Color bottomTint;
  final Color borderTint;
  final Color lightTop;
  final Color lightBottom;
  final Color lightBorder;
  final Color lightAccent;

  const _EmotionItem({
    required this.tag,
    required this.label,
    required this.subtitle,
    required this.motif,
    required this.topTint,
    required this.bottomTint,
    required this.borderTint,
    required this.lightTop,
    required this.lightBottom,
    required this.lightBorder,
    required this.lightAccent,
  });
}

class FeelingsScreen extends StatefulWidget {
  const FeelingsScreen({super.key});

  @override
  State<FeelingsScreen> createState() => _FeelingsScreenState();
}

class _FeelingsScreenState extends State<FeelingsScreen>
    with SingleTickerProviderStateMixin {
  static const List<_EmotionItem> _emotions = [
    _EmotionItem(
      tag: 'anxious',
      label: 'قَلِقَة',
      subtitle: 'طُمَأْنِينَةٌ لِقَلْبِكِ',
      motif: _MoodMotif.cozyCandle,
      topTint: Color(0xFF98B0A0),
      bottomTint: Color(0xFF5D7666),
      borderTint: Color(0xFFB7CBB9),
      lightTop: Color(0xFFEAF5EE),
      lightBottom: Color(0xFFC5DFD0),
      lightBorder: Color(0xFF86B098),
      lightAccent: Color(0xFF3A604B),
    ),
    _EmotionItem(
      tag: 'sad',
      label: 'حَزِينَة',
      subtitle: 'جَبْرٌ وَسَلْوَانٌ',
      motif: _MoodMotif.cozyUmbrella,
      topTint: Color(0xFFA794BC),
      bottomTint: Color(0xFF6B5A80),
      borderTint: Color(0xFFCBBAD9),
      lightTop: Color(0xFFF3ECFA),
      lightBottom: Color(0xFFD6C5E8),
      lightBorder: Color(0xFFA78DC4),
      lightAccent: Color(0xFF584072),
    ),
    _EmotionItem(
      tag: 'tired',
      label: 'مُتْعَبَة',
      subtitle: 'رَاحَةٌ وَسَكِينَةٌ',
      motif: _MoodMotif.cozyPillow,
      topTint: Color(0xFF8CA3B8),
      bottomTint: Color(0xFF54697D),
      borderTint: Color(0xFFB3C7D9),
      lightTop: Color(0xFFEBF3FB),
      lightBottom: Color(0xFFC8DDF0),
      lightBorder: Color(0xFF8CB0CF),
      lightAccent: Color(0xFF3D5B75),
    ),
    _EmotionItem(
      tag: 'happy',
      label: 'سَعِيدَة',
      subtitle: 'شُكْرٌ وَامْتِنَانٌ',
      motif: _MoodMotif.cozyTeacup,
      topTint: Color(0xFFD1B378),
      bottomTint: Color(0xFF8E7241),
      borderTint: Color(0xFFE9D2A2),
      lightTop: Color(0xFFFFF4D6),
      lightBottom: Color(0xFFEFD292),
      lightBorder: Color(0xFFC99D4E),
      lightAccent: Color(0xFF7D591F),
    ),
    _EmotionItem(
      tag: 'angry',
      label: 'غَاضِبَة',
      subtitle: 'هُدُوءٌ وَصَفَاءٌ',
      motif: _MoodMotif.cozyFan,
      topTint: Color(0xFFC28C94),
      bottomTint: Color(0xFF82535C),
      borderTint: Color(0xFFE2B4BC),
      lightTop: Color(0xFFFDECEF),
      lightBottom: Color(0xFFEDC5CE),
      lightBorder: Color(0xFFD190A0),
      lightAccent: Color(0xFF7A4150),
    ),
    _EmotionItem(
      tag: 'lost',
      label: 'تَائِهَة',
      subtitle: 'هُدًى وَنُورٌ',
      motif: _MoodMotif.cozyLantern,
      topTint: Color(0xFFC999AE),
      bottomTint: Color(0xFF865B6F),
      borderTint: Color(0xFFE8C0D1),
      lightTop: Color(0xFFFBEFF5),
      lightBottom: Color(0xFFE9C6D7),
      lightBorder: Color(0xFFCC93AF),
      lightAccent: Color(0xFF74425B),
    ),
    _EmotionItem(
      tag: 'lonely',
      label: 'وَحِيدَة',
      subtitle: 'أُنْسُ اللَّهِ وَقُرْبُهُ',
      motif: _MoodMotif.cozyCloudStar,
      topTint: Color(0xFF9194BA),
      bottomTint: Color(0xFF565980),
      borderTint: Color(0xFFBCC0DE),
      lightTop: Color(0xFFEEF0FB),
      lightBottom: Color(0xFFCBCFED),
      lightBorder: Color(0xFF9498CD),
      lightAccent: Color(0xFF45487A),
    ),
    _EmotionItem(
      tag: 'regret',
      label: 'نَادِمَة',
      subtitle: 'مَغْفِرَةٌ وَرَجَاءٌ',
      motif: _MoodMotif.cozyLetter,
      topTint: Color(0xFFC9A08F),
      bottomTint: Color(0xFF8A6557),
      borderTint: Color(0xFFE6C5B7),
      lightTop: Color(0xFFFDF0E8),
      lightBottom: Color(0xFFEACDBA),
      lightBorder: Color(0xFFCB9C82),
      lightAccent: Color(0xFF764E3A),
    ),
  ];

  static const int _initialMoodIndex = 3; // سعيدة في المنتصف افتراضيًا

  late final PageController _pageController;
  late final AnimationController _entryController;
  int _activeIndex = _initialMoodIndex;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: _initialMoodIndex,
      viewportFraction: 0.56,
    );
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _entryController.dispose();
    super.dispose();
  }

  void _openEmotion(_EmotionItem emotion) {
    Navigator.push(
      context,
      BookPageRoute(
        page: EmotionDetailScreen(
          emotionTag: emotion.tag,
          emotionLabel: emotion.label,
        ),
      ),
    );
  }

  Widget _fadeIn(int step, Widget child) {
    final start = (step * 0.12).clamp(0.0, 0.5);
    final end = (start + 0.5).clamp(0.0, 1.0);
    final anim = CurvedAnimation(
      parent: _entryController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.045),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;
        final primaryColor = isNightMode
            ? const Color(0xFFF6EFE6)
            : const Color(0xFF422A24);
        final secondaryColor = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.88)
            : const Color(0xFF6F5147);
        final deepGold = isNightMode
            ? const Color(0xFFE6C98A)
            : const Color(0xFF9C7233);
        final goldBorder = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.58)
            : const Color(0xFFC49D5E).withValues(alpha: 0.88);
        final cardBg = isNightMode
            ? const Color(0xFF2B1A19).withValues(alpha: 0.62)
            : const Color(0xFFFFFDF9).withValues(alpha: 0.96);

        return ScaffoldWithBackground(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 26),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // رأس الصفحة المتناسق مع باقي التطبيق (زر رجوع دائري ذهبي)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                        child: Row(
                          children: [
                            Material(
                              color: cardBg,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => Navigator.pop(context),
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: goldBorder),
                                  ),
                                  child: Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 19,
                                      color: deepGold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'لَحْظَةٌ مَعَ مَشَاعِرِكِ',
                                textAlign: TextAlign.center,
                                style: AppTypography.thuluth(
                                  fontSize: 30,
                                  color: primaryColor,
                                ).copyWith(height: 1.25),
                              ),
                            ),
                            const SizedBox(width: 40),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Center(
                        child: Opacity(
                          opacity: isNightMode ? 0.78 : 0.88,
                          child: Image.asset(
                            'assets/images/divider.png',
                            width: 190,
                            height: 20,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text(
                          'كَيْفَ حَالُ قَلْبِكِ الْيَوْمَ؟\nاخْتَارِي مَا تَشْعُرِينَ بِهِ لِنَبْحَثَ عَنِ السَّكِينَةِ فِي كَلِمَاتِ اللَّهِ',
                          textAlign: TextAlign.center,
                          style: AppTypography.arabic(fontSize: 15.5).copyWith(
                            color: secondaryColor,
                            height: 1.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      // شريط المشاعر الأفقي المائي (8 مشاعر)
                      _fadeIn(
                        0,
                        SizedBox(
                          height: 226,
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: _emotions.length,
                            physics: const BouncingScrollPhysics(),
                            onPageChanged: (index) {
                              setState(() => _activeIndex = index);
                            },
                            itemBuilder: (context, index) {
                              final emotion = _emotions[index];
                              return AnimatedBuilder(
                                animation: _pageController,
                                builder: (context, child) {
                                  double page = _activeIndex.toDouble();
                                  if (_pageController.positions.length == 1 &&
                                      _pageController.position.haveDimensions &&
                                      _pageController.page != null) {
                                    page = _pageController.page!;
                                  }
                                  final dist = (page - index).abs().clamp(0.0, 1.0);
                                  final scale = 1.0 - (dist * 0.14);
                                  final opacity = 1.0 - (dist * 0.24);
                                  return Transform.scale(
                                    scale: scale,
                                    child: Opacity(
                                      opacity: opacity,
                                      child: child,
                                    ),
                                  );
                                },
                                child: _CarouselEmotionCard(
                                  emotion: emotion,
                                  isActive: index == _activeIndex,
                                  isNightMode: isNightMode,
                                  onTap: () {
                                    if (index == _activeIndex) {
                                      _openEmotion(emotion);
                                    } else {
                                      _pageController.animateToPage(
                                        index,
                                        duration:
                                            const Duration(milliseconds: 320),
                                        curve: Curves.easeOutCubic,
                                      );
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // نقاط التنقل بين المشاعر الثمانية
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_emotions.length, (i) {
                          final active = i == _activeIndex;
                          return GestureDetector(
                            onTap: () => _pageController.animateToPage(
                              i,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOutCubic,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.symmetric(horizontal: 3.5),
                              width: active ? 20 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: active
                                    ? deepGold
                                    : deepGold.withValues(
                                        alpha: isNightMode ? 0.30 : 0.28,
                                      ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 22),

                      // فاصل ذهبي رقيق
                      Center(
                        child: Opacity(
                          opacity: isNightMode ? 0.55 : 0.68,
                          child: Image.asset(
                            'assets/images/divider.png',
                            width: 140,
                            height: 14,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // عنوان قسم أدعية لقلبكِ
                      _fadeIn(
                        1,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              size: 13,
                              color: deepGold.withValues(alpha: 0.9),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'أَدْعِيَةٌ لِقَلْبِكِ',
                              style: AppTypography.header(fontSize: 21).copyWith(
                                color: primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.auto_awesome,
                              size: 13,
                              color: deepGold.withValues(alpha: 0.9),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // شبكة 2×2 أنيقة لأقسام أدعية القلب
                      _fadeIn(
                        2,
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _HeartDuaGridCard(
                                      title: 'رُقْيَةٌ وَشِفَاءٌ',
                                      icon: Icons.spa_outlined,
                                      tint: const Color(0xFFDDA5B1),
                                      isNightMode: isNightMode,
                                      cardBg: cardBg,
                                      goldBorder: goldBorder,
                                      primaryColor: primaryColor,
                                      onTap: () => Navigator.push(
                                        context,
                                        BookPageRoute(
                                          page: const DuaCollectionScreen(
                                            mode: DuaCollectionMode.ruqyah,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _HeartDuaGridCard(
                                      title: 'طَلَبُ الْخِيرَةِ',
                                      icon: Icons.explore_outlined,
                                      tint: const Color(0xFFE0C082),
                                      isNightMode: isNightMode,
                                      cardBg: cardBg,
                                      goldBorder: goldBorder,
                                      primaryColor: primaryColor,
                                      onTap: () => Navigator.push(
                                        context,
                                        BookPageRoute(
                                          page: const DuaCollectionScreen(
                                            mode: DuaCollectionMode.istikhara,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _HeartDuaGridCard(
                                      title: 'مِنَ الْكِتَابِ وَالسُّنَّةِ',
                                      icon: Icons.menu_book_outlined,
                                      tint: const Color(0xFF9AB4CB),
                                      isNightMode: isNightMode,
                                      cardBg: cardBg,
                                      goldBorder: goldBorder,
                                      primaryColor: primaryColor,
                                      onTap: () => Navigator.push(
                                        context,
                                        BookPageRoute(
                                          page: const DuaCollectionScreen(
                                            mode:
                                                DuaCollectionMode.kitabSunnah,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _HeartDuaGridCard(
                                      title: 'أَحْسَنُ صِيغَةٍ لِلدُّعَاءِ',
                                      icon: Icons.auto_awesome_outlined,
                                      tint: const Color(0xFFBBA3CF),
                                      isNightMode: isNightMode,
                                      cardBg: cardBg,
                                      goldBorder: goldBorder,
                                      primaryColor: primaryColor,
                                      onTap: () => Navigator.push(
                                        context,
                                        BookPageRoute(
                                          page: const DuaCollectionScreen(
                                            mode:
                                                DuaCollectionMode.bestDuaMethod,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // بطاقة مميّزة عريضة لدفتر الأدعية الخاصة
                              _PersonalDiaryBanner(
                                isNightMode: isNightMode,
                                deepGold: deepGold,
                                goldBorder: goldBorder,
                                primaryColor: primaryColor,
                                secondaryColor: secondaryColor,
                                onTap: () => Navigator.push(
                                  context,
                                  BookPageRoute(
                                    page: const PersonalDuasScreen(),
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
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CarouselEmotionCard extends StatelessWidget {
  final _EmotionItem emotion;
  final bool isActive;
  final bool isNightMode;
  final VoidCallback onTap;

  const _CarouselEmotionCard({
    required this.emotion,
    required this.isActive,
    required this.isNightMode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isNightMode
        ? emotion.borderTint.withValues(alpha: isActive ? 0.85 : 0.42)
        : emotion.lightBorder.withValues(alpha: isActive ? 0.92 : 0.65);
    final labelColor = isNightMode
        ? const Color(0xFFFBF6EE)
        : Color.lerp(emotion.lightAccent, const Color(0xFF33201B), 0.35)!;
    final subtitleColor = isNightMode
        ? const Color(0xFFF3E7D8).withValues(alpha: 0.88)
        : emotion.lightAccent.withValues(alpha: 0.90);
    final motifColor = isNightMode
        ? const Color(0xFFF6E7D1)
        : emotion.lightAccent;
    final tintColor = isNightMode ? emotion.borderTint : emotion.lightBorder;
    final surfaceFill = isNightMode
        ? Colors.white.withValues(alpha: 0.14)
        : const Color(0xFFFFFCF9).withValues(alpha: 0.88);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          splashColor: emotion.borderTint.withValues(alpha: 0.25),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: isNightMode
                    ? [
                        emotion.topTint.withValues(alpha: isActive ? 0.72 : 0.50),
                        emotion.bottomTint
                            .withValues(alpha: isActive ? 0.84 : 0.62),
                      ]
                    : [
                        emotion.lightTop.withValues(
                          alpha: isActive ? 0.98 : 0.90,
                        ),
                        emotion.lightBottom.withValues(
                          alpha: isActive ? 0.96 : 0.84,
                        ),
                      ],
              ),
              border: Border.all(
                color: borderColor,
                width: isActive ? 1.5 : 1.0,
              ),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: (isNightMode
                                ? emotion.topTint
                                : emotion.lightBorder)
                            .withValues(alpha: isNightMode ? 0.24 : 0.34),
                        blurRadius: isNightMode ? 18 : 22,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : (isNightMode
                      ? null
                      : [
                          BoxShadow(
                            color: emotion.lightBorder.withValues(alpha: 0.18),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ]),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: Stack(
                children: [
                  // هالة ضوء ناعمة في المنتصف (تأثير الألوان المائية)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(0, -0.2),
                          radius: 0.95,
                          colors: [
                            Colors.white.withValues(
                              alpha: isNightMode ? 0.14 : 0.45,
                            ),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  // لمسة زهور رقيقة في الزاويتين المتقابلتين
                  if (isActive) ...[
                    Positioned(
                      top: -12,
                      right: -14,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: isNightMode ? 0.22 : 0.26,
                          child: Transform.flip(
                            flipX: true,
                            child: Image.asset(
                              'assets/images/day_rose_corner.png',
                              width: 82,
                              height: 66,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -14,
                      left: -14,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: isNightMode ? 0.20 : 0.22,
                          child: Transform.rotate(
                            angle: math.pi,
                            child: Image.asset(
                              'assets/images/day_rose_corner.png',
                              width: 78,
                              height: 62,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  // إطار داخلي رفيع جداً للبطاقة النشطة
                  if (isActive)
                    Positioned.fill(
                      child: Container(
                        margin: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isNightMode
                                ? Colors.white.withValues(alpha: 0.22)
                                : Colors.white.withValues(alpha: 0.78),
                            width: isNightMode ? 0.75 : 1.0,
                          ),
                        ),
                      ),
                    ),
                  // المحتوى الرئيسي
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 74,
                            height: 74,
                            child: CustomPaint(
                              painter: _MoodMotifPainter(
                                motif: emotion.motif,
                                color: motifColor,
                                tint: tintColor,
                                surfaceFill: surfaceFill,
                                isNightMode: isNightMode,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            emotion.label,
                            textAlign: TextAlign.center,
                            style: AppTypography.header(
                              fontSize: isActive ? 25 : 22,
                            ).copyWith(
                              color: labelColor,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                          if (isActive) ...[
                            const SizedBox(height: 5),
                            Text(
                              emotion.subtitle,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.arabic(fontSize: 13.5)
                                  .copyWith(
                                color: subtitleColor,
                                height: 1.25,
                              ),
                            ),
                          ],
                        ],
                      ),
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
}

class _HeartDuaGridCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color tint;
  final bool isNightMode;
  final Color cardBg;
  final Color goldBorder;
  final Color primaryColor;
  final VoidCallback onTap;

  const _HeartDuaGridCard({
    required this.title,
    required this.icon,
    required this.tint,
    required this.isNightMode,
    required this.cardBg,
    required this.goldBorder,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final medallionColor = isNightMode
        ? tint.withValues(alpha: 0.30)
        : Color.lerp(Colors.white, tint, 0.32)!;
    final iconColor = isNightMode
        ? const Color(0xFFFBF5EC)
        : Color.lerp(tint, const Color(0xFF3A241E), 0.56)!;
    final lightCardTop = Color.lerp(const Color(0xFFFFFDFB), tint, 0.08)!;
    final lightCardBottom = Color.lerp(const Color(0xFFFFFBF7), tint, 0.22)!;
    final lightCardBorder = Color.lerp(goldBorder, tint, 0.38)!;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        splashColor: tint.withValues(alpha: 0.22),
        child: Container(
          height: 108,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: isNightMode ? cardBg : null,
            gradient: isNightMode
                ? null
                : LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [lightCardTop, lightCardBottom],
                  ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isNightMode
                  ? goldBorder.withValues(alpha: 0.56)
                  : lightCardBorder.withValues(alpha: 0.78),
              width: 1.05,
            ),
            boxShadow: isNightMode
                ? null
                : [
                    BoxShadow(
                      color: tint.withValues(alpha: 0.24),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: medallionColor,
                  border: Border.all(
                    color: tint.withValues(alpha: isNightMode ? 0.65 : 0.78),
                    width: 0.9,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: tint.withValues(alpha: isNightMode ? 0.22 : 0.18),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Icon(icon, size: 22, color: iconColor),
              ),
              const SizedBox(height: 9),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: AppTypography.header(fontSize: 15.5).copyWith(
                      color: primaryColor,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PersonalDiaryBanner extends StatelessWidget {
  final bool isNightMode;
  final Color deepGold;
  final Color goldBorder;
  final Color primaryColor;
  final Color secondaryColor;
  final VoidCallback onTap;

  const _PersonalDiaryBanner({
    required this.isNightMode,
    required this.deepGold,
    required this.goldBorder,
    required this.primaryColor,
    required this.secondaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const blushTint = Color(0xFFE7A8BA);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        splashColor: blushTint.withValues(alpha: 0.22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: isNightMode
                  ? [
                      const Color(0xFF56343C).withValues(alpha: 0.78),
                      const Color(0xFF332022).withValues(alpha: 0.72),
                    ]
                  : [
                      const Color(0xFFF6D9E3),
                      const Color(0xFFFFFDF9),
                    ],
            ),
            border: Border.all(
              color: isNightMode
                  ? const Color(0xFFE6B6C4).withValues(alpha: 0.56)
                  : const Color(0xFFC8869B).withValues(alpha: 0.82),
              width: 1.15,
            ),
            boxShadow: [
              BoxShadow(
                color: (isNightMode ? Colors.black : const Color(0xFFB57488))
                    .withValues(alpha: isNightMode ? 0.22 : 0.20),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      blushTint.withValues(alpha: isNightMode ? 0.45 : 0.55),
                      blushTint.withValues(alpha: 0.16),
                    ],
                  ),
                  border: Border.all(
                    color: blushTint.withValues(alpha: 0.75),
                    width: 1.0,
                  ),
                ),
                child: Icon(
                  Icons.favorite_rounded,
                  size: 22,
                  color: isNightMode
                      ? const Color(0xFFFCE2E9)
                      : const Color(0xFFB5697E),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'دَفْتَرُ أَدْعِيَتِي الْخَاصَّةُ',
                      style: AppTypography.header(fontSize: 17).copyWith(
                        color: primaryColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'اكْتُبِي مَا فِي قَلْبِكِ وَاحْفَظِيهِ لِنَفْسِكِ',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.uiBody(
                        fontSize: 12,
                        color: secondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 22,
                  color: deepGold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// أيقونات «دفء السكينة» (Douceurs cocooning) مرسومة مباشرةً على البطاقة بدون دائرة بيضاء خلفية.
class _MoodMotifPainter extends CustomPainter {
  final _MoodMotif motif;
  final Color color;
  final Color tint;
  final Color surfaceFill;
  final bool isNightMode;

  const _MoodMotifPainter({
    required this.motif,
    required this.color,
    required this.tint,
    required this.surfaceFill,
    required this.isNightMode,
  });

  void _sparkle(Canvas canvas, double x, double y, double r, Color col) {
    final p = Path()
      ..moveTo(x, y - r)
      ..quadraticBezierTo(x, y, x + r, y)
      ..quadraticBezierTo(x, y, x, y + r)
      ..quadraticBezierTo(x, y, x - r, y)
      ..quadraticBezierTo(x, y, x, y - r)
      ..close();
    canvas.drawPath(p, Paint()..color = col);
  }

  void _drawWarmGlow(Canvas canvas, Offset center, double radius, Color glow) {
    final p = Paint()
      ..shader = RadialGradient(
        colors: [
          glow.withValues(alpha: isNightMode ? 0.42 : 0.48),
          glow.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, p);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) / 64.0;
    canvas.save();
    canvas.translate(
      (size.width - 64.0 * scale) / 2,
      (size.height - 64.0 * scale) / 2,
    );
    canvas.scale(scale, scale);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final bodyFill = Paint()
      ..color = surfaceFill
      ..style = PaintingStyle.fill;

    final softTintFill = Paint()
      ..color = tint.withValues(alpha: isNightMode ? 0.48 : 0.56)
      ..style = PaintingStyle.fill;

    final warmGold = isNightMode
        ? const Color(0xFFF6D996)
        : const Color(0xFFE3B65F);
    final blushRose = isNightMode
        ? const Color(0xFFF2B6C4)
        : const Color(0xFFDF94A8);
    final sparkleColor = isNightMode
        ? const Color(0xFFF9E9C6).withValues(alpha: 0.85)
        : tint.withValues(alpha: 0.82);

    switch (motif) {
      case _MoodMotif.cozyTeacup:
        // فنجان دافئ ببخار ناعم (سعيدة -> شكر وامتنان)
        _drawWarmGlow(canvas, const Offset(30, 34), 22, warmGold);
        final cup = Path()
          ..moveTo(16, 30)
          ..lineTo(42, 30)
          ..lineTo(42, 37.5)
          ..cubicTo(42, 44.5, 36.8, 49, 29, 49)
          ..cubicTo(21.2, 49, 16, 44.5, 16, 37.5)
          ..close();
        canvas.drawPath(cup, bodyFill);
        canvas.drawPath(cup, stroke);
        // مقبض الفنجان
        final handle = Path()
          ..moveTo(42, 32.5)
          ..lineTo(45.5, 32.5)
          ..cubicTo(49, 32.5, 50, 35, 50, 37.2)
          ..cubicTo(50, 39.8, 48, 42, 44.5, 42)
          ..lineTo(41, 42);
        canvas.drawPath(handle, stroke);
        // صحن الفنجان
        canvas.drawLine(const Offset(13, 52), const Offset(46, 52), stroke);
        // خيوط البخار
        final steamPaint = Paint()
          ..color = warmGold.withValues(alpha: isNightMode ? 0.92 : 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round;
        for (final dx in [-6.5, 0.0, 6.5]) {
          final sx = 29.0 + dx;
          final sPath = Path()
            ..moveTo(sx, 25)
            ..quadraticBezierTo(sx - 2.6, 21.5, sx + 0.4, 18.5)
            ..quadraticBezierTo(sx + 2.4, 16.5, sx - 0.6, 13.5);
          canvas.drawPath(sPath, steamPaint);
        }
        // قلب صغير دافئ على الفنجان
        final heart = Path()
          ..moveTo(29, 42.5)
          ..cubicTo(25.2, 39.8, 24.4, 36.2, 26.8, 35.4)
          ..cubicTo(28, 35, 28.7, 36.1, 29, 36.7)
          ..cubicTo(29.3, 36.1, 30, 35, 31.2, 35.4)
          ..cubicTo(33.6, 36.2, 32.8, 39.8, 29, 42.5)
          ..close();
        canvas.drawPath(
          heart,
          Paint()..color = warmGold.withValues(alpha: isNightMode ? 0.85 : 0.72),
        );
        _sparkle(canvas, 48, 20, 2.8, warmGold);

      case _MoodMotif.cozyCandle:
        // شمعة هادئة بلهب دافئ (قلقة -> طمأنينة لقلبكِ)
        _drawWarmGlow(canvas, const Offset(32, 20), 19, warmGold);
        final waxRect = RRect.fromRectAndCorners(
          const Rect.fromLTWH(22, 29, 20, 23),
          topLeft: const Radius.circular(3.5),
          topRight: const Radius.circular(3.5),
          bottomLeft: const Radius.circular(4.5),
          bottomRight: const Radius.circular(4.5),
        );
        canvas.drawRRect(waxRect, bodyFill);
        canvas.drawRRect(waxRect, stroke);
        // ذوبان شمع ناعم عند الحافة
        final drip = Path()
          ..moveTo(25.5, 30)
          ..quadraticBezierTo(25.5, 35.5, 27.6, 35.5)
          ..quadraticBezierTo(29.5, 35.5, 29.5, 30);
        canvas.drawPath(drip, softTintFill);
        // قاعدة رقيقة
        canvas.drawLine(const Offset(18, 52), const Offset(46, 52), stroke);
        // فتيل
        canvas.drawLine(const Offset(32, 29), const Offset(32, 25.5), stroke);
        // لهب متوهّج
        final flameOuter = Path()
          ..moveTo(32, 11)
          ..quadraticBezierTo(38, 18.5, 36.2, 22.8)
          ..cubicTo(34.6, 26.2, 29.4, 26.2, 27.8, 22.8)
          ..quadraticBezierTo(26, 18.5, 32, 11)
          ..close();
        canvas.drawPath(
          flameOuter,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(0, 0.25),
              radius: 0.9,
              colors: [
                const Color(0xFFFFF7DE),
                warmGold,
              ],
            ).createShader(const Rect.fromLTWH(26, 11, 12, 16)),
        );
        final flameInner = Path()
          ..moveTo(32, 16.5)
          ..quadraticBezierTo(34.4, 20.5, 33.4, 22.8)
          ..cubicTo(32.8, 24.1, 31.2, 24.1, 30.6, 22.8)
          ..quadraticBezierTo(29.6, 20.5, 32, 16.5)
          ..close();
        canvas.drawPath(
          flameInner,
          Paint()..color = const Color(0xFFFFFCF0).withValues(alpha: 0.92),
        );
        _sparkle(canvas, 16.5, 22, 2.8, sparkleColor);
        _sparkle(canvas, 47.5, 25, 2.4, sparkleColor);

      case _MoodMotif.cozyUmbrella:
        // مظلة شاعرية مع قطرات مطر هادئة (حزينة -> جبر وسلوان)
        final canopy = Path()
          ..moveTo(12, 34)
          ..cubicTo(12, 18.5, 52, 18.5, 52, 34)
          ..quadraticBezierTo(46, 30.5, 40, 34)
          ..quadraticBezierTo(36, 30.8, 32, 34)
          ..quadraticBezierTo(28, 30.8, 24, 34)
          ..quadraticBezierTo(18, 30.5, 12, 34)
          ..close();
        canvas.drawPath(canopy, softTintFill);
        canvas.drawPath(canopy, stroke);
        // خطوط رقيقة للمظلة
        final ribPaint = Paint()
          ..color = color.withValues(alpha: 0.42)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1;
        canvas.drawLine(const Offset(32, 18), const Offset(24, 33.5), ribPaint);
        canvas.drawLine(const Offset(32, 18), const Offset(40, 33.5), ribPaint);
        // طرف علوي ومقبض
        canvas.drawLine(const Offset(32, 14), const Offset(32, 18), stroke);
        final stick = Path()
          ..moveTo(32, 34)
          ..lineTo(32, 48.5)
          ..cubicTo(32, 52, 27.5, 52.5, 26.5, 49.5);
        canvas.drawPath(stick, stroke);
        // قطرات لطيفة
        final dropPaint = Paint()
          ..color = tint.withValues(alpha: isNightMode ? 0.92 : 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.7
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(19, 41), const Offset(17.5, 45.5), dropPaint);
        canvas.drawLine(const Offset(44, 40), const Offset(42.5, 44.5), dropPaint);
        canvas.drawLine(const Offset(47, 46), const Offset(46, 49.5), dropPaint);
        _sparkle(canvas, 17, 17, 2.3, sparkleColor);

      case _MoodMotif.cozyPillow:
        // وسادة ناعمة هادئة مع عيون نائمة (متعبة -> راحة وسكينة)
        final pillow = Path()
          ..moveTo(15, 28)
          ..quadraticBezierTo(11, 20, 22, 21)
          ..quadraticBezierTo(32, 22.8, 42, 21)
          ..quadraticBezierTo(53, 20, 49, 28)
          ..quadraticBezierTo(47, 34, 49, 40)
          ..quadraticBezierTo(53, 48, 42, 47)
          ..quadraticBezierTo(32, 45.2, 22, 47)
          ..quadraticBezierTo(11, 48, 15, 40)
          ..quadraticBezierTo(17, 34, 15, 28)
          ..close();
        canvas.drawPath(pillow, bodyFill);
        canvas.drawPath(pillow, stroke);
        // خط خياطة داخلي ناعم
        final seam = Paint()
          ..color = tint.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(20, 26, 24, 16),
            const Radius.circular(6),
          ),
          seam,
        );
        // عيون مستريحة مغمضة
        final eye = Path()
          ..moveTo(23.5, 34)
          ..quadraticBezierTo(26.5, 37.2, 29.5, 34);
        canvas.drawPath(eye, stroke);
        final eye2 = Path()
          ..moveTo(34.5, 34)
          ..quadraticBezierTo(37.5, 37.2, 40.5, 34);
        canvas.drawPath(eye2, stroke);
        // خدود وردية خفيفة جداً
        final cheek = Paint()
          ..color = blushRose.withValues(alpha: isNightMode ? 0.34 : 0.28);
        canvas.drawCircle(const Offset(23.5, 38.2), 2.2, cheek);
        canvas.drawCircle(const Offset(40.5, 38.2), 2.2, cheek);
        _sparkle(canvas, 49, 15, 3.0, sparkleColor);
        _sparkle(canvas, 17, 15, 2.2, sparkleColor);

      case _MoodMotif.cozyFan:
        // مروحة حريرية مطوية للتهوية والهدوء (غاضبة -> هدوء وصفاء)
        final fan = Path()
          ..moveTo(32, 49)
          ..lineTo(11, 29)
          ..cubicTo(19, 15, 45, 15, 53, 29)
          ..close();
        canvas.drawPath(fan, softTintFill);
        canvas.drawPath(fan, stroke);
        // شريط لؤلؤي أسفل القوس
        final arc = Path()
          ..moveTo(21.5, 39)
          ..cubicTo(25.5, 32, 38.5, 32, 42.5, 39);
        canvas.drawPath(arc, bodyFill);
        // طيّات رقيقة
        final pleat = Paint()
          ..color = (isNightMode ? Colors.white : const Color(0xFFFFFFFF))
              .withValues(alpha: isNightMode ? 0.58 : 0.78)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.15;
        canvas.drawLine(const Offset(32, 49), const Offset(20.5, 22), pleat);
        canvas.drawLine(const Offset(32, 49), const Offset(32, 18.5), pleat);
        canvas.drawLine(const Offset(32, 49), const Offset(43.5, 22), pleat);
        // لؤلؤة في المفصل
        canvas.drawCircle(const Offset(32, 49), 3.0, bodyFill);
        canvas.drawCircle(const Offset(32, 49), 3.0, stroke);
        _sparkle(canvas, 50, 17, 2.5, sparkleColor);

      case _MoodMotif.cozyLantern:
        // فانوس نور دافئ يهدي القلب (تائهة -> هدى ونور)
        _drawWarmGlow(canvas, const Offset(32, 35), 21, warmGold);
        // حلقة التعليق
        canvas.drawArc(
          const Rect.fromLTWH(27, 12, 10, 10),
          math.pi,
          math.pi,
          false,
          stroke,
        );
        // غطاء الفانوس
        final cap = Path()
          ..moveTo(22, 24)
          ..quadraticBezierTo(32, 17, 42, 24)
          ..close();
        canvas.drawPath(cap, softTintFill);
        canvas.drawPath(cap, stroke);
        // جسم الفانوس
        final body = Path()
          ..moveTo(23, 24)
          ..lineTo(41, 24)
          ..lineTo(44.5, 42)
          ..quadraticBezierTo(44.5, 47, 39, 47)
          ..lineTo(25, 47)
          ..quadraticBezierTo(19.5, 47, 19.5, 42)
          ..close();
        canvas.drawPath(body, bodyFill);
        canvas.drawPath(body, stroke);
        // وهج داخلي
        final innerLight = Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFF8DF),
              warmGold.withValues(alpha: 0.92),
              warmGold.withValues(alpha: 0.0),
            ],
            stops: const [0.0, 0.45, 1.0],
          ).createShader(Rect.fromCircle(center: const Offset(32, 35.5), radius: 10));
        canvas.drawCircle(const Offset(32, 35.5), 10, innerLight);
        // قاعدة
        canvas.drawLine(const Offset(21, 50.5), const Offset(43, 50.5), stroke);
        _sparkle(canvas, 14.5, 29, 2.3, sparkleColor);
        _sparkle(canvas, 49.5, 28, 2.6, warmGold);

      case _MoodMotif.cozyCloudStar:
        // سحابة ناعمة يضيء بجانبها قمر ونجوم (وحيدة -> أنس الله وقربه)
        _drawWarmGlow(canvas, const Offset(42, 20), 14, warmGold);
        // قمر دافئ صغير
        canvas.drawCircle(
          const Offset(42, 20),
          5.8,
          Paint()..color = warmGold.withValues(alpha: isNightMode ? 0.94 : 0.88),
        );
        // سحابة لؤلؤية
        final cloud = Path()
          ..moveTo(15, 44)
          ..cubicTo(10, 44, 10, 34, 17, 33.5)
          ..cubicTo(18.5, 25.5, 29.5, 23, 35.5, 28.8)
          ..cubicTo(40.5, 25, 48, 28, 48.5, 34.2)
          ..cubicTo(54, 34.8, 53.5, 44, 47, 44)
          ..close();
        canvas.drawPath(cloud, bodyFill);
        canvas.drawPath(cloud, stroke);
        _sparkle(canvas, 18, 21, 2.6, sparkleColor);
        _sparkle(canvas, 50, 14, 2.0, warmGold);

      case _MoodMotif.cozyLetter:
        // رسالة مغلقة بختم قلب وردي (نادمة -> مغفرة ورجاء)
        _drawWarmGlow(canvas, const Offset(32, 36), 16, blushRose);
        final env = RRect.fromRectAndRadius(
          const Rect.fromLTWH(13, 21, 38, 26),
          const Radius.circular(5.5),
        );
        canvas.drawRRect(env, bodyFill);
        canvas.drawRRect(env, stroke);
        // طيّة المظروف
        final flap = Path()
          ..moveTo(14.5, 22.8)
          ..lineTo(32, 36.2)
          ..lineTo(49.5, 22.8);
        canvas.drawPath(flap, stroke);
        // خطوط جانبية خفيفة
        final foldPaint = Paint()
          ..color = color.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1;
        canvas.drawLine(const Offset(14.5, 45), const Offset(27, 34.5), foldPaint);
        canvas.drawLine(const Offset(49.5, 45), const Offset(37, 34.5), foldPaint);
        // ختم الشمع الوردي
        canvas.drawCircle(
          const Offset(32, 35.5),
          6.0,
          Paint()..color = blushRose,
        );
        // قلب أبيض رقيق داخل الختم
        final sealHeart = Path()
          ..moveTo(32, 38.4)
          ..cubicTo(29.2, 36.2, 28.6, 33.7, 30.3, 33.2)
          ..cubicTo(31.2, 32.9, 31.7, 33.6, 32, 34.2)
          ..cubicTo(32.3, 33.6, 32.8, 32.9, 33.7, 33.2)
          ..cubicTo(35.4, 33.7, 34.8, 36.2, 32, 38.4)
          ..close();
        canvas.drawPath(
          sealHeart,
          Paint()..color = const Color(0xFFFFF8F9),
        );
        _sparkle(canvas, 49, 16, 2.5, sparkleColor);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MoodMotifPainter oldDelegate) =>
      oldDelegate.motif != motif ||
      oldDelegate.color != color ||
      oldDelegate.tint != tint ||
      oldDelegate.surfaceFill != surfaceFill ||
      oldDelegate.isNightMode != isNightMode;
}
