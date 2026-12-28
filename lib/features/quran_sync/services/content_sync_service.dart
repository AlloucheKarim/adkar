import 'dart:async';

import '../../../core/errors/quran_exceptions.dart';
import '../../../core/network/connectivity_service.dart';
import '../../quran/data/datasources/quran_local_datasource.dart';
import '../../quran/data/datasources/quran_remote_datasource.dart';
import '../../quran/data/models/quran_dtos.dart';
import '../../quran/domain/entities/quran_entities.dart';

/// Filtre canonique Content Sync (trié et dédoublonné).
/// Un `sync_token` ne doit JAMAIS être réutilisé avec un autre filtre.
class SyncResourceSpec {
  final List<int> translationIds;
  final List<int> wordByWordTranslationIds;
  final List<int> tafsirIds;
  final List<int> recitationIds;
  final List<int> chapterRecitationIds;
  final bool includeQuranCore;

  const SyncResourceSpec({
    this.includeQuranCore = true,
    this.translationIds = const [],
    this.wordByWordTranslationIds = const [806],
    this.tafsirIds = const [],
    this.recitationIds = const [],
    this.chapterRecitationIds = const [],
  });

  /// Construit la chaîne canonique attendue par `GET /resources/sync`.
  /// Exemple : `chapter_recitations:7;quran_core:1;translations:31;word_by_word_translations:806`
  String toCanonicalFilter() {
    final entries = <String, List<int>>{};
    if (includeQuranCore) entries['quran_core'] = [1];
    if (translationIds.isNotEmpty) {
      entries['translations'] = _sortedUnique(translationIds);
    }
    if (wordByWordTranslationIds.isNotEmpty) {
      entries['word_by_word_translations'] =
          _sortedUnique(wordByWordTranslationIds);
    }
    if (tafsirIds.isNotEmpty) {
      entries['tafsirs'] = _sortedUnique(tafsirIds);
    }
    if (recitationIds.isNotEmpty) {
      entries['recitations'] = _sortedUnique(recitationIds);
    }
    if (chapterRecitationIds.isNotEmpty) {
      entries['chapter_recitations'] = _sortedUnique(chapterRecitationIds);
    }

    final sortedKeys = entries.keys.toList()..sort();
    return sortedKeys
        .map((key) => '$key:${entries[key]!.join(',')}')
        .join(';');
  }

  static List<int> _sortedUnique(List<int> ids) {
    final set = ids.where((id) => id > 0).toSet().toList()..sort();
    return set;
  }
}

class SyncProgressEvent {
  final String phase;
  final int pagesProcessed;
  final int mutationsApplied;
  final String? message;
  final bool isRunning;
  final bool succeeded;

  const SyncProgressEvent({
    required this.phase,
    this.pagesProcessed = 0,
    this.mutationsApplied = 0,
    this.message,
    this.isRunning = false,
    this.succeeded = false,
  });
}

/// Service officiel **Content Resource Sync** (Quran Foundation API v4).
/// - Bootstrap initial + pagination complète (`has_more == false`).
/// - Stockage du `next_sync_token` strictement lié au filtre canonique.
/// - Application transactionnelle des mutations (`RESOURCE_CREATE`,
///   `RESOURCE_UPDATE`, `RESOURCE_DELETE`, `RESOURCE_INVALIDATE`).
/// - Remplacement atomique lorsqu'une mutation contient un `snapshot_url`.
/// - Conservation des anciennes données si une erreur réseau survient.
class ContentSyncService {
  final QuranRemoteDataSource remote;
  final QuranLocalDataSource local;
  final ConnectivityService connectivity;

  final _progressController = StreamController<SyncProgressEvent>.broadcast();
  Stream<SyncProgressEvent> get progressStream => _progressController.stream;

  bool _isSyncing = false;
  bool get isSyncing => _isSyncing;
  final Map<int, String> _wordUthmaniLookup = <int, String>{};

  ContentSyncService({
    required this.remote,
    required this.local,
    required this.connectivity,
  });

