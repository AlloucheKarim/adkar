import 'package:adhkars_app/core/database/quran_database.dart';
import 'package:adhkars_app/core/errors/quran_exceptions.dart';
import 'package:adhkars_app/core/network/connectivity_service.dart';
import 'package:adhkars_app/features/quran/data/datasources/quran_local_datasource.dart';
import 'package:adhkars_app/features/quran/data/datasources/quran_remote_datasource.dart';
import 'package:adhkars_app/features/quran/domain/entities/quran_entities.dart';
import 'package:adhkars_app/features/quran_sync/services/content_sync_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements QuranRemoteDataSource {}

class _MockConnectivity extends Mock implements ConnectivityService {}

void main() {
  late QuranDatabase db;
  late QuranLocalDataSource local;
  late _MockRemote remote;
  late _MockConnectivity connectivity;
  late ContentSyncService syncService;

  setUpAll(() {
    registerFallbackValue(RecitationScope.chapter);
  });

  setUp(() {
    db = QuranDatabase(NativeDatabase.memory());
    local = QuranLocalDataSource(db);
    remote = _MockRemote();
    connectivity = _MockConnectivity();
    when(() => remote.isConfigured).thenReturn(true);
    when(() => connectivity.isOnline).thenAnswer((_) async => true);
    when(() => remote.fetchChapters(language: any(named: 'language')))
        .thenAnswer((_) async => const []);
    when(
      () => remote.fetchTranslationResources(language: any(named: 'language')),
    ).thenAnswer((_) async => const []);
    when(() => remote.fetchTafsirResources(language: any(named: 'language')))
        .thenAnswer((_) async => const []);
    when(() => remote.fetchReciters(scope: any(named: 'scope')))
        .thenAnswer((_) async => const []);

    syncService = ContentSyncService(
      remote: remote,
      local: local,
      connectivity: connectivity,
    );
  });

  tearDown(() async {
    syncService.dispose();
    await db.close();
  });

  test('builds canonical sorted resource filter', () {
    const spec = SyncResourceSpec(
      includeQuranCore: true,
      translationIds: [131, 31, 31],
      wordByWordTranslationIds: [806],
      chapterRecitationIds: [7],
    );
    expect(
      spec.toCanonicalFilter(),
      'chapter_recitations:7;quran_core:1;translations:31,131;word_by_word_translations:806',
    );
  });

  test('bootstraps across multiple pages, applies mutations and stores token', () async {
    const spec = SyncResourceSpec(
      includeQuranCore: true,
      wordByWordTranslationIds: [806],
    );
    final filter = spec.toCanonicalFilter();

    when(
      () => remote.syncResources(
        canonicalResourcesFilter: filter,
        bootstrap: true,
        syncToken: null,
      ),
    ).thenAnswer(
      (_) async => {
        'has_more': true,
        'next_sync_token': 'tok-page-1',
        'changes': [
          {
            'type': 'RESOURCE_CREATE',
            'resource_group': 'quran_core',
            'payload': {
              'id': 1,
              'verse_key': '1:1',
              'chapter_id': 1,
              'verse_number': 1,
              'text_uthmani': 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
              'juz_number': 1,
              'hizb_number': 1,
              'page_number': 1,
            },
          },
        ],
      },
    );

    when(
      () => remote.syncResources(
        canonicalResourcesFilter: filter,
        bootstrap: false,
        syncToken: 'tok-page-1',
      ),
    ).thenAnswer(
      (_) async => {
        'has_more': false,
        'next_sync_token': 'tok-final',
        'changes': [
          {
            'type': 'RESOURCE_UPDATE',
            'resource_group': 'quran_core',
            'payload': {
              'id': 2,
              'verse_key': '1:2',
              'chapter_id': 1,
              'verse_number': 2,
              'text_uthmani': 'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَـٰلَمِينَ',
              'juz_number': 1,
              'hizb_number': 1,
              'page_number': 1,
            },
          },
        ],
      },
    );

    await syncService.sync(spec);

    final state = await local.getSyncState(filter);
    expect(state?.status, 'ok');
    expect(state?.syncToken, 'tok-final');
    expect(await local.countVerses(), 2);

    // Incremental delete mutation keeps verse 1:1 and deletes 1:2
    when(
      () => remote.syncResources(
        canonicalResourcesFilter: filter,
        bootstrap: false,
        syncToken: 'tok-final',
      ),
    ).thenAnswer(
      (_) async => {
        'has_more': false,
        'next_sync_token': 'tok-after-delete',
        'changes': [
          {
            'type': 'RESOURCE_DELETE',
            'resource_group': 'quran_core',
            'payload': {'verse_key': '1:2'},
          },
        ],
      },
    );

    await syncService.sync(spec);
    expect(await local.countVerses(), 1);
    expect(await local.getVerseByKey('1:1'), isNotNull);
    expect(await local.getVerseByKey('1:2'), isNull);
  });

  test('preserves local data when network sync fails mid-flight', () async {
    const spec = SyncResourceSpec(
      includeQuranCore: true,
      wordByWordTranslationIds: [806],
    );
    final filter = spec.toCanonicalFilter();

    when(
      () => remote.syncResources(
        canonicalResourcesFilter: filter,
        bootstrap: true,
        syncToken: null,
      ),
    ).thenAnswer(
      (_) async => {
        'has_more': false,
        'next_sync_token': 'tok-good',
        'changes': [
          {
            'type': 'RESOURCE_CREATE',
            'resource_group': 'quran_core',
            'payload': {
              'id': 1,
              'verse_key': '1:1',
              'chapter_id': 1,
              'verse_number': 1,
              'text_uthmani': 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
              'juz_number': 1,
              'hizb_number': 1,
              'page_number': 1,
            },
          },
        ],
      },
    );
    await syncService.sync(spec);
    expect(await local.countVerses(), 1);

    when(
      () => remote.syncResources(
        canonicalResourcesFilter: filter,
        bootstrap: false,
        syncToken: 'tok-good',
      ),
    ).thenThrow(const QuranOfflineException());

    await expectLater(
      () => syncService.sync(spec),
      throwsA(isA<QuranOfflineException>()),
    );

    // Données existantes intactes et syncToken précédent conservé
    expect(await local.countVerses(), 1);
    final state = await local.getSyncState(filter);
    expect(state?.syncToken, 'tok-good');
    expect(state?.status, 'error');
  });

  test('downloads and applies snapshot URL atomically', () async {
    const spec = SyncResourceSpec(
      includeQuranCore: true,
      translationIds: [31],
      wordByWordTranslationIds: [],
    );
    final filter = spec.toCanonicalFilter();

    when(
      () => remote.syncResources(
        canonicalResourcesFilter: filter,
        bootstrap: true,
        syncToken: null,
      ),
    ).thenAnswer(
      (_) async => {
        'has_more': false,
        'next_sync_token': 'tok-snap',
        'changes': [
          {
            'type': 'RESOURCE_UPDATE',
            'resource_group': 'translations',
            'resource_id': 31,
            'snapshot_url': 'https://cdn.example/translations-31.json',
          },
        ],
      },
    );
    when(() => remote.fetchSnapshot('https://cdn.example/translations-31.json'))
        .thenAnswer(
      (_) async => {
        'translations': [
          {
            'verse_key': '1:1',
            'language_name': 'french',
            'text': 'Au nom d’Allah',
          },
        ],
      },
    );

    await syncService.sync(spec);
    final results = await local.searchLocal('au nom');
    expect(results.any((r) => r.verseKey == '1:1'), isTrue);
  });
}
