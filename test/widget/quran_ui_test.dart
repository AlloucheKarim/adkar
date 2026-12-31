import 'package:adhkars_app/core/database/quran_database.dart';
import 'package:adhkars_app/features/quran/data/datasources/quran_local_datasource.dart';
import 'package:adhkars_app/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:adhkars_app/features/quran/domain/entities/quran_entities.dart';
import 'package:adhkars_app/features/quran/presentation/providers/quran_providers.dart';
import 'package:adhkars_app/features/quran/presentation/screens/quran_home_screen.dart';
import 'package:adhkars_app/features/quran/presentation/screens/quran_reader_screen.dart';
import 'package:adhkars_app/core/network/connectivity_service.dart';
import 'package:adhkars_app/core/network/quran_api_client.dart';
import 'package:adhkars_app/features/quran/data/datasources/quran_remote_datasource.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:adhkars_app/core/theme_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockConnectivity extends Mock implements ConnectivityService {}

void main() {
  setUpAll(() {
    // Initialise le singleton existant hors de la FakeAsync zone de testWidgets
    // pour éviter que son Timer.periodic interne ne soit attribué au premier test.
    ThemeService();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('QuranHomeScreen displays chapters and resume reading card offline',
      (tester) async {
    final db = QuranDatabase(NativeDatabase.memory());
    final local = QuranLocalDataSource(db);
    await local.upsertChapters(const [
      QuranChapter(
        id: 1,
        nameArabic: 'الفاتحة',
        nameSimple: 'Al-Fatihah',
        nameComplex: 'Al-Fātiĥah',
        nameFrench: "L'ouverture",
        revelationPlace: 'makkah',
        revelationOrder: 5,
        versesCount: 7,
        chapterOrder: 1,
        bismillahPre: false,
      ),
    ]);
    await local.saveReadingProgress(chapterId: 1, verseKey: '1:2');

    final connectivity = _MockConnectivity();
    when(() => connectivity.isOnline).thenAnswer((_) async => false);
    when(() => connectivity.onConnectivityChanged)
        .thenAnswer((_) => Stream.value(false));

    final client = QuranApiClient(baseUrlOverride: '');
    final repo = QuranRepositoryImpl(
      local: local,
      remote: QuranRemoteDataSource(client),
      connectivity: connectivity,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          quranDatabaseProvider.overrideWithValue(db),
          quranLocalDataSourceProvider.overrideWithValue(local),
          quranApiClientProvider.overrideWithValue(client),
          connectivityServiceProvider.overrideWithValue(connectivity),
          quranRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: QuranHomeScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الْقُرْآنُ الْكَرِيمُ'), findsOneWidget);
    expect(find.textContaining('متابعة'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('الْفَاتِحَة'), findsOneWidget);

    await db.close();
  });

  testWidgets('QuranReaderScreen displays exact Uthmani text in RTL',
      (tester) async {
    final db = QuranDatabase(NativeDatabase.memory());
    final local = QuranLocalDataSource(db);
    const chapter = QuranChapter(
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
    );
    await local.upsertChapters(const [chapter]);
    const exactUthmani = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ';
    await local.upsertVersesBundle(const [
      QuranVerse(
        id: 1,
        verseKey: '1:1',
        chapterId: 1,
        verseNumber: 1,
        textUthmani: exactUthmani,
        juzNumber: 1,
        hizbNumber: 1,
        pageNumber: 1,
      ),
    ]);

    final connectivity = _MockConnectivity();
    when(() => connectivity.isOnline).thenAnswer((_) async => false);
    when(() => connectivity.onConnectivityChanged)
        .thenAnswer((_) => Stream.value(false));
    final client = QuranApiClient(baseUrlOverride: '');
    final repo = QuranRepositoryImpl(
      local: local,
      remote: QuranRemoteDataSource(client),
      connectivity: connectivity,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          quranDatabaseProvider.overrideWithValue(db),
          quranLocalDataSourceProvider.overrideWithValue(local),
          quranApiClientProvider.overrideWithValue(client),
          connectivityServiceProvider.overrideWithValue(connectivity),
          quranRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: QuranReaderScreen(chapter: chapter),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining(exactUthmani), findsOneWidget);
    expect(find.text('القائمة'), findsOneWidget);
    expect(find.text('الورد اليومي'), findsOneWidget);
    expect(find.text('التركيز'), findsOneWidget);
    expect(find.text('التلاوة'), findsOneWidget);
    expect(find.text('العرض'), findsOneWidget);
    expect(find.text('المزيد'), findsNothing);

    await db.close();
  });
}
