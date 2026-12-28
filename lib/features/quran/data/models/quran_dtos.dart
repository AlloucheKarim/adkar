import '../../domain/entities/quran_entities.dart';

/// Utilitaires de parsing robustes pour les réponses Quran Foundation Content API v4
/// et Content Sync. Aucune donnée fictive n'est injectée en cas de champ absent.
class QuranDtos {
  const QuranDtos._();

  static QuranChapter chapterFromJson(Map<String, dynamic> json) {
    final translated = json['translated_name'];
    String? nameFrench;
    if (translated is Map) {
      final lang = translated['language_name']?.toString().toLowerCase() ?? '';
      if (lang.startsWith('french') || lang == 'fr' || lang.startsWith('français')) {
        nameFrench = translated['name']?.toString();
      }
    }

    return QuranChapter(
      id: _asInt(json['id']) ?? 0,
      nameArabic: json['name_arabic']?.toString() ?? '',
      nameSimple: json['name_simple']?.toString() ?? '',
      nameComplex: json['name_complex']?.toString() ?? '',
      nameFrench: nameFrench,
      revelationPlace: json['revelation_place']?.toString() ?? '',
      revelationOrder: _asInt(json['revelation_order']) ?? 0,
      versesCount: _asInt(json['verses_count']) ?? 0,
      chapterOrder: _asInt(json['chapter_order'] ?? json['id']) ?? 0,
      bismillahPre: json['bismillah_pre'] is bool
          ? json['bismillah_pre'] as bool
          : true,
    );
  }

  static QuranVerse verseFromJson(
    Map<String, dynamic> json, {
    int? defaultWordResourceId,
  }) {
    final verseKey = json['verse_key']?.toString() ?? '';
    final keyParts = verseKey.split(':');
    final chapterId =
        _asInt(json['chapter_id']) ?? (keyParts.isNotEmpty ? int.tryParse(keyParts[0]) : null) ?? 0;
    final verseNumber =
        _asInt(json['verse_number']) ?? (keyParts.length > 1 ? int.tryParse(keyParts[1]) : null) ?? 0;

    QuranTranslation? translation;
    final translationsRaw = json['translations'];
    if (translationsRaw is List && translationsRaw.isNotEmpty) {
      final first = translationsRaw.first;
      if (first is Map) {
        final tMap = Map<String, dynamic>.from(first);
        translation = QuranTranslation(
          resourceId: _asInt(tMap['resource_id']) ?? 0,
          verseKey: verseKey,
          language: tMap['language_name']?.toString() ?? 'fr',
          text: stripHtmlTags(tMap['text']?.toString() ?? ''),
          resourceName: tMap['resource_name']?.toString(),
        );
      }
    }

    final words = <QuranWordItem>[];
    final wordsRaw = json['words'];
    if (wordsRaw is List) {
      for (final raw in wordsRaw) {
        if (raw is Map) {
          final w = Map<String, dynamic>.from(raw);
          final tr = w['translation'];
          final tl = w['transliteration'];
          words.add(
            QuranWordItem(
              wordId: _asInt(w['id']) ?? 0,
              verseKey: verseKey,
              resourceId: defaultWordResourceId ??
                  (tr is Map ? _asInt(tr['resource_id']) : null) ??
                  806,
              position: _asInt(w['position']) ?? 0,
              textUthmani:
                  w['text_uthmani']?.toString() ?? w['text']?.toString() ?? '',
              translationText: tr is Map ? tr['text']?.toString() : null,
              transliteration: tl is Map ? tl['text']?.toString() : null,
              charTypeName: w['char_type_name']?.toString() ?? 'word',
              audioUrl: _normalizeAudioUrl(w['audio_url']?.toString()),
            ),
          );
        }
      }
    }

    return QuranVerse(
      id: _asInt(json['id']) ?? 0,
      verseKey: verseKey,
      chapterId: chapterId,
      verseNumber: verseNumber,
      textUthmani: json['text_uthmani']?.toString() ?? '',
      textTajweed: json['text_uthmani_tajweed']?.toString(),
      juzNumber: _asInt(json['juz_number']) ?? 0,
      hizbNumber: _asInt(json['hizb_number']) ?? 0,
      rubElHizbNumber: _asInt(json['rub_el_hizb_number']) ?? 0,
      pageNumber: _asInt(json['page_number']) ?? 0,
      translation: translation,
      words: words,
    );
  }

