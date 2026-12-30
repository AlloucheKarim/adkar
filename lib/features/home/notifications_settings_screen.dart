import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/notification_service.dart';
import '../../core/prayer_service.dart';
import '../../core/theme_service.dart';
import '../../shared/scaffold_with_background.dart';

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  State<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends State<NotificationsSettingsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;

  static const List<Prayer> _prayers = [
    Prayer.fajr,
    Prayer.dhuhr,
    Prayer.asr,
    Prayer.maghrib,
    Prayer.isha,
  ];

  static const List<({int minutes, String label})> _leadOptions = [
    (minutes: 0, label: 'عِنْدَ الْأَذَانِ'),
    (minutes: 5, label: '5 دَقَائِقَ'),
    (minutes: 10, label: '10 دَقَائِقَ'),
    (minutes: 15, label: '15 دَقِيقَةً'),
  ];

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    NotificationService().refreshPermissionStatus();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  Widget _staggered(int index, Widget child) {
    final start = (index * 0.08).clamp(0.0, 0.45);
    final end = (start + 0.48).clamp(0.0, 1.0);
    final anim = CurvedAnimation(
      parent: _entryController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  void _showSnack(String message, {bool isWarning = false}) {
    final isNightMode = ThemeService().isNightMode;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          backgroundColor: isWarning
              ? (isNightMode
                  ? const Color(0xFF5D3A3E)
                  : const Color(0xFF8A4A52))
              : (isNightMode
                  ? const Color(0xFF4A332D)
                  : const Color(0xFF6B4C3B)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: const Color(0xFFE6C98A).withValues(alpha: 0.45),
            ),
          ),
          content: Text(
            message,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTypography.uiBody(
              fontSize: 13.5,
              color: const Color(0xFFFFFBF3),
            ),
          ),
        ),
      );
  }

  Future<void> _handleToggle(
    Future<bool> Function(bool) action,
    bool value,
  ) async {
    final ok = await action(value);
    if (!mounted) return;
    if (value && !ok && !kIsWeb) {
      _showSnack(
        'يُرْجَى السَّمَاحُ بِالْإِشْعَارَاتِ مِنْ إِعْدَادَاتِ الْجِهَازِ',
        isWarning: true,
      );
    }
  }

  Future<void> _pickTime({
    required TimeOfDay initialTime,
    required ValueChanged<TimeOfDay> onSelected,
  }) async {
    final isNightMode = ThemeService().isNightMode;
    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (ctx, child) {
        final base = isNightMode ? ThemeData.dark() : ThemeData.light();
        return Theme(
          data: base.copyWith(
            colorScheme: base.colorScheme.copyWith(
              primary: isNightMode
                  ? const Color(0xFFD2AB67)
                  : const Color(0xFFB58A48),
              onPrimary: const Color(0xFFFFFCF5),
              surface: isNightMode
                  ? const Color(0xFF33201E)
                  : const Color(0xFFFFFCF8),
              onSurface: isNightMode
                  ? const Color(0xFFF5F5DC)
                  : const Color(0xFF5D4037),
            ),
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          ),
        );
      },
    );
    if (picked != null && mounted) {
      onSelected(picked);
    }
  }

  Future<void> _sendPreview() async {
    if (kIsWeb) {
      _showSnack(
        'نسيم طمأنينة لقلبك 🌸 — هكذا ستصلك التذكيرات اللطيفة على الهاتف.',
      );
      return;
    }
    final sent = await NotificationService().sendTestNotification();
    if (!mounted) return;
    if (sent) {
      _showSnack('تم إرسال تنبيه تجريبي لطيف ✨');
    } else {
      _showSnack(
        'يرجى السماح بالإشعارات أولا',
        isWarning: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        ThemeService(),
        NotificationService(),
        PrayerService(),
      ]),
      builder: (context, _) {
        final isNightMode = ThemeService().isNightMode;
        final notif = NotificationService();
        final prayerService = PrayerService();

        final primaryColor =
            isNightMode ? const Color(0xFFF5F5DC) : const Color(0xFF5D4037);
        final secondaryColor = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.88)
            : const Color(0xFF8D6E63);
        final goldOuter = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.54)
            : const Color(0xFFC9A66B).withValues(alpha: 0.65);
        final goldInner = isNightMode
            ? const Color(0xFFE6C98A).withValues(alpha: 0.16)
            : const Color(0xFFE6C98A).withValues(alpha: 0.34);

        return ScaffoldWithBackground(
          appBar: AppBar(
            title: Text(
              'تَنْبِيهَاتِي اللَّطِيفَةُ',
              style: AppTypography.thuluth(fontSize: 26).copyWith(
                color: primaryColor,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: BackButton(color: primaryColor),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 30),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // الفاصل الذهبي والبطاقة الترحيبية
                      _staggered(
                        0,
                        Column(
                          children: [
                            Image.asset(
                              'assets/images/divider.png',
                              width: 210,
                              height: 24,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 10),
                            _VintageCard(
                              isNightMode: isNightMode,
                              goldOuter: goldOuter,
                              goldInner: goldInner,
                              padding: const EdgeInsets.all(16),
                              child: Directionality(
                                textDirection: TextDirection.rtl,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: const Color(0xFFF4C6D7)
                                                .withValues(
                                              alpha: isNightMode ? 0.18 : 0.42,
                                            ),
                                            border: Border.all(
                                              color: goldOuter.withValues(
                                                alpha: 0.55,
                                              ),
                                              width: 0.9,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons
                                                .notifications_active_outlined,
                                            color: isNightMode
                                                ? const Color(0xFFE6C98A)
                                                : const Color(0xFF9E6A77),
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'تَذْكِيرٌ هَادِئٌ يُرَافِقُكِ دُونَ إِزْعَاجٍ',
                                                style: AppTypography.header(
                                                  fontSize: 16.5,
                                                  color: primaryColor,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                kIsWeb
                                                    ? 'تُحْفَظُ تَفْضِيلَاتُكِ هُنَا وَتَعْمَلُ التَّنْبِيهَاتُ عَلَى Android وَ iOS.'
                                                    : 'رَسَائِلُ دَافِئَةٌ تَعْمَلُ حَتَّى دُونَ اتِّصَالٍ بِالْإِنْتَرْنِتِ.',
                                                style: AppTypography.uiBody(
                                                  fontSize: 12.5,
                                                  color: secondaryColor,
                                                ).copyWith(height: 1.35),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (kDebugMode) ...[
                                      const SizedBox(height: 14),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 42,
                                        child: OutlinedButton.icon(
                                          onPressed: _sendPreview,
                                          icon: Icon(
                                            Icons.auto_awesome_outlined,
                                            size: 17,
                                            color: isNightMode
                                                ? const Color(0xFFE6C98A)
                                                : const Color(0xFF8B652E),
                                          ),
                                          label: Text(
                                            'تَجْرِبَةُ تَنْبِيهٍ لَطِيفٍ',
                                            style: AppTypography.uiBody(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                              color: isNightMode
                                                  ? const Color(0xFFE6C98A)
                                                  : const Color(0xFF7A5626),
                                            ),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            backgroundColor: isNightMode
                                                ? const Color(0xFFE6C98A)
                                                    .withValues(alpha: 0.08)
                                                : const Color(0xFFF9F1E4)
                                                    .withValues(alpha: 0.72),
                                            side: BorderSide(
                                              color: goldOuter.withValues(
                                                alpha: 0.70,
                                              ),
                                              width: 1.0,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(18),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // القسم الأول: تنبيهات الصلوات
                      _staggered(
                        1,
                        _SectionTitle(
                          title: 'تَنْبِيهَاتُ الصَّلَوَاتِ',
                          icon: Icons.access_time_rounded,
                          primaryColor: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _staggered(
                        2,
                        _VintageCard(
                          isNightMode: isNightMode,
                          goldOuter: goldOuter,
                          goldInner: goldInner,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _SwitchTile(
                                  title: 'تَفْعِيلُ تَنْبِيهَاتِ الصَّلَاةِ',
                                  subtitle: 'لِلصَّلَوَاتِ الْخَمْسِ حَسَبَ مَوْقِعِكِ',
                                  value: notif.prayersEnabled,
                                  isNightMode: isNightMode,
                                  primaryColor: primaryColor,
                                  secondaryColor: secondaryColor,
                                  onChanged: (v) => _handleToggle(
                                    notif.setPrayersEnabled,
                                    v,
                                  ),
                                ),
                                if (!prayerService.hasData) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isNightMode
                                          ? const Color(0xFF4F342A)
                                              .withValues(alpha: 0.45)
                                          : const Color(0xFFFDF0E2)
                                              .withValues(alpha: 0.85),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: goldOuter.withValues(alpha: 0.4),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 16,
                                          color: isNightMode
                                              ? const Color(0xFFE6C98A)
                                              : const Color(0xFF9E783B),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'حَدِّدِي مَوْقِعَكِ لِجَدْوَلَةِ مَوَاقِيتِ الصَّلَاةِ بِدِقَّةٍ.',
                                            style: AppTypography.uiBody(
                                              fontSize: 12,
                                              color: primaryColor,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              prayerService.fetchPrayerTimes(),
                                          child: Text(
                                            'تَحْدِيدٌ',
                                            style: AppTypography.uiBody(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFFB58A48),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                AnimatedCrossFade(
                                  duration: const Duration(milliseconds: 240),
                                  crossFadeState: notif.prayersEnabled
                                      ? CrossFadeState.showFirst
                                      : CrossFadeState.showSecond,
                                  firstChild: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      const SizedBox(height: 10),
                                      Container(
                                        height: 0.7,
                                        color:
                                            goldOuter.withValues(alpha: 0.25),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        'وَقْتُ التَّذْكِيرِ',
                                        style: AppTypography.uiBody(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: secondaryColor,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: _leadOptions.map((opt) {
                                          final selected =
                                              notif.prayerLeadMinutes ==
                                                  opt.minutes;
                                          return _LeadPill(
                                            label: opt.label,
                                            selected: selected,
                                            isNightMode: isNightMode,
                                            goldOuter: goldOuter,
                                            onTap: () => notif
                                                .setPrayerLeadMinutes(
                                              opt.minutes,
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                      const SizedBox(height: 12),
                                      ..._prayers.map((prayer) {
                                        final timeStr =
                                            prayerService.hasData
                                                ? prayerService
                                                    .formatPrayerTime(prayer)
                                                : '--:--';
                                        return _PrayerMiniRow(
                                          name: PrayerService
                                                  .prayerNames[prayer] ??
                                              '',
                                          time: timeStr,
                                          enabled:
                                              notif.isPrayerEnabled(prayer),
                                          isNightMode: isNightMode,
                                          primaryColor: primaryColor,
                                          secondaryColor: secondaryColor,
                                          showDivider: prayer != Prayer.isha,
                                          onChanged: (v) => notif
                                              .setSinglePrayerEnabled(
                                            prayer,
                                            v,
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                  secondChild: const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      // القسم الثاني: تنبيهات الأذكار والورد
                      _staggered(
                        3,
                        _SectionTitle(
                          title: 'تَنْبِيهَاتُ الْأَذْكَارِ وَالْوِرْدِ',
                          icon: Icons.spa_outlined,
                          primaryColor: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _staggered(
                        4,
                        _VintageCard(
                          isNightMode: isNightMode,
                          goldOuter: goldOuter,
                          goldInner: goldInner,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Column(
                              children: [
                                _AdhkarReminderRow(
                                  title: 'أَذْكَارُ الصَّبَاحِ',
                                  subtitle: 'صَبَاحُ السَّكِينَةِ وَالنُّورِ',
                                  icon: Icons.wb_sunny_outlined,
                                  tint: const Color(0xFFF3DAB0),
                                  time: notif.morningTime,
                                  enabled: notif.morningEnabled,
                                  isNightMode: isNightMode,
                                  primaryColor: primaryColor,
                                  secondaryColor: secondaryColor,
                                  goldOuter: goldOuter,
                                  onChanged: (v) => _handleToggle(
                                    notif.setMorningEnabled,
                                    v,
                                  ),
                                  onPickTime: () => _pickTime(
                                    initialTime: notif.morningTime,
                                    onSelected: notif.setMorningTime,
                                  ),
                                ),
                                _AdhkarReminderRow(
                                  title: 'أَذْكَارُ الْمَسَاءِ',
                                  subtitle: 'مَسَاءُ الْهُدُوءِ وَالْأَمَانِ',
                                  icon: Icons.wb_twilight_rounded,
                                  tint: const Color(0xFFF2C6D7),
                                  time: notif.eveningTime,
                                  enabled: notif.eveningEnabled,
                                  isNightMode: isNightMode,
                                  primaryColor: primaryColor,
                                  secondaryColor: secondaryColor,
                                  goldOuter: goldOuter,
                                  onChanged: (v) => _handleToggle(
                                    notif.setEveningEnabled,
                                    v,
                                  ),
                                  onPickTime: () => _pickTime(
                                    initialTime: notif.eveningTime,
                                    onSelected: notif.setEveningTime,
                                  ),
                                ),
                                _AdhkarReminderRow(
                                  title: 'سُورَةُ الْمُلْكِ',
                                  subtitle: 'نُورٌ يُرَافِقُكِ قَبْلَ الْمَنَامِ',
                                  icon: Icons.auto_stories_outlined,
                                  tint: const Color(0xFFC8DCE8),
                                  time: notif.mulkTime,
                                  enabled: notif.mulkEnabled,
                                  isNightMode: isNightMode,
                                  primaryColor: primaryColor,
                                  secondaryColor: secondaryColor,
                                  goldOuter: goldOuter,
                                  onChanged: (v) => _handleToggle(
                                    notif.setMulkEnabled,
                                    v,
                                  ),
                                  onPickTime: () => _pickTime(
                                    initialTime: notif.mulkTime,
                                    onSelected: notif.setMulkTime,
                                  ),
                                ),
                                _AdhkarReminderRow(
                                  title: 'أَذْكَارُ قَبْلَ النَّوْمِ',
                                  subtitle: 'لَيْلَةٌ هَادِئَةٌ فِي حِفْظِ الرَّحْمَنِ',
                                  icon: Icons.bedtime_outlined,
                                  tint: const Color(0xFFE2CEE8),
                                  time: notif.sleepTime,
                                  enabled: notif.sleepEnabled,
                                  isNightMode: isNightMode,
                                  primaryColor: primaryColor,
                                  secondaryColor: secondaryColor,
                                  goldOuter: goldOuter,
                                  onChanged: (v) => _handleToggle(
                                    notif.setSleepEnabled,
                                    v,
                                  ),
                                  onPickTime: () => _pickTime(
                                    initialTime: notif.sleepTime,
                                    onSelected: notif.setSleepTime,
                                  ),
                                ),
                                _AdhkarReminderRow(
                                  title: 'سُورَةُ الْكَهْفِ (الْجُمُعَةَ)',
                                  subtitle: 'نُورُ مَا بَيْنَ الْجُمُعَتَيْنِ',
                                  icon: Icons.star_border_rounded,
                                  tint: const Color(0xFFCFE0D2),
                                  time: notif.fridayKahfTime,
                                  enabled: notif.fridayKahfEnabled,
                                  isNightMode: isNightMode,
                                  primaryColor: primaryColor,
                                  secondaryColor: secondaryColor,
                                  goldOuter: goldOuter,
                                  showDivider: false,
                                  onChanged: (v) => _handleToggle(
                                    notif.setFridayKahfEnabled,
                                    v,
                                  ),
                                  onPickTime: () => _pickTime(
                                    initialTime: notif.fridayKahfTime,
                                    onSelected: notif.setFridayKahfTime,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color primaryColor;

  const _SectionTitle({
    required this.title,
    required this.icon,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        children: [
          Icon(icon, size: 17, color: const Color(0xFFC9A66B)),
          const SizedBox(width: 8),
          Text(
            title,
            style: AppTypography.header(
              fontSize: 18,
              color: primaryColor,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _VintageCard extends StatelessWidget {
  final bool isNightMode;
  final Color goldOuter;
  final Color goldInner;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const _VintageCard({
    required this.isNightMode,
    required this.goldOuter,
    required this.goldInner,
    required this.padding,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isNightMode
            ? const Color(0xFF2B1A19).withValues(alpha: 0.58)
            : const Color(0xFFFFFCF8).withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: goldOuter, width: 1.15),
        boxShadow: isNightMode
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFFC9A66B).withValues(alpha: 0.14),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Container(
        margin: const EdgeInsets.all(3),
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: goldInner, width: 0.7),
        ),
        child: child,
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final bool isNightMode;
  final Color primaryColor;
  final Color secondaryColor;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.isNightMode,
    required this.primaryColor,
    required this.secondaryColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.header(
                  fontSize: 16,
                  color: primaryColor,
                ),
              ),
              Text(
                subtitle,
                style: AppTypography.uiBody(
                  fontSize: 12,
                  color: secondaryColor,
                ).copyWith(height: 1.3),
              ),
            ],
          ),
        ),
        Switch.adaptive(
          value: value,
          activeTrackColor: isNightMode
              ? const Color(0xFFD2AB67).withValues(alpha: 0.55)
              : const Color(0xFFE6B6C6),
          activeThumbColor: isNightMode
              ? const Color(0xFFFFF3D4)
              : const Color(0xFF9E5A6C),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _LeadPill extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isNightMode;
  final Color goldOuter;
  final VoidCallback onTap;

  const _LeadPill({
    required this.label,
    required this.selected,
    required this.isNightMode,
    required this.goldOuter,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? (isNightMode
              ? const Color(0xFFD2AB67).withValues(alpha: 0.25)
              : const Color(0xFFF4C6D7).withValues(alpha: 0.45))
          : Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? (isNightMode
                  ? const Color(0xFFE6C98A)
                  : const Color(0xFFC28799))
              : goldOuter.withValues(alpha: 0.40),
          width: selected ? 1.1 : 0.8,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            label,
            style: AppTypography.uiBody(
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              color: isNightMode
                  ? const Color(0xFFF5F5DC)
                  : const Color(0xFF5D4037),
            ).copyWith(height: 1.2),
          ),
        ),
      ),
    );
  }
}

class _PrayerMiniRow extends StatelessWidget {
  final String name;
  final String time;
  final bool enabled;
  final bool isNightMode;
  final Color primaryColor;
  final Color secondaryColor;
  final bool showDivider;
  final ValueChanged<bool> onChanged;

  const _PrayerMiniRow({
    required this.name,
    required this.time,
    required this.enabled,
    required this.isNightMode,
    required this.primaryColor,
    required this.secondaryColor,
    required this.showDivider,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: AppTypography.scheherazade(
                    fontSize: 19,
                    color: enabled
                        ? primaryColor
                        : primaryColor.withValues(alpha: 0.45),
                  ),
                ),
              ),
              Text(
                time,
                style: AppTypography.phonetic(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: enabled
                      ? secondaryColor
                      : secondaryColor.withValues(alpha: 0.4),
                ),
              ),
              const SizedBox(width: 10),
              Transform.scale(
                scale: 0.85,
                child: Switch.adaptive(
                  value: enabled,
                  activeTrackColor: isNightMode
                      ? const Color(0xFFD2AB67).withValues(alpha: 0.55)
                      : const Color(0xFFE6B6C6),
                  activeThumbColor: isNightMode
                      ? const Color(0xFFFFF3D4)
                      : const Color(0xFF9E5A6C),
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            color: const Color(0xFFE6C98A).withValues(alpha: 0.22),
          ),
      ],
    );
  }
}

class _AdhkarReminderRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
  final TimeOfDay time;
  final bool enabled;
  final bool isNightMode;
  final Color primaryColor;
  final Color secondaryColor;
  final Color goldOuter;
  final bool showDivider;
  final ValueChanged<bool> onChanged;
  final VoidCallback onPickTime;

  const _AdhkarReminderRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tint,
    required this.time,
    required this.enabled,
    required this.isNightMode,
    required this.primaryColor,
    required this.secondaryColor,
    required this.goldOuter,
    this.showDivider = true,
    required this.onChanged,
    required this.onPickTime,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tint.withValues(alpha: isNightMode ? 0.16 : 0.45),
                  border: Border.all(
                    color: goldOuter.withValues(alpha: 0.35),
                    width: 0.8,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 19,
                  color: isNightMode
                      ? const Color(0xFFE6C98A)
                      : const Color(0xFF6B4C3B),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.header(
                        fontSize: 15.5,
                        color: enabled
                            ? primaryColor
                            : primaryColor.withValues(alpha: 0.72),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: AppTypography.uiBody(
                        fontSize: 11.5,
                        color: secondaryColor.withValues(
                          alpha: enabled ? 0.90 : 0.60,
                        ),
                      ).copyWith(height: 1.25),
                    ),
                    const SizedBox(height: 5),
                    InkWell(
                      onTap: onPickTime,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isNightMode
                              ? const Color(0xFFE6C98A).withValues(alpha: 0.12)
                              : const Color(0xFFF7ECDA).withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: goldOuter.withValues(alpha: 0.45),
                            width: 0.7,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 12,
                              color: isNightMode
                                  ? const Color(0xFFE6C98A)
                                  : const Color(0xFF8B652E),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              NotificationService.formatTimeOfDay(time),
                              style: AppTypography.phonetic(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: isNightMode
                                    ? const Color(0xFFE6C98A)
                                    : const Color(0xFF7A5626),
                              ).copyWith(height: 1.1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: enabled,
                activeTrackColor: isNightMode
                    ? const Color(0xFFD2AB67).withValues(alpha: 0.55)
                    : const Color(0xFFE6B6C6),
                activeThumbColor: isNightMode
                    ? const Color(0xFFFFF3D4)
                    : const Color(0xFF9E5A6C),
                onChanged: onChanged,
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            color: const Color(0xFFE6C98A).withValues(alpha: 0.25),
          ),
      ],
    );
  }
}
