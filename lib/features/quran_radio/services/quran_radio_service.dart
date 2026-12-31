import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/audio_exclusivity.dart';

import 'package:dio/dio.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../quran/domain/entities/quran_entities.dart';

class QuranRadioPlaybackState {
  final QuranRadioStation? station;
  final bool playing;
  final bool loading;
  final String? error;
  final int? sleepTimerRemainingSec;

  const QuranRadioPlaybackState({
    this.station,
    this.playing = false,
    this.loading = false,
    this.error,
    this.sleepTimerRemainingSec,
  });

  bool get isActive => station != null && (playing || loading);
}

/// Service de streaming des radios Coran en direct via MP3Quran API v3.
class QuranRadioService {
  static const String _endpoint = 'https://www.mp3quran.net/api/v3/radios';

  final Dio _dio;
  final AudioPlayer _player;

  QuranRadioStation? _activeStation;
  QuranRadioStation? get activeStation => _activeStation;

  Timer? _sleepTimer;
  int? _sleepRemainingSec;
  int? get sleepRemainingSec => _sleepRemainingSec;

  static String formatSleepRemaining(int seconds) {
    final safe = seconds < 0 ? 0 : seconds;
    final mins = safe ~/ 60;
    final secs = safe % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  QuranRadioPlaybackState _state = const QuranRadioPlaybackState();
  QuranRadioPlaybackState get currentState => _state;

  final _stateController = StreamController<QuranRadioPlaybackState>.broadcast();
  Stream<QuranRadioPlaybackState> get stateStream => _stateController.stream;

  QuranRadioService({Dio? dio, AudioPlayer? player})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 20),
              ),
            ),
        _player = player ?? AudioPlayer() {
    _player.playerStateStream.listen((ps) {
      if (_activeStation == null) return;
      _emit(
        QuranRadioPlaybackState(
          station: _activeStation,
          playing: ps.playing,
          loading: ps.processingState == ProcessingState.loading ||
              ps.processingState == ProcessingState.buffering,
          sleepTimerRemainingSec: _sleepRemainingSec,
        ),
      );
    });
  }

  void _emit(QuranRadioPlaybackState next) {
    _state = next;
    if (!_stateController.isClosed) {
      _stateController.add(next);
    }
  }

  Future<List<QuranRadioStation>> fetchRadios({String language = 'ar'}) async {
    final response = await _dio.get<dynamic>(
      _endpoint,
      queryParameters: {'language': language},
    );
    final data = response.data;
    final list = data is Map ? data['radios'] : null;
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map(
          (e) => QuranRadioStation(
            id: (e['id'] is num) ? (e['id'] as num).toInt() : 0,
            name: e['name']?.toString().trim() ?? '',
            url: e['url']?.toString().trim() ?? '',
          ),
        )
        .where((s) => s.name.isNotEmpty && s.url.startsWith('http'))
        .toList(growable: false);
  }

  Future<void> toggleStation(QuranRadioStation station) async {
    if (_activeStation?.id == station.id) {
      await stop();
      return;
    }
    _activeStation = station;
    // Émission immédiate pour afficher le bouton إيقاف dès le clic sur Play.
    _emit(
      QuranRadioPlaybackState(
        station: station,
        playing: false,
        loading: true,
      ),
    );
    try {
      await AudioExclusivity.claim(this, stop);
      await _player.stop();
      await _player.setAudioSource(
        AudioSource.uri(
          Uri.parse(station.url),
          tag: MediaItem(
            id: 'radio_${station.id}',
            album: 'إذاعة القرآن الكريم',
            title: station.name,
            artist: 'بث مباشر • أذكار المسلمة',
          ),
        ),
      );
      if (_activeStation?.id != station.id) return;
      await _player.play();
      _emit(
        QuranRadioPlaybackState(
          station: station,
          playing: true,
          loading: false,
        ),
      );
    } catch (_) {
      if (_activeStation?.id != station.id) return;
      _activeStation = null;
      _emit(
        QuranRadioPlaybackState(
          station: station,
          playing: false,
          loading: false,
          error: 'تعذّر تشغيل البث المباشر. تحققي من اتصال الإنترنت.',
        ),
      );
    }
  }

  void setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    if (minutes == null || minutes <= 0) {
      _sleepRemainingSec = null;
      _emit(
        QuranRadioPlaybackState(
          station: _activeStation,
          playing: _state.playing,
          loading: _state.loading,
          error: _state.error,
        ),
      );
      return;
    }
    _sleepRemainingSec = minutes * 60;
    _emit(
      QuranRadioPlaybackState(
        station: _activeStation,
        playing: _state.playing,
        loading: _state.loading,
        sleepTimerRemainingSec: _sleepRemainingSec,
      ),
    );
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final next = (_sleepRemainingSec ?? 0) - 1;
      if (next <= 0) {
        timer.cancel();
        _sleepTimer = null;
        _sleepRemainingSec = null;
        unawaited(stop());
      } else {
        _sleepRemainingSec = next;
        _emit(
          QuranRadioPlaybackState(
            station: _activeStation,
            playing: _state.playing,
            loading: _state.loading,
            sleepTimerRemainingSec: next,
          ),
        );
      }
    });
  }

  Future<void> stop() async {
    AudioExclusivity.release(this);
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepRemainingSec = null;
    _activeStation = null;
    _emit(const QuranRadioPlaybackState());
    try {
      await _player.stop();
    } catch (e) {
      if (kDebugMode) debugPrint('QuranRadioService stop error: $e');
    }
  }

  Future<void> dispose() async {
    AudioExclusivity.release(this);
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepRemainingSec = null;
    _activeStation = null;
    await _player.dispose();
    await _stateController.close();
  }
}
