import 'package:flutter/material.dart';

import '../../../../core/design_system.dart';
import '../../../../core/theme_service.dart';
import '../../../../shared/scaffold_with_background.dart';
import '../widgets/quran_theme_palette.dart';
import '../widgets/quran_vintage_chrome.dart';
import '../widgets/tajweed_text_parser.dart';

/// شاشة `منهج المصحف` : دليل ألوان أحكام التجويد الرسمية.
class TajweedLegendScreen extends StatelessWidget {
  const TajweedLegendScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  title: 'دَلِيلُ أَلْوَانِ التَّجْوِيدِ',
                  fontSize: 25,
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    itemCount: TajweedTextParser.legendRules.length + 1,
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
                                  'تُلوَّن حروف التجويد مباشرةً من بيانات القرآن الرسمية دون أي تغيير في الرسم العثماني أو الحركات.',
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

                      final rule = TajweedTextParser.legendRules[index - 1];
                      final displayColor = TajweedTextParser.colorForRule(
                        rule.cssClass,
                        isNightMode: palette.isNightMode,
                      );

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
                                    rule.nameAr,
                                    style: AppTypography.uiBody(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: displayColor,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    rule.descriptionAr,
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
