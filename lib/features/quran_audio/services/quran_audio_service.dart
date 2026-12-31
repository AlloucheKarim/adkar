import 'dart:async';
import 'dart:convert';

import 'package:audio_session/audio_session.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/audio_exclusivity.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../../core/errors/quran_exceptions.dart';
import '../../../core/network/quran_api_client.dart';
import '../../../core/storage/quran_audio_file_store.dart';
import '../../../core/storage/quran_preferences_store.dart';
import '../data/everyayah_reciters.dart';
import '../../quran/data/datasources/quran_local_datasource.dart';
import '../../quran/domain/entities/quran_entities.dart';
import '../../quran/domain/repositories/quran_repository.dart';

enum QuranRepeatMode { off, repeatVerse, repeatChapter }

/// Configuration avancée de répétition et de passage (`المقطع` + `التكرار`).
class RecitationRepeatConfig {
  final int startChapterId;
  final int startVerse;
  final RecitationEndMode endMode;
  final int? endChapterId;
  final int? endVerse; // null = jusqu'à la fin définie par `endMode`
  final int repeatPerVerse; // 1,2,3,5,7,10,20 ou 0 (infini)
  final int pauseBetweenVersesSec; // 0,2,5,10,15,30 ou -1 (durée du verset)
  final int repeatRange; // 1,2,3,5,7,10,20 ou 0 (infini)
  final int pauseBetweenRangesSec; // 0,2,5,10,15,30 ou -1 (durée du verset)

  const RecitationRepeatConfig({
    this.startChapterId = 1,
    this.startVerse = 1,
    this.endMode = RecitationEndMode.endOfSurah,
    this.endChapterId,
    this.endVerse,
    this.repeatPerVerse = 1,
    this.pauseBetweenVersesSec = 0,
    this.repeatRange = 1,
    this.pauseBetweenRangesSec = 0,
  });

  /// Calcule le verset de fin effectif selon `endMode` et vérifie `end >= start`.
  int? resolvedEndVerse({
    required int totalVersesInStartChapter,
    int? lastVerseOnPage,
    int? lastVerseInJuz,
  }) {
    final rawEnd = switch (endMode) {
      RecitationEndMode.singleVerse => startVerse,
      RecitationEndMode.customVerse =>
        endVerse ?? totalVersesInStartChapter,
      RecitationEndMode.endOfSurah => totalVersesInStartChapter,
      RecitationEndMode.endOfPage =>
        lastVerseOnPage ?? totalVersesInStartChapter,
      RecitationEndMode.endOfJuz =>
        lastVerseInJuz ?? totalVersesInStartChapter,
      RecitationEndMode.endOfQuran => null,
    };
    if (rawEnd == null) return null;
    return rawEnd < startVerse ? startVerse : rawEnd;
  }
}

enum RepeatNextAction { replayCurrent, playNextIndex, restartRange, stop }

/// Décision pure et déterministe pour le passage au morceau suivant.
class RepeatStepDecision {
  final RepeatNextAction action;
  final int nextIndex;
  final int nextVerseRepeat;
  final int nextRangeRepeat;
  final int rawDelaySeconds; // -1 = durée égale au verset récité

  const RepeatStepDecision({
    required this.action,
    required this.nextIndex,
    required this.nextVerseRepeat,
    required this.nextRangeRepeat,
    required this.rawDelaySeconds,
  });

  /// Convertit `-1` en durée réelle du verset en millisecondes.
  Duration resolveDelay(Duration lastVerseDuration) {
    if (rawDelaySeconds == QuranReadingSettings.pauseEqualToVerseDuration) {
      return lastVerseDuration > Duration.zero
          ? lastVerseDuration
          : const Duration(seconds: 2);
    }
    if (rawDelaySeconds <= 0) return Duration.zero;
    return Duration(seconds: rawDelaySeconds);
  }
}

class QuranAudioPlaybackState {
  final bool isPlaying;
  final bool isLoading;
  final bool isPausingBetweenRepeats;
  final int? chapterId;
  final String? chapterName;
  final String? verseKey;
  final int? reciterId;
  final String? reciterName;
  final Duration position;
  final Duration duration;
  final double speed;
  final QuranRepeatMode repeatMode;
  final bool isOfflineSource;
  final int? sleepTimerMinutes;
  final int? sleepTimerRemainingSec;
  final bool sleepAtEndOfSurah;
  final int currentVerseRepeat;
  final int totalVerseRepeats;
  final int currentRangeRepeat;
  final int totalRangeRepeats;
  final int queueLength;
  final int queueIndex;
  final String? errorMessage;

  const QuranAudioPlaybackState({
    this.isPlaying = false,
    this.isLoading = false,
    this.isPausingBetweenRepeats = false,
    this.chapterId,
    this.chapterName,
    this.verseKey,
    this.reciterId,
    this.reciterName,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.speed = 1.0,
    this.repeatMode = QuranRepeatMode.off,
    this.isOfflineSource = false,
    this.sleepTimerMinutes,
    this.sleepTimerRemainingSec,
    this.sleepAtEndOfSurah = false,
    this.currentVerseRepeat = 1,
    this.totalVerseRepeats = 1,
    this.currentRangeRepeat = 1,
    this.totalRangeRepeats = 1,
    this.queueLength = 0,
    this.queueIndex = 0,
    this.errorMessage,
  });

