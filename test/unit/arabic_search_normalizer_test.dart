import 'package:adhkars_app/features/quran_search/domain/arabic_search_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ArabicSearchNormalizer', () {
    test('removes diacritics and unifies alif variants for search only', () {
      const original = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ';
      final normalized = ArabicSearchNormalizer.normalize(original);

      expect(normalized, equals('بسم الله الرحمن الرحيم'));
      // Vérifie que la chaîne d'origine n'est jamais mutée
      expect(original, contains('\u0650'));
      expect(original, contains('\u0671'));
    });

    test('normalizes French accents for local translation search', () {
      expect(
        ArabicSearchNormalizer.normalize('Miséricordieux — Éternité'),
        equals('misericordieux — eternite'),
      );
    });

    test('parses valid verse key references and rejects invalid ones', () {
      expect(ArabicSearchNormalizer.parseVerseKeyQuery('2:255'), '2:255');
      expect(ArabicSearchNormalizer.parseVerseKeyQuery('67 : 1'), '67:1');
      expect(ArabicSearchNormalizer.parseVerseKeyQuery('115:1'), isNull);
      expect(ArabicSearchNormalizer.parseVerseKeyQuery('0:1'), isNull);
      expect(ArabicSearchNormalizer.parseVerseKeyQuery('2:0'), isNull);
      expect(ArabicSearchNormalizer.parseVerseKeyQuery('fatiha'), isNull);
    });
  });
}
