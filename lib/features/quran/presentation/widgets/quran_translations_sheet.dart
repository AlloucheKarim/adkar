import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/design_system.dart';
import '../../../../core/network/quran_api_client.dart';
import '../../domain/entities/quran_entities.dart';
import 'quran_theme_palette.dart';

final Dio _externalDio = Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 12),
    receiveTimeout: const Duration(seconds: 15),
  ),
);

String _toArabicIndic(int number) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return number.toString().split('').map((ch) {
    final d = int.tryParse(ch);
    return d != null ? digits[d] : ch;
  }).join();
}

/// نافذة الترجمات المخصّصة للآية:
/// تعرض **الفرنسية** و**الإنجليزية** (`M.A.S. Abdel Haleem • ID 85`).
class VerseTranslationsSheet extends StatefulWidget {
  final QuranVerse verse;
  final String chapterNameArabic;
  final QuranThemePalette palette;
  final QuranApiClient apiClient;
  final double arabicFontSize;
  final bool isWarsh;

  const VerseTranslationsSheet({
    super.key,
    required this.verse,
    required this.chapterNameArabic,
    required this.palette,
    required this.apiClient,
    required this.arabicFontSize,
    this.isWarsh = false,
  });

  @override
  State<VerseTranslationsSheet> createState() =>
      VerseTranslationsSheetState();
}

enum _TranslationMode { all, french, english, russian, wordByWord }

class VerseTranslationsSheetState extends State<VerseTranslationsSheet> {
  static const int _frenchTranslationId = 136; // Montada Islamic Foundation
  static const int _englishTranslationId = 85; // M.A.S. Abdel Haleem

  _TranslationMode _mode = _TranslationMode.all;
  String? _frenchFallbackText;
  String? _frenchFallbackSource;
  bool _loadingFrench = false;

  String? _englishText;
  String? _englishSource;
  bool _loadingEnglish = true;

  String? _russianText;
  String? _russianSource;
  bool _loadingRussian = true;

  @override
  void initState() {
    super.initState();
    final localFr = widget.verse.translation?.text.trim();
    if (localFr == null || localFr.isEmpty) {
      _loadingFrench = true;
      _loadFrenchFallback();
    }
    _loadEnglish();
    _loadRussian();
  }

  static String _stripHtml(String raw) {
    return raw
        .replaceAll(RegExp(r'<sup[^>]*>.*?</sup>', dotAll: true), '')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .trim();
  }

  /// مواءمة ترقيم الفاتحة في ورش مع مصادر الترجمة المعتمدة على عدّ حفص.
  String get _lookupVerseKey {
    final key = widget.verse.verseKey;
    if (!widget.isWarsh) return key;
    final parts = key.split(':');
    if (parts.length == 2 && parts[0] == '1') {
      final v = int.tryParse(parts[1]);
      if (v != null && v >= 1 && v <= 7) {
        return '1:${v < 7 ? v + 1 : 7}';
      }
    }
    return key;
  }