  QuranAudioPlaybackState copyWith({
    bool? isPlaying,
    bool? isLoading,
    bool? isPausingBetweenRepeats,
    int? chapterId,
    String? chapterName,
    String? verseKey,
    int? reciterId,
    String? reciterName,
    Duration? position,
    Duration? duration,
    double? speed,
    QuranRepeatMode? repeatMode,
    bool? isOfflineSource,
    int? sleepTimerMinutes,
    int? sleepTimerRemainingSec,
    bool? sleepAtEndOfSurah,
    bool clearSleepTimer = false,
    int? currentVerseRepeat,
    int? totalVerseRepeats,
    int? currentRangeRepeat,
    int? totalRangeRepeats,
    int? queueLength,
    int? queueIndex,
    String? errorMessage,
    bool clearError = false,
    bool clearTrack = false,
  }) {
    return QuranAudioPlaybackState(
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      isPausingBetweenRepeats:
          isPausingBetweenRepeats ?? this.isPausingBetweenRepeats,
      chapterId: clearTrack ? null : (chapterId ?? this.chapterId),
      chapterName: clearTrack ? null : (chapterName ?? this.chapterName),
      verseKey: clearTrack ? null : (verseKey ?? this.verseKey),
      reciterId: reciterId ?? this.reciterId,
      reciterName: reciterName ?? this.reciterName,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
      repeatMode: repeatMode ?? this.repeatMode,
      isOfflineSource: clearTrack ? false : (isOfflineSource ?? this.isOfflineSource),
      sleepTimerMinutes: clearSleepTimer
          ? null
          : (sleepTimerMinutes ?? this.sleepTimerMinutes),
      sleepTimerRemainingSec: clearSleepTimer
          ? null
          : (sleepTimerRemainingSec ?? this.sleepTimerRemainingSec),
      sleepAtEndOfSurah:
          clearSleepTimer ? false : (sleepAtEndOfSurah ?? this.sleepAtEndOfSurah),
      currentVerseRepeat: currentVerseRepeat ?? this.currentVerseRepeat,
      totalVerseRepeats: totalVerseRepeats ?? this.totalVerseRepeats,
      currentRangeRepeat: currentRangeRepeat ?? this.currentRangeRepeat,
      totalRangeRepeats: totalRangeRepeats ?? this.totalRangeRepeats,
      queueLength: clearTrack ? 0 : (queueLength ?? this.queueLength),
      queueIndex: clearTrack ? 0 : (queueIndex ?? this.queueIndex),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Service audio **unique** (un seul `AudioPlayer` actif à la fois).
/// - Supporte `singleVerse`, `customVerse`, `endOfSurah`, `endOfPage`, `endOfJuz`, `endOfQuran`.
/// - Supporte les répétitions simultanées par verset et par passage avec pauses fixes
///   ou **égales à la durée du verset** (`-1`).
/// - Utilise `unawaited(_player.play())` + `processingStateStream.distinct()` + `LoopMode.one`.
class QuranAudioService {
  final AudioPlayer _player;
  final QuranRepository _repository;
  final QuranLocalDataSource _local;
  final QuranApiClient _apiClient;
  final QuranAudioFileStore _fileStore;

  final _stateController =
      StreamController<QuranAudioPlaybackState>.broadcast();
  Stream<QuranAudioPlaybackState> get stateStream => _stateController.stream;

  QuranAudioPlaybackState _state = const QuranAudioPlaybackState();
  QuranAudioPlaybackState get state => _state;

  final Map<String, CancelToken> _downloadCancelTokens = {};
  final _downloadsController =
      StreamController<Map<String, double>>.broadcast();
  Stream<Map<String, double>> get downloadProgressStream =>
      _downloadsController.stream;
  final Map<String, double> _downloadProgress = {};

  List<QuranRecitationAudio> _currentQueue = const [];
  final Map<int, String> _chapterNamesCache = {};
  int _queueIndex = 0;
  RecitationRepeatConfig _repeatConfig = const RecitationRepeatConfig();
  int _currentVerseRepeatCount = 1;
  int _currentRangeRepeatCount = 1;
  bool _hasActiveRepeatConfig = false;
  bool _trackArmed = false;
  bool _stopRequested = false;
  int _playbackSessionToken = 0;
  Duration _lastKnownDuration = Duration.zero;
  String? _currentOfflineFilePath;
  Future<void> Function()? _pendingPauseAction;
  Timer? _pauseTimer;
  Timer? _sleepTimer;
  bool _sessionConfigured = false;

  QuranAudioService({
    required QuranRepository repository,
    required QuranLocalDataSource local,
    required QuranApiClient apiClient,
    required QuranAudioFileStore fileStore,
    AudioPlayer? player,
  }) : _repository = repository,
       _local = local,
       _apiClient = apiClient,
       _fileStore = fileStore,
       _player = player ?? AudioPlayer() {
    _bindPlayerStreams();
  }

  /// Machine à états pure pour calculer la prochaine étape de répétition.
  static RepeatStepDecision computeNextRepeatStep({
    required int currentIndex,
    required int queueLength,
    required int currentVerseRepeat,
    required int currentRangeRepeat,
    required RecitationRepeatConfig config,
  }) {
    // 1. Répéter le même verset (0 = infini)
    if (queueLength > 0 &&
        (config.repeatPerVerse == 0 ||
            currentVerseRepeat < config.repeatPerVerse)) {
      return RepeatStepDecision(
        action: RepeatNextAction.replayCurrent,
        nextIndex: currentIndex,
        nextVerseRepeat: currentVerseRepeat + 1,
        nextRangeRepeat: currentRangeRepeat,
        rawDelaySeconds: config.pauseBetweenVersesSec,
      );
    }

    // 2. Verset suivant dans le passage
    if (queueLength > 0 && currentIndex + 1 < queueLength) {
      return RepeatStepDecision(
        action: RepeatNextAction.playNextIndex,
        nextIndex: currentIndex + 1,
        nextVerseRepeat: 1,
        nextRangeRepeat: currentRangeRepeat,
        rawDelaySeconds: config.pauseBetweenVersesSec,
      );
    }

    // 3. Recommencer tout le passage (0 = infini)
    if (config.repeatRange == 0 || currentRangeRepeat < config.repeatRange) {
      return RepeatStepDecision(
        action: RepeatNextAction.restartRange,
        nextIndex: 0,
        nextVerseRepeat: 1,
        nextRangeRepeat: currentRangeRepeat + 1,
        rawDelaySeconds: config.pauseBetweenRangesSec,
      );
    }

    // 4. Fin définitive
    return const RepeatStepDecision(
      action: RepeatNextAction.stop,
      nextIndex: 0,
      nextVerseRepeat: 1,
      nextRangeRepeat: 1,
      rawDelaySeconds: 0,
    );
  }

  /// Filtre et trie numériquement une liste d'audios verset par verset.
  static List<QuranRecitationAudio> filterAndSortQueue(
    List<QuranRecitationAudio> audios,
    RecitationRepeatConfig config, {
    int? resolvedEndVerse,
  }) {
    final sorted = List<QuranRecitationAudio>.from(audios)
      ..sort((a, b) {
        final chCmp = a.chapterId.compareTo(b.chapterId);
        if (chCmp != 0) return chCmp;
        return verseNumberFromKey(a.verseKey)
            .compareTo(verseNumberFromKey(b.verseKey));
      });
    final effectiveEnd = resolvedEndVerse ?? config.endVerse;
    return sorted.where((a) {
      final num = verseNumberFromKey(a.verseKey);
      if (num <= 0) return false;
      if (a.chapterId == config.startChapterId && num < config.startVerse) {
        return false;
      }
      if (effectiveEnd != null &&
          a.chapterId == config.startChapterId &&
          num > effectiveEnd) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  static int verseNumberFromKey(String verseKey) {
    final parts = verseKey.split(':');
    if (parts.length < 2) return 0;
    return int.tryParse(parts[1]) ?? 0;
  }

  Future<void> _ensureAudioSession() async {
    if (_sessionConfigured) return;
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      session.interruptionEventStream.listen((event) {
        if (event.begin) {
          _player.pause();
        } else if (event.type == AudioInterruptionType.pause) {
          unawaited(_player.play());
        }
      });
      session.becomingNoisyEventStream.listen((_) => _player.pause());
      _sessionConfigured = true;
    } catch (e) {
      debugPrint('AudioSession configuration skipped: $e');
    }
  }

  void _bindPlayerStreams() {
    _player.playingStream.listen((isPlaying) {
      if (_stopRequested) return;
      if (isPlaying) {
        _trackArmed = true;
      }
      _updateState(_state.copyWith(isPlaying: isPlaying));
    });

    _player.processingStateStream.distinct().listen((processingState) {
      if (_stopRequested) return;
      if (processingState == ProcessingState.ready) {
        _trackArmed = true;
        _updateState(_state.copyWith(isLoading: false));
      } else if (processingState == ProcessingState.loading ||
          processingState == ProcessingState.buffering) {
        _updateState(_state.copyWith(isLoading: true));
      } else if (processingState == ProcessingState.completed && _trackArmed) {
        _trackArmed = false;
        _updateState(_state.copyWith(isPlaying: false, isLoading: false));
        unawaited(_handleTrackCompleted(_playbackSessionToken));
      }
    });

    _player.positionStream.listen((pos) {
      if (!_stopRequested) {
        _updateState(_state.copyWith(position: pos));
      }
    });

    _player.durationStream.listen((dur) {
      if (dur != null && !_stopRequested) {
        _lastKnownDuration = dur;
        _updateState(_state.copyWith(duration: dur));
      }
    });
  }

  static String formatSleepRemaining(int seconds) {
    final safe = seconds < 0 ? 0 : seconds;
    final mins = safe ~/ 60;
    final secs = safe % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    if (minutes == null || minutes <= 0) {
      _updateState(_state.copyWith(clearSleepTimer: true));
      return;
    }
    var remaining = minutes * 60;
    _updateState(
      _state.copyWith(
        sleepTimerMinutes: minutes,
        sleepTimerRemainingSec: remaining,
        sleepAtEndOfSurah: false,
      ),
    );
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      remaining--;
      if (remaining <= 0) {
        timer.cancel();
        _sleepTimer = null;
        unawaited(stop());
        _updateState(_state.copyWith(clearSleepTimer: true));
      } else {
        _updateState(_state.copyWith(sleepTimerRemainingSec: remaining));
      }
    });
  }

  void setSleepAtEndOfSurah(bool enabled) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    if (!enabled) {
      _updateState(_state.copyWith(clearSleepTimer: true));
      return;
    }
    _updateState(
      _state.copyWith(
        clearSleepTimer: true,
      ).copyWith(sleepAtEndOfSurah: true),
    );
  }

  Future<void> playChapter({
    required QuranReciter reciter,
    required int chapterId,
    String? chapterName,
    String? startVerseKey,
    RecitationRepeatConfig? repeatConfig,
    double? playbackSpeed,
    int? lastVerseOnPage,
    int? lastVerseInJuz,
  }) async {
    await AudioExclusivity.claim(this, stop);
    _playbackSessionToken++;
    final sessionToken = _playbackSessionToken;
    _pauseTimer?.cancel();
    _pendingPauseAction = null;
    _currentOfflineFilePath = null;
    _trackArmed = false;
    _stopRequested = false;

    if (chapterName != null) {
      _chapterNamesCache[chapterId] = chapterName;
    } else {
      final ch = await _repository.getChapterById(chapterId);
      if (ch != null) _chapterNamesCache[chapterId] = ch.nameArabic;
    }

    final effectiveSpeed =
        playbackSpeed != null ? playbackSpeed.clamp(0.5, 2.0) : _state.speed;
    _hasActiveRepeatConfig = repeatConfig != null;
    _repeatConfig = repeatConfig ??
        RecitationRepeatConfig(
          startChapterId: chapterId,
          startVerse: startVerseKey != null
              ? verseNumberFromKey(startVerseKey).clamp(1, 300)
              : 1,
        );
    _currentVerseRepeatCount = 1;
    _currentRangeRepeatCount = 1;

    await _ensureAudioSession();
    _updateState(
      _state.copyWith(
        isLoading: true,
        isPlaying: false,
        isPausingBetweenRepeats: false,
        chapterId: chapterId,
        chapterName: _chapterNamesCache[chapterId],
        verseKey: startVerseKey ?? '$chapterId:${_repeatConfig.startVerse}',
        reciterId: reciter.id,
        reciterName: reciter.displayName,
        position: Duration.zero,
        duration: Duration.zero,
        speed: effectiveSpeed,
        repeatMode:
            _hasActiveRepeatConfig ? QuranRepeatMode.off : _state.repeatMode,
        currentVerseRepeat: 1,
        totalVerseRepeats: _repeatConfig.repeatPerVerse,
        currentRangeRepeat: 1,
        totalRangeRepeats: _repeatConfig.repeatRange,
        queueLength: 0,
        queueIndex: 0,
        clearError: true,
      ),
    );

    try {
      // 1. Audio sourate complète hors ligne (uniquement si pas de plage verset par verset)
      final useChapterOffline =
          reciter.scope == RecitationScope.chapter && repeatConfig == null;
      if (useChapterOffline) {
        final downloaded = await _local.getDownload(
          reciterId: reciter.id,
          chapterId: chapterId,
          scope: RecitationScope.chapter,
        );
        if (downloaded != null &&
            downloaded.status == DownloadStatus.completed &&
            await _fileStore.exists(downloaded.filePath)) {
          _currentQueue = const [];
          _currentOfflineFilePath = downloaded.filePath;
          await _resetPlayerForNewSource(forceStop: true);
          await _player.setLoopMode(LoopMode.off);
          await _player.setAudioSource(
            AudioSource.file(
              downloaded.filePath,
              tag: _buildMediaItem(
                id: 'offline_${reciter.id}_$chapterId',
                chapterId: chapterId,
                verseKey: startVerseKey,
                chapterName: _chapterNamesCache[chapterId] ?? _state.chapterName,
                reciterName: reciter.name,
              ),
            ),
          );
          await _player.setSpeed(effectiveSpeed);
          _updateState(
            _state.copyWith(
              isOfflineSource: true,
              verseKey: startVerseKey ?? '$chapterId:1',
              isLoading: false,
              queueLength: 0,
              queueIndex: 0,
            ),
          );
          _trackArmed = true;
          unawaited(_player.play());
          return;
        }
      }

      // 2. Récupération des métadonnées audio (Husary Warsh / EveryAyah / SQLite / API)
      final ch = await _repository.getChapterById(chapterId);
      final List<QuranRecitationAudio> audios;
      if (EveryAyahReciters.isHusaryWarsh(reciter.id)) {
        audios = await EveryAyahReciters.fetchHusaryWarshAudios(chapterId);
      } else if (EveryAyahReciters.isQuranHubWarsh(reciter.id)) {
        audios = await EveryAyahReciters.fetchQuranHubWarshAudios(
          reciter.id,
          chapterId,
        );
      } else if (EveryAyahReciters.isEveryAyahId(reciter.id)) {
        final fallbackCount = ch?.versesCount ??
            (chapterId == 1
                ? 7
                : chapterId == 2
                    ? 286
                    : (_repeatConfig.endVerse ?? _repeatConfig.startVerse));
        audios = EveryAyahReciters.buildChapterAudios(
          reciterId: reciter.id,
          chapterId: chapterId,
          versesCount: fallbackCount,
        );
      } else {
        audios = await _repository.getAudioForChapter(
          reciter.id,
          chapterId,
          scope: reciter.scope,
        );
      }
      if (sessionToken != _playbackSessionToken || _stopRequested) return;
      if (audios.isEmpty) {
        throw const QuranAudioException(
          'التلاوة غير متاحة حالياً. تحققي من الاتصال بالإنترنت أو قومي بتنزيلها.',
        );
      }

      if (reciter.scope == RecitationScope.ayah) {
        final totalVerses = ch?.versesCount ?? audios.length;
        final resolvedEnd = _repeatConfig.resolvedEndVerse(
          totalVersesInStartChapter: totalVerses,
          lastVerseOnPage: lastVerseOnPage,
          lastVerseInJuz: lastVerseInJuz,
        );
        final filtered = filterAndSortQueue(
          audios,
          _repeatConfig,
          resolvedEndVerse: resolvedEnd,
        );
        if (filtered.isEmpty) {
          throw const QuranAudioException(
            'لم يتم العثور على آيات ضمن المقطع المحدد.',
          );
        }
        _currentQueue = filtered;
        _queueIndex = 0;
        if (kDebugMode) {
          debugPrint(
            '[QURAN_AUDIO] playChapter ch=$chapterId start=${_repeatConfig.startVerse} '
            'end=$resolvedEnd reciter=${reciter.id} queue=${filtered.length} '
            'first=${filtered.first.verseKey} url=${filtered.first.audioUrl} '
            'vRep=${_repeatConfig.repeatPerVerse} rRep=${_repeatConfig.repeatRange}',
          );
        }
      } else {
        _currentQueue = audios;
        _queueIndex = 0;
        if (kDebugMode) {
          debugPrint(
            '[QURAN_AUDIO] playChapter(chapter-scope) ch=$chapterId '
            'reciter=${reciter.id} url=${audios.first.audioUrl}',
          );
        }
      }

      await _playQueueIndex(_queueIndex, sessionToken);
    } catch (e) {
      if (sessionToken != _playbackSessionToken) return;
      _updateState(
        _state.copyWith(
          isLoading: false,
          isPlaying: false,
          errorMessage: e is QuranException
              ? e.message
              : 'تعذّر تشغيل التلاوة الصوتية.',
        ),
      );
    }
  }

  /// يشغّل قائمة آيات جاهزة مباشرةً عبر المشغّل الموحّد (مفيد لمعاينة ورش أو قوائم خارجية).
  Future<void> playDirectQueue({
    required int chapterId,
    required String chapterName,
    required int reciterId,
    required String reciterName,
    required List<QuranRecitationAudio> queue,
    int startIndex = 0,
  }) async {
    if (queue.isEmpty) return;
    await AudioExclusivity.claim(this, stop);
    _playbackSessionToken++;
    final sessionToken = _playbackSessionToken;
    _pauseTimer?.cancel();
    _pendingPauseAction = null;
    _currentOfflineFilePath = null;
    _trackArmed = false;
    _stopRequested = false;

    _chapterNamesCache[chapterId] = chapterName;
    final safeIndex = startIndex.clamp(0, queue.length - 1);
    final first = queue[safeIndex];
    _hasActiveRepeatConfig = false;
    _repeatConfig = RecitationRepeatConfig(
      startChapterId: chapterId,
      startVerse: verseNumberFromKey(first.verseKey),
    );
    _currentVerseRepeatCount = 1;
    _currentRangeRepeatCount = 1;
    _currentQueue = queue;
    _queueIndex = safeIndex;

    await _ensureAudioSession();
    _updateState(
      _state.copyWith(
        isLoading: true,
        isPlaying: false,
        isPausingBetweenRepeats: false,
        chapterId: chapterId,
        chapterName: chapterName,
        verseKey: first.verseKey,
        reciterId: reciterId,
        reciterName: reciterName,
        position: Duration.zero,
        duration: Duration.zero,
        isOfflineSource: false,
        currentVerseRepeat: 1,
        totalVerseRepeats: 1,
        currentRangeRepeat: 1,
        totalRangeRepeats: 1,
        queueLength: queue.length,
        queueIndex: safeIndex,
        clearError: true,
      ),
    );

    try {
      await _playQueueIndex(_queueIndex, sessionToken);
    } catch (e) {
      if (sessionToken != _playbackSessionToken) return;
      _updateState(
        _state.copyWith(
          isLoading: false,
          isPlaying: false,
          errorMessage: e is QuranException
              ? e.message
              : 'تعذّر تشغيل التلاوة الصوتية.',
        ),
      );
    }
  }

  /// Réinitialise proprement le lecteur avant un changement de piste ou un replay.
  /// Indispensable sur `just_audio_web` 0.4.16 où `onEnded()` laisse `playing == true`
  /// et `_playing == true`, rendant un simple `seek(0) + play()` inopérant.
  Future<void> _resetPlayerForNewSource({required bool forceStop}) async {
    try {
      if (forceStop || _player.processingState == ProcessingState.completed) {
        await _player.stop();
      } else if (_player.playing) {
        await _player.pause();
      }
    } catch (_) {
      // Ne bloque jamais le chargement de la nouvelle piste.
    }
  }

  MediaItem _buildMediaItem({
    required String id,
    required int chapterId,
    String? verseKey,
    String? chapterName,
    String? reciterName,
  }) {
    final surahLabel = (chapterName != null && chapterName.isNotEmpty)
        ? 'سورة $chapterName'
        : 'سورة $chapterId';
    final title = (verseKey != null && verseKey.isNotEmpty)
        ? '$surahLabel • $verseKey'
        : surahLabel;
    return MediaItem(
      id: id,
      album: 'أذكار المسلمة',
      title: title,
      artist: (reciterName != null && reciterName.isNotEmpty)
          ? reciterName
          : 'القرآن الكريم',
    );
  }

  Future<void> _setItemSource(QuranRecitationAudio item) async {
    final mediaItem = _buildMediaItem(
      id: '${item.reciterId}_${item.chapterId}_${item.isChapterLevel ? 'full' : item.verseKey}',
      chapterId: item.chapterId,
      verseKey: item.isChapterLevel ? null : item.verseKey,
      chapterName: _chapterNamesCache[item.chapterId] ?? _state.chapterName,
      reciterName: _state.reciterName,
    );
    final seg = item.segmentsJson;
    if (seg != null && seg.contains('clip_start_ms')) {
      try {
        final map = jsonDecode(seg);
        if (map is Map) {
          final startMs = map['clip_start_ms'];
          final endMs = map['clip_end_ms'];
          if (startMs is int && endMs is int && endMs > startMs) {
            await _player.setAudioSource(
              ClippingAudioSource(
                child: AudioSource.uri(Uri.parse(item.audioUrl)),
                start: Duration(milliseconds: startMs),
                end: Duration(milliseconds: endMs),
                tag: mediaItem,
              ),
            );
            return;
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('QuranAudioService cache error: $e');
      }
    }
    await _player.setAudioSource(
      AudioSource.uri(Uri.parse(item.audioUrl), tag: mediaItem),
    );
  }

  Future<void> _playQueueIndex(int index, int sessionToken) async {
    if (sessionToken != _playbackSessionToken || _stopRequested) return;
    if (index < 0 || index >= _currentQueue.length) return;
    final item = _currentQueue[index];
    _currentOfflineFilePath = null;
    _trackArmed = false;
    if (kDebugMode) {
      debugPrint(
        '[QURAN_AUDIO] playQueueIndex idx=$index/${_currentQueue.length} '
        'v=${item.verseKey} url=${item.audioUrl}',
      );
    }
    try {
      // forceStop: true garantit une vraie réinitialisation HTMLAudioElement/native
      // lors du passage d'une آية à une autre (skipNext / skipPrevious / auto-next).
      await _resetPlayerForNewSource(forceStop: true);
      if (sessionToken != _playbackSessionToken || _stopRequested) return;
      await _player.setLoopMode(LoopMode.off);
      await _setItemSource(item);
      await _player.setSpeed(_state.speed);
    } on PlayerInterruptedException {
      return;
    }
    if (sessionToken != _playbackSessionToken || _stopRequested) return;
    _updateState(
      _state.copyWith(
        verseKey: item.isChapterLevel ? '${item.chapterId}:1' : item.verseKey,
        chapterId: item.chapterId,
        chapterName: _chapterNamesCache[item.chapterId] ?? _state.chapterName,
        position: Duration.zero,
        isOfflineSource: false,
        isLoading: false,
        isPausingBetweenRepeats: false,
        currentVerseRepeat: _currentVerseRepeatCount,
        totalVerseRepeats: _repeatConfig.repeatPerVerse,
        currentRangeRepeat: _currentRangeRepeatCount,
        totalRangeRepeats: _repeatConfig.repeatRange,
        queueLength: _currentQueue.length,
        queueIndex: index,
        clearError: true,
      ),
    );
    _trackArmed = true;
    unawaited(_player.play());
  }

  Future<void> _replayCurrentTrack(int sessionToken) async {
    if (sessionToken != _playbackSessionToken || _stopRequested) return;
    _trackArmed = false;
    _updateState(
      _state.copyWith(
        isPausingBetweenRepeats: false,
        isLoading: false,
        position: Duration.zero,
        currentVerseRepeat: _currentVerseRepeatCount,
        totalVerseRepeats: _repeatConfig.repeatPerVerse,
        currentRangeRepeat: _currentRangeRepeatCount,
        totalRangeRepeats: _repeatConfig.repeatRange,
      ),
    );
    try {
      // stop() garantit un état neuf (idle -> loading -> ready -> completed)
      // sur Web (just_audio_web), Android et iOS afin que chaque répétition se rejoue
      // et redéclenche correctement `ProcessingState.completed`.
      await _resetPlayerForNewSource(forceStop: true);
      if (sessionToken != _playbackSessionToken || _stopRequested) return;
      await _player.setLoopMode(LoopMode.off);
      if (_currentOfflineFilePath != null) {
        final chId = _state.chapterId ?? 1;
        await _player.setAudioSource(
          AudioSource.file(
            _currentOfflineFilePath!,
            tag: _buildMediaItem(
              id: 'offline_${_state.reciterId ?? 0}_$chId',
              chapterId: chId,
              verseKey: _state.verseKey,
              chapterName: _chapterNamesCache[chId] ?? _state.chapterName,
              reciterName: _state.reciterName,
            ),
          ),
        );
      } else if (_currentQueue.isNotEmpty &&
          _queueIndex < _currentQueue.length) {
        await _setItemSource(_currentQueue[_queueIndex]);
      } else {
        await _player.seek(Duration.zero);
      }
      await _player.setSpeed(_state.speed);
    } on PlayerInterruptedException {
      return;
    } catch (_) {
      return;
    }
    if (sessionToken != _playbackSessionToken || _stopRequested) return;
    if (kDebugMode) {
      debugPrint(
        '[QURAN_AUDIO] replay idx=$_queueIndex v=${_state.verseKey} '
        'vRep=$_currentVerseRepeatCount/${_repeatConfig.repeatPerVerse} '
        'rRep=$_currentRangeRepeatCount/${_repeatConfig.repeatRange}',
      );
    }
    _trackArmed = true;
    unawaited(_player.play());
  }

  Future<void> _scheduleAfterDelay(
    Duration delay,
    int sessionToken,
    Future<void> Function() action,
  ) async {
    _pauseTimer?.cancel();
    _pendingPauseAction = null;
    if (sessionToken != _playbackSessionToken || _stopRequested) return;
    if (delay <= Duration.zero) {
      await action();
      return;
    }
    _pendingPauseAction = action;
    _updateState(
      _state.copyWith(isPlaying: false, isPausingBetweenRepeats: true),
    );
    _pauseTimer = Timer(delay, () {
      _pendingPauseAction = null;
      if (sessionToken != _playbackSessionToken || _stopRequested) return;
      unawaited(action());
    });
  }

  Future<void> _handleTrackCompleted(int sessionToken) async {
    if (sessionToken != _playbackSessionToken || _stopRequested) return;

    // Mode répétition rapide (hors panneau التلاوة الصوتية)
    if (!_hasActiveRepeatConfig) {
      if (_state.repeatMode == QuranRepeatMode.repeatVerse) {
        await _replayCurrentTrack(sessionToken);
        return;
      }
      if (_currentQueue.isNotEmpty && _queueIndex + 1 < _currentQueue.length) {
        _queueIndex++;
        await _playQueueIndex(_queueIndex, sessionToken);
        return;
      }
      if (_state.sleepAtEndOfSurah) {
        _updateState(_state.copyWith(clearSleepTimer: true));
        await stop(clearTrack: false);
        return;
      }
      if (_state.repeatMode == QuranRepeatMode.repeatChapter) {
        _queueIndex = 0;
        if (_currentQueue.isNotEmpty) {
          await _playQueueIndex(0, sessionToken);
        } else {
          await _replayCurrentTrack(sessionToken);
        }
        return;
      }
      await stop(clearTrack: false);
      return;
    }

    // Mode configuré depuis `التلاوة الصوتية`
    final decision = computeNextRepeatStep(
      currentIndex: _queueIndex,
      queueLength: _currentQueue.length,
      currentVerseRepeat: _currentVerseRepeatCount,
      currentRangeRepeat: _currentRangeRepeatCount,
      config: _repeatConfig,
    );

    final delay = decision.resolveDelay(_lastKnownDuration);

    switch (decision.action) {
      case RepeatNextAction.replayCurrent:
        _currentVerseRepeatCount = decision.nextVerseRepeat;
        await _scheduleAfterDelay(
          delay,
          sessionToken,
          () => _replayCurrentTrack(sessionToken),
        );
      case RepeatNextAction.playNextIndex:
        _queueIndex = decision.nextIndex;
        _currentVerseRepeatCount = decision.nextVerseRepeat;
        await _scheduleAfterDelay(
          delay,
          sessionToken,
          () => _playQueueIndex(_queueIndex, sessionToken),
        );
      case RepeatNextAction.restartRange:
        _queueIndex = decision.nextIndex;
        _currentVerseRepeatCount = decision.nextVerseRepeat;
        _currentRangeRepeatCount = decision.nextRangeRepeat;
        await _scheduleAfterDelay(
          delay,
          sessionToken,
          () => _playQueueIndex(_queueIndex, sessionToken),
        );
      case RepeatNextAction.stop:
        if (_state.sleepAtEndOfSurah) {
          _updateState(_state.copyWith(clearSleepTimer: true));
          await stop(clearTrack: false);
          return;
        }
        // Si `endOfQuran`, tenter de charger automatiquement la sourate suivante si disponible.
        if (_repeatConfig.endMode == RecitationEndMode.endOfQuran &&
            _state.chapterId != null &&
            _state.chapterId! < 114 &&
            _state.reciterId != null) {
          final nextChapterId = _state.chapterId! + 1;
          final nextAudios = await _repository.getAudioForChapter(
            _state.reciterId!,
            nextChapterId,
            scope: RecitationScope.ayah,
          );
          if (nextAudios.isNotEmpty) {
            final nextCh = await _repository.getChapterById(nextChapterId);
            if (nextCh != null) {
              _chapterNamesCache[nextChapterId] = nextCh.nameArabic;
            }
            _currentQueue = filterAndSortQueue(
              nextAudios,
              RecitationRepeatConfig(
                startChapterId: nextChapterId,
                startVerse: 1,
                endMode: RecitationEndMode.endOfQuran,
                repeatPerVerse: _repeatConfig.repeatPerVerse,
                pauseBetweenVersesSec: _repeatConfig.pauseBetweenVersesSec,
              ),
            );
            _queueIndex = 0;
            _currentVerseRepeatCount = 1;
            await _playQueueIndex(0, sessionToken);
            return;
          }
        }
        await stop(clearTrack: false);
    }
  }

  Future<void> togglePlayPause() async {
    if (_pendingPauseAction != null) {
      final pending = _pendingPauseAction!;
      _pauseTimer?.cancel();
      _pendingPauseAction = null;
      _stopRequested = false;
      await pending();
      return;
    }
    _pauseTimer?.cancel();
    if (_player.processingState == ProcessingState.completed) {
      _stopRequested = false;
      await _replayCurrentTrack(_playbackSessionToken);
      return;
    }
    if (_player.playing) {
      await _player.pause();
    } else {
      _stopRequested = false;
      _trackArmed = true;
      unawaited(_player.play());
    }
  }

  Future<void> pause() async {
    _pauseTimer?.cancel();
    _pendingPauseAction = null;
    await _player.pause();
    if (_state.isPausingBetweenRepeats) {
      _updateState(_state.copyWith(isPausingBetweenRepeats: false));
    }
  }

  Future<void> stop({bool clearTrack = true}) async {
    AudioExclusivity.release(this);
    _playbackSessionToken++;
    _stopRequested = true;
    _trackArmed = false;
    _pauseTimer?.cancel();
    _pendingPauseAction = null;
    await _player.stop();
    if (clearTrack) {
      _currentQueue = const [];
      _currentOfflineFilePath = null;
      _queueIndex = 0;
      _currentVerseRepeatCount = 1;
      _currentRangeRepeatCount = 1;
    }
    _updateState(
      _state.copyWith(
        isPlaying: false,
        isLoading: false,
        isPausingBetweenRepeats: false,
        position: Duration.zero,
        clearError: true,
        clearTrack: clearTrack,
      ),
    );
  }

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> skipNext() async {
    _playbackSessionToken++;
    final token = _playbackSessionToken;
    _stopRequested = false;
    _pauseTimer?.cancel();
    _pendingPauseAction = null;
    _currentVerseRepeatCount = 1;
    if (kDebugMode) {
      debugPrint(
        '[QURAN_AUDIO] skipNext pressed idx=$_queueIndex/${_currentQueue.length}',
      );
    }
    if (_currentQueue.isNotEmpty && _queueIndex + 1 < _currentQueue.length) {
      _queueIndex += 1;
      await _playQueueIndex(_queueIndex, token);
    }
  }

  Future<void> skipPrevious() async {
    _playbackSessionToken++;
    final token = _playbackSessionToken;
    _stopRequested = false;
    _pauseTimer?.cancel();
    _pendingPauseAction = null;
    _currentVerseRepeatCount = 1;
    if (kDebugMode) {
      debugPrint(
        '[QURAN_AUDIO] skipPrevious pressed idx=$_queueIndex/${_currentQueue.length}',
      );
    }
    if (_currentQueue.isNotEmpty && _queueIndex > 0) {
      _queueIndex -= 1;
      await _playQueueIndex(_queueIndex, token);
    } else {
      await _replayCurrentTrack(token);
    }
  }

  Future<void> setSpeed(double speed) async {
    final clamped = speed.clamp(0.5, 2.0);
    await _player.setSpeed(clamped);
    _updateState(_state.copyWith(speed: clamped));
  }

  void cycleRepeatMode() {
    _hasActiveRepeatConfig = false;
    final next = switch (_state.repeatMode) {
      QuranRepeatMode.off => QuranRepeatMode.repeatVerse,
      QuranRepeatMode.repeatVerse => QuranRepeatMode.repeatChapter,
      QuranRepeatMode.repeatChapter => QuranRepeatMode.off,
    };

    final loopMode =
        next == QuranRepeatMode.repeatVerse ? LoopMode.one : LoopMode.off;
    unawaited(_player.setLoopMode(loopMode));

    _updateState(
      _state.copyWith(
        repeatMode: next,
        totalVerseRepeats: next == QuranRepeatMode.repeatVerse ? 0 : 1,
        totalRangeRepeats: next == QuranRepeatMode.repeatChapter ? 0 : 1,
      ),
    );

    if (next == QuranRepeatMode.repeatVerse &&
        _player.processingState == ProcessingState.completed) {
      _stopRequested = false;
      unawaited(_replayCurrentTrack(_playbackSessionToken));
    }
  }

  // -------------------------------------------------------------------------
  // DOWNLOADS (stockage privé hors SQLite)
  // -------------------------------------------------------------------------

  String downloadKey(int reciterId, int chapterId) => '$reciterId:$chapterId';

  Future<void> downloadChapterAudio({
    required QuranReciter reciter,
    required int chapterId,
  }) async {
    final key = downloadKey(reciter.id, chapterId);
    if (_downloadCancelTokens.containsKey(key)) return;

    final audios = await _repository.getAudioForChapter(
      reciter.id,
      chapterId,
      scope: RecitationScope.chapter,
    );
    if (audios.isEmpty) {
      throw const QuranAudioException(
        'رابط الملف الصوتي غير متاح لهذه السورة.',
      );
    }

    final targetPath = await _fileStore.targetPathForChapter(
      reciterId: reciter.id,
      chapterId: chapterId,
      scope: RecitationScope.chapter,
    );
    final cancelToken = CancelToken();
    _downloadCancelTokens[key] = cancelToken;

    await _local.upsertDownload(
      reciterId: reciter.id,
      chapterId: chapterId,
      scope: RecitationScope.chapter,
      filePath: targetPath,
      fileSize: 0,
      bytesDownloaded: 0,
      status: DownloadStatus.downloading,
    );

    try {
      await _apiClient.downloadFile(
        audios.first.audioUrl,
        targetPath,
        cancelToken: cancelToken,
        onProgress: (received, total) {
          final ratio = total > 0 ? (received / total).clamp(0.0, 1.0) : 0.0;
          _downloadProgress[key] = ratio;
          if (!_downloadsController.isClosed) {
            _downloadsController.add(Map.unmodifiable(_downloadProgress));
          }
        },
      );

      final size = await _fileStore.fileSize(targetPath);
      await _local.upsertDownload(
        reciterId: reciter.id,
        chapterId: chapterId,
        scope: RecitationScope.chapter,
        filePath: targetPath,
        fileSize: size,
        bytesDownloaded: size,
        status: DownloadStatus.completed,
      );
    } catch (e) {
      await _local.upsertDownload(
        reciterId: reciter.id,
        chapterId: chapterId,
        scope: RecitationScope.chapter,
        filePath: targetPath,
        fileSize: 0,
        bytesDownloaded: 0,
        status: DownloadStatus.failed,
      );
      await _fileStore.deleteFile(targetPath);
      rethrow;
    } finally {
      _downloadCancelTokens.remove(key);
      _downloadProgress.remove(key);
      if (!_downloadsController.isClosed) {
        _downloadsController.add(Map.unmodifiable(_downloadProgress));
      }
    }
  }

  Future<void> cancelDownload(int reciterId, int chapterId) async {
    final key = downloadKey(reciterId, chapterId);
    _downloadCancelTokens[key]?.cancel('Cancelled by user');
    _downloadCancelTokens.remove(key);
  }

  Future<void> deleteDownload(QuranDownloadItem item) async {
    await _fileStore.deleteFile(item.filePath);
    await _local.deleteDownloadRecord(item.id);
  }

  Future<List<QuranDownloadItem>> getAllDownloads() => _local.getAllDownloads();

  Future<int> getTotalDownloadedBytes() => _fileStore.computeTotalUsedBytes();

  void _updateState(QuranAudioPlaybackState next) {
    _state = next;
    if (!_stateController.isClosed) {
      _stateController.add(next);
    }
  }

  Future<void> dispose() async {
    AudioExclusivity.release(this);
    _playbackSessionToken++;
    _stopRequested = true;
    _pauseTimer?.cancel();
    _sleepTimer?.cancel();
    for (final token in _downloadCancelTokens.values) {
      token.cancel();
    }
    _downloadCancelTokens.clear();
    await _player.dispose();
    await _stateController.close();
    await _downloadsController.close();
  }
}
