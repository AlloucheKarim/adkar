import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/theme_service.dart';
import '../home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _glowController;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _dividerFade;
  late final Animation<double> _sloganFade;
  late final Animation<Offset> _sloganSlide;

  Timer? _navTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    );

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _logoFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.93, end: 1.0).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutCubic),
      ),
    );
    _dividerFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.38, 0.78, curve: Curves.easeOut),
    );
    _sloganFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.54, 1.0, curve: Curves.easeOut),
    );
    _sloganSlide = Tween<Offset>(
      begin: const Offset(0, 0.28),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.54, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _entryController.forward();
    _navTimer = Timer(const Duration(milliseconds: 2900), _goHome);
  }

  void _goHome() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _navTimer?.cancel();
    Navigator.pushReplacement(
      context,
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const HomeScreen(),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: child,
        ),
        transitionDuration: const Duration(milliseconds: 850),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _entryController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  static const double _nightW = 1406.0;
  static const double _nightH = 922.0;

  Widget _cornerRose(bool isNightMode) {
    const scale = 0.27;
    if (!isNightMode) {
      return Opacity(
        opacity: 0.46,
        child: Image.asset(
          'assets/images/day_rose_corner.png',
          width: 310 * scale * 1.12,
          height: 250 * scale * 1.12,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        ),
      );
    }
    return Opacity(
      opacity: 0.44,
      child: SizedBox(
        width: 370 * scale,
        height: 260 * scale,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: _nightW * scale,
            maxWidth: _nightW * scale,
            minHeight: _nightH * scale,
            maxHeight: _nightH * scale,
            child: Image.asset(
              'assets/images/doua_frame-night.png',
              width: _nightW * scale,
              height: _nightH * scale,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;
        final bgColors = isNightMode
            ? const [
                Color(0xFF342221),
                Color(0xFF231616),
                Color(0xFF170F10),
              ]
            : const [
                Color(0xFFFFFDFB),
                Color(0xFFFDF0F4),
                Color(0xFFF5DDE6),
              ];
        final goldOuter = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.48)
            : const Color(0xFFC9A66B).withValues(alpha: 0.56);
        final goldInner = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.18)
            : const Color(0xFFE6C98A).withValues(alpha: 0.34);
        final sloganColor =
            isNightMode ? const Color(0xFFE6C98A) : const Color(0xFFA47E40);
        final dotColor = isNightMode
            ? const Color(0xFFE6C98A)
            : const Color(0xFFC09D63);

        return Scaffold(
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _goHome,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.12),
                  radius: 0.95,
                  colors: bgColors,
                  stops: const [0.0, 0.58, 1.0],
                ),
              ),
              child: SafeArea(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // إطار كتاب فاخر مزدوج بخط ذهبي رقيق
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: goldOuter, width: 1.0),
                        ),
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: goldInner, width: 0.7),
                          ),
                        ),
                      ),
                    ),

                    // زهور رقيقة في زاويتين متقابلتين دون أي تشويه
                    Positioned(
                      left: 2,
                      top: 2,
                      child: IgnorePointer(child: _cornerRose(isNightMode)),
                    ),
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: IgnorePointer(
                        child: Transform.rotate(
                          angle: math.pi,
                          child: _cornerRose(isNightMode),
                        ),
                      ),
                    ),

                    // المحتوى الرئيسي في المنتصف
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 34),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // هالة ضوء ناعمة خلف الشعار اللؤلؤي
                            AnimatedBuilder(
                              animation: _glowController,
                              builder: (context, child) {
                                final t = _glowController.value;
                                final haloAlpha = isNightMode
                                    ? 0.08 + (t * 0.08)
                                    : 0.30 + (t * 0.25);
                                return DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: (isNightMode
                                                ? const Color(0xFFE6C98A)
                                                : const Color(0xFFFFFFFF))
                                            .withValues(alpha: haloAlpha),
                                        blurRadius: 56 + (t * 16),
                                        spreadRadius: 8,
                                      ),
                                    ],
                                  ),
                                  child: child,
                                );
                              },
                              child: FadeTransition(
                                opacity: _logoFade,
                                child: ScaleTransition(
                                  scale: _logoScale,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 270,
                                    ),
                                    child: isNightMode
                                        ? const _NightSplashLogo()
                                        : Image.asset(
                                            'assets/images/home-screen.png',
                                            fit: BoxFit.contain,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // فاصل ذهبي رقيق يربط الشعار بالعبارة
                            FadeTransition(
                              opacity: _dividerFade,
                              child: Image.asset(
                                'assets/images/divider.png',
                                width: 175,
                                height: 22,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // الشعار الهادئ
                            FadeTransition(
                              opacity: _sloganFade,
                              child: SlideTransition(
                                position: _sloganSlide,
                                child: Text(
                                  'رُفْقَةٌ هَادِئَةٌ لِلْقَلْبِ',
                                  textAlign: TextAlign.center,
                                  textDirection: TextDirection.rtl,
                                  style: AppTypography.arabic(
                                    fontSize: 22,
                                    color: sloganColor,
                                  ).copyWith(
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.4,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ثلاث نقاط ذهبية ناعمة أسفل الشاشة
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 34,
                      child: FadeTransition(
                        opacity: _dividerFade,
                        child: AnimatedBuilder(
                          animation: _glowController,
                          builder: (context, _) {
                            final phase = _glowController.value;
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(3, (index) {
                                final dist = ((phase * 2) - index).abs();
                                final opacity =
                                    (0.9 - (dist * 0.42)).clamp(0.28, 0.92);
                                return Container(
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color:
                                        dotColor.withValues(alpha: opacity),
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// شعار مكيّف للوضع الليلي: يحافظ على ألوان قلب اللؤلؤ والشرابة الأصلية
/// ويلوّن خط «أذكار المسلمة» بالذهبي الكريمي ليظهر بوضوح فاخر على الخلفية الداكنة.
class _NightSplashLogo extends StatelessWidget {
  const _NightSplashLogo();

  static const double _splitFactor = 0.586;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: _splitFactor,
            child: Image.asset(
              'assets/images/home-screen.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
        ClipRect(
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1.0 - _splitFactor,
            child: ColorFiltered(
              colorFilter: const ColorFilter.mode(
                Color(0xFFF6E7C8),
                BlendMode.srcIn,
              ),
              child: Image.asset(
                'assets/images/home-screen.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

