import 'package:adhkars_app/features/quran/data/models/quran_dtos.dart';
import 'package:adhkars_app/features/quran/domain/entities/quran_entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('QuranDtos', () {
    test('preserves exact Uthmani Arabic text and diacritics', () {
      const uthmani = 'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَـٰلَمِينَ';
      final verse = QuranDtos.verseFromJson({
        'id': 2,
        'verse_key': '1:2',
        'chapter_id': 1,
        'verse_number': 2,
        'text_uthmani': uthmani,
        'juz_number': 1,
        'hizb_number': 1,
        'page_number': 1,
        'translations': [
          {
            'resource_id': 31,
            'language_name': 'french',
            'resource_name': 'Traduction FR',
            'text': 'Louange à Allah<sup>1</sup>',
          },
        ],
        'words': [
          {
            'id': 10,
            'position': 1,
            'text_uthmani': 'ٱلْحَمْدُ',
            'char_type_name': 'word',
            'translation': {'text': 'Louange'},
          },
          {
            'id': 11,
            'position': 2,
            'text_uthmani': 'لِلَّهِ',
            'char_type_name': 'word',
            'translation': {'text': 'à Allah'},
          },
        ],
      }, defaultWordResourceId: 806);

      expect(verse.textUthmani, equals(uthmani));
      expect(verse.verseKey, equals('1:2'));
      expect(verse.translation?.text, equals('Louange à Allah'));
      expect(verse.words.length, equals(2));
      expect(verse.words[0].position, equals(1));
      expect(verse.words[0].resourceId, equals(806));
      expect(verse.words[1].translationText, equals('à Allah'));
    });

    test('parses chapter metadata with French translated name', () {
      final chapter = QuranDtos.chapterFromJson({
        'id': 1,
        'name_arabic': 'الفاتحة',
        'name_simple': 'Al-Fatihah',
        'name_complex': 'Al-Fātiĥah',
        'revelation_place': 'makkah',
        'revelation_order': 5,
        'verses_count': 7,
        'bismillah_pre': false,
        'translated_name': {
          'language_name': 'french',
          'name': "L'ouverture",
        },
      });

      expect(chapter.id, 1);
      expect(chapter.nameFrench, "L'ouverture");
      expect(chapter.isMeccan, isTrue);
      expect(chapter.bismillahPre, isFalse);
    });

    test('normalizes relative audio URLs without inventing missing ones', () {
      final ayahAudio = QuranDtos.ayahAudioFromJson(
        {'id': 1, 'verse_key': '1:1', 'url': 'Alafasy/mp3/001001.mp3'},
        reciterId: 7,
        chapterId: 1,
      );
      expect(
        ayahAudio?.audioUrl,
        'https://verses.quran.foundation/Alafasy/mp3/001001.mp3',
      );

      final emptyAudio = QuranDtos.ayahAudioFromJson(
        {'id': 2, 'verse_key': '1:2', 'url': ''},
        reciterId: 7,
        chapterId: 1,
      );
      expect(emptyAudio, isNull);
    });

    test('parses reciters keeping scope separated', () {
      final reciter = QuranDtos.reciterFromJson(
        {'id': 7, 'reciter_name': 'Mishari Rashid', 'style': {'name': 'Murattal'}},
        scope: RecitationScope.chapter,
      );
      expect(reciter.scope, RecitationScope.chapter);
      expect(reciter.displayName, 'Mishari Rashid (Murattal)');
    });
  });
}
