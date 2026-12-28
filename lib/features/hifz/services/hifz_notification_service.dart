import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/hifz_models.dart';

/// خدمة التذكيرات اللطيفة والهادئة لخطط الحفظ (معرّفات `5000..5999` دون لمس تذكيرات الصلاة والأذكار).
class HifzNotificationService {
  HifzNotificationService._();
  static final HifzNotificationService instance = HifzNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'hifz_gentle_reminders';
  static const String _channelName = 'تذكيرات رحلتي مع القرآن';
  static const String _channelDesc =
      'تذكير لطيف وهادئ بموعد ورد الحفظ والمراجعة اليومي';

  /// معرّف مستقر (FNV-1a 32-bit) لا يتغيّر بين جلسات التشغيل.
  int _stableBaseId(String planId) {
    var hash = 0x811c9dc5;
    for (final unit in planId.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return 50000 + (hash % 4000) * 10;
  }

  Future<void> syncPlanReminder(HifzPlan plan) async {
    if (kIsWeb) return;
    final baseId = _stableBaseId(plan.id);
    try {
      // إلغاء أي تذكير سابق لهذا البرنامج (اليومي أو حسب أيام الأسبوع)
      for (var slot = 0; slot <= 7; slot++) {
        await _plugin.cancel(id: baseId + slot);
      }
      if (plan.paused || !plan.schedule.reminderEnabled || plan.isCompleted) {
        return;
      }

      final activeWeekdays = plan.schedule.weekdayRoles.entries
          .where((e) => e.value != HifzDayRole.rest)
          .map((e) => e.key)
          .toList(growable: false);
      if (activeWeekdays.isEmpty) return;

      final now = tz.TZDateTime.now(tz.local);
      final details = const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
      );

      // إذا كانت جميع أيام الأسبوع فعّالة نجدول تذكيرًا يوميًا واحدًا، وإلا نجدول لكل يوم فعّال دون أيام الراحة.
      if (activeWeekdays.length == 7) {
        var scheduled = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          plan.schedule.reminderHour,
          plan.schedule.reminderMinute,
        );
        if (scheduled.isBefore(now)) {
          scheduled = scheduled.add(const Duration(days: 1));
        }
        await _plugin.zonedSchedule(
          id: baseId,
          title: 'رحلتي مع القرآن • ${plan.name}',
          body: 'حان موعد وردكِ المبارك اليوم بهدوء وطمأنينة.',
          scheduledDate: scheduled,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } else {
        for (final wd in activeWeekdays) {
          var scheduled = tz.TZDateTime(
            tz.local,
            now.year,
            now.month,
            now.day,
            plan.schedule.reminderHour,
            plan.schedule.reminderMinute,
          );
          while (scheduled.weekday != wd || scheduled.isBefore(now)) {
            scheduled = scheduled.add(const Duration(days: 1));
          }
          await _plugin.zonedSchedule(
            id: baseId + wd,
            title: 'رحلتي مع القرآن • ${plan.name}',
            body: 'حان موعد وردكِ المبارك اليوم بهدوء وطمأنينة.',
            scheduledDate: scheduled,
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          );
        }
      }
    } catch (_) {
      // لا نعطّل الحفظ المحلي إذا لم تكن صلاحية الإشعارات متوفرة بعد
    }
  }

  Future<void> cancelPlanReminder(String planId) async {
    if (kIsWeb) return;
    final baseId = _stableBaseId(planId);
    try {
      for (var slot = 0; slot <= 7; slot++) {
        await _plugin.cancel(id: baseId + slot);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('HifzNotificationService cancel error: $e');
    }
  }
}
