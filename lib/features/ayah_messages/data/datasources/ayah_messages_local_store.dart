import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/ayah_message.dart';

/// Persistance légère via `SharedPreferences` :
/// - Date de début du cycle de 365 jours
/// - Identifiants des messages favoris
/// - Dernier message consulté
/// - Préférences de notification
/// - Paramètres d'affichage
class AyahMessagesLocalStore {
  static const String _kStartDate = 'ayah_messages_start_date_v1';
  static const String _kFavorites = 'ayah_messages_favorites_v1';
  static const String _kLastViewed = 'ayah_messages_last_viewed_v1';
  static const String _kNotifEnabled = 'ayah_messages_notif_enabled_v1';
  static const String _kNotifHour = 'ayah_messages_notif_hour_v1';
  static const String _kNotifMinute = 'ayah_messages_notif_minute_v1';
  static const String _kShowSimpleMeaning =
      'ayah_messages_show_simple_meaning_v1';
  static const String _kShowReflectionQuestion =
      'ayah_messages_show_reflection_question_v1';

  Future<AyahMessagePrefs> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AyahMessagePrefs(
      startDateKey: prefs.getString(_kStartDate),
      favoriteIds:
          List<String>.unmodifiable(prefs.getStringList(_kFavorites) ?? const []),
      lastViewedMessageId: prefs.getString(_kLastViewed),
      notificationsEnabled: prefs.getBool(_kNotifEnabled) ?? false,
      notificationHour: (prefs.getInt(_kNotifHour) ?? 8).clamp(0, 23),
      notificationMinute: (prefs.getInt(_kNotifMinute) ?? 0).clamp(0, 59),
      showSimpleMeaning: prefs.getBool(_kShowSimpleMeaning) ?? true,
      showReflectionQuestion: prefs.getBool(_kShowReflectionQuestion) ?? true,
    );
  }

  Future<void> save(AyahMessagePrefs next) async {
    final prefs = await SharedPreferences.getInstance();
    if (next.startDateKey != null && next.startDateKey!.isNotEmpty) {
      await prefs.setString(_kStartDate, next.startDateKey!);
    } else {
      await prefs.remove(_kStartDate);
    }
    await prefs.setStringList(_kFavorites, next.favoriteIds);
    if (next.lastViewedMessageId != null &&
        next.lastViewedMessageId!.isNotEmpty) {
      await prefs.setString(_kLastViewed, next.lastViewedMessageId!);
    } else {
      await prefs.remove(_kLastViewed);
    }
    await prefs.setBool(_kNotifEnabled, next.notificationsEnabled);
    await prefs.setInt(_kNotifHour, next.notificationHour.clamp(0, 23));
    await prefs.setInt(_kNotifMinute, next.notificationMinute.clamp(0, 59));
    await prefs.setBool(_kShowSimpleMeaning, next.showSimpleMeaning);
    await prefs.setBool(_kShowReflectionQuestion, next.showReflectionQuestion);
  }

  Future<String> ensureStartDateKey(String todayDateKey) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_kStartDate);
    if (existing != null && existing.trim().isNotEmpty) {
      return existing.trim();
    }
    await prefs.setString(_kStartDate, todayDateKey);
    return todayDateKey;
  }

  Future<void> saveFavorites(List<String> favoriteIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kFavorites, favoriteIds);
  }

  Future<void> saveLastViewed(String messageId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLastViewed, messageId);
  }
}