  Future<bool> shouldSync(SyncResourceSpec spec) async {
    final filter = spec.toCanonicalFilter();
    final state = await local.getSyncState(filter);
    if (state == null) return true;
    return state.needsRefresh;
  }

  Future<void> sync(
    SyncResourceSpec spec, {
    bool forceBootstrap = false,
    int maxPages = 100,
  }) async {
    if (_isSyncing) return;

    final filter = spec.toCanonicalFilter();
    if (!remote.isConfigured) {
      await local.upsertSyncState(
        canonicalFilter: filter,
        status: 'error',
        lastError: 'Proxy API non configuré (QURAN_PROXY_BASE_URL manquant).',
      );
      _emit(
        const SyncProgressEvent(
          phase: 'unconfigured',
          message: 'Backend Quran Foundation non configuré.',
        ),
      );
      return;
    }

    if (!await connectivity.isOnline) {
      _emit(
        const SyncProgressEvent(
          phase: 'offline',
          message: 'Mode hors ligne : données locales conservées.',
        ),
      );
      return;
    }

    _isSyncing = true;
    var pagesProcessed = 0;
    var mutationsApplied = 0;

    try {
      await local.upsertSyncState(
        canonicalFilter: filter,
        status: 'syncing',
        lastError: null,
      );

      final existingState = await local.getSyncState(filter);
      String? token = forceBootstrap ? null : existingState?.syncToken;
      var bootstrap = forceBootstrap || token == null || token.isEmpty;
      var hasMore = true;

      _emit(
        SyncProgressEvent(
          phase: bootstrap ? 'bootstrap' : 'incremental',
          isRunning: true,
          message: bootstrap
              ? 'Initialisation de la synchronisation…'
              : 'Vérification des mises à jour…',
        ),
      );

      // Rafraîchit immédiatement le catalogue léger des 114 sourates et catalogues FR
      // afin que l'utilisatrice voie toutes les sourates même si un gros snapshot est lent.
      await _refreshReferenceCatalogs();

      while (hasMore && pagesProcessed < maxPages) {
        Map<String, dynamic> rawResponse;
        try {
          rawResponse = await remote.syncResources(
            canonicalResourcesFilter: filter,
            bootstrap: bootstrap,
            syncToken: bootstrap ? null : token,
          );
        } on QuranApiException catch (e) {
          // Si le sync_token local est obsolète (ex: passage prelive -> production),
          // on relance automatiquement un bootstrap complet une seule fois.
          if (!bootstrap && e.statusCode == 410) {
            bootstrap = true;
            token = null;
            rawResponse = await remote.syncResources(
              canonicalResourcesFilter: filter,
              bootstrap: true,
              syncToken: null,
            );
          } else {
            rethrow;
          }
        }
        final response = rawResponse['sync'] is Map
            ? Map<String, dynamic>.from(rawResponse['sync'] as Map)
            : rawResponse;

        final changesRaw =
            response['mutations'] ?? response['changes'] ?? response['data'];
        final changes = changesRaw is List ? changesRaw : const [];

        // On applique d'abord les snapshots (qui font des appels HTTP et leurs propres
        // transactions/batches) hors d'une transaction ouverte, puis les petites mutations
        // restantes dans une transaction atomique.
        final snapshotMutations = <Map<String, dynamic>>[];
        final inlineMutations = <Map<String, dynamic>>[];
        for (final rawItem in changes) {
          if (rawItem is! Map) continue;
          final mutation = Map<String, dynamic>.from(rawItem);
          final snapshotUrl = mutation['snapshot_url']?.toString();
          if (snapshotUrl != null && snapshotUrl.isNotEmpty) {
            snapshotMutations.add(mutation);
          } else {
            inlineMutations.add(mutation);
          }
        }

        for (final mutation in snapshotMutations) {
          final group = (mutation['resource_group'] ?? mutation['group'] ?? '')
              .toString();
          _emit(
            SyncProgressEvent(
              phase: 'syncing',
              pagesProcessed: pagesProcessed,
              mutationsApplied: mutationsApplied,
              isRunning: true,
              message: 'Téléchargement des données ($group)…',
            ),
          );
          await _applyMutation(mutation);
          mutationsApplied++;
        }

        if (inlineMutations.isNotEmpty) {
          await local.db.transaction(() async {
            for (final mutation in inlineMutations) {
              await _applyMutation(mutation);
              mutationsApplied++;
            }
          });
        }

        final nextToken = response['next_sync_token']?.toString();
        if (nextToken != null && nextToken.isNotEmpty) {
          token = nextToken;
        }
        hasMore = response['has_more'] == true;
        bootstrap = false;
        pagesProcessed++;

        // Persistance intermédiaire pour permettre une reprise propre après interruption
        await local.upsertSyncState(
          canonicalFilter: filter,
          syncToken: token,
          status: hasMore ? 'syncing' : 'ok',
          lastSuccessfulSync: hasMore ? null : DateTime.now(),
          lastError: null,
        );

        _emit(
          SyncProgressEvent(
            phase: hasMore ? 'syncing' : 'completed',
            pagesProcessed: pagesProcessed,
            mutationsApplied: mutationsApplied,
            isRunning: hasMore,
            succeeded: !hasMore,
            message: hasMore
                ? 'Synchronisation… ($pagesProcessed page(s), $mutationsApplied élément(s))'
                : 'Synchronisation terminée.',
          ),
        );
      }

      if (hasMore && pagesProcessed >= maxPages) {
        throw const QuranSyncException(
          'Pagination Content Sync interrompue (limite de pages atteinte). Reprise possible.',
        );
      }
    } catch (e) {
      await local.upsertSyncState(
        canonicalFilter: filter,
        status: 'error',
        lastError: e.toString(),
      );
      _emit(
        SyncProgressEvent(
          phase: 'error',
          pagesProcessed: pagesProcessed,
          mutationsApplied: mutationsApplied,
          isRunning: false,
          succeeded: false,
          message: 'Synchronisation interrompue. Les données locales restent intactes.',
        ),
      );
      rethrow;
    } finally {
      _wordUthmaniLookup.clear();
      _isSyncing = false;
    }
  }

