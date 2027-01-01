import 'package:flutter/material.dart';
import '../../../core/utils.dart';
import '../../../core/design_system.dart';
import '../../../core/prayer_service.dart';
import '../prayer_times_sheet.dart';

class PrayerIndicator extends StatelessWidget {
  final bool isNightMode;

  const PrayerIndicator({super.key, required this.isNightMode});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: PrayerService(),
      builder: (context, _) {
        final prayerService = PrayerService();

        final bgColor = isNightMode
            ? const Color(0xFF4E342E).withValues(alpha: 0.7)
            : Colors.white.withValues(alpha: 0.7);
        final primaryColor = isNightMode
            ? const Color(0xFFF5F5DC)
            : const Color(0xFF5D4037);
        final accentColor = isNightMode
            ? const Color(0xFFE6C98A)
            : const Color(0xFF9F7534);

        // Don't show if no data and not loading
        if (!prayerService.hasData &&
            !prayerService.isLoading &&
            prayerService.errorMessage == null) {
          return const SizedBox.shrink();
        }

        return GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              builder: (context) => const PrayerTimesSheet(),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.5),
                width: 1,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                Icon(
                  isNightMode
                      ? Icons.nights_stay_outlined
                      : Icons.access_time_rounded,
                  size: 16,
                  color: accentColor,
                ),
                const SizedBox(width: 8),
                if (prayerService.isLoading)
                  Text(
                    'جَارِي التَّحْمِيل...'.preventOrphan(),
                    style: AppTypography.arabic(
                      fontSize: 14,
                    ).copyWith(color: primaryColor.withValues(alpha: 0.7)),
                  )
                else if (prayerService.errorMessage != null)
                  Text(
                    'اضْغَطِي لِتَحْدِيد الْمَوْقِع'.preventOrphan(),
                    style: AppTypography.arabic(
                      fontSize: 14,
                    ).copyWith(color: primaryColor.withValues(alpha: 0.7)),
                  )
                else if (prayerService.hasData)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: prayerService.nextPrayerName,
                          style: AppTypography.arabic(fontSize: 14).copyWith(
                            color: accentColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const WidgetSpan(child: SizedBox(width: 6)),
                        TextSpan(
                          text: 'بَعْدَ'.preventOrphan(),
                          style: AppTypography.arabic(
                            fontSize: 13.5,
                          ).copyWith(color: primaryColor),
                        ),
                        const WidgetSpan(child: SizedBox(width: 7)),
                        TextSpan(
                          text: prayerService.formattedTimeUntilNextPrayer,
                          style: AppTypography.arabic(fontSize: 14).copyWith(
                            color: accentColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(width: 6),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: accentColor.withValues(alpha: 0.7),
                ),
              ],
            ),
            ),
          ),
        );
      },
    );
  }
}
