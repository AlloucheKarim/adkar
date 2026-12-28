/// Utilitaire de normalisation arabe **EXCLUSIVEMENT** destiné à l'indexation
/// et aux requêtes de recherche locales.
///
/// RÈGLE ABSOLUE : Ne JAMAIS utiliser cette classe pour modifier, formater
/// ou afficher le texte sacré du Coran (`text_uthmani` ou les mots officiels).
class ArabicSearchNormalizer {
  const ArabicSearchNormalizer._();

  // Signes diacritiques arabes, tashkil, tatweel, marques coraniques (pause/waqf).
  static final RegExp _arabicDiacriticsAndMarks = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06DC\u06DF-\u06E8\u06EA-\u06ED\u0640]',
  );

  static final RegExp _multipleSpaces = RegExp(r'\s+');

  /// Normalise une chaîne arabe ou latine uniquement pour la comparaison de recherche.
  static String normalize(String input) {
    if (input.isEmpty) return '';

    var result = input.toLowerCase();

    // Retrait des diacritiques / signes de récitation (recherche uniquement)
    result = result.replaceAll(_arabicDiacriticsAndMarks, '');

    // Unification des variantes de Alif
    result = result
        .replaceAll('\u0622', '\u0627') // آ -> ا
        .replaceAll('\u0623', '\u0627') // أ -> ا
        .replaceAll('\u0625', '\u0627') // إ -> ا
        .replaceAll('\u0671', '\u0627') // ٱ -> ا
        .replaceAll('\u0649', '\u064A') // ى -> ي
        .replaceAll('\u0624', '\u0648') // ؤ -> و
        .replaceAll('\u0626', '\u064A') // ئ -> ي
        .replaceAll('\u0629', '\u0647'); // ة -> ه

    // Normalisation légère des accents français pour la recherche
    result = result
        .replaceAll(RegExp(r'[àáâãäå]'), 'a')
        .replaceAll(RegExp(r'[ç]'), 'c')
        .replaceAll(RegExp(r'[èéêë]'), 'e')
        .replaceAll(RegExp(r'[ìíîï]'), 'i')
        .replaceAll(RegExp(r'[òóôõö]'), 'o')
        .replaceAll(RegExp(r'[ùúûü]'), 'u')
        .replaceAll(RegExp(r'[ÿ]'), 'y')
        .replaceAll('œ', 'oe')
        .replaceAll('æ', 'ae');

    return result.replaceAll(_multipleSpaces, ' ').trim();
  }

  /// Reconnaît une référence de verset du type `2:255`, `67:1`, `1:1`.
  static String? parseVerseKeyQuery(String query) {
    final trimmed = query.trim();
    final match = RegExp(r'^(\d{1,3})\s*[:./-]\s*(\d{1,3})$').firstMatch(trimmed);
    if (match == null) return null;
    final chapter = int.tryParse(match.group(1)!);
    final verse = int.tryParse(match.group(2)!);
    if (chapter == null || verse == null || chapter < 1 || chapter > 114 || verse < 1) {
      return null;
    }
    return '$chapter:$verse';
  }
}