  Future<void> _refreshReferenceCatalogs() async {
    try {
      final chapters = await remote.fetchChapters(language: 'fr');
      if (chapters.isNotEmpty) {
        await local.upsertChapters(chapters);
      }
      final translations = await remote.fetchTranslationResources(language: 'fr');
      if (translations.isNotEmpty) {
        await local.upsertResourcesCatalog(translations);
      }
      final tafsirs = await remote.fetchTafsirResources(language: 'fr');
      if (tafsirs.isNotEmpty) {
        await local.upsertResourcesCatalog(tafsirs);
      }
      final chapterReciters =
          await remote.fetchReciters(scope: RecitationScope.chapter);
      if (chapterReciters.isNotEmpty) {
        await local.upsertReciters(chapterReciters);
      }
    } catch (_) {
      // Non bloquant : le cœur Content Sync a déjà été validé.
    }
  }

  Future<void> _applyMutation(Map<String, dynamic> mutation) async {
    final op = (mutation['type'] ?? mutation['operation'] ?? '')
        .toString()
        .toUpperCase();
    final resourceGroup =
        (mutation['resource_group'] ?? mutation['group'] ?? mutation['resource'] ?? '')
            .toString()
            .toLowerCase();
    final resourceId = _asInt(mutation['resource_id']);
    final snapshotUrl = mutation['snapshot_url']?.toString();

    // Si une URL de snapshot est fournie, elle remplace intégralement la ressource ciblée.
    if (snapshotUrl != null && snapshotUrl.isNotEmpty) {
      await _applySnapshot(
        resourceGroup: resourceGroup,
        resourceId: resourceId,
        snapshotUrl: snapshotUrl,
      );
      return;
    }

    final payloadRaw = mutation['payload'] ?? mutation['data'];
    final payload = payloadRaw is Map
        ? Map<String, dynamic>.from(payloadRaw)
        : const <String, dynamic>{};

    if (op == 'RESOURCE_DELETE' || op == 'RESOURCE_INVALIDATE' || op == 'DELETE') {
      await _handleDeleteMutation(resourceGroup, resourceId, payload);
      return;
    }

    // RESOURCE_CREATE / RESOURCE_UPDATE / UPSERT
    await _handleUpsertMutation(resourceGroup, resourceId, payload);
  }

