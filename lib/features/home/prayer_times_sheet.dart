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

                          if (prayerService.hasData) ...[
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  prayerService.isManualLocation
                                      ? Icons.push_pin_outlined
                                      : Icons.location_on_outlined,
                                  size: 13,
                                  color: secondaryColor,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    prayerService.locationDisplayLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.uiBody(
                                      fontSize: 11.5,
                                      color: secondaryColor,
                                    ),
                                  ),
                                ),
                              ],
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

                          if (prayerService.hasData) ...[
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  prayerService.isUsingApi
                                      ? Icons.cloud_done_outlined
                                      : Icons.offline_pin_outlined,
                                  size: 13,
                                  color: secondaryColor,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    '${prayerService.method.labelAr} • ${prayerService.sourceLabelAr}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.uiBody(
                                      fontSize: 11,
                                      color: secondaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],

                          const SizedBox(height: 14),

                          // أزرار تنبيهات الصلوات + ضبط طريقة الحساب والتوقيت
                          Row(
                            children: [
                              Expanded(
                                flex: 6,
                                child: SizedBox(
                                  height: 46,
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.pop(context);
                                      Navigator.push(
                                        context,
                                        BookPageRoute(
                                          page:
                                              const NotificationsSettingsScreen(),
                                        ),
                                      );
                                    },
                                    icon: Icon(
                                      Icons.notifications_none_rounded,
                                      size: 18,
                                      color: deepGold,
                                    ),
                                    label: Text(
                                      'التَّنْبِيهَاتُ',
                                      style: AppTypography.uiBody(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: deepGold,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: roseWash,
                                      side: BorderSide(
                                        color: goldBorder,
                                        width: 1.0,
                                      ),
                                      shape: const StadiumBorder(),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 5,
                                child: SizedBox(
                                  height: 46,
                                  child: OutlinedButton.icon(
                                    onPressed: () => showModalBottomSheet<void>(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (_) =>
                                          const _PrayerSettingsSheet(),
                                    ),
                                    icon: Icon(
                                      Icons.tune_rounded,
                                      size: 18,
                                      color: deepGold,
                                    ),
                                    label: Text(
                                      'ضَبْطُ التَّوْقِيتِ',
                                      style: AppTypography.uiBody(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: deepGold,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: roseWash,
                                      side: BorderSide(
                                        color: goldBorder,
                                        width: 1.0,
                                      ),
                                      shape: const StadiumBorder(),
                                    ),
                                  ),
                                ),
                              ),
                            ],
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

class _PrayerSettingsSheet extends StatefulWidget {
  const _PrayerSettingsSheet();

  @override
  State<_PrayerSettingsSheet> createState() => _PrayerSettingsSheetState();
}

class _PrayerSettingsSheetState extends State<_PrayerSettingsSheet> {
  final TextEditingController _cityController = TextEditingController();
  List<PrayerCityOption> _cityResults = const [];
  bool _searchingCity = false;
  bool _searchedOnce = false;

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _searchCities() async {
    final query = _cityController.text.trim();
    if (query.length < 2) return;
    setState(() {
      _searchingCity = true;
      _searchedOnce = true;
    });
    final results = await PrayerService().searchCities(query);
    if (!mounted) return;
    setState(() {
      _cityResults = results;
      _searchingCity = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([PrayerService(), ThemeService()]),
      builder: (context, _) {
        final service = PrayerService();
        final isNightMode = ThemeService().isNightMode;
        final bgColor =
            isNightMode ? const Color(0xFF2B1A19) : const Color(0xFFFFF9F7);
        final primaryColor =
            isNightMode ? const Color(0xFFF6EFE6) : const Color(0xFF4D342E);
        final secondaryColor =
            isNightMode ? const Color(0xFFCBB9A8) : const Color(0xFF7D5F57);
        final deepGold =
            isNightMode ? const Color(0xFFE6C98A) : const Color(0xFF9B7438);
        final goldBorder = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.55)
            : const Color(0xFFC9A66B).withValues(alpha: 0.72);
        final roseWash =
            isNightMode ? const Color(0xFF3C2524) : const Color(0xFFFDF0F2);

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.88,
              ),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(color: goldBorder, width: 1.0),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: goldBorder.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                      child: Row(
                        children: [
                          Icon(Icons.tune_rounded, size: 19, color: deepGold),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'ضَبْطُ مَوَاقِيتِ الصَّلَاةِ',
                              style: AppTypography.header(
                                fontSize: 18,
                                color: primaryColor,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.close_rounded,
                              color: secondaryColor,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
                        children: [
                          // اختيار المدينة يدوياً أو استخدام GPS
                          Text(
                            'الموقع الحالي: ${service.locationDisplayLabel}',
                            style: AppTypography.uiBody(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: deepGold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _cityController,
                                  textInputAction: TextInputAction.search,
                                  onSubmitted: (_) => _searchCities(),
                                  style: AppTypography.uiBody(
                                    fontSize: 13.5,
                                    color: primaryColor,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'ابحثي عن مدينة (مثل Lyon, Alger)...',
                                    hintStyle: AppTypography.uiBody(
                                      fontSize: 12,
                                      color: secondaryColor.withValues(
                                        alpha: 0.75,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: roseWash,
                                    isDense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(
                                        color: goldBorder.withValues(alpha: 0.5),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(
                                        color: goldBorder.withValues(alpha: 0.45),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(color: deepGold),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                height: 42,
                                child: ElevatedButton(
                                  onPressed:
                                      _searchingCity ? null : _searchCities,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: deepGold,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                  ),
                                  child: _searchingCity
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.search_rounded,
                                          size: 20,
                                        ),
                                ),
                              ),
                            ],
                          ),
                          if (service.isManualLocation)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () async {
                                  setState(() {
                                    _cityResults = const [];
                                    _searchedOnce = false;
                                    _cityController.clear();
                                  });
                                  await service.useAutoGpsLocation();
                                },
                                icon: Icon(
                                  Icons.my_location_rounded,
                                  size: 16,
                                  color: deepGold,
                                ),
                                label: Text(
                                  'العودة إلى الموقع التلقائي (GPS)',
                                  style: AppTypography.uiBody(
                                    fontSize: 12,
                                    color: deepGold,
                                  ),
                                ),
                              ),
                            ),
                          if (_cityResults.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 8),
                              decoration: BoxDecoration(
                                color: roseWash,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: goldBorder.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Column(
                                children: _cityResults
                                    .map(
                                      (city) => ListTile(
                                        dense: true,
                                        leading: Icon(
                                          Icons.location_on_outlined,
                                          size: 18,
                                          color: deepGold,
                                        ),
                                        title: Text(
                                          city.displayLabel,
                                          style: AppTypography.uiBody(
                                            fontSize: 13,
                                            color: primaryColor,
                                          ),
                                        ),
                                        onTap: () async {
                                          setState(() {
                                            _cityResults = const [];
                                            _searchedOnce = false;
                                            _cityController.clear();
                                          });
                                          await service.setManualCity(city);
                                        },
                                      ),
                                    )
                                    .toList(growable: false),
                              ),
                            )
                          else if (_searchedOnce && !_searchingCity)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                'لم يتم العثور على مدينة مطابقة.',
                                style: AppTypography.uiBody(
                                  fontSize: 12,
                                  color: secondaryColor,
                                ),
                              ),
                            ),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 6),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            activeThumbColor: deepGold,
                            title: Text(
                              'كشف تلقائي للطريقة حسب الموقع',
                              style: AppTypography.uiBody(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: primaryColor,
                              ),
                            ),
                            subtitle: Text(
                              service.method.labelAr,
                              style: AppTypography.uiBody(
                                fontSize: 12,
                                color: secondaryColor,
                              ),
                            ),
                            value: service.useAutoMethod,
                            onChanged: (v) => service.setCalculationMethod(
                              v ? null : service.method,
                              auto: v,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'طريقة الحساب (مع معاينة الفجر والعشاء)',
                            style: AppTypography.uiBody(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: deepGold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final m in PrayerCalcMethod.values)
                            Builder(
                              builder: (context) {
                                final selected = !service.useAutoMethod &&
                                    service.method == m;
                                final activeAuto = service.useAutoMethod &&
                                    service.method == m;
                                final preview = service.previewFajrIsha(m);
                                return InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => service.setCalculationMethod(
                                    m,
                                    auto: false,
                                  ),
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 6),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? deepGold.withValues(alpha: 0.16)
                                          : roseWash,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: selected
                                            ? deepGold
                                            : (activeAuto
                                                ? deepGold.withValues(
                                                    alpha: 0.65,
                                                  )
                                                : goldBorder.withValues(
                                                    alpha: 0.35,
                                                  )),
                                        width: selected ? 1.2 : 0.8,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          selected || activeAuto
                                              ? Icons.radio_button_checked
                                              : Icons.radio_button_off,
                                          size: 18,
                                          color: selected || activeAuto
                                              ? deepGold
                                              : secondaryColor,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            m.labelAr,
                                            style: AppTypography.uiBody(
                                              fontSize: 12.5,
                                              fontWeight: selected || activeAuto
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: primaryColor,
                                            ),
                                          ),
                                        ),
                                        if (preview != null)
                                          Directionality(
                                            textDirection: TextDirection.ltr,
                                            child: Text(
                                              '${preview.fajr} / ${preview.isha}',
                                              style: AppTypography.phonetic(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: selected || activeAuto
                                                    ? deepGold
                                                    : secondaryColor,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                        const SizedBox(height: 16),
                        Text(
                          'مذهب صلاة العصر',
                          style: AppTypography.uiBody(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: deepGold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: Center(
                                  child: Text(
                                    'الشافعي / المالكي / الحنبلي',
                                    style: AppTypography.uiBody(
                                      fontSize: 11.5,
                                      color: service.madhab == Madhab.shafi
                                          ? Colors.white
                                          : primaryColor,
                                    ),
                                  ),
                                ),
                                selected: service.madhab == Madhab.shafi,
                                selectedColor: deepGold,
                                backgroundColor: roseWash,
                                onSelected: (_) =>
                                    service.setMadhab(Madhab.shafi),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ChoiceChip(
                                label: Center(
                                  child: Text(
                                    'الحنفي',
                                    style: AppTypography.uiBody(
                                      fontSize: 11.5,
                                      color: service.madhab == Madhab.hanafi
                                          ? Colors.white
                                          : primaryColor,
                                    ),
                                  ),
                                ),
                                selected: service.madhab == Madhab.hanafi,
                                selectedColor: deepGold,
                                backgroundColor: roseWash,
                                onSelected: (_) =>
                                    service.setMadhab(Madhab.hanafi),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'تعديل يدوي بالدقائق (لمطابقة المسجد)',
                                style: AppTypography.uiBody(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: deepGold,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: service.resetAllOffsets,
                              child: Text(
                                'إعادة الضبط',
                                style: AppTypography.uiBody(
                                  fontSize: 11.5,
                                  color: secondaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        for (final p in const [
                          Prayer.fajr,
                          Prayer.sunrise,
                          Prayer.dhuhr,
                          Prayer.asr,
                          Prayer.maghrib,
                          Prayer.isha,
                        ])
                          _OffsetRow(
                            prayer: p,
                            offset: service.getOffsetMinutes(p),
                            primaryColor: primaryColor,
                            deepGold: deepGold,
                            roseWash: roseWash,
                            goldBorder: goldBorder,
                            onChanged: (v) => service.setMinuteOffset(p, v),
                          ),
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

class _OffsetRow extends StatelessWidget {
  final Prayer prayer;
  final int offset;
  final Color primaryColor;
  final Color deepGold;
  final Color roseWash;
  final Color goldBorder;
  final ValueChanged<int> onChanged;

  const _OffsetRow({
    required this.prayer,
    required this.offset,
    required this.primaryColor,
    required this.deepGold,
    required this.roseWash,
    required this.goldBorder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final label = offset == 0
        ? '0 د'
        : (offset > 0 ? '+$offset د' : '$offset د');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              PrayerService.prayerNames[prayer] ?? '',
              style: AppTypography.scheherazade(
                fontSize: 18,
                color: primaryColor,
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.remove_circle_outline_rounded, color: deepGold),
            onPressed: offset <= -10 ? null : () => onChanged(offset - 1),
          ),
          Container(
            width: 58,
            padding: const EdgeInsets.symmetric(vertical: 4),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: roseWash,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: goldBorder.withValues(alpha: 0.45)),
            ),
            child: Text(
              label,
              style: AppTypography.uiBody(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: offset == 0 ? primaryColor : deepGold,
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.add_circle_outline_rounded, color: deepGold),
            onPressed: offset >= 10 ? null : () => onChanged(offset + 1),
          ),
        ],
      ),
    );
  }
}
