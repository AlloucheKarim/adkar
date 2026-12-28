import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/prayer_service.dart';
import '../../core/theme_service.dart';
import '../../core/transitions.dart';
import '../../core/utils.dart';
import 'notifications_settings_screen.dart';

/// نافذة مواقيت الصلاة بهوية أذكار المسلمة (نacre، وردي هادئ، وإطار ذهبي مزدوج).
class PrayerTimesSheet extends StatelessWidget {
  const PrayerTimesSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([PrayerService(), ThemeService()]),
      builder: (context, _) {
        final prayerService = PrayerService();
        final isNightMode = ThemeService().isNightMode;

        final bgColor = isNightMode
            ? const Color(0xFF2B1A19)
            : const Color(0xFFFFF9F7);
        final primaryColor = isNightMode
            ? const Color(0xFFF6EFE6)
            : const Color(0xFF4D342E);
        final secondaryColor = isNightMode
            ? const Color(0xFFCBB9A8)
            : const Color(0xFF7D5F57);
        final deepGold = isNightMode
            ? const Color(0xFFE6C98A)
            : const Color(0xFF9B7438);
        final goldBorder = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.55)
            : const Color(0xFFC9A66B).withValues(alpha: 0.72);
        final roseWash = isNightMode
            ? const Color(0xFF3C2524)
            : const Color(0xFFFDF0F2);

        final nextName = prayerService.nextPrayerName;
        final countdown = prayerService.formattedTimeUntilNextPrayer;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(
                top: BorderSide(color: goldBorder, width: 1.2),
                left: BorderSide(color: goldBorder, width: 0.8),
                right: BorderSide(color: goldBorder, width: 0.8),
              ),
            ),
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              child: Stack(
                children: [
                  if (!isNightMode)
                    Positioned(
                      top: -12,
                      left: -14,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 0.25,
                          child: Image.asset(
                            'assets/images/day_rose_corner.png',
                            width: 88,
                            height: 70,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // المقبض العلوي
                          Container(
                            width: 42,
                            height: 4,
                            decoration: BoxDecoration(
                              color: goldBorder.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // العنوان + الفاصل الزخرفي
                          Text(
                            'مَوَاقِيتُ الصَّلَاةِ'.preventOrphan(),
                            style: AppTypography.thuluth(
                              fontSize: 28,
                              color: primaryColor,
                            ).copyWith(height: 1.25),
                          ),
                          const SizedBox(height: 2),
                          Opacity(
                            opacity: isNightMode ? 0.72 : 0.85,
                            child: Image.asset(
                              'assets/images/divider.png',
                              width: 140,
                              height: 15,
                              fit: BoxFit.contain,
                            ),
                          ),

                          if (prayerService.hasData &&
                              nextName.isNotEmpty &&
                              countdown.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: roseWash,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: goldBorder.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 14,
                                    color: deepGold,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '$nextName $countdown',
                                    style: AppTypography.uiBody(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 14),

                          if (prayerService.isLoading)
                            Padding(
                              padding: const EdgeInsets.all(36),
                              child: CircularProgressIndicator(color: deepGold),
                            )
                          else if (prayerService.errorMessage != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.location_off_rounded,
                                    color: deepGold,
                                    size: 42,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    prayerService.errorMessage!,
                                    style: AppTypography.arabic(
                                      fontSize: 16,
                                    ).copyWith(color: primaryColor),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 14),
                                  ElevatedButton.icon(
                                    onPressed: () =>
                                        prayerService.fetchPrayerTimes(),
                                    icon: const Icon(Icons.refresh_rounded),
                                    label: Text(
                                      'إِعَادَةُ الْمُحَاوَلَةِ'.preventOrphan(),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: deepGold,
                                      foregroundColor: const Color(0xFFFFFCF5),
                                      shape: const StadiumBorder(),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else if (prayerService.hasData)
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: isNightMode
                                    ? const Color(0xFF231515)
                                        .withValues(alpha: 0.72)
                                    : Colors.white.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: goldBorder.withValues(alpha: 0.65),
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: goldBorder.withValues(alpha: 0.22),
                                    width: 0.75,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    for (final entry in const [
                                      (
                                        prayer: Prayer.fajr,
                                        icon: Icons.wb_twilight_rounded,
                                      ),
                                      (
                                        prayer: Prayer.sunrise,
                                        icon: Icons.wb_sunny_outlined,
                                      ),
                                      (
                                        prayer: Prayer.dhuhr,
                                        icon: Icons.light_mode_rounded,
                                      ),
                                      (
                                        prayer: Prayer.asr,
                                        icon: Icons.brightness_6_rounded,
                                      ),
                                      (
                                        prayer: Prayer.maghrib,
                                        icon: Icons.nights_stay_outlined,
                                      ),
                                      (
                                        prayer: Prayer.isha,
                                        icon: Icons.bedtime_rounded,
                                      ),
                                    ])
                                      _PrayerRow(
                                        prayer: entry.prayer,
                                        icon: entry.icon,
                                        isNightMode: isNightMode,
                                        primaryColor: primaryColor,
                                        secondaryColor: secondaryColor,
                                        deepGold: deepGold,
                                        goldBorder: goldBorder,
                                        roseWash: roseWash,
                                      ),
                                  ],
                                ),
                              ),
                            ),

                          const SizedBox(height: 16),

                          // زر تنبيهات الصلوات والأذكار
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  BookPageRoute(
                                    page: const NotificationsSettingsScreen(),
                                  ),
                                );
                              },
                              icon: Icon(
                                Icons.notifications_none_rounded,
                                size: 19,
                                color: deepGold,
                              ),
                              label: Text(
                                'تَنْبِيهَاتُ الصَّلَوَاتِ وَالْأَذْكَارِ',
                                style: AppTypography.uiBody(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: deepGold,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: roseWash,
                                side: BorderSide(color: goldBorder, width: 1.0),
                                shape: const StadiumBorder(),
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
        );
      },
    );
  }
}