  Future<void> _applySnapshot({
    required String resourceGroup,
    required int? resourceId,
    required String snapshotUrl,
  }) async {
    final data = await remote.fetchSnapshot(snapshotUrl);
    if (data == null) return;

    if (resourceGroup == 'quran_core') {
      await _applyQuranCoreSnapshot(data);
    } else if (resourceGroup == 'translations' && resourceId != null) {
      await _applyTranslationSnapshot(resourceId, data);
    } else if (resourceGroup == 'word_by_word_translations' &&
        resourceId != null) {
      await _applyWordSnapshot(resourceId, data);
    } else if (resourceGroup == 'tafsirs' && resourceId != null) {
      await _applyTafsirSnapshot(resourceId, data);
    } else if (resourceGroup == 'chapter_recitations' && resourceId != null) {
      await _applyChapterRecitationSnapshot(resourceId, data);
    }
  }

  Future<void> _applyQuranCoreSnapshot(dynamic data) async {
    if (data is! Map) return;
    final map = Map<String, dynamic>.from(data);

    // Format officiel Content Sync v4 : `records` contenant des entrées typées
    // (`chapter`, `verse`, `word`, `juz`, `hizb`, `rub_el_hizb`).
    final recordsRaw = map['records'];
    if (recordsRaw is List && recordsRaw.isNotEmpty) {
      final chapters = <QuranChapter>[];
      final verses = <QuranVerse>[];
      for (final raw in recordsRaw) {
        if (raw is! Map) continue;
        final rec = Map<String, dynamic>.from(raw);
        final type = (rec['record_type'] ?? rec['type'] ?? '').toString();
        if (type == 'chapter') {
          final ch = QuranDtos.chapterFromJson(rec);
          if (ch.id >= 1 && ch.id <= 114) chapters.add(ch);
        } else if (type == 'verse') {
          final v = QuranDtos.verseFromJson(rec);
          if (v.verseKey.isNotEmpty && v.textUthmani.isNotEmpty) {
            verses.add(v);
          }
        } else if (type == 'word') {
          final wordId = _asInt(rec['id'] ?? rec['word_id']);
          final arabic = (rec['text_uthmani'] ??
                  rec['text_qpc_hafs'] ??
                  rec['text_imlaei'] ??
                  rec['text'])
              ?.toString();
          if (wordId != null &&
              wordId > 0 &&
              arabic != null &&
              arabic.isNotEmpty) {
            _wordUthmaniLookup[wordId] = arabic;
          }
        }
      }
      if (chapters.isNotEmpty) {
        await local.upsertChapters(chapters);
      }
      const chunkSize = 500;
      for (var i = 0; i < verses.length; i += chunkSize) {
        final end = (i + chunkSize < verses.length)
            ? i + chunkSize
            : verses.length;
        await local.upsertVersesBundle(verses.sublist(i, end));
      }
      return;
    }

    // Rétrocompatibilité avec les payloads `{ chapters: [...], verses: [...] }`.
    final chaptersRaw = map['chapters'];
    if (chaptersRaw is List) {
      final chapters = chaptersRaw
          .whereType<Map>()
          .map((e) => QuranDtos.chapterFromJson(Map<String, dynamic>.from(e)))
          .where((c) => c.id >= 1 && c.id <= 114)
          .toList(growable: false);
      await local.upsertChapters(chapters);
    }

    final versesRaw = map['verses'];
    if (versesRaw is List) {
      final verses = versesRaw
          .whereType<Map>()
          .map((e) => QuranDtos.verseFromJson(Map<String, dynamic>.from(e)))
          .where((v) => v.verseKey.isNotEmpty && v.textUthmani.isNotEmpty)
          .toList(growable: false);
      const chunkSize = 500;
      for (var i = 0; i < verses.length; i += chunkSize) {
        final end = (i + chunkSize < verses.length)
            ? i + chunkSize
            : verses.length;
        await local.upsertVersesBundle(verses.sublist(i, end));
      }
    }
  }

