import 'package:adhkars_app/core/database/quran_database.dart';
import 'package:adhkars_app/features/quran/data/datasources/quran_local_datasource.dart';
import 'package:adhkars_app/features/quran/domain/entities/quran_entities.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late QuranDatabase db;
  late QuranLocalDataSource local;

  setUp(() {
    db = QuranDatabase(NativeDatabase.memory());
    local = QuranLocalDataSource(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('CRUD chapters, verses, translations, word-by-word and tafsir', () async {
    await local.upsertChapters(const [
      QuranChapter(
        id: 1,
        nameArabic: 'الفاتحة',
        nameSimple: 'Al-Fatihah',
        nameComplex: 'Al-Fātiĥah',
        nameFrench: "L'ouverture",
        revelationPlace: 'makkah',
        revelationOrder: 5,
        versesCount: 1,
        chapterOrder: 1,
        bismillahPre: false,
      ),
    ]);

    const uthmaniText = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ';
    await local.upsertVersesBundle(const [
      QuranVerse(
        id: 1,
        verseKey: '1:1',
        chapterId: 1,
        verseNumber: 1,
        textUthmani: uthmaniText,
        juzNumber: 1,
        hizbNumber: 1,
        pageNumber: 1,
        translation: QuranTranslation(
          resourceId: 31,
          verseKey: '1:1',
          language: 'french',
          text: 'Au nom d’Allah, le Tout Miséricordieux',
          resourceName: 'Test FR Resource',
        ),
        words: [
          QuranWordItem(
            wordId: 1,
            verseKey: '1:1',
            resourceId: 806,
            position: 1,
            textUthmani: 'بِسْمِ',
            translationText: 'Au nom de',
          ),
          QuranWordItem(
            wordId: 2,
            verseKey: '1:1',
            resourceId: 806,
            position: 2,
            textUthmani: 'ٱللَّهِ',
            translationText: 'Allah',
          ),
        ],
      ),
    ]);

    await local.upsertTafsir(
      const QuranTafsir(
        resourceId: 169,
        verseKey: '1:1',
        text: 'Explication officielle de test.',
        authorName: 'Ibn Kathir',
        resourceName: 'Tafsir Ibn Kathir',
        language: 'english',
      ),
    );

    final verses = await local.getVersesByChapter(
      1,
      translationResourceId: 31,
      wordByWordResourceId: 806,
      includeWords: true,
    );
    expect(verses.length, 1);
    expect(verses.first.textUthmani, uthmaniText);
    expect(verses.first.translation?.verseKey, '1:1');
    expect(verses.first.words.map((w) => w.position), [1, 2]);

    final tafsir = await local.getTafsir('1:1', 169);
    expect(tafsir?.authorName, 'Ibn Kathir');

    // Recherche locale hors ligne (arabe sans diacritiques + français + référence)
    final arSearch = await local.searchLocal('بسم الله');
    expect(arSearch.any((r) => r.verseKey == '1:1'), isTrue);

    final frSearch = await local.searchLocal('misericordieux');
    expect(frSearch.any((r) => r.verseKey == '1:1'), isTrue);

    final refSearch = await local.searchLocal('1:1');
    expect(refSearch.any((r) => r.type == QuranSearchResultType.reference), isTrue);
  });

  test('bookmarks and reading progress persist cleanly', () async {
    await local.upsertChapters(const [
      QuranChapter(
        id: 2,
        nameArabic: 'البقرة',
        nameSimple: 'Al-Baqarah',
        nameComplex: 'Al-Baqarah',
        revelationPlace: 'madinah',
        revelationOrder: 87,
        versesCount: 286,
        chapterOrder: 2,
      ),
    ]);

    await local.saveBookmark('2:255', note: 'Ayat al-Kursi');
    expect(await local.isBookmarked('2:255'), isTrue);

    final bookmarks = await local.getBookmarks();
    expect(bookmarks.length, 1);
    expect(bookmarks.first.note, 'Ayat al-Kursi');

    await local.saveReadingProgress(
      chapterId: 2,
      verseKey: '2:255',
      scrollPosition: 420.5,
    );
    final progress = await local.getReadingProgress();
    expect(progress?.lastChapterId, 2);
    expect(progress?.lastVerseKey, '2:255');
    expect(progress?.scrollPosition, 420.5);

    await local.deleteBookmark('2:255');
    expect(await local.isBookmarked('2:255'), isFalse);
  });

  test('integrity checker flags inconsistent chapter counts and empty text', () async {
    await local.upsertChapters(const [
      QuranChapter(
        id: 1,
        nameArabic: 'الفاتحة',
        nameSimple: 'Al-Fatihah',
        nameComplex: 'Al-Fātiĥah',
        revelationPlace: 'makkah',
        revelationOrder: 5,
        versesCount: 7,
        chapterOrder: 1,
      ),
    ]);

    final report = await local.verifyIntegrity();
    expect(report.isValid, isFalse);
    expect(report.issues.any((e) => e.contains('114')), isTrue);
  });
}
