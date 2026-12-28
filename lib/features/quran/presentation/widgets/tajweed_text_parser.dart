import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Définition d'une règle officielle de Tajwid (Quran Foundation `text_uthmani_tajweed`).
class TajweedRuleInfo {
  final String cssClass;
  final String nameAr;
  final String nameFr;
  final String descriptionAr;
  final Color color;

  const TajweedRuleInfo({
    required this.cssClass,
    required this.nameAr,
    required this.nameFr,
    required this.descriptionAr,
    required this.color,
  });
}

/// Parseur officiel pour le champ `text_uthmani_tajweed` retourné par Quran Foundation v4.
///
/// RÈGLE SACRÉE :
/// - Ne modifie, ne supprime et ne normalise JAMAIS les lettres arabes ni les diacritiques.
/// - Extrait uniquement les balises `<tajweed class="...">...</tajweed>` et `<span class="end">`.
class TajweedTextParser {
  const TajweedTextParser._();

  /// لوحة ألوان «مصحف التجويد» الكلاسيكية (دار المعرفة) مطابقة لصورة المرجع:
  /// - مدّ لازم (6 حركات): عنابي غامق
  /// - مدّ مشبع/واجب متّصل (4–6 حركات): وردي قرمزي
  /// - مدّ جائز (2/4/6 حركات): برتقالي
  /// - مدّ طبيعي (حركتان): ذهبي عسلي
  /// - إخفاء وغنّة وإدغام بغنّة وإقلاب: أخضر زمردي
  /// - قلقلة: أزرق سماوي (تركواز)
  /// - إدغام بلا غنّة وما لا يُلفظ: رمادي هادئ
  static const List<TajweedRuleInfo> legendRules = [
    TajweedRuleInfo(
      cssClass: 'madda_necessary',
      nameAr: 'مدّ 6 حركات لزومًا',
      nameFr: 'Madd nécessaire (6 temps)',
      descriptionAr: 'يُمدّ ستّ حركات وجوبًا عند اجتماع المد والسكون الأصلي.',
      color: Color(0xFFA00028),
    ),
    TajweedRuleInfo(
      cssClass: 'madda_obligatory',
      nameAr: 'مدّ واجب متّصل (4 / 5 / 6)',
      nameFr: 'Madd obligatoire (4 à 6 temps)',
      descriptionAr: 'يقع عندما تأتي الهمزة بعد حرف المد في كلمة واحدة.',
      color: Color(0xFFD81B60),
    ),
    TajweedRuleInfo(
      cssClass: 'madda_permissible',
      nameAr: 'مدّ 2 أو 4 أو 6 جوازًا',
      nameFr: 'Madd permis (2, 4 ou 6 temps)',
      descriptionAr: 'المد المنفصل أو العارض للسكون.',
      color: Color(0xFFE65100),
    ),
    TajweedRuleInfo(
      cssClass: 'madda_normal',
      nameAr: 'مدّ حركتان (طبيعي)',
      nameFr: 'Madd naturel (2 temps)',
      descriptionAr: 'يُمدّ الحرف بمقدار حركتين فقط.',
      color: Color(0xFFC98A1A),
    ),
    TajweedRuleInfo(
      cssClass: 'ghunnah',
      nameAr: 'غُنّة (حركتان)',
      nameFr: 'Ghunnah (nasalisation)',
      descriptionAr: 'صوت يخرج من الخيشوم بمقدار حركتين في النون والميم المشددتين.',
      color: Color(0xFF0F8F51),
    ),
    TajweedRuleInfo(
      cssClass: 'ikhafa',
      nameAr: 'إخفاء ومواقع الغنّة (حركتان)',
      nameFr: 'Ikhfa (dissimulation)',
      descriptionAr: 'نطق النون الساكنة أو التنوين بحالة بين الإظهار والإدغام مع غنّة.',
      color: Color(0xFF0F8F51),
    ),
    TajweedRuleInfo(
      cssClass: 'ikhafa_shafawi',
      nameAr: 'إخفاء شفوي',
      nameFr: 'Ikhfa labial',
      descriptionAr: 'إخفاء الميم الساكنة عند الباء مع غنّة.',
      color: Color(0xFF0F8F51),
    ),
    TajweedRuleInfo(
      cssClass: 'idgham_ghunnah',
      nameAr: 'إدغام بغنّة',
      nameFr: 'Idgham avec ghunnah',
      descriptionAr: 'إدغام النون الساكنة أو التنوين في حروف (ي ن م و) مع غنّة.',
      color: Color(0xFF0F8F51),
    ),
    TajweedRuleInfo(
      cssClass: 'idgham_shafawi',
      nameAr: 'إدغام شفوي',
      nameFr: 'Idgham labial',
      descriptionAr: 'إدغام الميم الساكنة في ميم أخرى مع غنّة.',
      color: Color(0xFF0F8F51),
    ),
    TajweedRuleInfo(
      cssClass: 'iqlab',
      nameAr: 'إقلاب',
      nameFr: 'Iqlab (conversion)',
      descriptionAr: 'قلب النون الساكنة أو التنوين ميماً مخفاة قبل الباء مع غنّة.',
      color: Color(0xFF0F8F51),
    ),
    TajweedRuleInfo(
      cssClass: 'qalaqah',
      nameAr: 'قلقلة',
      nameFr: 'Qalqalah (rebond)',
      descriptionAr: 'اهتزاز الصوت عند نطق حروف (ق ط ب ج د) الساكنة.',
      color: Color(0xFF0097B2),
    ),
    TajweedRuleInfo(
      cssClass: 'idgham_no_ghunnah',
      nameAr: 'إدغام بلا غنّة',
      nameFr: 'Idgham sans ghunnah',
      descriptionAr: 'إدغام النون الساكنة أو التنوين في اللام والراء دون غنّة.',
      color: Color(0xFF8E8E8E),
    ),
    TajweedRuleInfo(
      cssClass: 'ham_wasl',
      nameAr: 'همزة وصل / حروف لا تُلفظ',
      nameFr: 'Hamzat al-Wasl / lettres muettes',
      descriptionAr: 'همزة الوصل واللام الشمسية والحروف المكتوبة التي لا تُنطق وصلاً.',
      color: Color(0xFF8E8E8E),
    ),
  ];

