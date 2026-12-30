import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'prayer_service.dart';

/// خدمة التذكيرات اللطيفة والهادئة للصلوات والأذكار.
///
/// تحفظ التفضيلات محلياً في `SharedPreferences` وتعمل بشكل آمن على
/// Android و iOS، مع تعطيل الجدولة الأصلية تلقائياً على الويب (Chrome)
/// دون التسبب بأي خطأ.
class NotificationService extends ChangeNotifier {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _permissionGranted = false;

  // إعدادات الصلوات
  bool _prayersEnabled = false;
  int _prayerLeadMinutes = 0; // 0, 5, 10, 15
  final Map<Prayer, bool> _prayerToggles = {
    Prayer.fajr: true,
    Prayer.dhuhr: true,
    Prayer.asr: true,
    Prayer.maghrib: true,
    Prayer.isha: true,
  };

  // إعدادات الأذكار
  bool _morningEnabled = false;
  TimeOfDay _morningTime = const TimeOfDay(hour: 6, minute: 30);

  bool _eveningEnabled = false;
  TimeOfDay _eveningTime = const TimeOfDay(hour: 17, minute: 30);

  bool _sleepEnabled = false;
  TimeOfDay _sleepTime = const TimeOfDay(hour: 22, minute: 0);

  bool _mulkEnabled = false;
  TimeOfDay _mulkTime = const TimeOfDay(hour: 21, minute: 45);

  bool _fridayKahfEnabled = false;
  TimeOfDay _fridayKahfTime = const TimeOfDay(hour: 10, minute: 0);

  // Getters
  bool get isSupported => !kIsWeb;
  bool get isInitialized => _initialized;
  bool get permissionGranted => _permissionGranted;
  bool get prayersEnabled => _prayersEnabled;
  int get prayerLeadMinutes => _prayerLeadMinutes;
  bool isPrayerEnabled(Prayer p) => _prayerToggles[p] ?? false;

  bool get morningEnabled => _morningEnabled;
  TimeOfDay get morningTime => _morningTime;

  bool get eveningEnabled => _eveningEnabled;
  TimeOfDay get eveningTime => _eveningTime;

  bool get sleepEnabled => _sleepEnabled;
  TimeOfDay get sleepTime => _sleepTime;

  bool get mulkEnabled => _mulkEnabled;
  TimeOfDay get mulkTime => _mulkTime;

  bool get fridayKahfEnabled => _fridayKahfEnabled;
  TimeOfDay get fridayKahfTime => _fridayKahfTime;

  bool get hasAnyEnabled =>
      _prayersEnabled ||
      _morningEnabled ||
      _eveningEnabled ||
      _sleepEnabled ||
      _mulkEnabled ||
      _fridayKahfEnabled;

  // مفاتيح SharedPreferences
  static const _kPrayersEnabled = 'notif_prayers_enabled';
  static const _kPrayerLead = 'notif_prayer_lead_minutes';
  static const _kMorningEnabled = 'notif_morning_enabled';
  static const _kMorningHour = 'notif_morning_hour';
  static const _kMorningMin = 'notif_morning_min';
  static const _kEveningEnabled = 'notif_evening_enabled';
  static const _kEveningHour = 'notif_evening_hour';
  static const _kEveningMin = 'notif_evening_min';
  static const _kSleepEnabled = 'notif_sleep_enabled';
  static const _kSleepHour = 'notif_sleep_hour';
  static const _kSleepMin = 'notif_sleep_min';
  static const _kMulkEnabled = 'notif_mulk_enabled';
  static const _kMulkHour = 'notif_mulk_hour';
  static const _kMulkMin = 'notif_mulk_min';
  static const _kKahfEnabled = 'notif_kahf_enabled';
  static const _kKahfHour = 'notif_kahf_hour';
  static const _kKahfMin = 'notif_kahf_min';

  static String _prayerPrefKey(Prayer p) => 'notif_prayer_${p.name}';

  // معرفات الإشعارات
  static const int _prayerBaseId = 1000;
  static const int _prayerDaysAhead = 7;
  static const List<Prayer> _notifiedPrayers = [
    Prayer.fajr,
    Prayer.dhuhr,
    Prayer.asr,
    Prayer.maghrib,
    Prayer.isha,
  ];
  static const int _morningId = 2001;
  static const int _eveningId = 2002;
  static const int _sleepId = 2003;
  static const int _mulkId = 2004;
  static const int _kahfId = 2005;
  static const int _testId = 9001;

