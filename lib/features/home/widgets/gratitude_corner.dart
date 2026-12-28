import 'package:flutter/material.dart';
import '../../../core/design_system.dart';
import '../../../core/gratitude_service.dart';
import '../../../core/transitions.dart';
import '../../../core/utils.dart';
import '../../../core/app_image_helper.dart';
import '../gratitude_screen.dart';

class GratitudeCorner extends StatelessWidget {
  final bool isNightMode;
  const GratitudeCorner({super.key, this.isNightMode = false});

  @override
  Widget build(BuildContext context) {
    final goldOuter = isNightMode
        ? const Color(0xFFE6C98A).withValues(alpha: 0.58)
        : const Color(0xFFC99D62).withValues(alpha: 0.62);
    final goldInner = isNightMode
        ? const Color(0xFFE6C98A).withValues(alpha: 0.20)
        : const Color(0xFFE6C98A).withValues(alpha: 0.34);

    return ListenableBuilder(
      listenable: GratitudeService(),
      builder: (context, child) {
        final todaysEntry = GratitudeService().getTodaysEntry();

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            color: isNightMode
                ? const Color(0xFF2B1A19).withValues(alpha: 0.48)
                : const Color(0xFFFFFCF7).withValues(alpha: 0.60),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: goldOuter, width: 1.15),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFC09D63).withValues(
                  alpha: isNightMode ? 0.08 : 0.12,
                ),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(3),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: goldInner, width: 0.7),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      color: const Color(0xFFE6C98A).withValues(alpha: 0.85),
                      size: 15,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'رُكْن الِامْتِنَان'.stripKasraFromShadda(),
                      style: AppTypography.thuluth(fontSize: 22).copyWith(
                        color: isNightMode
                            ? const Color(0xFFF5F5DC)
                            : const Color(0xFF5D4037),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      Icons.auto_awesome,
                      color: const Color(0xFFE6C98A).withValues(alpha: 0.85),
                      size: 15,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (todaysEntry != null) ...[
                  if (todaysEntry.content.isNotEmpty)
                    Text(
                      '"${todaysEntry.content.preventOrphan()}"',
                      textAlign: TextAlign.center,
                      style: AppTypography.arabic(fontSize: 17).copyWith(
                        color: isNightMode
                            ? const Color(0xFFE6C98A)
                            : const Color(0xFF8D6E63),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  if (todaysEntry.imagePaths.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 68,
                      child: ListView.builder(
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        itemCount: todaysEntry.imagePaths.length,
                        itemBuilder: (ctx, idx) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFE6C98A)
                                    .withValues(alpha: 0.5),
                                width: 1.5,
                              ),
                            ),
                            child: AppImageHelper.buildWidget(
                              todaysEntry.imagePaths[idx],
                              width: 64,
                              height: 64,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ] else
                  Text(
                    'مَا هِيَ النِّعْمَةُ الَّتِي تَوَدِّينَ شُكْرَ اللَّهِ عَلَيْهَا الْيَوْمَ؟'
                        .preventOrphan(),
                    textAlign: TextAlign.center,
                    style: AppTypography.arabic(fontSize: 15).copyWith(
                      color: isNightMode
                          ? const Color(0xFFF5F5DC).withValues(alpha: 0.88)
                          : const Color(0xFF8D6E63).withValues(alpha: 0.78),
                    ),
                  ),
                const SizedBox(height: 14),
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    BookPageRoute(page: const GratitudeScreen()),
                  ),
                  icon: const Icon(
                    Icons.edit_note,
                    color: Color(0xFFC09D63),
                    size: 20,
                  ),
                  label: Text(
                    todaysEntry != null
                        ? 'تَحْدِيث خَاطِرَتِك'
                        : 'اكْتُبِي خَاطِرَتِك',
                    style: AppTypography.header(
                      fontSize: 14,
                      color: const Color(0xFFC09D63),
                    ),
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