  static final Map<String, Color> _colorByClass = {
    // إدغام بلا غنّة وما لا يُلفظ: رمادي هادئ
    'ham_wasl': const Color(0xFF8E8E8E),
    'slh': const Color(0xFF8E8E8E),
    'slnt': const Color(0xFF8E8E8E),
    'silent': const Color(0xFF8E8E8E),
    'laam_shamsiyyah': const Color(0xFF8E8E8E),
    'laam_shamsiyah': const Color(0xFF8E8E8E),
    'idgham_wo_ghunnah': const Color(0xFF8E8E8E),
    'idgham_no_ghunnah': const Color(0xFF8E8E8E),
    'idgham_mutajanisayn': const Color(0xFF8E8E8E),
    'idgham_mutaqaribayn': const Color(0xFF8E8E8E),
    // المدود حسب المرجع (عنابي / وردي / برتقالي / ذهبي عسلي)
    'madda_necessary': const Color(0xFFA00028),
    'madda_obligatory': const Color(0xFFD81B60),
    'madda_obligatory_mottasel': const Color(0xFFD81B60),
    'madda_permissible': const Color(0xFFE65100),
    'madda_obligatory_monfasel': const Color(0xFFE65100),
    'madda_normal': const Color(0xFFC98A1A),
    // قلقلة: أزرق سماوي (تركواز)
    'qalaqah': const Color(0xFF0097B2),
    'qalqalah': const Color(0xFF0097B2),
    // إخفاء، ومواقع الغنّة، وإدغام بغنّة، وإقلاب: أخضر زمردي
    'ghunnah': const Color(0xFF0F8F51),
    'ikhafa': const Color(0xFF0F8F51),
    'ikhafa_shafawi': const Color(0xFF0F8F51),
    'idgham_ghunnah': const Color(0xFF0F8F51),
    'idgham_shafawi': const Color(0xFF0F8F51),
    'iqlab': const Color(0xFF0F8F51),
  };

  /// En mode nuit, versions éclaircies pour garder un excellent contraste sur fond sombre.
  static Color colorForRule(String ruleClass, {bool isNightMode = false}) {
    final key = ruleClass.trim().toLowerCase();
    final base = _colorByClass[key];
    if (base == null) {
      return isNightMode ? const Color(0xFFF5F5DC) : const Color(0xFF3E2723);
    }
    if (!isNightMode) return base;
    return switch (key) {
      'madda_necessary' => const Color(0xFFFF4D73),
      'madda_obligatory' || 'madda_obligatory_mottasel' => const Color(0xFFFF6EA6),
      'madda_permissible' || 'madda_obligatory_monfasel' => const Color(0xFFFF9838),
      'madda_normal' => const Color(0xFFF2C14E),
      'qalaqah' || 'qalqalah' => const Color(0xFF4DD8EB),
      'ghunnah' ||
      'ikhafa' ||
      'ikhafa_shafawi' ||
      'idgham_ghunnah' ||
      'idgham_shafawi' ||
      'iqlab' =>
        const Color(0xFF4CD98A),
      'ham_wasl' ||
      'laam_shamsiyyah' ||
      'laam_shamsiyah' ||
      'slh' ||
      'slnt' ||
      'silent' ||
      'idgham_wo_ghunnah' ||
      'idgham_no_ghunnah' ||
      'idgham_mutajanisayn' ||
      'idgham_mutaqaribayn' =>
        const Color(0xFFB3ABA2),
      _ => base,
    };
  }

  static final RegExp _anyTagPattern = RegExp(
    r'<(/?)([a-zA-Z][a-zA-Z0-9_-]*)([^>]*)>',
    dotAll: true,
  );
  static final RegExp _classAttrPattern = RegExp(
    r'''class\s*=\s*(?:"([^"]+)"|'([^']+)'|([^\s>"']+))''',
    caseSensitive: false,
  );

