import 'package:adhkars_app/core/database/quran_database.dart';
import 'package:adhkars_app/core/theme_service.dart';
import 'package:adhkars_app/features/ayah_messages/data/datasources/ayah_messages_asset_datasource.dart';
import 'package:adhkars_app/features/ayah_messages/domain/models/ayah_message.dart';
import 'package:adhkars_app/features/ayah_messages/presentation/providers/ayah_messages_providers.dart';
import 'package:adhkars_app/features/ayah_messages/presentation/screens/ayah_messages_screen.dart';
import 'package:adhkars_app/features/quran/domain/entities/quran_entities.dart';
import 'package:adhkars_app/features/quran/domain/repositories/quran_repository.dart';
import 'package:adhkars_app/features/quran/presentation/providers/quran_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockQuranRepository extends Mock implements QuranRepository {}

void main() {
  const sampleMessages = [
    AyahMessage(
      id: 'message_001',
      surahNumber: 2,
      ayahNumber: 237,
      isExcerpt: false,
      categories: ['relationships'],
      categoryLabelAr: 'في الخلاف',
      tafsirSourceId: 'ar-tafsir-muyassar',
      simpleMeaning: 'في الطلاق قبل الدخول بعد تحديد المهر للمرأة نصفه.',
      heartMessage: 'تذكّري جميل الأمس ولو اختلفتما اليوم.',
      reflectionQuestion: 'هل محوت سنوات من الإحسان بسبب موقف؟',
      dailyAction: 'اذكري في نفسك معروفًا قديمًا.',
      dua: 'اللهم ارزقني الإنصاف عند الغضب.',
      duaType: 'personal',
      reviewStatusRaw: 'pending_review',
    ),
    AyahMessage(
      id: 'message_002',
      surahNumber: 14,
      ayahNumber: 7,
      isExcerpt: false,
      categories: ['gratitude'],
      categoryLabelAr: 'شكر النعم',
      tafsirSourceId: 'ar-tafsir-muyassar',
      simpleMeaning: 'وعد الله الشاكرين بالزيادة.',
      heartMessage: 'قد تعيشين اليوم أمنية الأمس.',
      reflectionQuestion: 'أي نعمة اعتدتِ عليها؟',
      dailyAction: 'اكتبي نعمة كنتِ تنتظرينها.',
      dua: 'اللهم أعنّي على شكر نعمك.',
      duaType: 'personal',
      reviewStatusRaw: 'pending_review',
    ),
  ];

  late _MockQuranRepository mockQuranRepo;
  late QuranDatabase db;

  setUpAll(() {
    // Initialise le singleton hors FakeAsync pour éviter l'alerte de timer périodique.
    ThemeService();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockQuranRepo = _MockQuranRepository();
    db = QuranDatabase(NativeDatabase.memory());

    when(() => mockQuranRepo.getChapters()).thenAnswer(
      (_) async => const [
        QuranChapter(
          id: 2,
          nameArabic: 'البقرة',
          nameSimple: 'Al-Baqarah',
          nameComplex: 'Al-Baqarah',
          revelationPlace: 'madinah',
          revelationOrder: 87,
          versesCount: 286,
          chapterOrder: 2,
          bismillahPre: true,
        ),
        QuranChapter(
          id: 14,
          nameArabic: 'إبراهيم',
          nameSimple: 'Ibrahim',
          nameComplex: 'Ibrahim',
          revelationPlace: 'makkah',
          revelationOrder: 72,
          versesCount: 52,
          chapterOrder: 14,
          bismillahPre: true,
        ),
      ],
    );
    when(() => mockQuranRepo.getVerseByKey('2:237', includeWords: false))
        .thenAnswer(
      (_) async => const QuranVerse(
        id: 244,
        verseKey: '2:237',
        chapterId: 2,
        verseNumber: 237,
        textUthmani: 'وَلَا تَنسَوُا الْفَضْلَ بَيْنَكُمْ',
        juzNumber: 3,
        hizbNumber: 5,
        pageNumber: 38,
      ),
    );
    when(() => mockQuranRepo.getVerseByKey('14:7', includeWords: false))
        .thenAnswer((_) async => null);
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('AyahMessagesScreen renders 4 tabs cleanly in RTL on 360px (day & night)',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final sampleJson =
        '[${sampleMessages.map((m) => '{"id":"${m.id}","surahNumber":${m.surahNumber},"ayahNumber":${m.ayahNumber},"isExcerpt":false,"excerptStartWord":null,"excerptEndWord":null,"categories":["${m.categories.first}"],"categoryLabelAr":"${m.categoryLabelAr}","tafsirSourceId":"${m.tafsirSourceId}","simpleMeaning":"${m.simpleMeaning}","heartMessage":"${m.heartMessage}","reflectionQuestion":"${m.reflectionQuestion}","dailyAction":"${m.dailyAction}","dua":"${m.dua}","duaType":"personal","duaReference":null,"reviewStatus":"pending_review"}').join(',')}]';

    for (final night in [false, true]) {
      if (ThemeService().isNightMode != night) {
        ThemeService().toggle();
      }

      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey('scope_$night'),
          overrides: [
            quranDatabaseProvider.overrideWithValue(db),
            quranRepositoryProvider.overrideWithValue(mockQuranRepo),
            ayahMessagesAssetDataSourceProvider.overrideWithValue(
              AyahMessagesAssetDataSource(
                isDebugOverride: true,
                rawJsonOverride: sampleJson,
              ),
            ),
            ayahMessagesClockProvider.overrideWithValue(
              () => DateTime(2026, 6, 15, 9, 0),
            ),
          ],
          child: const MaterialApp(home: AyahMessagesScreen()),
        ),
      );
      await tester.pumpAndSettle();

      // All 4 tabs visible
      expect(find.text('رسالة اليوم'), findsOneWidget);
      expect(find.text('المواضيع'), findsOneWidget);
      expect(find.text('المفضلة'), findsOneWidget);
      expect(find.text('تدبّراتي'), findsOneWidget);

      // Daily message & authentic verse rendered
      expect(find.textContaining('تذكّري جميل الأمس'), findsOneWidget);
      expect(find.textContaining('وَلَا تَنسَوُا الْفَضْلَ'), findsOneWidget);
      expect(find.text('أطبّقها اليوم'), findsOneWidget);

      // Navigate across tabs without overflow
      await tester.tap(find.text('المواضيع'));
      await tester.pumpAndSettle();
      expect(find.text('مشاعر القلب والتزكية'), findsOneWidget);
      expect(find.text('شكر النعم'), findsOneWidget);
      await tester.tap(find.text('الأسرة والصحبة والمجتمع'));
      await tester.pumpAndSettle();
      expect(find.text('في الخلاف'), findsOneWidget);

      await tester.tap(find.text('المفضلة'));
      await tester.pumpAndSettle();
      expect(find.text('مفضلتكِ فارغة حاليًا'), findsOneWidget);

      await tester.tap(find.text('تدبّراتي'));
      await tester.pumpAndSettle();
      expect(find.text('لم تكتبي أي تدبّر بعد'), findsOneWidget);
    }
  });

  testWidgets('AyahMessagesScreen handles zero approved messages in production cleanly',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          quranDatabaseProvider.overrideWithValue(db),
          quranRepositoryProvider.overrideWithValue(mockQuranRepo),
          ayahMessagesAssetDataSourceProvider.overrideWithValue(
            AyahMessagesAssetDataSource(
              isDebugOverride: false,
              rawJsonOverride: '[]',
            ),
          ),
        ],
        child: const MaterialApp(home: AyahMessagesScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('لا توجد رسائل معتمدة بعد'), findsOneWidget);
  });
}
