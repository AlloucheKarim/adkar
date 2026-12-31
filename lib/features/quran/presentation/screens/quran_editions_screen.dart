import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/storage/quran_preferences_store.dart';
import '../../../../core/theme_service.dart';
import '../../../../core/transitions.dart';
import '../../../../shared/scaffold_with_background.dart';
import '../../data/services/warsh_page_service.dart';
import '../providers/quran_providers.dart';
import '../widgets/quran_theme_palette.dart';
import '../widgets/quran_vintage_chrome.dart';
import 'tajweed_legend_screen.dart';

/// شاشة `المصاحف` : التبديل بين مصاحف حفص عن عاصم ومصاحف ورش عن نافع
/// (مصحف التجويد الملوّن أو المصحف الكلاسيكي لكل رواية).
class QuranEditionsScreen extends ConsumerWidget {
  const QuranEditionsScreen({super.key});

  Future<void> _selectEdition(
    BuildContext context,
    WidgetRef ref, {
    required MushafRiwaya riwaya,
    required bool showTajweed,
    required String snackLabel,
  }) async {
    if (riwaya == MushafRiwaya.warsh) {
      await WarshPageService.instance.ensureInitialized();
    }
    await ref.read(quranReadingSettingsProvider.notifier).setEdition(
          riwaya: riwaya,
          showTajweed: showTajweed,
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text('تم تفعيل: $snackLabel'),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(quranReadingSettingsProvider);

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
                  title: 'الْمَصَاحِفُ',
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    children: [
                      _RiwayaSectionHeader(
                        palette: palette,
                        title: 'حفص عن عاصم',
                        subtitle: 'مصحف المدينة المنورة (6236 آية)',
                      ),
                      const SizedBox(height: 8),
                      _EditionCard(
                        palette: palette,
                        title: 'مصحف التجويد الملوّن (حفص)',
                        subtitle:
                            'مصحف المدينة بـ 15 سطراً مع إبراز أحكام التجويد بالألوان الرسمية (QCF v4) في الوضعين النهاري والليلي.',
                        isSelected: !settings.isWarsh && settings.showTajweed,
                        badge: 'حفص • تجويد',
                        icon: Icons.palette_outlined,
                        onTap: () => _selectEdition(
                          context,
                          ref,
                          riwaya: MushafRiwaya.hafs,
                          showTajweed: true,
                          snackLabel: 'مصحف التجويد الملوّن (حفص)',
                        ),
                      ),
                      const SizedBox(height: 10),
                      _EditionCard(
                        palette: palette,
                        title: 'المصحف العثماني الكلاسيكي (حفص)',
                        subtitle:
                            'عرض هادئ وبسيط بالرسم العثماني بـ 15 سطراً (QCF v2) دون تلوين الأحكام للتركيز والتدبّر.',
                        isSelected: !settings.isWarsh && !settings.showTajweed,
                        badge: 'حفص • كلاسيكي',
                        icon: Icons.auto_stories_rounded,
                        onTap: () => _selectEdition(
                          context,
                          ref,
                          riwaya: MushafRiwaya.hafs,
                          showTajweed: false,
                          snackLabel: 'المصحف العثماني الكلاسيكي (حفص)',
                        ),
                      ),
                      const SizedBox(height: 20),
                      _RiwayaSectionHeader(
                        palette: palette,
                        title: 'ورش عن نافع',
                        subtitle: 'طريق الأزرق • 604 صفحات (6214 آية) • يعمل دون إنترنت',
                      ),
                      const SizedBox(height: 8),
                      _EditionCard(
                        palette: palette,
                        title: 'مصحف التجويد الملوّن (ورش)',
                        subtitle:
                            'كامل الصفحات الـ 604 برواية ورش عن نافع بخط Noto Naskh واضح وألوان أحكام التجويد (تقليل، نقل، إبدال، مدود، غنة…) دون اتصال.',
                        isSelected: settings.isWarsh && settings.showTajweed,
                        badge: 'ورش • تجويد',
                        icon: Icons.palette_rounded,
                        onTap: () => _selectEdition(
                          context,
                          ref,
                          riwaya: MushafRiwaya.warsh,
                          showTajweed: true,
                          snackLabel: 'مصحف التجويد الملوّن (ورش عن نافع)',
                        ),
                      ),
                      const SizedBox(height: 10),
                      _EditionCard(
                        palette: palette,
                        title: 'مصحف ورش الكلاسيكي',
                        subtitle:
                            'كامل الصفحات الـ 604 برواية ورش عن نافع بخط Noto Naskh هادئ وبدون ألوان تجويد لقراءة مركّزة.',
                        isSelected: settings.isWarsh && !settings.showTajweed,
                        badge: 'ورش • كلاسيكي',
                        icon: Icons.menu_book_rounded,
                        onTap: () => _selectEdition(
                          context,
                          ref,
                          riwaya: MushafRiwaya.warsh,
                          showTajweed: false,
                          snackLabel: 'مصحف ورش الكلاسيكي',
                        ),
                      ),
                      const SizedBox(height: 20),
                      QuranDoubleGoldCard(
                        palette: palette,
                        backgroundColor: palette.softSurface,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        onTap: () => Navigator.push(
                          context,
                          BookPageRoute(page: const TajweedLegendScreen()),
                        ),
                        child: Row(
                          children: [
                            QuranGoldMedallion(
                              palette: palette,
                              icon: Icons.color_lens_outlined,
                              size: 40,
                              iconSize: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'دليل ألوان التجويد',
                                    style: AppTypography.uiBody(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    settings.isWarsh
                                        ? 'معاني ألوان أحكام رواية ورش عن نافع'
                                        : 'تعرّفي على معاني الألوان والأحكام المعتمدة',
                                    style: AppTypography.uiBody(
                                      fontSize: 12,
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Icon(
                                Icons.chevron_left_rounded,
                                color: palette.deepGold,
                              ),
                            ),
                          ],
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

class _RiwayaSectionHeader extends StatelessWidget {
  final QuranThemePalette palette;
  final String title;
  final String subtitle;

  const _RiwayaSectionHeader({
    required this.palette,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.header(
              fontSize: 16.5,
              color: palette.textPrimary,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            subtitle,
            style: AppTypography.uiBody(
              fontSize: 11.5,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _EditionCard extends StatelessWidget {
  final QuranThemePalette palette;
  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _EditionCard({
    required this.palette,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return QuranDoubleGoldCard(
      palette: palette,
      highlighted: isSelected,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          QuranGoldMedallion(
            palette: palette,
            icon: icon,
            size: 48,
            iconSize: 22,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? palette.deepGold
                            : palette.accentGold.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        badge,
                        style: AppTypography.uiBody(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : palette.deepGold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (isSelected)
                      Icon(
                        Icons.check_circle_rounded,
                        color: palette.deepGold,
                        size: 21,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: AppTypography.uiBody(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: AppTypography.uiBody(
                    fontSize: 12.5,
                    color: palette.textSecondary,
                  ).copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
