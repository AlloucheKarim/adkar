import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design_system.dart';
import '../../../../core/theme_service.dart';
import '../../../../shared/scaffold_with_background.dart';
import '../../data/services/warsh_page_service.dart';
import '../providers/quran_providers.dart';
import '../widgets/quran_theme_palette.dart';
import '../widgets/quran_vintage_chrome.dart';
import '../widgets/tajweed_text_parser.dart';

/// شاشة `منهج المصحف` : دليل ألوان أحكام التجويد الرسمية (حفص أو ورش حسب المصحف المفعّل).
class TajweedLegendScreen extends ConsumerWidget {
  const TajweedLegendScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWarsh = ref.watch(
      quranReadingSettingsProvider.select((s) => s.isWarsh),
    );

    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, _) {
        final palette = QuranThemePalette(ThemeService().isNightMode);
        final itemCount = isWarsh
            ? WarshPageService.ahkamClasses.length + 1
            : TajweedTextParser.legendRules.length + 1;

        return ScaffoldWithBackground(
          body: SafeArea(
            child: Column(
              children: [
                QuranVintageHeader(
                  palette: palette,
                  title: isWarsh
                      ? 'دَلِيلُ أَلْوَانِ التَّجْوِيدِ • وَرْشٌ'
                      : 'دَلِيلُ أَلْوَانِ التَّجْوِيدِ',
                  fontSize: isWarsh ? 22 : 25,
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    itemCount: itemCount,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return QuranDoubleGoldCard(
                          palette: palette,
                          backgroundColor: palette.softSurface,
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              QuranGoldMedallion(
                                palette: palette,
                                icon: Icons.palette_outlined,
                                size: 40,
                                iconSize: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  isWarsh
                                      ? 'تُلوَّن حروف التجويد برواية ورش عن نافع من طريق الأزرق مباشرةً من بيانات أحكام التجويد (QUD / open-quran-view) دون أي تغيير في نص المصحف أو الحركات.'
                                      : 'تُلوَّن حروف التجويد مباشرةً من بيانات القرآن الرسمية دون أي تغيير في الرسم العثماني أو الحركات.',
                                  textDirection: TextDirection.rtl,
                                  style: AppTypography.uiBody(
                                    fontSize: 13.5,
                                    color: palette.textPrimary,
                                  ).copyWith(height: 1.55),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      final String nameAr;
                      final String descriptionAr;
                      final Color displayColor;

                      if (isWarsh) {
                        final rule = WarshPageService.ahkamClasses[index - 1];
                        nameAr = rule.labelAr;
                        descriptionAr = rule.descriptionAr;
                        displayColor = palette.isNightMode
                            ? rule.darkColor
                            : rule.color;
                      } else {
                        final rule = TajweedTextParser.legendRules[index - 1];
                        nameAr = rule.nameAr;
                        descriptionAr = rule.descriptionAr;
                        displayColor = TajweedTextParser.colorForRule(
                          rule.cssClass,
                          isNightMode: palette.isNightMode,
                        );
                      }

                      return QuranDoubleGoldCard(
                        palette: palette,
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              margin: const EdgeInsets.only(top: 2),
                              decoration: BoxDecoration(
                                color: displayColor.withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: displayColor.withValues(alpha: 0.65),
                                  width: 1.2,
                                ),
                              ),
                              child: Center(
                                child: Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: displayColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nameAr,
                                    style: AppTypography.uiBody(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: displayColor,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    descriptionAr,
                                    style: AppTypography.uiBody(
                                      fontSize: 13,
                                      color: palette.textSecondary,
                                    ).copyWith(height: 1.5),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
