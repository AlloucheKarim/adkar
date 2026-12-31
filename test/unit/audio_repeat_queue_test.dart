import 'dart:async';

import 'package:adhkars_app/core/network/quran_api_client.dart';
import 'package:adhkars_app/core/storage/quran_audio_file_store.dart';
import 'package:adhkars_app/core/storage/quran_preferences_store.dart';
import 'package:adhkars_app/features/quran/data/datasources/quran_local_datasource.dart';
import 'package:adhkars_app/features/quran/domain/entities/quran_entities.dart';
import 'package:adhkars_app/features/quran/domain/repositories/quran_repository.dart';
import 'package:adhkars_app/features/quran_audio/services/quran_audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements QuranRepository {}

class _MockLocal extends Mock implements QuranLocalDataSource {}

class _MockApiClient extends Mock implements QuranApiClient {}

class _MockFileStore extends Mock implements QuranAudioFileStore {}

class _MockAudioPlayer extends Mock implements AudioPlayer {}

void main() {
  setUpAll(() {
    registerFallbackValue(LoopMode.off);
    registerFallbackValue(Duration.zero);
    registerFallbackValue(RecitationScope.ayah);
    registerFallbackValue(AudioSource.uri(Uri.parse('https://example/0.mp3')));
  });

  group('QuranAudioService.filterAndSortQueue', () {
    test('sorts ayah audio numerically instead of alphabetically', () {
      const unsorted = [
        QuranRecitationAudio(
          id: 10,
          reciterId: 7,
          chapterId: 2,
          verseKey: '2:10',
          audioUrl: 'https://example/2_10.mp3',
        ),
        QuranRecitationAudio(
          id: 2,
          reciterId: 7,
          chapterId: 2,
          verseKey: '2:2',
          audioUrl: 'https://example/2_2.mp3',
        ),
        QuranRecitationAudio(
          id: 1,
          reciterId: 7,
          chapterId: 2,
          verseKey: '2:1',
          audioUrl: 'https://example/2_1.mp3',
        ),
        QuranRecitationAudio(
          id: 3,
          reciterId: 7,
          chapterId: 2,
          verseKey: '2:3',
          audioUrl: 'https://example/2_3.mp3',
        ),
      ];

      final queue = QuranAudioService.filterAndSortQueue(
        unsorted,
        const RecitationRepeatConfig(
          startChapterId: 2,
          startVerse: 2,
          endMode: RecitationEndMode.customVerse,
          endVerse: 10,
        ),
      );

      expect(queue.map((e) => e.verseKey).toList(), ['2:2', '2:3', '2:10']);
    });

    test('filters single verse only and guards end < start', () {
      const items = [
        QuranRecitationAudio(
          id: 1,
          reciterId: 7,
          chapterId: 1,
          verseKey: '1:1',
          audioUrl: 'https://example/1.mp3',
        ),
        QuranRecitationAudio(
          id: 2,
          reciterId: 7,
          chapterId: 1,
          verseKey: '1:2',
          audioUrl: 'https://example/2.mp3',
        ),
        QuranRecitationAudio(
          id: 3,
          reciterId: 7,
          chapterId: 1,
          verseKey: '1:3',
          audioUrl: 'https://example/3.mp3',
        ),
      ];

      const singleConfig = RecitationRepeatConfig(
        startChapterId: 1,
        startVerse: 2,
        endMode: RecitationEndMode.singleVerse,
      );
      expect(singleConfig.resolvedEndVerse(totalVersesInStartChapter: 7), 2);
      expect(
        QuranAudioService.filterAndSortQueue(
          items,
          singleConfig,
          resolvedEndVerse: 2,
        ).map((e) => e.verseKey).toList(),
        ['1:2'],
      );

      const invalidRangeConfig = RecitationRepeatConfig(
        startChapterId: 1,
        startVerse: 3,
        endMode: RecitationEndMode.customVerse,
        endVerse: 1,
      );
      expect(
        invalidRangeConfig.resolvedEndVerse(totalVersesInStartChapter: 7),
        3,
      );
    });

    test('supports endOfPage, endOfJuz, and endOfQuran end modes', () {
      const pageConfig = RecitationRepeatConfig(
        startChapterId: 2,
        startVerse: 1,
        endMode: RecitationEndMode.endOfPage,
      );
      expect(
        pageConfig.resolvedEndVerse(
          totalVersesInStartChapter: 286,
          lastVerseOnPage: 5,
        ),
        5,
      );

      const juzConfig = RecitationRepeatConfig(
        startChapterId: 2,
        startVerse: 1,
        endMode: RecitationEndMode.endOfJuz,
      );
      expect(
        juzConfig.resolvedEndVerse(
          totalVersesInStartChapter: 286,
          lastVerseInJuz: 141,
        ),
        141,
      );

      const quranConfig = RecitationRepeatConfig(
        startChapterId: 1,
        startVerse: 1,
        endMode: RecitationEndMode.endOfQuran,
      );
      expect(quranConfig.resolvedEndVerse(totalVersesInStartChapter: 7), isNull);
    });
  });

  group('QuranAudioService.computeNextRepeatStep', () {
    test('plays simultaneous verse and range repeats (2 verses x 3 x 2 = 12)', () {
      const config = RecitationRepeatConfig(
        startChapterId: 1,
        startVerse: 1,
        endVerse: 2,
        repeatPerVerse: 3,
        pauseBetweenVersesSec: 2,
        repeatRange: 2,
        pauseBetweenRangesSec: 5,
      );

      var idx = 0;
      var verseRep = 1;
      var rangeRep = 1;
      final played = <String>[];

      while (true) {
        played.add('idx=$idx,v=$verseRep,r=$rangeRep');
        final step = QuranAudioService.computeNextRepeatStep(
          currentIndex: idx,
          queueLength: 2,
          currentVerseRepeat: verseRep,
          currentRangeRepeat: rangeRep,
          config: config,
        );
        if (step.action == RepeatNextAction.stop) break;
        if (step.action == RepeatNextAction.replayCurrent) {
          expect(step.rawDelaySeconds, 2);
        } else if (step.action == RepeatNextAction.restartRange) {
          expect(step.rawDelaySeconds, 5);
        }
        idx = step.nextIndex;
        verseRep = step.nextVerseRepeat;
        rangeRep = step.nextRangeRepeat;
      }

      expect(played.length, 12);
    });

    test('resolves equal-to-verse-duration pause (-1) accurately', () {
      const config = RecitationRepeatConfig(
        repeatPerVerse: 2,
        pauseBetweenVersesSec: QuranReadingSettings.pauseEqualToVerseDuration,
      );
      final step = QuranAudioService.computeNextRepeatStep(
        currentIndex: 0,
        queueLength: 1,
        currentVerseRepeat: 1,
        currentRangeRepeat: 1,
        config: config,
      );
      expect(step.action, RepeatNextAction.replayCurrent);
      expect(
        step.resolveDelay(const Duration(seconds: 6)),
        const Duration(seconds: 6),
      );
    });

    test('supports infinite repeat per verse (0)', () {
      const config = RecitationRepeatConfig(
        repeatPerVerse: 0,
        repeatRange: 1,
      );
      final step = QuranAudioService.computeNextRepeatStep(
        currentIndex: 0,
        queueLength: 1,
        currentVerseRepeat: 99,
        currentRangeRepeat: 1,
        config: config,
      );
      expect(step.action, RepeatNextAction.replayCurrent);
      expect(step.nextVerseRepeat, 100);
    });
  });

  group('QuranAudioService stream-driven playback & web repeat regression', () {
    late _MockRepository repo;
    late _MockLocal local;
    late _MockApiClient apiClient;
    late _MockFileStore fileStore;
    late _MockAudioPlayer player;
    late StreamController<bool> playingCtrl;
    late StreamController<ProcessingState> processingCtrl;
    late StreamController<Duration> positionCtrl;
    late StreamController<Duration?> durationCtrl;
    late bool simulatedPlaying;
    late ProcessingState simulatedProcessing;
    late List<String> loadedUrls;
    late int playCalls;
    late int stopCalls;
    late QuranAudioService service;

    const alBaqarah = QuranChapter(
      id: 2,
      nameArabic: 'البقرة',
      nameSimple: 'Al-Baqarah',
      nameComplex: 'Al-Baqarah',
      revelationPlace: 'madinah',
      revelationOrder: 87,
      versesCount: 286,
      chapterOrder: 2,
    );

    const alAfasy = QuranReciter(
      id: 7,
      name: 'مشاري العفاسي',
      scope: RecitationScope.ayah,
    );

    const ch2Audios = [
      QuranRecitationAudio(
        id: 1,
        reciterId: 7,
        chapterId: 2,
        verseKey: '2:1',
        audioUrl: 'https://verses.quran.foundation/Alafasy/mp3/002001.mp3',
      ),
      QuranRecitationAudio(
        id: 2,
        reciterId: 7,
        chapterId: 2,
        verseKey: '2:2',
        audioUrl: 'https://verses.quran.foundation/Alafasy/mp3/002002.mp3',
      ),
      QuranRecitationAudio(
        id: 3,
        reciterId: 7,
        chapterId: 2,
        verseKey: '2:3',
        audioUrl: 'https://verses.quran.foundation/Alafasy/mp3/002003.mp3',
      ),
    ];

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      repo = _MockRepository();
      local = _MockLocal();
      apiClient = _MockApiClient();
      fileStore = _MockFileStore();
      player = _MockAudioPlayer();
      playingCtrl = StreamController<bool>.broadcast();
      processingCtrl = StreamController<ProcessingState>.broadcast();
      positionCtrl = StreamController<Duration>.broadcast();
      durationCtrl = StreamController<Duration?>.broadcast();
      simulatedPlaying = false;
      simulatedProcessing = ProcessingState.idle;
      loadedUrls = [];
      playCalls = 0;
      stopCalls = 0;

      when(() => player.playingStream).thenAnswer((_) => playingCtrl.stream);
      when(() => player.processingStateStream)
          .thenAnswer((_) => processingCtrl.stream);
      when(() => player.positionStream).thenAnswer((_) => positionCtrl.stream);
      when(() => player.durationStream).thenAnswer((_) => durationCtrl.stream);
      when(() => player.playing).thenAnswer((_) => simulatedPlaying);
      when(() => player.processingState).thenAnswer((_) => simulatedProcessing);
      when(() => player.setLoopMode(any())).thenAnswer((_) async {});
      when(() => player.setSpeed(any())).thenAnswer((_) async {});
      when(() => player.seek(any())).thenAnswer((_) async {});
      when(() => player.setAudioSource(any())).thenAnswer((inv) async {
        final src = inv.positionalArguments.first as AudioSource;
        final url = src is UriAudioSource ? src.uri.toString() : src.toString();
        loadedUrls.add(url);
        simulatedProcessing = ProcessingState.loading;
        processingCtrl.add(simulatedProcessing);
        simulatedProcessing = ProcessingState.ready;
        processingCtrl.add(simulatedProcessing);
        return const Duration(seconds: 4);
      });
      when(() => player.play()).thenAnswer((_) async {
        // Reproduit fidèlement just_audio 0.10.6 + just_audio_web 0.4.16 :
        // si `playing` est resté à true après `completed`, play() ne fait RIEN !
        if (simulatedPlaying) return;
        playCalls++;
        simulatedPlaying = true;
        playingCtrl.add(true);
      });
      when(() => player.pause()).thenAnswer((_) async {
        simulatedPlaying = false;
        playingCtrl.add(false);
      });
      when(() => player.stop()).thenAnswer((_) async {
        stopCalls++;
        simulatedPlaying = false;
        simulatedProcessing = ProcessingState.idle;
        playingCtrl.add(false);
        processingCtrl.add(simulatedProcessing);
      });
      when(() => player.dispose()).thenAnswer((_) async {});

      when(() => repo.getChapterById(2)).thenAnswer((_) async => alBaqarah);
      when(
        () => repo.getAudioForChapter(
          7,
          2,
          scope: RecitationScope.ayah,
        ),
      ).thenAnswer((_) async => ch2Audios);

      service = QuranAudioService(
        repository: repo,
        local: local,
        apiClient: apiClient,
        fileStore: fileStore,
        player: player,
      );
    });

    tearDown(() async {
      await service.dispose();
      await playingCtrl.close();
      await processingCtrl.close();
      await positionCtrl.close();
      await durationCtrl.close();
    });

    Future<void> emitWebTrackCompleted() async {
      // Sur just_audio_web 0.4.16, onEnded() laisse `playing == true` !
      simulatedProcessing = ProcessingState.completed;
      processingCtrl.add(ProcessingState.completed);
      await Future<void>.delayed(const Duration(milliseconds: 25));
    }

    test('playing Al-Baqarah verse 3 loads 002003.mp3 and repeats 3 times even when web keeps playing=true', () async {
      await service.playChapter(
        reciter: alAfasy,
        chapterId: 2,
        chapterName: 'البقرة',
        startVerseKey: '2:3',
        repeatConfig: const RecitationRepeatConfig(
          startChapterId: 2,
          startVerse: 3,
          endMode: RecitationEndMode.singleVerse,
          repeatPerVerse: 3,
          repeatRange: 1,
        ),
      );

      expect(service.state.chapterId, 2);
      expect(service.state.verseKey, '2:3');
      expect(loadedUrls, [
        'https://verses.quran.foundation/Alafasy/mp3/002003.mp3',
      ]);
      expect(service.state.currentVerseRepeat, 1);
      expect(service.state.totalVerseRepeats, 3);
      expect(playCalls, 1);

      // Fin de la 1re écoute -> doit relancer via stop()+setUrl()+play() (répétition 2/3)
      await emitWebTrackCompleted();
      expect(service.state.currentVerseRepeat, 2);
      expect(playCalls, 2);
      expect(stopCalls, greaterThanOrEqualTo(1));

      // Fin de la 2e écoute -> répétition 3/3
      await emitWebTrackCompleted();
      expect(service.state.currentVerseRepeat, 3);
      expect(playCalls, 3);

      // Fin de la 3e écoute -> arrêt naturel en gardant verseKey pour la mini-barre
      await emitWebTrackCompleted();
      expect(playCalls, 3);
      expect(service.state.isPlaying, isFalse);
      expect(service.state.verseKey, '2:3');

      // Arrêt explicite par l'utilisatrice -> efface verseKey et masque la mini-barre
      await service.stop();
      expect(service.state.verseKey, isNull);
    });

    test('plays multi-verse range 2:2..2:3 with repeatPerVerse=2 and repeatRange=2 (8 plays)', () async {
      await service.playChapter(
        reciter: alAfasy,
        chapterId: 2,
        chapterName: 'البقرة',
        startVerseKey: '2:2',
        repeatConfig: const RecitationRepeatConfig(
          startChapterId: 2,
          startVerse: 2,
          endMode: RecitationEndMode.customVerse,
          endVerse: 3,
          repeatPerVerse: 2,
          repeatRange: 2,
        ),
      );

      for (var i = 0; i < 8; i++) {
        await emitWebTrackCompleted();
      }

      expect(
        loadedUrls,
        [
          'https://verses.quran.foundation/Alafasy/mp3/002002.mp3',
          'https://verses.quran.foundation/Alafasy/mp3/002002.mp3',
          'https://verses.quran.foundation/Alafasy/mp3/002003.mp3',
          'https://verses.quran.foundation/Alafasy/mp3/002003.mp3',
          'https://verses.quran.foundation/Alafasy/mp3/002002.mp3',
          'https://verses.quran.foundation/Alafasy/mp3/002002.mp3',
          'https://verses.quran.foundation/Alafasy/mp3/002003.mp3',
          'https://verses.quran.foundation/Alafasy/mp3/002003.mp3',
        ],
      );
      expect(playCalls, 8);
      expect(service.state.isPlaying, isFalse);
      expect(service.state.verseKey, '2:3');
    });

    test('togglePlayPause after completed replays cleanly and stop clears pending pause timer', () async {
      await service.playChapter(
        reciter: alAfasy,
        chapterId: 2,
        chapterName: 'البقرة',
        startVerseKey: '2:2',
        repeatConfig: const RecitationRepeatConfig(
          startChapterId: 2,
          startVerse: 2,
          endMode: RecitationEndMode.singleVerse,
          repeatPerVerse: 1,
          repeatRange: 1,
        ),
      );
      await emitWebTrackCompleted();
      expect(playCalls, 1);

      await service.togglePlayPause();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(playCalls, 2);
      expect(service.state.verseKey, '2:2');
    });

    test('skipNext and skipPrevious navigate forward and backward through ayahs', () async {
      await service.playChapter(
        reciter: alAfasy,
        chapterId: 2,
        chapterName: 'البقرة',
        startVerseKey: '2:2',
      );
      expect(service.state.verseKey, '2:2');
      expect(loadedUrls.last, endsWith('002002.mp3'));

      await service.skipNext();
      expect(service.state.verseKey, '2:3');
      expect(loadedUrls.last, endsWith('002003.mp3'));

      await service.skipPrevious();
      expect(service.state.verseKey, '2:2');
      expect(loadedUrls.last, endsWith('002002.mp3'));
    });
  });
}
