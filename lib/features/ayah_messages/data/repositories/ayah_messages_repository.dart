import 'dart:math';

import '../../../../core/storage/quran_preferences_store.dart';
import '../../../quran/domain/entities/quran_entities.dart';
import '../../../quran/domain/repositories/quran_repository.dart';
import '../../../quran_audio/services/quran_audio_service.dart';
import '../../../quran_search/domain/arabic_search_normalizer.dart';
import '../../domain/models/ayah_message.dart';
import '../datasources/ayah_messages_asset_datasource.dart';

/// Longueurs canoniques des 114 sourates selon la numérotation Hafs 'an 'Asim.
const List<int> kHafsSurahVerseCounts = [
  7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, 128,
  111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34, 30, 73,
  54, 45, 83, 182, 88, 75, 85, 54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60,
  49, 62, 55, 78, 96, 29, 22, 24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52, 44,
  28, 28, 20, 56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19, 26, 30,
  20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5, 4, 7, 3, 6, 3, 5, 4,
  5, 6,
];

/// Exception métier claire lorsque l'écoute d'un verset unique n'est pas possible
/// avec un récitateur de niveau sourate (`RecitationScope.chapter`).
class SingleAyahAudioUnavailableException implements Exception {
  final String messageAr;
  const SingleAyahAudioUnavailableException(this.messageAr);

  @override
  String toString() => messageAr;
}

/// Repository principal de « آية ورسالة » (Offline-First).
class AyahMessagesRepository {
  final AyahMessagesAssetDataSource _assetDataSource;
  final QuranRepository _quranRepository;

  List<AyahMessage>? _cachedMessages;

  AyahMessagesRepository({
    required AyahMessagesAssetDataSource assetDataSource,
    required QuranRepository quranRepository,
  })  : _assetDataSource = assetDataSource,
        _quranRepository = quranRepository;

  static bool isValidHafsReference(int surahNumber, int ayahNumber) {
    if (surahNumber < 1 || surahNumber > 114) return false;
    return ayahNumber >= 1 && ayahNumber <= kHafsSurahVerseCounts[surahNumber - 1];
  }

  Future<List<AyahMessage>> getAllMessages({bool forceReload = false}) async {
    if (!forceReload && _cachedMessages != null) {
      return _cachedMessages!;
    }
    final loaded = await _assetDataSource.loadMessages();
    _cachedMessages = loaded;
    return loaded;
  }

