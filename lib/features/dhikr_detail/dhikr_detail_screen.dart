import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/models.dart';
import '../../core/theme_service.dart';
import '../../core/utils.dart';
import '../../shared/scaffold_with_background.dart';
import '../../shared/share_card_sheet.dart';
import '../../shared/silk_ribbon_diary_chrome.dart';

/// شاشة فضل الدعاء أو فضل الذكر بهوية أذكار المسلمة الوردية الذهبية (نهاري وليلي).
class DhikrDetailScreen extends StatefulWidget {
  final Dhikr dhikr;
  final List<Dhikr>? dhikrList;
  final int? initialIndex;

  const DhikrDetailScreen({
    super.key,
    required this.dhikr,
    this.dhikrList,
    this.initialIndex,
  });

  @override
  State<DhikrDetailScreen> createState() => _DhikrDetailScreenState();
}

class _DhikrDetailScreenState extends State<DhikrDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  late List<Dhikr> _items;
  late int _currentIndex;
  bool _isReminderExpanded = false;
  int _slideDirection = 1; // 1 = التالي, -1 = السابق

  @override
  void initState() {
    super.initState();
    final provided = widget.dhikrList;
    if (provided != null && provided.isNotEmpty) {
      _items = provided;
      if (widget.initialIndex != null &&
          widget.initialIndex! >= 0 &&
          widget.initialIndex! < _items.length) {
        _currentIndex = widget.initialIndex!;
      } else {
        final found = _items.indexWhere((e) => e.id == widget.dhikr.id);
        _currentIndex = found >= 0 ? found : 0;
      }
    } else {
      _items = [widget.dhikr];
      _currentIndex = 0;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _goTo(int nextIndex) {
    if (nextIndex < 0 || nextIndex >= _items.length || nextIndex == _currentIndex) {
      return;
    }
    setState(() {
      _slideDirection = nextIndex > _currentIndex ? 1 : -1;
      _currentIndex = nextIndex;
      _isReminderExpanded = false;
    });
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dhikr = _items[_currentIndex];
    final canBrowse = _items.length > 1;
    final hasPrev = _currentIndex > 0;
    final hasNext = _currentIndex < _items.length - 1;

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;
        final primaryColor = isNightMode
            ? const Color(0xFFF6EFE6)
            : const Color(0xFF4D342E);
        final secondaryColor = isNightMode
            ? const Color(0xFFCBB9A8)
            : const Color(0xFF7D5F57);
        final deepGold = isNightMode
            ? const Color(0xFFE6C98A)
            : const Color(0xFFA0793C);
        final goldBorder = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.62)
            : const Color(0xFFC9A66B).withValues(alpha: 0.78);
        final pillBg = isNightMode
            ? const Color(0xFF3D2726)
            : const Color(0xFFFDF0F2);

        final isDua = dhikr.category == DhikrCategory.feelings ||
            dhikr.category == DhikrCategory.leavingHome ||
            dhikr.category == DhikrCategory.enteringHome;
        final title = isDua ? 'فَضْلُ الدُّعَاءِ' : 'فَضْلُ الذِّكْرِ';
        final silk = SilkRibbonPalette(isNightMode);

        return ScaffoldWithBackground(
          body: SafeArea(
            child: Column(
              children: [
                // منطقة القراءة المزدوجة بنمط «شريط الحرير» (بدون أي صناديق متراصة)
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: EdgeInsets.zero,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        final offset = Tween<Offset>(
                          begin: Offset(_slideDirection * -0.05, 0),
                          end: Offset.zero,
                        ).animate(animation);
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: offset,
                            child: child,
                          ),
                        );
                      },
                      child: Column(
                        key: ValueKey(dhikr.id),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // === النصف العلوي المخملي الداكن + شريط الحرير المتدلي ===
                          Stack(
                            children: [
                              Container(
                                width: double.infinity,
                                color: silk.upperSurface,
                                padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // رأس الصفحة
                                    Row(
                                      children: [
                                        Material(
                                          color: Colors.transparent,
                                          shape: const CircleBorder(),
                                          child: InkWell(
                                            customBorder: const CircleBorder(),
                                            onTap: () => Navigator.pop(context),
                                            child: Container(
                                              width: 38,
                                              height: 38,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: goldBorder.withValues(alpha: 0.65),
                                                ),
                                              ),
                                              child: Directionality(
                                                textDirection: TextDirection.ltr,
                                                child: Icon(
                                                  Icons.arrow_forward_rounded,
                                                  size: 18,
                                                  color: deepGold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            title,
                                            textAlign: TextAlign.center,
                                            style: AppTypography.thuluth(
                                              fontSize: 30,
                                              color: primaryColor,
                                            ).copyWith(height: 1.2),
                                          ),
                                        ),
                                        const SizedBox(width: 38),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    // تذكير رقيق بالذكر / الدعاء (بعيد عن التواء شريط الحرير يساراً)
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(28, 0, 18, 0),
                                      child: _FadlDhikrExcerpt(
                                        text: dhikr.arabicText,
                                        repetitions: dhikr.repetitions,
                                        isDua: isDua,
                                        expanded: _isReminderExpanded,
                                        onToggleExpand: () => setState(
                                          () => _isReminderExpanded =
                                              !_isReminderExpanded,
                                        ),
                                        deepGold: deepGold,
                                        primaryColor: primaryColor,
                                        secondaryColor: secondaryColor,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    // الدليل / الحديث يطفو وسط هالة ذهبية ناعمة
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 16,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: RadialGradient(
                                          radius: 0.88,
                                          colors: [
                                            deepGold.withValues(
                                              alpha: isNightMode ? 0.16 : 0.18,
                                            ),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          _FadlOpenTitle(
                                            title: 'هَدْيٌ نَسْتَنِيرُ بِهِ',
                                            icon: Icons.auto_awesome_rounded,
                                            accentColor: deepGold,
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            dhikr.sourceText.preventOrphan(),
                                            textAlign: TextAlign.center,
                                            textDirection: TextDirection.rtl,
                                            style: AppTypography.scheherazade(
                                              fontSize: 22,
                                              color: primaryColor,
                                            ).copyWith(height: 1.98),
                                          ),
                                          if (dhikr.sourceRef.trim().isNotEmpty) ...[
                                            const SizedBox(height: 10),
                                            Text(
                                              dhikr.sourceRef,
                                              textAlign: TextAlign.center,
                                              style: AppTypography.uiBody(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                                color: deepGold.withValues(alpha: 0.92),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // شريط الحرير الوردي المتدلّي بانسيابية والتفاف طبيعي في أقصى اليسار
                              Positioned(
                                top: 0,
                                left: 2,
                                child: SilkRibbonBookmark(
                                  palette: silk,
                                  ribbonHeight: 168,
                                  width: 48,
                                ),
                              ),
                            ],
                          ),

                          // === الموجة المخيطة بالغُرز الذهبية ===
                          SilkStitchedWaveDivider(palette: silk, height: 48),

                          // === النصف السفلي الموف/الوردي الدافئ (بلا أي صناديق) ===
                          Container(
                            width: double.infinity,
                            color: silk.lowerSurface,
                            padding: EdgeInsets.fromLTRB(
                              24,
                              8,
                              24,
                              canBrowse ? 28 : 42,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _FadlOpenTitle(
                                  title: 'ثِمَارُهُ فِي حَيَاتِكِ',
                                  icon: Icons.spa_outlined,
                                  accentColor: deepGold,
                                ),
                                const SizedBox(height: 11),
                                Text(
                                  dhikr.virtue.preventOrphan(),
                                  textAlign: TextAlign.center,
                                  textDirection: TextDirection.rtl,
                                  style: AppTypography.arabic(
                                    fontSize: 18.5,
                                  ).copyWith(
                                    color: primaryColor.withValues(alpha: 0.96),
                                    fontWeight: FontWeight.w500,
                                    height: 1.9,
                                  ),
                                ),

                                if (dhikr.practiceTip != null &&
                                    dhikr.practiceTip!.trim().isNotEmpty) ...[
                                  SilkInnerDottedRule(color: deepGold),
                                  _FadlOpenPractice(
                                    tip: dhikr.practiceTip!.trim(),
                                    isSunnah: dhikr.practiceIsSunnah,
                                    isNightMode: isNightMode,
                                    deepGold: deepGold,
                                    primaryColor: primaryColor,
                                  ),
                                ],

                                const SizedBox(height: 24),
                                Center(
                                  child: TextButton.icon(
                                    onPressed: () => ShareCardSheet.show(
                                      context,
                                      text: dhikr.arabicText,
                                      secondaryArabicText: dhikr.virtue,
                                      sourceLabel: dhikr.sourceRef,
                                      badgeLabel: title,
                                    ),
                                    icon: Icon(
                                      Icons.share_outlined,
                                      size: 16,
                                      color: deepGold.withValues(alpha: 0.92),
                                    ),
                                    label: Text(
                                      'مُشَارَكَةُ الْفَضْلِ',
                                      style: AppTypography.uiBody(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: deepGold,
                                      ),
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Text(
                                    'انْشُرِي الْخَيْرَ فَلَعَلَّهُ يَكُونُ نُورًا لِغَيْرِكِ',
                                    style: AppTypography.uiBody(
                                      fontSize: 11,
                                      color: secondaryColor.withValues(alpha: 0.85),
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

                // شريط تصفّح هادئ متناغم مع لون الورق السفلي
                if (canBrowse)
                  _FadlPagerBar(
                    currentIndex: _currentIndex,
                    total: _items.length,
                    hasPrev: hasPrev,
                    hasNext: hasNext,
                    onPrev: () => _goTo(_currentIndex - 1),
                    onNext: () => _goTo(_currentIndex + 1),
                    isNightMode: isNightMode,
                    cardBg: silk.lowerBarBackground,
                    pillBg: pillBg,
                    goldBorder: goldBorder,
                    deepGold: deepGold,
                    primaryColor: primaryColor,
                    secondaryColor: secondaryColor,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FadlDhikrExcerpt extends StatelessWidget {
  final String text;
  final int repetitions;
  final bool isDua;
  final bool expanded;
  final VoidCallback onToggleExpand;
  final Color deepGold;
  final Color primaryColor;
  final Color secondaryColor;

  const _FadlDhikrExcerpt({
    required this.text,
    required this.repetitions,
    required this.isDua,
    required this.expanded,
    required this.onToggleExpand,
    required this.deepGold,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final cleaned = text.trim();
    final isLong = cleaned.length > 140;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isLong ? onToggleExpand : null,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isDua ? 'الدُّعَاءُ' : 'الذِّكْرُ',
                style: AppTypography.uiBody(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: deepGold.withValues(alpha: 0.85),
                ),
              ),
              if (repetitions > 1) ...[
                const SizedBox(width: 6),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '• ×$repetitions',
                    style: AppTypography.uiBody(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: deepGold,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            cleaned.preventOrphan(),
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            maxLines: isLong && !expanded ? 2 : null,
            overflow:
                isLong && !expanded ? TextOverflow.ellipsis : TextOverflow.visible,
            style: AppTypography.arabic(fontSize: 15.5).copyWith(
              color: primaryColor.withValues(alpha: 0.88),
              height: 1.7,
            ),
          ),
          if (isLong) ...[
            const SizedBox(height: 3),
            Text(
              expanded ? 'إِخْفَاءٌ' : 'عَرْضُ الْكُلِّ',
              style: AppTypography.uiBody(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: deepGold.withValues(alpha: 0.85),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FadlOpenTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accentColor;

  const _FadlOpenTitle({
    required this.title,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: accentColor),
        const SizedBox(width: 7),
        Text(
          title,
          style: AppTypography.arabic(fontSize: 16.5).copyWith(
            fontWeight: FontWeight.w700,
            color: accentColor,
          ),
        ),
      ],
    );
  }
}

class _FadlOpenPractice extends StatelessWidget {
  final String tip;
  final bool isSunnah;
  final bool isNightMode;
  final Color deepGold;
  final Color primaryColor;

  const _FadlOpenPractice({
    required this.tip,
    required this.isSunnah,
    required this.isNightMode,
    required this.deepGold,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isSunnah
        ? deepGold
        : (isNightMode ? const Color(0xFFF0C6D3) : const Color(0xFF9C5B6E));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: RadialGradient(
          radius: 1.0,
          colors: [
            accent.withValues(alpha: isNightMode ? 0.11 : 0.14),
            Colors.transparent,
          ],
        ),
      ),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 7,
            runSpacing: 4,
            children: [
              _FadlOpenTitle(
                title: 'كَيْفَ تَعِيشِينَهُ؟',
                icon: isSunnah ? Icons.menu_book_rounded : Icons.favorite_outline_rounded,
                accentColor: accent,
              ),
              Text(
                isSunnah ? '• مِنَ السُّنَّةِ' : '• تَوْجِيهٌ لِقَلْبِكِ',
                style: AppTypography.uiBody(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: accent.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            tip.preventOrphan(),
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTypography.arabic(fontSize: 16).copyWith(
              color: primaryColor.withValues(alpha: 0.94),
              height: 1.78,
            ),
          ),
        ],
      ),
    );
  }
}

class _FadlPagerBar extends StatelessWidget {
  final int currentIndex;
  final int total;
  final bool hasPrev;
  final bool hasNext;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final bool isNightMode;
  final Color cardBg;
  final Color pillBg;
  final Color goldBorder;
  final Color deepGold;
  final Color primaryColor;
  final Color secondaryColor;

  const _FadlPagerBar({
    required this.currentIndex,
    required this.total,
    required this.hasPrev,
    required this.hasNext,
    required this.onPrev,
    required this.onNext,
    required this.isNightMode,
    required this.cardBg,
    required this.pillBg,
    required this.goldBorder,
    required this.deepGold,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 9, 18, 11),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border(
          top: BorderSide(
            color: goldBorder.withValues(alpha: 0.24),
            width: 0.7,
          ),
        ),
      ),
      child: Row(
        children: [
          _PagerButton(
            label: 'السَّابِقُ',
            icon: Icons.chevron_right_rounded,
            iconFirst: true,
            enabled: hasPrev,
            onTap: onPrev,
            goldBorder: goldBorder,
            deepGold: deepGold,
            mutedColor: secondaryColor.withValues(alpha: 0.45),
          ),
          Expanded(
            child: Center(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '${currentIndex + 1} / $total',
                  style: AppTypography.uiBody(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: secondaryColor.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ),
          ),
          _PagerButton(
            label: 'التَّالِي',
            icon: Icons.chevron_left_rounded,
            iconFirst: false,
            enabled: hasNext,
            onTap: onNext,
            goldBorder: goldBorder,
            deepGold: deepGold,
            mutedColor: secondaryColor.withValues(alpha: 0.45),
          ),
        ],
      ),
    );
  }
}

class _PagerButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool iconFirst;
  final bool enabled;
  final VoidCallback onTap;
  final Color goldBorder;
  final Color deepGold;
  final Color mutedColor;

  const _PagerButton({
    required this.label,
    required this.icon,
    required this.iconFirst,
    required this.enabled,
    required this.onTap,
    required this.goldBorder,
    required this.deepGold,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    final fg = enabled ? deepGold : mutedColor;
    final iconWidget = Directionality(
      textDirection: TextDirection.ltr,
      child: Icon(icon, size: 19, color: fg),
    );
    final children = iconFirst
        ? [
            iconWidget,
            const SizedBox(width: 2),
            Text(
              label,
              style: AppTypography.uiBody(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ]
        : [
            Text(
              label,
              style: AppTypography.uiBody(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
            const SizedBox(width: 2),
            iconWidget,
          ];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: children,
          ),
        ),
      ),
    );
  }
}