  static QuranTafsir tafsirFromJson(
    Map<String, dynamic> json, {
    required int resourceId,
    String? fallbackVerseKey,
    String? language,
    String? authorName,
    String? resourceName,
  }) {
    return QuranTafsir(
      resourceId: _asInt(json['resource_id']) ?? resourceId,
      verseKey: json['verse_key']?.toString() ?? fallbackVerseKey ?? '',
      text: stripHtmlTags(json['text']?.toString() ?? ''),
      authorName: json['author_name']?.toString() ?? authorName,
      resourceName: json['resource_name']?.toString() ?? resourceName,
      language: json['language_name']?.toString() ?? language ?? '',
    );
  }

  static QuranResourceInfo resourceFromJson(
    String resourceType,
    Map<String, dynamic> json,
  ) {
    final translated = json['translated_name'];
    final translatedName =
        translated is Map ? translated['name']?.toString() : null;
    return QuranResourceInfo(
      resourceType: resourceType,
      resourceId: _asInt(json['id']) ?? 0,
      name: json['name']?.toString() ?? translatedName ?? '',
      authorName: json['author_name']?.toString(),
      languageName: json['language_name']?.toString(),
      slug: json['slug']?.toString(),
    );
  }

  static QuranReciter reciterFromJson(
    Map<String, dynamic> json, {
    required RecitationScope scope,
  }) {
    final translated = json['translated_name'];
    final translatedName =
        translated is Map ? translated['name']?.toString() : null;
    final translatedLang =
        translated is Map ? translated['language_name']?.toString() : null;
    final isArabicTranslated =
        translatedLang != null && translatedLang.toLowerCase().startsWith('ar');
    final arabicName = json['arabic_name']?.toString() ??
        (isArabicTranslated ? translatedName : null);
    final name = (isArabicTranslated && translatedName != null && translatedName.isNotEmpty)
        ? translatedName
        : (json['reciter_name']?.toString() ??
            json['name']?.toString() ??
            translatedName ??
            '');
    final styleRaw = json['style'];
    final style = styleRaw is Map
        ? styleRaw['name']?.toString()
        : styleRaw?.toString();

    return QuranReciter(
      id: _asInt(json['id']) ?? 0,
      name: name,
      arabicName: arabicName,
      style: style,
      scope: scope,
      languageName: translatedLang,
    );
  }

  static QuranRecitationAudio? ayahAudioFromJson(
    Map<String, dynamic> json, {
    required int reciterId,
    required int chapterId,
  }) {
    final url = _normalizeAudioUrl(json['url']?.toString());
    final verseKey = json['verse_key']?.toString() ?? '';
    if (url == null || url.isEmpty || verseKey.isEmpty) return null;
    return QuranRecitationAudio(
      id: _asInt(json['id']) ?? 0,
      reciterId: reciterId,
      chapterId: chapterId,
      verseKey: verseKey,
      audioUrl: url,
      durationMs: _asInt(json['duration']) ?? 0,
      isChapterLevel: false,
    );
  }

  static QuranRecitationAudio? chapterAudioFromJson(
    Map<String, dynamic> json, {
    required int reciterId,
  }) {
    final url = _normalizeAudioUrl(json['audio_url']?.toString());
    final chapterId = _asInt(json['chapter_id']) ?? 0;
    if (url == null || url.isEmpty || chapterId <= 0) return null;
    return QuranRecitationAudio(
      id: _asInt(json['id']) ?? 0,
      reciterId: reciterId,
      chapterId: chapterId,
      verseKey: '$chapterId:0',
      audioUrl: url,
      durationMs: _asInt(json['duration']) ?? 0,
      isChapterLevel: true,
      segmentsJson: json['timestamps']?.toString(),
    );
  }

  /// Normalise uniquement les URLs audio relatives retournées par QF (`//` ou chemin CDN).
  static String? _normalizeAudioUrl(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('https://') || trimmed.startsWith('http://')) {
      return trimmed;
    }
    if (trimmed.startsWith('//')) {
      return 'https:$trimmed';
    }
    return 'https://verses.quran.foundation/$trimmed';
  }

  /// Retire uniquement les balises HTML de notes de bas de page dans les traductions/tafsirs.
  /// Ne JAMAIS utiliser sur le texte arabe coranique.
  static String stripHtmlTags(String raw) {
    if (raw.isEmpty) return '';
    return raw
        .replaceAll(RegExp(r'<sup[^>]*>.*?</sup>', caseSensitive: false), '')
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ')
        .trim();
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