  Future<AyahMessage?> getMessageById(String id) async {
    final all = await getAllMessages();
    for (final m in all) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// Construit la liste ordonnée des thématiques (73 en mode debug) avec leur nombre exact.
  Future<List<AyahMessageTheme>> getThemes() async {
    final all = await getAllMessages();
    final counts = <String, int>{};
    final labels = <String, String>{};
    for (final m in all) {
      for (final slug in m.categories) {
        counts[slug] = (counts[slug] ?? 0) + 1;
        labels.putIfAbsent(slug, () => m.categoryLabelAr);
      }
    }
    return counts.entries
        .map(
          (e) => AyahMessageTheme(
            slug: e.key,
            labelAr: labels[e.key] ?? e.key,
            count: e.value,
          ),
        )
        .toList(growable: false);
  }

  /// Recherche & filtrage local multi-critères (utilisant `ArabicSearchNormalizer`).
  List<AyahMessage> filterMessages({
    required List<AyahMessage> messages,
    required AyahMessageFilter filter,
    Set<String> readIds = const {},
  }) {
    final rawQuery = filter.query.trim();
    final verseKeyQuery = ArabicSearchNormalizer.parseVerseKeyQuery(rawQuery);
    final normalizedQuery = ArabicSearchNormalizer.normalize(rawQuery);

    return messages.where((m) {
      if (filter.surahNumber != null && m.surahNumber != filter.surahNumber) {
        return false;
      }
      if (filter.themeSlug != null &&
          filter.themeSlug!.isNotEmpty &&
          !m.categories.contains(filter.themeSlug)) {
        return false;
      }
      if (filter.isRead != null) {
        final isRead = readIds.contains(m.id);
        if (filter.isRead! && !isRead) return false;
        if (!filter.isRead! && isRead) return false;
      }
      if (rawQuery.isEmpty) return true;
      if (verseKeyQuery != null && m.verseKey == verseKeyQuery) return true;

      final haystack = ArabicSearchNormalizer.normalize(
        '${m.categoryLabelAr} ${m.simpleMeaning} ${m.heartMessage} '
        '${m.reflectionQuestion} ${m.dailyAction} ${m.dua}',
      );
      return haystack.contains(normalizedQuery);
    }).toList(growable: false);
  }

  /// Navigation « السابق / التالي » au sein d'une liste donnée (ou globale).
  AyahMessage? getPreviousMessage({
    required List<AyahMessage> scope,
    required String currentId,
  }) {
    final idx = scope.indexWhere((m) => m.id == currentId);
    if (idx <= 0) return null;
    return scope[idx - 1];
  }

  AyahMessage? getNextMessage({
    required List<AyahMessage> scope,
    required String currentId,
  }) {
    final idx = scope.indexWhere((m) => m.id == currentId);
    if (idx < 0 || idx >= scope.length - 1) return null;
    return scope[idx + 1];
  }

  /// Sélectionne un message aléatoire sans jamais modifier la progression quotidienne.
  AyahMessage? getRandomMessage({
    required List<AyahMessage> scope,
    String? excludeId,
    Random? random,
  }) {
    if (scope.isEmpty) return null;
    if (scope.length == 1) return scope.first;
    final candidates = excludeId == null
        ? scope
        : scope.where((m) => m.id != excludeId).toList(growable: false);
    final pool = candidates.isEmpty ? scope : candidates;
    final rng = random ?? Random();
    return pool[rng.nextInt(pool.length)];
  }

  /// Récupère le verset coranique authentique depuis le cache SQLite prioritaire.
  /// Ne retourne JAMAIS de texte coranique fictif : retourne `null` si absent hors ligne.
  Future<QuranVerse?> getAuthenticVerse(AyahMessage message) {
    return _quranRepository.getVerseByKey(
      message.verseKey,
      includeWords: false,
    );
  }

  /// Récupère les métadonnées de sourate (nom arabe, etc.).
  Future<QuranChapter?> getChapter(int surahNumber) {
    return _quranRepository.getChapterById(surahNumber);
  }

  /// Résout l'identifiant numérique officiel du Tafsir correspondant à `tafsirSourceId`
  /// (`ar-tafsir-muyassar`), sans JAMAIS confondre avec `simpleMeaning` ni `heartMessage`.
  int? resolveOfficialTafsirResourceId({
    required List<QuranResourceInfo> resources,
    required String tafsirSourceId,
  }) {
    final target = tafsirSourceId.toLowerCase().replaceAll('_', '-');
    for (final r in resources) {
      final name = r.name.toLowerCase();
      final slug = (r.slug ?? '').toLowerCase().replaceAll('_', '-');
      if (slug == target) return r.resourceId;
      if (target.contains('muyassar') &&
          (name.contains('muyassar') ||
              name.contains('الميسر') ||
              slug.contains('muyassar'))) {
        return r.resourceId;
      }
    }
    return null;
  }

  /// Lance la lecture AUDIO STRICTEMENT limitée à la seule Ayah demandée.
  /// S'arrête automatiquement à la fin du verset grâce à `RecitationEndMode.singleVerse`.
  Future<void> playSingleAyah({
    required QuranAudioService audioService,
    required QuranReciter reciter,
    required AyahMessage message,
    String? chapterName,
  }) async {
    if (reciter.scope != RecitationScope.ayah) {
      throw const SingleAyahAudioUnavailableException(
        'الاستماع لآية واحدة يتطلب قارئًا بنظام «آية بآية».',
      );
    }
    await audioService.playChapter(
      reciter: reciter,
      chapterId: message.surahNumber,
      chapterName: chapterName,
      startVerseKey: message.verseKey,
      repeatConfig: RecitationRepeatConfig(
        startChapterId: message.surahNumber,
        startVerse: message.ayahNumber,
        endMode: RecitationEndMode.singleVerse,
        endVerse: message.ayahNumber,
        repeatPerVerse: 1,
        repeatRange: 1,
      ),
    );
  }
}