  Future<({String text, String source})?> _fetchRemoteTranslation({
    required int translationId,
    required String cacheKey,
    required String fallbackSource,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(cacheKey);
      if (cached != null && cached.isNotEmpty) {
        return (text: cached, source: fallbackSource);
      }
    } catch (_) {}

    if (!widget.apiClient.isConfigured) return null;

    try {
      final json = await widget.apiClient.getJson(
        '/verses/by_key/${Uri.encodeComponent(_lookupVerseKey)}',
        queryParameters: {
          'translations': '$translationId',
          'translation_fields': 'resource_name,language_name',
        },
      );
      final verseMap = json['verse'];
      final list = verseMap is Map ? verseMap['translations'] : null;
      if (list is List && list.isNotEmpty && list.first is Map) {
        final first = Map<String, dynamic>.from(list.first as Map);
        final cleaned = _stripHtml(first['text']?.toString() ?? '');
        final src = first['resource_name']?.toString() ?? fallbackSource;
        if (cleaned.isNotEmpty) {
          SharedPreferences.getInstance()
              .then((p) => p.setString(cacheKey, cleaned))
              .ignore();
          return (text: cleaned, source: src);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<void> _loadFrenchFallback() async {
    final res = await _fetchRemoteTranslation(
      translationId: _frenchTranslationId,
      cacheKey: 'qf_fr_tr_$_lookupVerseKey',
      fallbackSource: 'Montada Islamic Foundation',
    );
    if (!mounted) return;
    setState(() {
      _frenchFallbackText = res?.text;
      _frenchFallbackSource = res?.source;
      _loadingFrench = false;
    });
  }

  Future<void> _loadEnglish() async {
    final res = await _fetchRemoteTranslation(
      translationId: _englishTranslationId,
      cacheKey: 'qf_en_tr_$_lookupVerseKey',
      fallbackSource: 'M.A.S. Abdel Haleem',
    );
    if (!mounted) return;
    setState(() {
      _englishText = res?.text;
      _englishSource = res?.source;
      _loadingEnglish = false;
    });
  }

  Future<void> _loadRussian() async {
    const fallbackSource = 'Elmir Kuliev';
    final cacheKey = 'aq_ru_kuliev_$_lookupVerseKey';
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(cacheKey);
      if (cached != null && cached.isNotEmpty) {
        if (!mounted) return;
        setState(() {
          _russianText = cached;
          _russianSource = fallbackSource;
          _loadingRussian = false;
        });
        return;
      }
    } catch (_) {}

    String? text;
    try {
      final resp = await _externalDio.get<dynamic>(
        'https://api.alquran.cloud/v1/ayah/${Uri.encodeComponent(_lookupVerseKey)}/ru.kuliev',
      );
      if (resp.statusCode == 200 && resp.data != null) {
        final body = resp.data is String
            ? jsonDecode(resp.data as String) as Map<String, dynamic>
            : Map<String, dynamic>.from(resp.data as Map);
        final data = body['data'];
        final rawText = data is Map ? data['text']?.toString().trim() : null;
        if (rawText != null && rawText.isNotEmpty) {
          text = rawText;
          SharedPreferences.getInstance()
              .then((p) => p.setString(cacheKey, rawText))
              .ignore();
        }
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _russianText = text;
      _russianSource = text != null ? fallbackSource : null;
      _loadingRussian = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final frText = widget.verse.translation?.text.trim();
    final frSource = widget.verse.translation?.resourceName;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: palette.sheetBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border.all(color: palette.goldBorder),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: palette.cardBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.translate_rounded,
                      size: 19,
                      color: palette.deepGold,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'ترجمة ${widget.chapterNameArabic} (${widget.verse.verseKey})',
                        style: AppTypography.header(
                          fontSize: 18,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: palette.textSecondary,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // بطاقة الآية العربية
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: palette.softSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.cardBorder),
                  ),
                  child: Text(
                    '${widget.verse.textUthmani} ﴿${_toArabicIndic(widget.verse.verseNumber)}﴾',
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.scheherazade(
                      fontSize: 22,
                      color: palette.textPrimary,
                    ).copyWith(height: 1.8),
                  ),
                ),
                const SizedBox(height: 14),

                // خيارات الترجمة السريعة موزعة بالتساوي في سطر واحد
                Row(
                  children: [
                    for (final opt in const [
                      (mode: _TranslationMode.all, label: 'الكل'),
                      (mode: _TranslationMode.french, label: 'الفرنسية'),
                      (mode: _TranslationMode.english, label: 'الإنجليزية'),
                      (mode: _TranslationMode.russian, label: 'الروسية'),
                      (mode: _TranslationMode.wordByWord, label: 'كلمة بكلمة'),
                    ])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Material(
                            color: _mode == opt.mode
                                ? palette.deepGold
                                : palette.softSurface,
                            shape: StadiumBorder(
                              side: BorderSide(
                                color: _mode == opt.mode
                                    ? palette.deepGold
                                    : palette.cardBorder,
                                width: _mode == opt.mode ? 1.1 : 0.9,
                              ),
                            ),
                            child: InkWell(
                              customBorder: const StadiumBorder(),
                              onTap: () => setState(() => _mode = opt.mode),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 7,
                                  horizontal: 4,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    opt.label,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.uiBody(
                                      fontSize: 11,
                                      fontWeight: _mode == opt.mode
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: _mode == opt.mode
                                          ? const Color(0xFFFFFCF5)
                                          : palette.textPrimary,
                                    ).copyWith(height: 1.2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),

                // بطاقة الترجمة الفرنسية
                if (_mode == _TranslationMode.all ||
                    _mode == _TranslationMode.french) ...[
                  if (_loadingFrench)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: palette.softSurface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: palette.cardBorder),
                      ),
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: palette.deepGold,
                          ),
                        ),
                      ),
                    )
                  else
                    _TranslationLangCard(
                      palette: palette,
                      langBadge: 'الفرنسية • Français',
                      text: (frText != null && frText.isNotEmpty)
                          ? frText
                          : (_frenchFallbackText != null &&
                                  _frenchFallbackText!.isNotEmpty)
                              ? _frenchFallbackText!
                              : 'الترجمة الفرنسية غير متاحة حالياً لهذه الآية.',
                      isEmpty: (frText == null || frText.isEmpty) &&
                          (_frenchFallbackText == null ||
                              _frenchFallbackText!.isEmpty),
                      source: (frText != null && frText.isNotEmpty)
                          ? frSource
                          : _frenchFallbackSource,
                    ),
                  if (_mode == _TranslationMode.all)
                    const SizedBox(height: 12),
                ],

                // بطاقة الترجمة الإنجليزية
                if (_mode == _TranslationMode.all ||
                    _mode == _TranslationMode.english) ...[
                  if (_loadingEnglish)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: palette.cardBackground,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: palette.cardBorder),
                      ),
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: palette.deepGold,
                          ),
                        ),
                      ),
                    )
                  else
                    _TranslationLangCard(
                      palette: palette,
                      langBadge: 'الإنجليزية • English',
                      text: (_englishText != null && _englishText!.isNotEmpty)
                          ? _englishText!
                          : 'الترجمة الإنجليزية غير متاحة حالياً (تحققي من الاتصال).',
                      isEmpty: _englishText == null || _englishText!.isEmpty,
                      source: _englishSource,
                    ),
                  if (_mode == _TranslationMode.all)
                    const SizedBox(height: 12),
                ],

                // بطاقة الترجمة الروسية
                if (_mode == _TranslationMode.all ||
                    _mode == _TranslationMode.russian) ...[
                  if (_loadingRussian)
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: palette.cardBackground,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: palette.cardBorder),
                      ),
                      child: Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: palette.deepGold,
                          ),
                        ),
                      ),
                    )
                  else
                    _TranslationLangCard(
                      palette: palette,
                      langBadge: 'الروسية • Русский',
                      text: (_russianText != null && _russianText!.isNotEmpty)
                          ? _russianText!
                          : 'الترجمة الروسية غير متاحة حالياً (تحققي من الاتصال).',
                      isEmpty: _russianText == null || _russianText!.isEmpty,
                      source: _russianSource,
                    ),
                ],

                // وضع كلمة بكلمة (الفرنسية / الإنجليزية)
                if (_mode == _TranslationMode.wordByWord)
                  WordByWordSection(
                    verse: widget.verse,
                    palette: palette,
                    arabicFontSize: widget.arabicFontSize,
                    apiClient: widget.apiClient,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TranslationLangCard extends StatelessWidget {
  final QuranThemePalette palette;
  final String langBadge;
  final String text;
  final bool isEmpty;
  final String? source;

  const _TranslationLangCard({
    required this.palette,
    required this.langBadge,
    required this.text,
    required this.isEmpty,
    this.source,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.cardBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.goldBorder.withValues(alpha: 0.72)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: palette.accentGold.withValues(alpha: 0.20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                langBadge,
                style: AppTypography.uiBody(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: palette.deepGold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Directionality(
            textDirection: isEmpty ? TextDirection.rtl : TextDirection.ltr,
            child: Text(
              text,
              textAlign: isEmpty ? TextAlign.center : TextAlign.left,
              style: isEmpty
                  ? AppTypography.uiBody(
                      fontSize: 13,
                      color: palette.textSecondary,
                    )
                  : AppTypography.phonetic(
                      fontSize: 15,
                      color: palette.textPrimary,
                    ).copyWith(height: 1.55),
            ),
          ),
          if (!isEmpty && source != null && source!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                'المصدر: $source',
                textDirection: TextDirection.rtl,
                style: AppTypography.uiBody(
                  fontSize: 11,
                  color: palette.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// قسم «ترجمة كلمة بكلمة» مع تبديل فوري بين **الفرنسية (806)** و**الإنجليزية**
/// (يجلب الكلمات الإنجليزية رسمياً من Quran Foundation API ويخزّنها محلياً).
class WordByWordSection extends StatefulWidget {
  final QuranVerse verse;
  final QuranThemePalette palette;
  final double arabicFontSize;
  final QuranApiClient apiClient;

  const WordByWordSection({
    super.key,
    required this.verse,
    required this.palette,
    required this.arabicFontSize,
    required this.apiClient,
  });

  @override
  State<WordByWordSection> createState() => WordByWordSectionState();
}

class WordByWordSectionState extends State<WordByWordSection> {
  bool _english = false;
  bool _loadingEn = false;
  List<({String arabic, String trans})>? _enWords;
  String? _enError;

  Future<void> _selectEnglish() async {
    setState(() {
      _english = true;
      _enError = null;
    });
    if (_enWords != null || _loadingEn) return;

    final cacheKey = 'qf_en_wbw_${widget.verse.verseKey}';
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(cacheKey);
      if (cached != null && cached.isNotEmpty) {
        final decoded = jsonDecode(cached) as List<dynamic>;
        final parsed = decoded
            .whereType<Map>()
            .map(
              (m) => (
                arabic: m['a']?.toString() ?? '',
                trans: m['t']?.toString() ?? '',
              ),
            )
            .where((e) => e.arabic.isNotEmpty)
            .toList(growable: false);
        if (parsed.isNotEmpty && mounted) {
          setState(() => _enWords = parsed);
          return;
        }
      }
    } catch (_) {}

    if (!widget.apiClient.isConfigured) {
      if (mounted) {
        setState(() => _enError = 'الترجمة الإنجليزية غير متاحة بدون اتصال.');
      }
      return;
    }

    setState(() => _loadingEn = true);
    try {
      final json = await widget.apiClient.getJson(
        '/verses/by_key/${Uri.encodeComponent(widget.verse.verseKey)}',
        queryParameters: {
          'language': 'en',
          'words': 'true',
          'word_fields': 'text_uthmani,position,char_type_name',
        },
      );
      final verseMap = json['verse'];
      final rawWords = verseMap is Map ? verseMap['words'] : null;
      if (rawWords is List) {
        final parsed = <({String arabic, String trans})>[];
        for (final raw in rawWords) {
          if (raw is! Map) continue;
          if (raw['char_type_name']?.toString() == 'end') continue;
          final arabic = raw['text_uthmani']?.toString() ?? '';
          final trMap = raw['translation'];
          final trans =
              trMap is Map ? (trMap['text']?.toString().trim() ?? '') : '';
          if (arabic.isNotEmpty) {
            parsed.add((arabic: arabic, trans: trans));
          }
        }
        if (parsed.isNotEmpty) {
          SharedPreferences.getInstance().then((prefs) {
            final encoded = jsonEncode(
              parsed.map((e) => {'a': e.arabic, 't': e.trans}).toList(),
            );
            prefs.setString(cacheKey, encoded);
          }).ignore();
          if (mounted) {
            setState(() {
              _enWords = parsed;
              _loadingEn = false;
            });
          }
          return;
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _loadingEn = false;
        _enError = 'تعذّر تحميل الترجمة الإنجليزية كلمة بكلمة حالياً.';
      });
    }
  }

  Widget _langPill({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    final palette = widget.palette;
    return Material(
      color: active ? palette.deepGold : palette.softSurface,
      shape: StadiumBorder(
        side: BorderSide(
          color: active ? palette.deepGold : palette.cardBorder,
          width: 0.9,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          child: Text(
            label,
            style: AppTypography.uiBody(
              fontSize: 11,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              color: active ? const Color(0xFFFFFCF5) : palette.textPrimary,
            ).copyWith(height: 1.2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final frWords = widget.verse.words
        .where((w) => !w.isEndMarker)
        .map((w) => (arabic: w.textUthmani, trans: w.translationText ?? ''))
        .toList(growable: false);
    final wordsToShow = _english ? (_enWords ?? const []) : frWords;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              'ترجمة كلمة بكلمة',
              style: AppTypography.uiBody(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: palette.deepGold,
              ),
            ),
            const Spacer(),
            _langPill(
              label: 'الفرنسية',
              active: !_english,
              onTap: () => setState(() => _english = false),
            ),
            const SizedBox(width: 6),
            _langPill(
              label: 'الإنجليزية',
              active: _english,
              onTap: _selectEnglish,
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_english && _loadingEn)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: palette.deepGold,
                ),
              ),
            ),
          )
        else if (_english && _enError != null)
          Text(
            _enError!,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTypography.uiBody(
              fontSize: 12,
              color: palette.textSecondary,
            ),
          )
        else
          Directionality(
            textDirection: TextDirection.rtl,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: wordsToShow.map((w) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: palette.softSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: palette.cardBorder),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        w.arabic,
                        textDirection: TextDirection.rtl,
                        style: AppTypography.scheherazade(
                          fontSize: widget.arabicFontSize * 0.88,
                          color: palette.textPrimary,
                        ),
                      ),
                      if (w.trans.trim().isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            w.trans.trim(),
                            textAlign: TextAlign.center,
                            style: AppTypography.phonetic(
                              fontSize: 11,
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(growable: false),
            ),
          ),
      ],
    );
  }
}