  /// En mode nuit, les classes inconnues / structurelles (ex: `custom-alef-maksora`)
  /// retournent `null` afin d'hériter proprement de la couleur parente (ex: `madda_normal`).
  static Color? _ruleColorOrNull(String ruleClass, {required bool isNightMode}) {
    final key = ruleClass.trim().toLowerCase();
    if (!_colorByClass.containsKey(key)) return null;
    return colorForRule(key, isNightMode: isNightMode);
  }

  static final RegExp _leadingCombiningMarks = RegExp(
    r'^[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06DC\u06DF-\u06E4\u06E7-\u06E8\u06EA-\u06ED]+',
  );

  /// Parseur à pile (stack parser) supportant les balises imbriquées de l'API v4
  /// (ex: `<rule class=madda_normal>َ<rule class=custom-alef-maksora>ٰ</rule></rule>`).
  /// Garanti 0 balise HTML résiduelle affichée, conservation stricte de chaque lettre/haraka,
  /// et rattachement de tout signe combinant orphelin à sa lettre de base pour préserver
  /// l'ancrage GPOS (shadda, kasra, petit mim `ۭ`, madd `ٓ`, etc.).
  static List<InlineSpan> buildSpans(
    String tajweedHtml, {
    required TextStyle baseStyle,
    required bool isNightMode,
    GestureRecognizer? recognizer,
  }) {
    if (tajweedHtml.isEmpty) return const [];
    final spans = <TextSpan>[];
    final styleStack = <Color?>[null];
    var cursor = 0;
    var skipEndDepth = 0;

    void emitText(String raw) {
      if (skipEndDepth > 0 || raw.isEmpty) return;
      var decoded = _decodeEntities(raw);
      if (decoded.isEmpty) return;

      final activeColor = styleStack.last;

      // Ne jamais couper une lettre de base de ses signes combinants orphelins
      // qui suivent une fermeture `</rule>` (`activeColor == null`, ex. `د` + `ِۭ` dans `مَّسَدِۭ` 111:5),
      // tout en préservant la couleur propre d'une règle explicite (`madda_normal`, etc.).
      if (spans.isNotEmpty &&
          (activeColor == null || activeColor == spans.last.style?.color)) {
        final m = _leadingCombiningMarks.firstMatch(decoded);
        if (m != null) {
          final marks = m.group(0)!;
          final prev = spans.removeLast();
          spans.add(
            TextSpan(
              text: '${prev.text ?? ''}$marks',
              style: prev.style,
              recognizer: prev.recognizer,
            ),
          );
          decoded = decoded.substring(m.end);
          if (decoded.isEmpty) return;
        }
      }

      spans.add(
        TextSpan(
          text: decoded,
          style: activeColor == null
              ? baseStyle
              : baseStyle.copyWith(color: activeColor),
          recognizer: recognizer,
        ),
      );
    }

    for (final match in _anyTagPattern.allMatches(tajweedHtml)) {
      if (match.start > cursor) {
        emitText(tajweedHtml.substring(cursor, match.start));
      }

      final isClosing = match.group(1) == '/';
      final tagName = (match.group(2) ?? '').toLowerCase();
      final attrs = match.group(3) ?? '';
      final isSelfClosing = attrs.trimRight().endsWith('/');

      if (tagName == 'span') {
        if (isClosing) {
          if (skipEndDepth > 0) skipEndDepth--;
        } else if (!isSelfClosing) {
          final cm = _classAttrPattern.firstMatch(attrs);
          final cls = (cm?.group(1) ?? cm?.group(2) ?? cm?.group(3) ?? '')
              .toLowerCase();
          if (cls == 'end') skipEndDepth++;
        }
      } else if (tagName == 'rule' || tagName == 'tajweed') {
        if (isClosing) {
          if (styleStack.length > 1) styleStack.removeLast();
        } else if (!isSelfClosing) {
          final cm = _classAttrPattern.firstMatch(attrs);
          final cls = cm?.group(1) ?? cm?.group(2) ?? cm?.group(3) ?? '';
          final resolved = cls.isEmpty
              ? null
              : _ruleColorOrNull(cls, isNightMode: isNightMode);
          // Si la classe est purement structurelle (ex: `custom-alef-maksora`),
          // on hérite de la couleur parente (`styleStack.last`).
          styleStack.add(resolved ?? styleStack.last);
        }
      }

      cursor = match.end;
    }

    if (cursor < tajweedHtml.length) {
      emitText(tajweedHtml.substring(cursor));
    }

    return spans;
  }

  static String _cleanNonContentMarkup(String raw) {
    return _decodeEntities(raw.replaceAll(RegExp(r'<[^>]+>'), ''));
  }

  static String _decodeEntities(String raw) {
    return raw
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
  }

  /// Extrait le texte arabe brut depuis du HTML Tajwid (pour vérifications de cohérence).
  static String stripTajweedTags(String tajweedHtml) {
    return _cleanNonContentMarkup(tajweedHtml).trim();
  }
}
