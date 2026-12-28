import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/storage/quran_preferences_store.dart';
import '../../../../core/theme_service.dart';
import '../../../../core/transitions.dart';
import '../providers/quran_providers.dart';
import '../widgets/quran_theme_palette.dart';
import 'tajweed_legend_screen.dart';

/// لوحة `العرض` المبسّطة والهادئة: تحتوي فقط على الخيارات الأساسية للعرض
/// (الترجمة والتفسير لهما خياراتهما المباشرة داخل نافذة كل آية).
class QuranSettingsSheet extends ConsumerWidget {
  const QuranSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(quranReadingSettingsProvider);
    final notifier = ref.read(quranReadingSettingsProvider.notifier);

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);
        final activePageTheme = palette.effectivePageTheme(settings);

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
            decoration: BoxDecoration(
              color: palette.sheetBackground,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(26)),
              border: Border.all(color: palette.goldBorder),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: palette.cardBorder,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 19,
                          color: palette.deepGold,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'إعدادات العرض والقراءة',
                            style: AppTypography.header(
                              fontSize: 19,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.close_rounded,
                            color: palette.textSecondary,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // لون صفحة المصحف
                    Text(
                      'لون صفحة المصحف',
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
                        _PageThemeDot(
                          label: 'كريمي',
                          color: const Color(0xFFF6E7CC),
                          selected: activePageTheme == MushafPageTheme.cream,
                          borderColor: palette.deepGold,
                          textColor: palette.textPrimary,
                          onTap: () =>
                              notifier.setPageTheme(MushafPageTheme.cream),
                        ),
                        _PageThemeDot(
                          label: 'سيبيا',
                          color: const Color(0xFFE7CEAA),
                          selected: activePageTheme == MushafPageTheme.sepia,
                          borderColor: palette.deepGold,
                          textColor: palette.textPrimary,
                          onTap: () =>
                              notifier.setPageTheme(MushafPageTheme.sepia),
                        ),
                        _PageThemeDot(
                          label: 'أبيض هادئ',
                          color: const Color(0xFFFFFFFF),
                          selected:
                              activePageTheme == MushafPageTheme.softWhite,
                          borderColor: palette.deepGold,
                          textColor: palette.textPrimary,
                          onTap: () =>
                              notifier.setPageTheme(MushafPageTheme.softWhite),
                        ),
                        _PageThemeDot(
                          label: 'ليلي',
                          color: const Color(0xFF312023),
                          selected: activePageTheme == MushafPageTheme.night,
                          borderColor: palette.deepGold,
                          textColor: palette.textPrimary,
                          onTap: () =>
                              notifier.setPageTheme(MushafPageTheme.night),
                        ),
                        _PageThemeDot(
                          label: 'خلفية الزهور',
                          color: palette.blushRose,
                          icon: Icons.local_florist_rounded,
                          selected: activePageTheme == MushafPageTheme.floral,
                          borderColor: palette.deepGold,
                          textColor: palette.textPrimary,
                          onTap: () =>
                              notifier.setPageTheme(MushafPageTheme.floral),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // اتجاه تقليب الصفحات (يظهر فقط في وضع المصحف بالصفحة)
                    if (settings.mushafMode) ...[
                      Text(
                        'اتجاه تقليب الصفحات',
                        style: AppTypography.uiBody(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _DirectionOption(
                              label: 'أفقي',
                              icon: Icons.swap_horiz_rounded,
                              selected: !settings.verticalScroll,
                              palette: palette,
                              onTap: () => notifier.setVerticalScroll(false),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _DirectionOption(
                              label: 'عمودي',
                              icon: Icons.swap_vert_rounded,
                              selected: settings.verticalScroll,
                              palette: palette,
                              onTap: () => notifier.setVerticalScroll(true),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],

                    // المفاتيح الأساسية فقط في بطاقة واحدة هادئة
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: palette.softSurface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: palette.cardBorder),
                      ),
                      child: Column(
                        children: [
                          _SettingSwitchRow(
                            title: 'تلوين أحكام التجويد',
                            icon: Icons.palette_outlined,
                            value: settings.showTajweed,
                            palette: palette,
                            onChanged: notifier.setTajweed,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: () {
                                  Navigator.pop(context);
                                  Navigator.push(
                                    context,
                                    BookPageRoute(
                                      page: const TajweedLegendScreen(),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 3,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.info_outline_rounded,
                                        size: 14,
                                        color: palette.deepGold,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        'دليل ألوان التجويد',
                                        style: AppTypography.uiBody(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: palette.deepGold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Divider(
                            height: 1,
                            color: palette.cardBorder.withValues(alpha: 0.7),
                          ),
                          _SettingSwitchRow(
                            title: 'علامات الحزب والنصف والربع',
                            icon: Icons.bookmark_border_rounded,
                            value: settings.showHizbRubMarkers,
                            palette: palette,
                            onChanged: notifier.setHizbRubMarkers,
                          ),
                          Divider(
                            height: 1,
                            color: palette.cardBorder.withValues(alpha: 0.7),
                          ),
                          _SettingSwitchRow(
                            title: 'علامات الأثمان (تقسيم مثمّن)',
                            icon: Icons.filter_tilt_shift_rounded,
                            value: settings.showThumunMarkers,
                            palette: palette,
                            onChanged: notifier.setThumunMarkers,
                          ),
                          Divider(
                            height: 1,
                            color: palette.cardBorder.withValues(alpha: 0.7),
                          ),
                          _SettingSwitchRow(
                            title: 'عرض المصحف بالصفحة',
                            icon: Icons.menu_book_outlined,
                            value: settings.mushafMode,
                            palette: palette,
                            onChanged: notifier.setMushafMode,
                          ),
                          Divider(
                            height: 1,
                            color: palette.cardBorder.withValues(alpha: 0.7),
                          ),
                          _SettingSwitchRow(
                            title: 'اختبار الحفظ (إخفاء الآيات)',
                            icon: Icons.visibility_off_outlined,
                            value: settings.hifzMode,
                            palette: palette,
                            onChanged: notifier.setHifzMode,
                          ),
                          if (!settings.mushafMode) ...[
                            Divider(
                              height: 1,
                              color: palette.cardBorder.withValues(alpha: 0.7),
                            ),
                            _SettingSwitchRow(
                              title: 'إظهار الترجمة أسفل كل آية',
                              icon: Icons.translate_rounded,
                              value: settings.showTranslation,
                              palette: palette,
                              onChanged: (_) => notifier.toggleTranslation(),
                            ),
                            if (settings.showTranslation)
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(4, 2, 4, 10),
                                child: Row(
                                  children: [
                                    for (final opt in const [
                                      (
                                        lang: QuranTranslationLang.fr,
                                        label: 'الفرنسية',
                                      ),
                                      (
                                        lang: QuranTranslationLang.en,
                                        label: 'الإنجليزية',
                                      ),
                                      (
                                        lang: QuranTranslationLang.ru,
                                        label: 'الروسية',
                                      ),
                                    ])
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 3,
                                          ),
                                          child: _CompactLangPill(
                                            label: opt.label,
                                            selected:
                                                settings.translationLang ==
                                                    opt.lang,
                                            palette: palette,
                                            onTap: () => notifier
                                                .setTranslationLang(opt.lang),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            Divider(
                              height: 1,
                              color: palette.cardBorder.withValues(alpha: 0.7),
                            ),
                            _SettingSwitchRow(
                              title: 'ترجمة كلمة بكلمة',
                              icon: Icons.view_module_outlined,
                              value: settings.showWordByWord,
                              palette: palette,
                              onChanged: (_) => notifier.toggleWordByWord(),
                            ),
                            if (settings.showWordByWord)
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(4, 2, 4, 10),
                                child: Row(
                                  children: [
                                    for (final opt in const [
                                      (
                                        lang: QuranWbwLang.fr,
                                        label: 'الفرنسية',
                                      ),
                                      (
                                        lang: QuranWbwLang.en,
                                        label: 'الإنجليزية',
                                      ),
                                    ])
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 3,
                                          ),
                                          child: _CompactLangPill(
                                            label: opt.label,
                                            selected:
                                                settings.wbwLang == opt.lang,
                                            palette: palette,
                                            onTap: () =>
                                                notifier.setWbwLang(opt.lang),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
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
    );
  }
}

class _DirectionOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final QuranThemePalette palette;
  final VoidCallback onTap;

  const _DirectionOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? palette.accentGold.withValues(alpha: 0.24)
          : palette.softSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? palette.deepGold : palette.cardBorder,
          width: selected ? 1.3 : 0.9,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? palette.deepGold : palette.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTypography.uiBody(
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingSwitchRow extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool value;
  final QuranThemePalette palette;
  final ValueChanged<bool> onChanged;

  const _SettingSwitchRow({
    required this.title,
    required this.icon,
    required this.value,
    required this.palette,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 19, color: palette.deepGold),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: AppTypography.uiBody(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: palette.textPrimary,
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: palette.accentGold.withValues(alpha: 0.55),
            activeThumbColor: palette.deepGold,
            inactiveTrackColor: palette.isNightMode
                ? const Color(0xFF4F3438)
                : const Color(0xFFEBD9DE),
            inactiveThumbColor: palette.isNightMode
                ? const Color(0xFFBFA5A8)
                : const Color(0xFF9F8285),
            trackOutlineColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? Colors.transparent
                  : palette.goldBorder.withValues(alpha: 0.35),
            ),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _CompactLangPill extends StatelessWidget {
  final String label;
  final bool selected;
  final QuranThemePalette palette;
  final VoidCallback onTap;

  const _CompactLangPill({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? palette.deepGold
          : palette.sheetBackground.withValues(alpha: 0.6),
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? palette.deepGold : palette.cardBorder,
          width: selected ? 1.1 : 0.9,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.uiBody(
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? const Color(0xFFFFFCF5) : palette.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _PageThemeDot extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final bool selected;
  final Color borderColor;
  final Color textColor;
  final VoidCallback onTap;

  const _PageThemeDot({
    required this.label,
    required this.color,
    this.icon,
    required this.selected,
    required this.borderColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? borderColor
                : borderColor.withValues(alpha: 0.25),
            width: selected ? 1.6 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: borderColor.withValues(alpha: 0.45)),
              ),
              child: icon != null
                  ? Icon(icon, size: 11, color: borderColor)
                  : null,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.uiBody(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