  Future<void> _applyTranslationSnapshot(int resourceId, dynamic data) async {
    final list = _extractRecordList(data, const ['translations', 'records', 'items']);
    final rows = <QuranTranslation>[];
    for (final map in list) {
      final verseKey = map['verse_key']?.toString() ?? '';
      final text = QuranDtos.stripHtmlTags(map['text']?.toString() ?? '');
      if (verseKey.isEmpty || text.isEmpty) continue;
      rows.add(
        QuranTranslation(
          resourceId: resourceId,
          verseKey: verseKey,
          language: map['language_name']?.toString() ?? 'fr',
          text: text,
          resourceName: map['resource_name']?.toString(),
        ),
      );
    }
    if (rows.isNotEmpty) {
      await local.replaceTranslationsForResource(resourceId, rows);
    }
  }

  Future<void> _applyWordSnapshot(int resourceId, dynamic data) async {
    final list = _extractRecordList(
      data,
      const ['word_translations', 'words', 'records', 'items'],
    );
    final rows = <QuranWordItem>[];
    for (final map in list) {
      final verseKey = map['verse_key']?.toString() ?? '';
      final wordId = _asInt(map['word_id'] ?? map['id']) ?? 0;
      if (verseKey.isEmpty || wordId <= 0) continue;
      // Dans les snapshots `word_by_word_translations` v4, le champ `text`
      // contient la traduction (ex. français), jamais le texte arabe.
      final hasTranslationField = map['translation_text'] != null ||
          map['translation'] is Map ||
          map['language_name'] != null ||
          map['language_id'] != null;
      final translationText = map['translation_text']?.toString() ??
          (map['translation'] is Map
              ? (map['translation'] as Map)['text']?.toString()
              : (hasTranslationField ? map['text']?.toString() : null));
      final arabicText = map['text_uthmani']?.toString() ??
          _wordUthmaniLookup[wordId] ??
          (hasTranslationField ? '' : (map['text']?.toString() ?? ''));
      rows.add(
        QuranWordItem(
          wordId: wordId,
          verseKey: verseKey,
          resourceId: resourceId,
          position: _asInt(map['position']) ?? 0,
          textUthmani: arabicText,
          translationText: translationText,
          transliteration: map['transliteration']?.toString(),
          charTypeName: map['char_type_name']?.toString() ?? 'word',
          audioUrl: map['audio_url']?.toString(),
        ),
      );
    }
    if (rows.isNotEmpty) {
      await local.replaceWordsForResource(resourceId, rows);
    }
  }

  Future<void> _applyTafsirSnapshot(int resourceId, dynamic data) async {
    final list = _extractRecordList(data, const ['tafsirs', 'records', 'items']);
    final rows = <QuranTafsir>[];
    for (final map in list) {
      final tf = QuranDtos.tafsirFromJson(map, resourceId: resourceId);
      if (tf.verseKey.isEmpty || tf.text.isEmpty) continue;
      rows.add(tf);
    }
    if (rows.isNotEmpty) {
      await local.replaceTafsirsForResource(resourceId, rows);
    }
  }