  // قنوات Android هادئة وناعمة بلون وردي بودرة
  static const Color _roseAccent = Color(0xFFD9A7B8);

  static const AndroidNotificationDetails _prayerAndroidDetails =
      AndroidNotificationDetails(
    'gentle_prayers_channel',
    'تنبيهات الصلوات اللطيفة',
    channelDescription: 'تذكيرات هادئة ودافئة بمواقيت الصلاة اليومية.',
    importance: Importance.high,
    priority: Priority.defaultPriority,
    color: _roseAccent,
    enableLights: true,
    ledColor: _roseAccent,
    styleInformation: BigTextStyleInformation(''),
  );

  static const AndroidNotificationDetails _adhkarAndroidDetails =
      AndroidNotificationDetails(
    'gentle_adhkar_channel',
    'تنبيهات الأذكار والورد',
    channelDescription: 'تذكيرات رقيقة بأذكار الصباح والمساء والنوم وسورة الملك والكهف.',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
    color: _roseAccent,
    styleInformation: BigTextStyleInformation(''),
  );

  static const DarwinNotificationDetails _darwinDetails =
      DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: false,
    presentSound: true,
    interruptionLevel: InterruptionLevel.active,
  );

  NotificationDetails get _prayerDetails => const NotificationDetails(
        android: _prayerAndroidDetails,
        iOS: _darwinDetails,
      );

  NotificationDetails get _adhkarDetails => const NotificationDetails(
        android: _adhkarAndroidDetails,
        iOS: _darwinDetails,
      );

  // نصوص لطيفة وأنثوية لكل صلاة
  static ({String title, String body, String leadLabel}) _prayerMessage(
    Prayer prayer,
  ) {
    return switch (prayer) {
      Prayer.fajr => (
          title: 'بداية هادئة بذكر الله ✨',
          body:
              'حان وقت صلاة الفجر… دقائق السكينة مع ربك خير من الدنيا وما فيها.',
          leadLabel: 'الفجر',
        ),
      Prayer.dhuhr => (
          title: 'وقفة راحة لقلبك 🕊️',
          body:
              'حان وقت صلاة الظهر… خذي استراحة لطيفة وجددي طمأنينتك بين يدي الله.',
          leadLabel: 'الظهر',
        ),
      Prayer.asr => (
          title: 'نور العصر وبركته 🌸',
          body:
              'حان وقت صلاة العصر… اتركي مشاغل يومك لحظات واجعلي لقلبك نصيبا من السكينة.',
          leadLabel: 'العصر',
        ),
      Prayer.maghrib => (
          title: 'مساء الرحمة والدعاء 🌙',
          body:
              'حان وقت صلاة المغرب… لحظة دافئة تختمين بها نهارك بالحمد والشكر.',
          leadLabel: 'المغرب',
        ),
      Prayer.isha => (
          title: 'ختام مطمئن ليومك ✨',
          body:
              'حان وقت صلاة العشاء… أريحي قلبك بالصلاة وودعي يومك بسلام وطمأنينة.',
          leadLabel: 'العشاء',
        ),
      _ => (
          title: 'حان وقت الصلاة 🌸',
          body: 'لحظات طمأنينة بين يدي الله.',
          leadLabel: 'الصلاة',
        ),
    };
  }

  Future<void> initialize() async {
    if (_initialized) return;
    await _loadPrefs();

    if (kIsWeb) {
      _initialized = true;
      notifyListeners();
      return;
    }

    try {
      tz_data.initializeTimeZones();
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzInfo.identifier));
    } catch (e) {
      debugPrint('Timezone init fallback to UTC: $e');
      try {
        tz_data.initializeTimeZones();
      } catch (e) {
        if (kDebugMode) debugPrint('NotificationService tz init error: $e');
      }
    }

    try {
      const androidInit =
          AndroidInitializationSettings('@mipmap/launcher_icon');
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidInit,
        iOS: iosInit,
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;

      await refreshPermissionStatus();
      if (_permissionGranted) {
        await rescheduleAll();
      }
    } catch (e) {
      debugPrint('NotificationService init error: $e');
    }
    notifyListeners();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _prayersEnabled = prefs.getBool(_kPrayersEnabled) ?? false;
    _prayerLeadMinutes = prefs.getInt(_kPrayerLead) ?? 0;
    for (final p in _notifiedPrayers) {
      _prayerToggles[p] = prefs.getBool(_prayerPrefKey(p)) ?? true;
    }

    _morningEnabled = prefs.getBool(_kMorningEnabled) ?? false;
    _morningTime = TimeOfDay(
      hour: prefs.getInt(_kMorningHour) ?? 6,
      minute: prefs.getInt(_kMorningMin) ?? 30,
    );

    _eveningEnabled = prefs.getBool(_kEveningEnabled) ?? false;
    _eveningTime = TimeOfDay(
      hour: prefs.getInt(_kEveningHour) ?? 17,
      minute: prefs.getInt(_kEveningMin) ?? 30,
    );

    _sleepEnabled = prefs.getBool(_kSleepEnabled) ?? false;
    _sleepTime = TimeOfDay(
      hour: prefs.getInt(_kSleepHour) ?? 22,
      minute: prefs.getInt(_kSleepMin) ?? 0,
    );

    _mulkEnabled = prefs.getBool(_kMulkEnabled) ?? false;
    _mulkTime = TimeOfDay(
      hour: prefs.getInt(_kMulkHour) ?? 21,
      minute: prefs.getInt(_kMulkMin) ?? 45,
    );

    _fridayKahfEnabled = prefs.getBool(_kKahfEnabled) ?? false;
    _fridayKahfTime = TimeOfDay(
      hour: prefs.getInt(_kKahfHour) ?? 10,
      minute: prefs.getInt(_kKahfMin) ?? 0,
    );
  }

  Future<void> refreshPermissionStatus() async {
    if (kIsWeb) return;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        final enabled = await android.areNotificationsEnabled();
        _permissionGranted = enabled ?? false;
        notifyListeners();
        return;
      }
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        final check = await ios.checkPermissions();
        _permissionGranted = check?.isEnabled ?? false;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Permission check error: $e');
    }
  }

  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        final granted = await android.requestNotificationsPermission();
        _permissionGranted = granted ?? false;
        notifyListeners();
        return _permissionGranted;
      }
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        final granted = await ios.requestPermissions(
          alert: true,
          badge: false,
          sound: true,
        );
        _permissionGranted = granted ?? false;
        notifyListeners();
        return _permissionGranted;
      }
    } catch (e) {
      debugPrint('Request notification permission error: $e');
    }
    return false;
  }

  Future<bool> _ensurePermissionIfEnabling(bool enabling) async {
    if (!enabling || kIsWeb) return true;
    await refreshPermissionStatus();
    if (_permissionGranted) return true;
    return requestPermissions();
  }

  // --- التحكم في إعدادات الصلوات ---

  Future<bool> setPrayersEnabled(bool value) async {
    final ok = await _ensurePermissionIfEnabling(value);
    if (value && !ok) return false;
    _prayersEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kPrayersEnabled, value);
    await reschedulePrayerNotifications();
    notifyListeners();
    return true;
  }

  Future<void> setPrayerLeadMinutes(int minutes) async {
    _prayerLeadMinutes = minutes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kPrayerLead, minutes);
    if (_prayersEnabled) {
      await reschedulePrayerNotifications();
    }
    notifyListeners();
  }

  Future<void> setSinglePrayerEnabled(Prayer prayer, bool value) async {
    _prayerToggles[prayer] = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prayerPrefKey(prayer), value);
    if (_prayersEnabled) {
      await reschedulePrayerNotifications();
    }
    notifyListeners();
  }

  // --- التحكم في إعدادات الأذكار ---

  Future<bool> setMorningEnabled(bool value) async {
    final ok = await _ensurePermissionIfEnabling(value);
    if (value && !ok) return false;
    _morningEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kMorningEnabled, value);
    await _rescheduleAdhkarNotifications();
    notifyListeners();
    return true;
  }

  Future<void> setMorningTime(TimeOfDay time) async {
    _morningTime = time;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kMorningHour, time.hour);
    await prefs.setInt(_kMorningMin, time.minute);
    if (_morningEnabled) await _rescheduleAdhkarNotifications();
    notifyListeners();
  }

  Future<bool> setEveningEnabled(bool value) async {
    final ok = await _ensurePermissionIfEnabling(value);
    if (value && !ok) return false;
    _eveningEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEveningEnabled, value);
    await _rescheduleAdhkarNotifications();
    notifyListeners();
    return true;
  }

  Future<void> setEveningTime(TimeOfDay time) async {
    _eveningTime = time;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kEveningHour, time.hour);
    await prefs.setInt(_kEveningMin, time.minute);
    if (_eveningEnabled) await _rescheduleAdhkarNotifications();
    notifyListeners();
  }

  Future<bool> setSleepEnabled(bool value) async {
    final ok = await _ensurePermissionIfEnabling(value);
    if (value && !ok) return false;
    _sleepEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSleepEnabled, value);
    await _rescheduleAdhkarNotifications();
    notifyListeners();
    return true;
  }

  Future<void> setSleepTime(TimeOfDay time) async {
    _sleepTime = time;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kSleepHour, time.hour);
    await prefs.setInt(_kSleepMin, time.minute);
    if (_sleepEnabled) await _rescheduleAdhkarNotifications();
    notifyListeners();
  }

  Future<bool> setMulkEnabled(bool value) async {
    final ok = await _ensurePermissionIfEnabling(value);
    if (value && !ok) return false;
    _mulkEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kMulkEnabled, value);
    await _rescheduleAdhkarNotifications();
    notifyListeners();
    return true;
  }

  Future<void> setMulkTime(TimeOfDay time) async {
    _mulkTime = time;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kMulkHour, time.hour);
    await prefs.setInt(_kMulkMin, time.minute);
    if (_mulkEnabled) await _rescheduleAdhkarNotifications();
    notifyListeners();
  }

  Future<bool> setFridayKahfEnabled(bool value) async {
    final ok = await _ensurePermissionIfEnabling(value);
    if (value && !ok) return false;
    _fridayKahfEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kKahfEnabled, value);
    await _rescheduleAdhkarNotifications();
    notifyListeners();
    return true;
  }

  Future<void> setFridayKahfTime(TimeOfDay time) async {
    _fridayKahfTime = time;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kKahfHour, time.hour);
    await prefs.setInt(_kKahfMin, time.minute);
    if (_fridayKahfEnabled) await _rescheduleAdhkarNotifications();
    notifyListeners();
  }

  // --- الجدولة ---

  Future<void> rescheduleAll() async {
    if (kIsWeb || !_initialized) return;
    await reschedulePrayerNotifications();
    await _rescheduleAdhkarNotifications();
  }

  Future<void> _cancelPrayerNotifications() async {
    for (var dayOffset = 0; dayOffset < _prayerDaysAhead; dayOffset++) {
      for (var pIdx = 0; pIdx < _notifiedPrayers.length; pIdx++) {
        await _plugin.cancel(id: _prayerBaseId + dayOffset * 10 + pIdx);
      }
    }
  }

  Future<void> reschedulePrayerNotifications() async {
    if (kIsWeb || !_initialized) return;
    await _cancelPrayerNotifications();
    if (!_prayersEnabled || !_permissionGranted) return;

    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble('prayer_lat');
    final lng = prefs.getDouble('prayer_lng');
    if (lat == null || lng == null) return;

    final coords = Coordinates(lat, lng);
    final cfg = await PrayerService.loadPersistedConfig(lat, lng);
    final params = PrayerService.buildAdhanParams(cfg.method, cfg.madhab);

    final now = tz.TZDateTime.now(tz.local);

    for (var dayOffset = 0; dayOffset < _prayerDaysAhead; dayOffset++) {
      final date = now.add(Duration(days: dayOffset));
      final prayerTimes = PrayerTimes(
        coords,
        DateComponents(date.year, date.month, date.day),
        params,
      );

      for (var pIdx = 0; pIdx < _notifiedPrayers.length; pIdx++) {
        final prayer = _notifiedPrayers[pIdx];
        if (!isPrayerEnabled(prayer)) continue;

        final baseTime = prayerTimes.timeForPrayer(prayer);
        if (baseTime == null) continue;
        final rawTime = baseTime.add(
          Duration(minutes: cfg.offsets[prayer] ?? 0),
        );

        final triggerDate = tz.TZDateTime.from(
          rawTime.subtract(Duration(minutes: _prayerLeadMinutes)),
          tz.local,
        );
        if (!triggerDate.isAfter(now)) continue;

        final msg = _prayerMessage(prayer);
        final title = _prayerLeadMinutes > 0
            ? 'اقترب وقت ${msg.leadLabel} 🌸'
            : msg.title;
        final body = _prayerLeadMinutes > 0
            ? 'بعد $_prayerLeadMinutes دقائق يدخل وقت صلاة ${msg.leadLabel}… تهيئي بهدوء للقاء ربك.'
            : msg.body;

        await _scheduleSafe(
          id: _prayerBaseId + dayOffset * 10 + pIdx,
          title: title,
          body: body,
          scheduledDate: triggerDate,
          details: _prayerDetails,
          payload: 'prayer:${prayer.name}',
        );
      }
    }
  }

  Future<void> _rescheduleAdhkarNotifications() async {
    if (kIsWeb || !_initialized) return;
    await _plugin.cancel(id: _morningId);
    await _plugin.cancel(id: _eveningId);
    await _plugin.cancel(id: _sleepId);
    await _plugin.cancel(id: _mulkId);
    await _plugin.cancel(id: _kahfId);

    if (!_permissionGranted) return;

    if (_morningEnabled) {
      await _scheduleSafe(
        id: _morningId,
        title: 'صباح السكينة والنور 🌷',
        body:
            'بضع دقائق من أذكار الصباح تحفظ قلبك وتملأ يومك بركة وطمأنينة.',
        scheduledDate: _nextInstanceOfTime(_morningTime),
        details: _adhkarDetails,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'adhkar:morning',
      );
    }

    if (_eveningEnabled) {
      await _scheduleSafe(
        id: _eveningId,
        title: 'مساء الهدوء والأمان 🌸',
        body:
            'حان وقت أذكار المساء… حصني نفسك وامنحي روحك لحظة سلام.',
        scheduledDate: _nextInstanceOfTime(_eveningTime),
        details: _adhkarDetails,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'adhkar:evening',
      );
    }

    if (_sleepEnabled) {
      await _scheduleSafe(
        id: _sleepId,
        title: 'تصبحين على طمأنينة وأمان 🌙',
        body:
            'لا تنسي أذكار النوم… لينعم قلبك بليلة هادئة في حفظ الرحمن.',
        scheduledDate: _nextInstanceOfTime(_sleepTime),
        details: _adhkarDetails,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'adhkar:sleep',
      );
    }

    if (_mulkEnabled) {
      await _scheduleSafe(
        id: _mulkId,
        title: 'نور يرافقك في منامك ✨',
        body:
            'تلاوة سورة الملك قبل النوم طمأنينة لقلبك وبركة لليلتك.',
        scheduledDate: _nextInstanceOfTime(_mulkTime),
        details: _adhkarDetails,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'adhkar:mulk',
      );
    }

    if (_fridayKahfEnabled) {
      await _scheduleSafe(
        id: _kahfId,
        title: 'جمعة مباركة طيبة 🤍',
        body:
            'سورة الكهف والصلاة على النبي ﷺ نور يضيء لك ما بين الجمعتين.',
        scheduledDate: _nextInstanceOfWeekdayTime(
          DateTime.friday,
          _fridayKahfTime,
        ),
        details: _adhkarDetails,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: 'adhkar:kahf',
      );
    }
  }

  Future<void> _scheduleSafe({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
    DateTimeComponents? matchDateTimeComponents,
    String? payload,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: matchDateTimeComponents,
        payload: payload,
      );
    } catch (e) {
      debugPrint('Failed to schedule notification #$id: $e');
    }
  }

  tz.TZDateTime _nextInstanceOfTime(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  tz.TZDateTime _nextInstanceOfWeekdayTime(int weekday, TimeOfDay time) {
    var scheduled = _nextInstanceOfTime(time);
    while (scheduled.weekday != weekday) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  /// إرسال إشعار تجريبي لطيف (على الويب يعيد false ليظهر عرض داخل التطبيق).
  Future<bool> sendTestNotification() async {
    if (kIsWeb || !_initialized) return false;
    final ok = await _ensurePermissionIfEnabling(true);
    if (!ok) return false;
    try {
      await _plugin.show(
        id: _testId,
        title: 'نسيم طمأنينة لقلبك 🌸',
        body:
            'هذا تنبيه تجريبي… ستصلك تذكيرات الصلاة والأذكار بهذا الأسلوب اللطيف.',
        notificationDetails: _adhkarDetails,
      );
      return true;
    } catch (e) {
      debugPrint('Test notification failed: $e');
      return false;
    }
  }

  static String formatTimeOfDay(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
