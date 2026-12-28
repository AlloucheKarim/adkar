import 'package:drift/drift.dart';

import '../../../../core/database/quran_database.dart';
import '../../../quran_search/domain/arabic_search_normalizer.dart';
import '../../domain/models/ayah_message.dart';

/// Persistance durable locale via Drift pour « آية ورسالة » :
/// - Journal personnel « تدبّراتي » (strictement privé et local)
/// - Suivi des actions quotidiennes « أطبّقها اليوم » (par message & date)
/// - Historique des messages consultés
class AyahMessagesDriftDataSource {
  final QuranDatabase _db;

  AyahMessagesDriftDataSource(this._db);

  // -------------------------------------------------------------------------
  // JOURNAL PERSONNEL « تدبّراتي »
  // -------------------------------------------------------------------------

  Future<PersonalReflection> createReflection({
    required String messageId,
    required int surahNumber,
    required int ayahNumber,
    required String content,
    DateTime? now,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Reflection content must not be empty.');
    }
    final ts = now ?? DateTime.now();
    final insertedId = await _db.into(_db.ayahReflections).insert(
          AyahReflectionsCompanion.insert(
            messageId: messageId,
            surahNumber: surahNumber,
            ayahNumber: ayahNumber,
            content: trimmed,
            createdAt: ts,
            updatedAt: ts,
          ),
        );
    return PersonalReflection(
      id: insertedId,
      messageId: messageId,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      content: trimmed,
      createdAt: ts,
      updatedAt: ts,
    );
  }

  Future<PersonalReflection?> updateReflection({
    required int id,
    required String content,
    DateTime? now,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Reflection content must not be empty.');
    }
    final ts = now ?? DateTime.now();
    final updated = await (_db.update(_db.ayahReflections)
          ..where((t) => t.id.equals(id)))
        .write(
      AyahReflectionsCompanion(
        content: Value(trimmed),
        updatedAt: Value(ts),
      ),
    );
    if (updated == 0) return null;
    final row = await (_db.select(_db.ayahReflections)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _mapReflection(row);
  }

  Future<bool> deleteReflection(int id) async {
    final deleted = await (_db.delete(_db.ayahReflections)
          ..where((t) => t.id.equals(id)))
        .go();
    return deleted > 0;
  }

  Future<List<PersonalReflection>> getAllReflections() async {
    final rows = await (_db.select(_db.ayahReflections)
          ..orderBy([
            (t) => OrderingTerm.desc(t.updatedAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
        .get();
    return rows.map(_mapReflection).toList(growable: false);
  }

  Future<List<PersonalReflection>> getReflectionsByMessage(
    String messageId,
  ) async {
    final rows = await (_db.select(_db.ayahReflections)
          ..where((t) => t.messageId.equals(messageId))
          ..orderBy([
            (t) => OrderingTerm.desc(t.updatedAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
        .get();
    return rows.map(_mapReflection).toList(growable: false);
  }

  Future<List<PersonalReflection>> searchReflections(String query) async {
    final all = await getAllReflections();
    final normalizedQuery = ArabicSearchNormalizer.normalize(query);
    if (normalizedQuery.isEmpty) return all;
    return all
        .where(
          (r) =>
              ArabicSearchNormalizer.normalize(r.content)
                  .contains(normalizedQuery) ||
              r.verseKey.contains(query.trim()),
        )
        .toList(growable: false);
  }

  PersonalReflection _mapReflection(AyahReflection row) => PersonalReflection(
        id: row.id,
        messageId: row.messageId,
        surahNumber: row.surahNumber,
        ayahNumber: row.ayahNumber,
        content: row.content,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  // -------------------------------------------------------------------------
  // ACTIONS QUOTIDIENNES « أطبّقها اليوم »
  // -------------------------------------------------------------------------

  Future<AyahDailyActionEntry> setActionStatus({
    required String messageId,
    required String dateKey,
    required AyahMessageActionStatus status,
    DateTime? now,
  }) async {
    final ts = now ?? DateTime.now();
    await _db.into(_db.ayahDailyActions).insertOnConflictUpdate(
          AyahDailyActionsCompanion.insert(
            messageId: messageId,
            dateKey: dateKey,
            status: status.name,
            updatedAt: ts,
          ),
        );
    return AyahDailyActionEntry(
      messageId: messageId,
      dateKey: dateKey,
      status: status,
      updatedAt: ts,
    );
  }

  Future<AyahMessageActionStatus> getActionStatus({
    required String messageId,
    required String dateKey,
  }) async {
    final row = await (_db.select(_db.ayahDailyActions)
          ..where(
            (t) => t.messageId.equals(messageId) & t.dateKey.equals(dateKey),
          ))
        .getSingleOrNull();
    return AyahMessageActionStatus.fromName(row?.status);
  }

  Future<List<AyahDailyActionEntry>> getActionsForMessage(
    String messageId,
  ) async {
    final rows = await (_db.select(_db.ayahDailyActions)
          ..where((t) => t.messageId.equals(messageId))
          ..orderBy([(t) => OrderingTerm.desc(t.dateKey)]))
        .get();
    return rows.map(_mapAction).toList(growable: false);
  }

  Future<List<AyahDailyActionEntry>> getActionsByDate(String dateKey) async {
    final rows = await (_db.select(_db.ayahDailyActions)
          ..where((t) => t.dateKey.equals(dateKey))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
    return rows.map(_mapAction).toList(growable: false);
  }

  Future<List<AyahDailyActionEntry>> getAllActions() async {
    final rows = await (_db.select(_db.ayahDailyActions)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
    return rows.map(_mapAction).toList(growable: false);
  }

  AyahDailyActionEntry _mapAction(AyahDailyAction row) => AyahDailyActionEntry(
        messageId: row.messageId,
        dateKey: row.dateKey,
        status: AyahMessageActionStatus.fromName(row.status),
        updatedAt: row.updatedAt,
      );

  // -------------------------------------------------------------------------
  // HISTORIQUE DES MESSAGES CONSULTÉS
  // -------------------------------------------------------------------------

  Future<AyahMessageViewHistoryEntry> recordView({
    required String messageId,
    required int surahNumber,
    required int ayahNumber,
    String source = 'daily',
    DateTime? now,
  }) async {
    final ts = now ?? DateTime.now();
    final insertedId = await _db.into(_db.ayahViewHistory).insert(
          AyahViewHistoryCompanion.insert(
            messageId: messageId,
            surahNumber: surahNumber,
            ayahNumber: ayahNumber,
            viewedAt: ts,
            source: Value(source),
          ),
        );
    return AyahMessageViewHistoryEntry(
      id: insertedId,
      messageId: messageId,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      viewedAt: ts,
      source: source,
    );
  }

  Future<List<AyahMessageViewHistoryEntry>> getViewHistory({
    int limit = 100,
  }) async {
    final rows = await (_db.select(_db.ayahViewHistory)
          ..orderBy([
            (t) => OrderingTerm.desc(t.viewedAt),
            (t) => OrderingTerm.desc(t.id),
          ])
          ..limit(limit))
        .get();
    return rows
        .map(
          (row) => AyahMessageViewHistoryEntry(
            id: row.id,
            messageId: row.messageId,
            surahNumber: row.surahNumber,
            ayahNumber: row.ayahNumber,
            viewedAt: row.viewedAt,
            source: row.source,
          ),
        )
        .toList(growable: false);
  }

  Future<Set<String>> getReadMessageIds() async {
    final rows = await _db.select(_db.ayahViewHistory).get();
    return rows.map((r) => r.messageId).toSet();
  }
}
