import '../../../../core/network/quran_api_client.dart';
import '../../domain/entities/quran_entities.dart';
import '../models/quran_dtos.dart';

/// Source de données distante vers le backend proxy Quran Foundation v4.
class QuranRemoteDataSource {
  final QuranApiClient _client;

  QuranRemoteDataSource(this._client);

  bool get isConfigured => _client.isConfigured;

  Future<List<QuranChapter>> fetchChapters({String language = 'fr'}) async {
    final json = await _client.getJson(
      '/chapters',
      queryParameters: {'language': language},
    );
    final list = json['chapters'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map((e) => QuranDtos.chapterFromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<List<QuranVerse>> fetchVersesByChapter(
    int chapterId, {
    String language = 'fr',
    int? translationId,
    bool includeWords = true,
    int? wordByWordResourceId,
    int page = 1,
    int perPage = 50,
  }) async {
    final query = <String, dynamic>{
      'language': language,
      'fields':
          'text_uthmani,text_uthmani_tajweed,chapter_id,juz_number,hizb_number,rub_el_hizb_number,page_number',
      'page': page,
      'per_page': perPage,
    };
    if (translationId != null) {
      query['translations'] = '$translationId';
      query['translation_fields'] = 'resource_id,resource_name,language_name';
    }
    if (includeWords) {
      query['words'] = 'true';
      query['word_fields'] = 'text_uthmani,position,char_type_name,audio_url';
    }
    final json = await _client.getJson(
      '/verses/by_chapter/$chapterId',
      queryParameters: query,
    );
    final list = json['verses'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map(
          (e) => QuranDtos.verseFromJson(
            Map<String, dynamic>.from(e),
            defaultWordResourceId: wordByWordResourceId,
          ),
        )
        .toList(growable: false);
  }

  Future<List<QuranResourceInfo>> fetchTranslationResources({
    String language = 'fr',
  }) async {
    final json = await _client.getJson(
      '/resources/translations',
      queryParameters: {'language': language},
    );
    final list = json['translations'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map(
          (e) => QuranDtos.resourceFromJson(
            'translation',
            Map<String, dynamic>.from(e),
          ),
        )
        .toList(growable: false);
  }

  Future<List<QuranResourceInfo>> fetchTafsirResources({
    String language = 'fr',
  }) async {
    final json = await _client.getJson(
      '/resources/tafsirs',
      queryParameters: {'language': language},
    );
    final list = json['tafsirs'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map(
          (e) => QuranDtos.resourceFromJson(
            'tafsir',
            Map<String, dynamic>.from(e),
          ),
        )
        .toList(growable: false);
  }

  Future<QuranTafsir?> fetchTafsirByAyah(
    int tafsirId,
    String verseKey, {
    String? language,
  }) async {
    final json = await _client.getJson(
      '/tafsirs/$tafsirId/by_ayah/${Uri.encodeComponent(verseKey)}',
      queryParameters: language != null ? {'locale': language} : null,
    );
    final raw = json['tafsir'];
    if (raw is! Map) return null;
    return QuranDtos.tafsirFromJson(
      Map<String, dynamic>.from(raw),
      resourceId: tafsirId,
      fallbackVerseKey: verseKey,
      language: language,
    );
  }

  Future<List<QuranReciter>> fetchReciters({
    RecitationScope scope = RecitationScope.chapter,
    String language = 'fr',
  }) async {
    final path = scope == RecitationScope.chapter
        ? '/resources/chapter_reciters'
        : '/resources/recitations';
    final json = await _client.getJson(
      path,
      queryParameters: {'language': language},
    );
    final list = json['reciters'] ?? json['recitations'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map(
          (e) => QuranDtos.reciterFromJson(
            Map<String, dynamic>.from(e),
            scope: scope,
          ),
        )
        .where((r) => r.id > 0 && r.name.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<QuranRecitationAudio>> fetchAyahAudioByChapter(
    int reciterId,
    int chapterId,
  ) async {
    final json = await _client.getJson(
      '/recitations/$reciterId/by_chapter/$chapterId',
      queryParameters: {'per_page': 300},
    );
    final list = json['audio_files'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map(
          (e) => QuranDtos.ayahAudioFromJson(
            Map<String, dynamic>.from(e),
            reciterId: reciterId,
            chapterId: chapterId,
          ),
        )
        .whereType<QuranRecitationAudio>()
        .toList(growable: false);
  }

  Future<QuranRecitationAudio?> fetchChapterAudio(
    int reciterId,
    int chapterId,
  ) async {
    final json = await _client.getJson(
      '/chapter_recitations/$reciterId/$chapterId',
      queryParameters: {'segments': 'true'},
    );
    final raw = json['audio_file'];
    if (raw is! Map) return null;
    return QuranDtos.chapterAudioFromJson(
      Map<String, dynamic>.from(raw),
      reciterId: reciterId,
    );
  }

  /// Appelle l'endpoint officiel Content Resource Sync.
  Future<Map<String, dynamic>> syncResources({
    required String canonicalResourcesFilter,
    bool bootstrap = false,
    String? syncToken,
  }) {
    final query = <String, dynamic>{
      'resources': canonicalResourcesFilter,
    };
    if (bootstrap) {
      query['bootstrap'] = 'true';
    }
    if (syncToken != null && syncToken.isNotEmpty) {
      query['sync_token'] = syncToken;
    }
    return _client.getJson('/resources/sync', queryParameters: query);
  }

  Future<dynamic> fetchSnapshot(String snapshotUrl) {
    final trimmed = snapshotUrl.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return _client.fetchExternalJson(trimmed);
    }
    final normalizedPath = trimmed.startsWith('/api/v4/')
        ? trimmed.substring('/api/v4'.length)
        : trimmed;
    return _client.getJson(
      normalizedPath,
      receiveTimeout: const Duration(minutes: 3),
    );
  }
}