class _PrayerRow extends StatelessWidget {
  final Prayer prayer;
  final IconData icon;
  final bool isNightMode;
  final Color primaryColor;
  final Color secondaryColor;
  final Color deepGold;
  final Color goldBorder;
  final Color roseWash;

  const _PrayerRow({
    required this.prayer,
    required this.icon,
    required this.isNightMode,
    required this.primaryColor,
    required this.secondaryColor,
    required this.deepGold,
    required this.goldBorder,
    required this.roseWash,
  });

  @override
  Widget build(BuildContext context) {
    final prayerService = PrayerService();
    final isNext = prayerService.nextPrayer == prayer;

    final rowBg = isNext
        ? LinearGradient(
            colors: isNightMode
                ? [
                    const Color(0xFF4A312F),
                    const Color(0xFF3E2925),
                  ]
                : [
                    const Color(0xFFFDF0F2),
                    const Color(0xFFFAF0DF),
                  ],
          )
        : null;

    final timeColor = isNext ? (isNightMode ? deepGold : primaryColor) : primaryColor;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        gradient: rowBg,
        borderRadius: BorderRadius.circular(14),
        border: isNext ? Border.all(color: goldBorder, width: 1.1) : null,
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isNext
                  ? (isNightMode
                      ? deepGold.withValues(alpha: 0.22)
                      : Colors.white.withValues(alpha: 0.85))
                  : roseWash.withValues(alpha: 0.8),
              shape: BoxShape.circle,
              border: Border.all(
                color: isNext
                    ? goldBorder
                    : goldBorder.withValues(alpha: 0.25),
                width: 0.8,
              ),
            ),
            child: Icon(
              icon,
              size: 17,
              color: isNext ? deepGold : secondaryColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                Text(
                  PrayerService.prayerNames[prayer] ?? '',
                  style: AppTypography.scheherazade(
                    fontSize: 20.5,
                    color: primaryColor,
                  ).copyWith(
                    fontWeight: isNext ? FontWeight.w700 : FontWeight.w500,
                    height: 1.25,
                  ),
                ),
                if (isNext) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: deepGold,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'الْقَادِمَةُ',
                      style: AppTypography.uiBody(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFFFCF5),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            prayerService.formatPrayerTime(prayer),
            style: AppTypography.phonetic(
              fontSize: 16,
              fontWeight: isNext ? FontWeight.w700 : FontWeight.w600,
              color: timeColor,
            ),
          ),
        ],
      ),
    );
  }
}
