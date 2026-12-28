import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:adhkars_app/core/database/quran_database.dart';
import 'package:adhkars_app/core/storage/quran_preferences_store.dart';
import 'package:adhkars_app/features/ayah_messages/data/datasources/ayah_messages_asset_datasource.dart';
import 'package:adhkars_app/features/ayah_messages/data/datasources/ayah_messages_drift_datasource.dart';
import 'package:adhkars_app/features/ayah_messages/data/datasources/ayah_messages_local_store.dart';
import 'package:adhkars_app/features/ayah_messages/data/repositories/ayah_messages_repository.dart';
import 'package:adhkars_app/features/ayah_messages/domain/models/ayah_message.dart';
import 'package:adhkars_app/features/ayah_messages/domain/services/ayah_daily_cycle_service.dart';
import 'package:adhkars_app/features/quran/domain/entities/quran_entities.dart';
import 'package:adhkars_app/features/quran/domain/repositories/quran_repository.dart';
import 'package:adhkars_app/features/quran_audio/services/quran_audio_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockQuranRepository extends Mock implements QuranRepository {}

class _MockQuranAudioService extends Mock implements QuranAudioService {}

void main() {
  late String rawJson;
  late _MockQuranRepository mockQuranRepo;

  setUpAll(() {
    registerFallbackValue(
      const QuranReciter(
        id: 7,
        name: 'Alafasy',
        scope: RecitationScope.ayah,
      ),
    );
    registerFallbackValue(const RecitationRepeatConfig());
    rawJson = File('assets/data/quran/ayah_messages_ar.json').readAsStringSync();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockQuranRepo = _MockQuranRepository();
  });

  group('JSON integrity & Hafs references', () {
    test('loads all 365 messages, 73 themes (5 each), unique IDs & valid Hafs refs', () async {
      final ds = AyahMessagesAssetDataSource(
        isDebugOverride: true,
        rawJsonOverride: rawJson,
      );
      final repo = AyahMessagesRepository(
        assetDataSource: ds,
        quranRepository: mockQuranRepo,
      );

      final messages = await repo.getAllMessages();
      expect(messages.length, 365);

      // Unique IDs & exact message_001..message_365
      final ids = messages.map((m) => m.id).toSet();
      expect(ids.length, 365);
      expect(messages.first.id, 'message_001');
      expect(messages.last.id, 'message_365');

      // All pending_review untouched
      expect(
        messages.every((m) => m.reviewStatus == AyahMessageReviewStatus.pendingReview),
        isTrue,
      );

      // 73 themes, 5 messages each
      final themes = await repo.getThemes();
      expect(themes.length, 73);
      expect(themes.every((t) => t.count == 5), isTrue);

      // Valid unique Hafs references
      final refs = <String>{};
      for (final m in messages) {
        expect(
          AyahMessagesRepository.isValidHafsReference(m.surahNumber, m.ayahNumber),
          isTrue,
          reason: 'Invalid Hafs ref on ${m.id}: ${m.verseKey}',
        );
        expect(refs.add(m.verseKey), isTrue, reason: 'Duplicate verseKey ${m.verseKey}');
      }
    });
  });

  group('Validation status filtering (debug vs production)', () {
    test('production strictly excludes pending_review and handles zero approved', () async {
      final prodZero = AyahMessagesAssetDataSource(
        isDebugOverride: false,
        rawJsonOverride: rawJson,
      );
      final loadedZero = await prodZero.loadMessages();
      expect(loadedZero, isEmpty);

      final cycle = const AyahDailyCycleService().resolveDailyMessage(
        messages: loadedZero,
        startDateKey: '2026-01-01',
        now: DateTime(2026, 1, 1),
      );
      expect(cycle, isNull);
    });

    test('production cycle uses real count of approved messages only', () async {
      final decoded = jsonDecode(rawJson) as List<dynamic>;
      final mixed = [
        Map<String, dynamic>.from(decoded[0] as Map)..['reviewStatus'] = 'approved',
        Map<String, dynamic>.from(decoded[1] as Map)..['reviewStatus'] = 'pending_review',
        Map<String, dynamic>.from(decoded[2] as Map)..['reviewStatus'] = 'approved',
      ];
      final ds = AyahMessagesAssetDataSource(
        isDebugOverride: false,
        rawJsonOverride: jsonEncode(mixed),
      );
      final approved = await ds.loadMessages();
      expect(approved.length, 2);
      expect(approved.map((m) => m.id).toList(), ['message_001', 'message_003']);

      const cycleService = AyahDailyCycleService();
      final day1 = cycleService.resolveDailyMessage(
        messages: approved,
        startDateKey: '2026-05-01',
        now: DateTime(2026, 5, 1, 10),
      )!;
      final day2 = cycleService.resolveDailyMessage(
        messages: approved,
        startDateKey: '2026-05-01',
        now: DateTime(2026, 5, 2, 10),
      )!;
      final day3 = cycleService.resolveDailyMessage(
        messages: approved,
        startDateKey: '2026-05-01',
        now: DateTime(2026, 5, 3, 10),
      )!;
      expect(day1.message.id, 'message_001');
      expect(day2.message.id, 'message_003');
      expect(day3.message.id, 'message_001');
    });
  });

  group('Personalized 365-day calendar cycle', () {
    const cycle = AyahDailyCycleService();

    test('day 1, day 2, day 365, wrap to day 366 -> message_001', () async {
      final ds = AyahMessagesAssetDataSource(
        isDebugOverride: true,
        rawJsonOverride: rawJson,
      );
      final messages = await ds.loadMessages();

      final d1 = cycle.resolveDailyMessage(
        messages: messages,
        startDateKey: '2026-01-01',
        now: DateTime(2026, 1, 1, 23, 59),
      )!;
      expect(d1.message.id, 'message_001');
      expect(d1.cycleDayNumber, 1);

      final d2 = cycle.resolveDailyMessage(
        messages: messages,
        startDateKey: '2026-01-01',
        now: DateTime(2026, 1, 2, 0, 1),
      )!;
      expect(d2.message.id, 'message_002');
      expect(d2.cycleDayNumber, 2);

      final d365 = cycle.resolveDailyMessage(
        messages: messages,
        startDateKey: '2026-01-01',
        now: DateTime(2026, 12, 31, 12, 0),
      )!;
      expect(d365.message.id, 'message_365');
      expect(d365.cycleDayNumber, 365);

      final d366 = cycle.resolveDailyMessage(
        messages: messages,
        startDateKey: '2026-01-01',
        now: DateTime(2027, 1, 1, 0, 0),
      )!;
      expect(d366.message.id, 'message_001');
      expect(d366.cycleDayNumber, 1);
    });

    test('handles leap year Feb 29 as a distinct calendar day', () async {
      final ds = AyahMessagesAssetDataSource(
        isDebugOverride: true,
        rawJsonOverride: rawJson,
      );
      final messages = await ds.loadMessages();

      final feb28 = cycle.resolveDailyMessage(
        messages: messages,
        startDateKey: '2024-02-28',
        now: DateTime(2024, 2, 28, 22),
      )!;
      final feb29 = cycle.resolveDailyMessage(
        messages: messages,
        startDateKey: '2024-02-28',
        now: DateTime(2024, 2, 29, 8),
      )!;
      final mar01 = cycle.resolveDailyMessage(
        messages: messages,
        startDateKey: '2024-02-28',
        now: DateTime(2024, 3, 1, 8),
      )!;
      expect(feb28.message.id, 'message_001');
      expect(feb29.message.id, 'message_002');
      expect(mar01.message.id, 'message_003');
    });

    test('handles missed days, negative timezone delta, and midnight delay', () {
      expect(
        cycle.calendarDaysBetween('2026-05-01', DateTime(2026, 5, 11, 9)),
        10,
      );
      // Timezone backwards shift never returns negative
      expect(
        cycle.calendarDaysBetween('2026-05-10', DateTime(2026, 5, 9, 23)),
        0,
      );
      // Midnight duration check
      final delay = cycle.durationUntilNextMidnight(DateTime(2026, 5, 1, 23, 59, 30));
      expect(delay.inSeconds, 31);
    });
  });

  group('SharedPreferences persistence (favorites, startDate, settings)', () {
    test('persists startDate, favorites, lastViewed, and notification prefs', () async {
      final store = AyahMessagesLocalStore();
      final start = await store.ensureStartDateKey('2026-06-15');
      expect(start, '2026-06-15');
      // Does not overwrite existing startDate
      expect(await store.ensureStartDateKey('2026-07-01'), '2026-06-15');

      await store.save(
        const AyahMessagePrefs(
          startDateKey: '2026-06-15',
          favoriteIds: ['message_002', 'message_010'],
          lastViewedMessageId: 'message_010',
          notificationsEnabled: true,
          notificationHour: 7,
          notificationMinute: 30,
          showSimpleMeaning: false,
          showReflectionQuestion: true,
        ),
      );

      final reloaded = await store.load();
      expect(reloaded.startDateKey, '2026-06-15');
      expect(reloaded.favoriteIds, ['message_002', 'message_010']);
      expect(reloaded.lastViewedMessageId, 'message_010');
      expect(reloaded.notificationsEnabled, isTrue);
      expect(reloaded.notificationHour, 7);
      expect(reloaded.notificationMinute, 30);
      expect(reloaded.showSimpleMeaning, isFalse);
      expect(reloaded.showReflectionQuestion, isTrue);
    });
  });

  group('Drift persistence (تدبّراتي, أطبّقها اليوم, history)', () {
    late QuranDatabase db;
    late AyahMessagesDriftDataSource driftDs;

    setUp(() {
      db = QuranDatabase(NativeDatabase.memory());
      driftDs = AyahMessagesDriftDataSource(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('PersonalReflection CRUD + multiple notes per verse + Arabic search', () async {
      final r1 = await driftDs.createReflection(
        messageId: 'message_002',
        surahNumber: 14,
        ayahNumber: 7,
        content: 'الحمدُ للهِ على نِعمةِ الصحةِ والعافيةِ',
      );
      final r2 = await driftDs.createReflection(
        messageId: 'message_002',
        surahNumber: 14,
        ayahNumber: 7,
        content: 'سأبدأ يومي بشكر نعمة صغيرة',
      );
      expect(r1.id, isNot(r2.id));

      final byMsg = await driftDs.getReflectionsByMessage('message_002');
      expect(byMsg.length, 2);

      final updated = await driftDs.updateReflection(
        id: r1.id,
        content: 'تأمّل عميق في الشكر والرضا',
      );
      expect(updated?.content, 'تأمّل عميق في الشكر والرضا');

      // Search ignoring diacritics
      final found = await driftDs.searchReflections('الشكر');
      expect(found.length, 1);
      expect(found.first.id, r1.id);

      final deleted = await driftDs.deleteReflection(r2.id);
      expect(deleted, isTrue);
      final all = await driftDs.getAllReflections();
      expect(all.length, 1);
    });

    test('Daily actions keep explicit states per message/date; viewing never completes', () async {
      // Viewing message adds history ONLY — action remains notStarted
      await driftDs.recordView(
        messageId: 'message_001',
        surahNumber: 2,
        ayahNumber: 237,
        source: 'theme',
      );
      final initialStatus = await driftDs.getActionStatus(
        messageId: 'message_001',
        dateKey: '2026-06-15',
      );
      expect(initialStatus, AyahMessageActionStatus.notStarted);
      expect(initialStatus.labelAr, 'لم أبدأ بعد');

      // Verify all 4 Arabic labels
      expect(AyahMessageActionStatus.committed.labelAr, 'سأعمل بها اليوم');
      expect(AyahMessageActionStatus.completed.labelAr, 'عملتُ بها، الحمد لله');
      expect(AyahMessageActionStatus.postponed.labelAr, 'سأحاول مرة أخرى');

      await driftDs.setActionStatus(
        messageId: 'message_001',
        dateKey: '2026-06-15',
        status: AyahMessageActionStatus.committed,
      );
      await driftDs.setActionStatus(
        messageId: 'message_001',
        dateKey: '2026-06-15',
        status: AyahMessageActionStatus.completed,
      );
      expect(
        await driftDs.getActionStatus(
          messageId: 'message_001',
          dateKey: '2026-06-15',
        ),
        AyahMessageActionStatus.completed,
      );
      // Different date remains independent
      expect(
        await driftDs.getActionStatus(
          messageId: 'message_001',
          dateKey: '2026-06-16',
        ),
        AyahMessageActionStatus.notStarted,
      );

      final readIds = await driftDs.getReadMessageIds();
      expect(readIds, contains('message_001'));
    });
  });

  group('Repository search, navigation, offline fallback & single-ayah audio', () {
    test('filter, navigation, random, offline verse null, and audio stop config', () async {
      final ds = AyahMessagesAssetDataSource(
        isDebugOverride: true,
        rawJsonOverride: rawJson,
      );
      final repo = AyahMessagesRepository(
        assetDataSource: ds,
        quranRepository: mockQuranRepo,
      );
      final messages = await repo.getAllMessages();

      // Search by normalized Arabic keyword
      final gratitude = repo.filterMessages(
        messages: messages,
        filter: const AyahMessageFilter(query: 'شكر'),
      );
      expect(gratitude, isNotEmpty);

      // Filter by surah + read state
      final baqarahUnread = repo.filterMessages(
        messages: messages,
        filter: const AyahMessageFilter(surahNumber: 2, isRead: false),
        readIds: {'message_001'},
      );
      expect(baqarahUnread.any((m) => m.id == 'message_001'), isFalse);
      expect(baqarahUnread.every((m) => m.surahNumber == 2), isTrue);

      // Prev / Next navigation
      expect(repo.getPreviousMessage(scope: messages, currentId: 'message_001'), isNull);
      expect(repo.getNextMessage(scope: messages, currentId: 'message_001')?.id, 'message_002');
      expect(repo.getPreviousMessage(scope: messages, currentId: 'message_002')?.id, 'message_001');

      // Random excluding current
      final rnd = repo.getRandomMessage(
        scope: messages,
        excludeId: 'message_001',
        random: Random(42),
      );
      expect(rnd, isNotNull);
      expect(rnd!.id, isNot('message_001'));

      // Offline missing verse returns null safely (no invented Quran text)
      when(
        () => mockQuranRepo.getVerseByKey('2:237', includeWords: false),
      ).thenAnswer((_) async => null);
      expect(await repo.getAuthenticVerse(messages.first), isNull);

      // Single-ayah audio refuses chapter-level reciter
      final audio = _MockQuranAudioService();
      const chapterReciter = QuranReciter(
        id: 1,
        name: 'Chapter Only',
        scope: RecitationScope.chapter,
      );
      expect(
        () => repo.playSingleAyah(
          audioService: audio,
          reciter: chapterReciter,
          message: messages.first,
        ),
        throwsA(isA<SingleAyahAudioUnavailableException>()),
      );

      // Single-ayah audio configures RecitationEndMode.singleVerse
      const ayahReciter = QuranReciter(
        id: 7,
        name: 'Alafasy',
        scope: RecitationScope.ayah,
      );
      RecitationRepeatConfig? capturedConfig;
      when(
        () => audio.playChapter(
          reciter: any(named: 'reciter'),
          chapterId: any(named: 'chapterId'),
          chapterName: any(named: 'chapterName'),
          startVerseKey: any(named: 'startVerseKey'),
          repeatConfig: any(named: 'repeatConfig'),
        ),
      ).thenAnswer((inv) async {
        capturedConfig = inv.namedArguments[#repeatConfig] as RecitationRepeatConfig?;
      });

      await repo.playSingleAyah(
        audioService: audio,
        reciter: ayahReciter,
        message: messages.first,
      );
      expect(capturedConfig, isNotNull);
      expect(capturedConfig!.endMode, RecitationEndMode.singleVerse);
      expect(capturedConfig!.startVerse, messages.first.ayahNumber);
      expect(capturedConfig!.endVerse, messages.first.ayahNumber);
      expect(capturedConfig!.repeatPerVerse, 1);
      expect(capturedConfig!.repeatRange, 1);
    });
  });
}
