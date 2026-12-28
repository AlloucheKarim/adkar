import '../models/ayah_message.dart';

/// Service pur (indépendant de l'UI) gérant le cycle quotidien personnalisé
/// basé strictement sur la différence entre dates calendaires locales (`yyyy-MM-dd`).
///
/// Garanties :
/// - Insensible au passage à l'heure d'été/hiver (jours de 23h ou 25h).
/// - Compatible années bissextiles (29 février = jour distinct).
/// - Tolérant aux changements de fuseau horaire (delta négatif ramené à 0).
/// - En production, le cycle suit la taille réelle de la liste de messages approuvés.
class AyahDailyCycleService {
  const AyahDailyCycleService();

  /// Clé calendaire locale au format `yyyy-MM-dd`.
  static String dateKeyFromLocal(DateTime dateTime) {
    final local = dateTime.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Convertit une clé `yyyy-MM-dd` en date UTC neutre (sans heure ni DST).
  static DateTime? parseDateKey(String? key) {
    if (key == null) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(key.trim());
    if (match == null) return null;
    final y = int.tryParse(match.group(1)!);
    final m = int.tryParse(match.group(2)!);
    final d = int.tryParse(match.group(3)!);
    if (y == null || m == null || d == null) return null;
    final parsed = DateTime.utc(y, m, d);
    // Vérifie l'absence de débordement (ex. 2025-02-29 invalide)
    if (parsed.year != y || parsed.month != m || parsed.day != d) return null;
    return parsed;
  }

  /// Nombre de jours calendaires locaux entre `startDateKey` et `now`.
  /// Retourne `0` si `now` précède `startDateKey` (ex. changement de fuseau horaire).
  int calendarDaysBetween(String startDateKey, DateTime now) {
    final startUtc = parseDateKey(startDateKey);
    final todayKey = dateKeyFromLocal(now);
    final todayUtc = parseDateKey(todayKey);
    if (startUtc == null || todayUtc == null) return 0;
    final diff = todayUtc.difference(startUtc).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// Résout le message du jour pour une liste donnée (`messages`).
  /// Retourne `null` si `messages` est vide (ex. zéro message `approved` en production).
  AyahMessageCycleResult? resolveDailyMessage({
    required List<AyahMessage> messages,
    required String startDateKey,
    required DateTime now,
  }) {
    if (messages.isEmpty) return null;

    final daysSinceStart = calendarDaysBetween(startDateKey, now);
    final index = daysSinceStart % messages.length;
    return AyahMessageCycleResult(
      message: messages[index],
      cycleDayNumber: index + 1,
      totalMessages: messages.length,
      daysSinceStart: daysSinceStart,
      todayDateKey: dateKeyFromLocal(now),
      startDateKey: startDateKey,
    );
  }

  /// Durée restante jusqu'au prochain minuit local (+ 1 seconde de marge).
  Duration durationUntilNextMidnight(DateTime now) {
    final local = now.toLocal();
    final nextMidnight = DateTime(local.year, local.month, local.day + 1, 0, 0, 1);
    final diff = nextMidnight.difference(local);
    return diff.isNegative ? const Duration(seconds: 1) : diff;
  }
}