  Future<void> _applyChapterRecitationSnapshot(
    int reciterId,
    dynamic data,
  ) async {
    final list = _extractRecordList(
      data,
      const ['audio_files', 'chapter_audio_files', 'records', 'items'],
    );
    final rows = list
        .map((m) => QuranDtos.chapterAudioFromJson(m, reciterId: reciterId))
        .whereType<QuranRecitationAudio>()
        .toList(growable: false);
    if (rows.isNotEmpty) {
      await local.upsertRecitations(rows);
    }
  }

  Future<void> _handleDeleteMutation(
    String resourceGroup,
    int? resourceId,
    Map<String, dynamic> payload,
  ) async {
    final verseKey = payload['verse_key']?.toString();
    if (verseKey == null || verseKey.isEmpty) return;
    if (resourceGroup == 'quran_core') {
      await local.deleteVerseByKey(verseKey);
    } else if (resourceGroup == 'translations' && resourceId != null) {
      await local.deleteTranslation(verseKey, resourceId);
    } else if (resourceGroup == 'tafsirs' && resourceId != null) {
      await local.deleteTafsir(verseKey, resourceId);
    }
  }

  Future<void> _handleUpsertMutation(
    String resourceGroup,
    int? resourceId,
    Map<String, dynamic> payload,
  ) async {
    if (payload.isEmpty) return;
    if (resourceGroup == 'quran_core') {
      if (payload.containsKey('verses_count')) {
        await local.upsertChapters([QuranDtos.chapterFromJson(payload)]);
      } else if (payload.containsKey('verse_key')) {
        await local.upsertVersesBundle([QuranDtos.verseFromJson(payload)]);
      }
    } else if (resourceGroup == 'translations' && resourceId != null) {
      final verseKey = payload['verse_key']?.toString() ?? '';
      final text = QuranDtos.stripHtmlTags(payload['text']?.toString() ?? '');
      if (verseKey.isNotEmpty && text.isNotEmpty) {
        await local.upsertTranslation(
          QuranTranslation(
            resourceId: resourceId,
            verseKey: verseKey,
            language: payload['language_name']?.toString() ?? 'fr',
            text: text,
            resourceName: payload['resource_name']?.toString(),
          ),
        );
      }
    } else if (resourceGroup == 'tafsirs' && resourceId != null) {
      final tf = QuranDtos.tafsirFromJson(payload, resourceId: resourceId);
      if (tf.verseKey.isNotEmpty && tf.text.isNotEmpty) {
        await local.upsertTafsir(tf);
      }
    } else if (resourceGroup == 'word_by_word_translations' &&
        resourceId != null) {
      final verseKey = payload['verse_key']?.toString() ?? '';
      final wordId = _asInt(payload['word_id'] ?? payload['id']) ?? 0;
      if (verseKey.isNotEmpty && wordId > 0) {
        await local.upsertWordTranslation(
          QuranWordItem(
            wordId: wordId,
            verseKey: verseKey,
            resourceId: resourceId,
            position: _asInt(payload['position']) ?? 0,
            textUthmani:
                payload['text_uthmani']?.toString() ?? payload['text']?.toString() ?? '',
            translationText: payload['translation_text']?.toString(),
            transliteration: payload['transliteration']?.toString(),
            charTypeName: payload['char_type_name']?.toString() ?? 'word',
            audioUrl: payload['audio_url']?.toString(),
          ),
        );
      }
    } else if (resourceGroup == 'chapter_recitations' && resourceId != null) {
      final audio =
          QuranDtos.chapterAudioFromJson(payload, reciterId: resourceId);
      if (audio != null) {
        await local.upsertRecitations([audio]);
      }
    }
  }

  List<Map<String, dynamic>> _extractRecordList(
    dynamic data,
    List<String> candidateKeys,
  ) {
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(growable: false);
    }
    if (data is Map) {
      for (final key in candidateKeys) {
        final nested = data[key];
        if (nested is List) {
          return nested
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList(growable: false);
        }
      }
    }
    return const [];
  }

  int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  void _emit(SyncProgressEvent event) {
    if (!_progressController.isClosed) {
      _progressController.add(event);
    }
  }

  void dispose() {
    _progressController.close();
  }
}
