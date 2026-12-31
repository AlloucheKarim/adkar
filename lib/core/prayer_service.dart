import 'dart:async';
import 'dart:convert';

import 'package:adhan/adhan.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_service.dart';

/// طرق حساب مواقيت الصلاة المعتمدة (متوافقة مع AlAdhan API ومع مكتبة `adhan` المحلية).
enum PrayerCalcMethod {
  uoif(
    id: 'uoif',
    labelAr: 'فرنسا (UOIF • 12°)',
    alAdhanMethodId: 12,
  ),
  parisMosque(
    id: 'paris_18',
    labelAr: 'مسجد باريس الكبير (18°)',
    alAdhanMethodId: 99,
    customMethodSettings: '18,null,18',
  ),
  algeria(
    id: 'algeria',
    labelAr: 'الجزائر (الشؤون الدينية)',
    alAdhanMethodId: 19,
  ),
  morocco(
    id: 'morocco',
    labelAr: 'المغرب (الأوقاف)',
    alAdhanMethodId: 21,
  ),
  tunisia(
    id: 'tunisia',
    labelAr: 'تونس (الشؤون الدينية)',
    alAdhanMethodId: 18,
  ),
  egyptian(
    id: 'egyptian',
    labelAr: 'مصر (الهيئة العامة)',
    alAdhanMethodId: 5,
  ),
  ummAlQura(
    id: 'umm_al_qura',
    labelAr: 'مكة المكرمة (أم القرى)',
    alAdhanMethodId: 4,
  ),
  mwl(
    id: 'mwl',
    labelAr: 'رابطة العالم الإسلامي',
    alAdhanMethodId: 3,
  ),
  turkey(
    id: 'turkey',
    labelAr: 'تركيا (ديانت)',
    alAdhanMethodId: 13,
  ),
  isna(
    id: 'isna',
    labelAr: 'أمريكا الشمالية (ISNA)',
    alAdhanMethodId: 2,
  ),
  karachi(
    id: 'karachi',
    labelAr: 'كراتشي (جامعة العلوم)',
    alAdhanMethodId: 1,
  );

  final String id;
  final String labelAr;
  final int alAdhanMethodId;
  final String? customMethodSettings;

  const PrayerCalcMethod({
    required this.id,
    required this.labelAr,
    required this.alAdhanMethodId,
    this.customMethodSettings,
  });

  static PrayerCalcMethod fromId(String? raw) {
    if (raw == null) return PrayerCalcMethod.mwl;
    for (final m in values) {
      if (m.id == raw) return m;
    }
    return PrayerCalcMethod.mwl;
  }

  /// كشف تلقائي ذكي للطريقة الأنسب حسب الإحداثيات الجغرافية.
  static PrayerCalcMethod detectFromCoordinates(double lat, double lng) {
    // فرنسا الكبرى
    if (lat >= 41.3 && lat <= 51.1 && lng >= -5.2 && lng <= 9.6) {
      return PrayerCalcMethod.uoif;
    }
    // تونس
    if (lat >= 30.0 && lat <= 37.6 && lng >= 7.5 && lng <= 11.6) {
      return PrayerCalcMethod.tunisia;
    }
    // المغرب
    if (lat >= 21.0 && lat <= 36.0 && lng >= -17.2 && lng <= -1.0) {
      return PrayerCalcMethod.morocco;
    }
    // الجزائر
    if (lat >= 19.0 && lat <= 37.2 && lng >= -8.7 && lng <= 12.0) {
      return PrayerCalcMethod.algeria;
    }
    // مصر
    if (lat >= 22.0 && lat <= 31.7 && lng >= 24.7 && lng <= 36.9) {
      return PrayerCalcMethod.egyptian;
    }
    // تركيا
    if (lat >= 35.8 && lat <= 42.2 && lng >= 25.6 && lng <= 45.0) {
      return PrayerCalcMethod.turkey;
    }
    // السعودية والخليج العربي
    if (lat >= 12.0 && lat <= 32.2 && lng >= 34.5 && lng <= 60.0) {
      return PrayerCalcMethod.ummAlQura;
    }
    // أمريكا الشمالية
    if (lat >= 24.0 && lat <= 72.0 && lng >= -170.0 && lng <= -52.0) {
      return PrayerCalcMethod.isna;
    }
    return PrayerCalcMethod.mwl;
  }
}

enum PrayerTimesSource { none, alAdhanApi, alAdhanCache, localAdhan }

class PrayerCityOption {
  final String name;
  final String? region;
  final String? country;
  final double latitude;
  final double longitude;

  const PrayerCityOption({
    required this.name,
    this.region,
    this.country,
    required this.latitude,
    required this.longitude,
  });

  String get displayLabel {
    final parts = <String>[name];
    if (region != null && region!.isNotEmpty && region != name) {
      parts.add(region!);
    }
    if (country != null && country!.isNotEmpty) {
      parts.add(country!);
    }
    return parts.join('، ');
  }
}

class PrayerService extends ChangeNotifier {
  static final PrayerService _instance = PrayerService._internal();
  factory PrayerService() => _instance;
  PrayerService._internal();

  static const _kLat = 'prayer_lat';
  static const _kLng = 'prayer_lng';
  static const _kCityName = 'prayer_city_name';
  static const _kManualLocation = 'prayer_manual_location';
  static const _kMethodId = 'prayer_calc_method_id';
  static const _kMethodAuto = 'prayer_calc_method_auto';
  static const _kMadhabHanafi = 'prayer_madhab_hanafi';
  static const _kOffsetsJson = 'prayer_minute_offsets_json';
  static const _kApiCacheJson = 'prayer_aladhan_cache_v1';

  static const List<Prayer> _orderedPrayers = [
    Prayer.fajr,
    Prayer.sunrise,
    Prayer.dhuhr,
    Prayer.asr,
    Prayer.maghrib,
    Prayer.isha,
  ];

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 6),
      sendTimeout: const Duration(seconds: 5),
    ),
  );

  PrayerTimes? _prayerTimes;
  Map<Prayer, DateTime> _effectiveTimes = const {};
  Position? _position;
  bool _isLoading = false;
  bool _prefsLoaded = false;
  String? _errorMessage;
  Timer? _refreshTimer;
  double? _lastLat;
  double? _lastLng;
  String? _cityName;
  bool _isManualLocation = false;

  PrayerCalcMethod _method = PrayerCalcMethod.mwl;
  bool _useAutoMethod = true;
  Madhab _madhab = Madhab.shafi;
  final Map<Prayer, int> _minuteOffsets = {};
  PrayerTimesSource _source = PrayerTimesSource.none;

  // Getters
  PrayerTimes? get prayerTimes => _prayerTimes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasData => _effectiveTimes.isNotEmpty;
  PrayerCalcMethod get method => _method;
  bool get useAutoMethod => _useAutoMethod;
  Madhab get madhab => _madhab;
  PrayerTimesSource get source => _source;
  String? get cityName => _cityName;
  bool get isManualLocation => _isManualLocation;
  double? get latitude => _lastLat;
  double? get longitude => _lastLng;
  String get locationDisplayLabel {
    if (_cityName != null && _cityName!.trim().isNotEmpty) {
      return _cityName!.trim();
    }
    if (_lastLat != null && _lastLng != null) {
      return '${_lastLat!.toStringAsFixed(2)}, ${_lastLng!.toStringAsFixed(2)}';
    }
    return 'موقع غير محدد';
  }
  bool get isUsingApi =>
      _source == PrayerTimesSource.alAdhanApi ||
      _source == PrayerTimesSource.alAdhanCache;

  int getOffsetMinutes(Prayer prayer) => _minuteOffsets[prayer] ?? 0;

  String get sourceLabelAr => switch (_source) {
        PrayerTimesSource.alAdhanApi => 'AlAdhan API (مباشر)',
        PrayerTimesSource.alAdhanCache => 'AlAdhan API (محفوظ لليوم)',
        PrayerTimesSource.localAdhan => 'حساب محلي (دون إنترنت)',
        PrayerTimesSource.none => '',
      };

  // Location-based dates
  DateTime get currentDate => DateTime.now();

  HijriCalendar get currentHijriDate {
    final now = DateTime.now();
    var hDate = HijriCalendar.fromDate(now);
    final maghribTime = getTimeForPrayer(Prayer.maghrib);
    // In Islam, the new day starts exactly at Maghrib
    if (maghribTime != null && now.isAfter(maghribTime)) {
      hDate = HijriCalendar.fromDate(now.add(const Duration(days: 1)));
    }
    return hDate;
  }

  // Prayer names in Arabic
  static const Map<Prayer, String> prayerNames = {
    Prayer.fajr: 'الْفَجْر',
    Prayer.sunrise: 'الشُّرُوق',
    Prayer.dhuhr: 'الظُّهْر',
    Prayer.asr: 'الْعَصْر',
    Prayer.maghrib: 'الْمَغْرِب',
    Prayer.isha: 'الْعِشَاء',
  };

  /// يبني إعدادات مكتبة `adhan` المحلية مطابقةً للطريقة والمذهب المختارين.
  static CalculationParameters buildAdhanParams(
    PrayerCalcMethod method,
    Madhab madhab,
  ) {
    final CalculationParameters params = switch (method) {
      PrayerCalcMethod.uoif => CalculationParameters(
          fajrAngle: 12.0,
          ishaAngle: 12.0,
        ),
      PrayerCalcMethod.parisMosque => CalculationParameters(
          fajrAngle: 18.0,
          ishaAngle: 18.0,
        ),
      PrayerCalcMethod.algeria => CalculationParameters(
          fajrAngle: 18.0,
          ishaAngle: 17.0,
        ),
      PrayerCalcMethod.morocco => CalculationParameters(
          fajrAngle: 19.0,
          ishaAngle: 17.0,
        ),
      PrayerCalcMethod.tunisia => CalculationParameters(
          fajrAngle: 18.0,
          ishaAngle: 18.0,
        ),
      PrayerCalcMethod.egyptian => CalculationMethod.egyptian.getParameters(),
      PrayerCalcMethod.ummAlQura =>
        CalculationMethod.umm_al_qura.getParameters(),
      PrayerCalcMethod.mwl =>
        CalculationMethod.muslim_world_league.getParameters(),
      PrayerCalcMethod.turkey => CalculationMethod.turkey.getParameters(),
      PrayerCalcMethod.isna => CalculationMethod.north_america.getParameters(),
      PrayerCalcMethod.karachi => CalculationMethod.karachi.getParameters(),
    };
    params.madhab = madhab;
    return params;
  }

  /// معاينة سريعة لمواقيت الفجر والعشاء لكل طريقة حساب على الموقع الحالي (محلياً دون إنترنت).
  ({String fajr, String isha})? previewFajrIsha(PrayerCalcMethod targetMethod) {
    if (_lastLat == null || _lastLng == null) return null;
    final coords = Coordinates(_lastLat!, _lastLng!);
    final params = buildAdhanParams(targetMethod, _madhab);
    final pt = PrayerTimes(coords, DateComponents.from(DateTime.now()), params);
    final f = pt.fajr.add(Duration(minutes: getOffsetMinutes(Prayer.fajr)));
    final i = pt.isha.add(Duration(minutes: getOffsetMinutes(Prayer.isha)));
    String fmt(DateTime t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    return (fajr: fmt(f), isha: fmt(i));
  }

  /// البحث عن مدينة بالاسم لاختيارها يدوياً دون الاعتماد على GPS.
  Future<List<PrayerCityOption>> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];
    try {
      final response = await _dio.get<dynamic>(
        'https://geocoding-api.open-meteo.com/v1/search',
        queryParameters: {
          'name': trimmed,
          'count': 6,
          'language': 'fr',
          'format': 'json',
        },
      );
      final data = response.data;
      if (data is Map && data['results'] is List) {
        final out = <PrayerCityOption>[];
        for (final raw in data['results'] as List) {
          if (raw is! Map) continue;
          final lat = (raw['latitude'] as num?)?.toDouble();
          final lng = (raw['longitude'] as num?)?.toDouble();
          final name = raw['name']?.toString().trim() ?? '';
          if (lat == null || lng == null || name.isEmpty) continue;
          out.add(
            PrayerCityOption(
              name: name,
              region: raw['admin1']?.toString().trim(),
              country: raw['country']?.toString().trim(),
              latitude: lat,
              longitude: lng,
            ),
          );
        }
        return out;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[PRAYER] City search failed: $e');
    }
    return const [];
  }

  Future<void> setManualCity(PrayerCityOption city) async {
    await _loadSettings();
    final prefs = await SharedPreferences.getInstance();
    _isManualLocation = true;
    _cityName = city.displayLabel;
    _lastLat = city.latitude;
    _lastLng = city.longitude;
    _errorMessage = null;
    await prefs.setBool(_kManualLocation, true);
    await prefs.setString(_kCityName, _cityName!);
    await prefs.setDouble(_kLat, city.latitude);
    await prefs.setDouble(_kLng, city.longitude);
    if (_useAutoMethod) {
      _method =
          PrayerCalcMethod.detectFromCoordinates(city.latitude, city.longitude);
      await prefs.setString(_kMethodId, _method.id);
    }
    await _recalculateWithCurrentCoords(forceApiRefresh: true);
  }

  Future<void> useAutoGpsLocation() async {
    await _loadSettings();
    final prefs = await SharedPreferences.getInstance();
    _isManualLocation = false;
    await prefs.setBool(_kManualLocation, false);
    await fetchPrayerTimes(forceGps: true);
  }

  Future<void> _resolveCityNameSilently(double lat, double lng) async {
    try {
      final response = await _dio.get<dynamic>(
        'https://api.bigdatacloud.net/data/reverse-geocode-client',
        queryParameters: {
          'latitude': lat,
          'longitude': lng,
          'localityLanguage': 'fr',
        },
      );
      final data = response.data;
      if (data is Map) {
        final city = (data['city'] ??
                data['locality'] ??
                data['principalSubdivision'] ??
                '')
            .toString()
            .trim();
        final country = (data['countryName'] ?? '').toString().trim();
        final label = [
          if (city.isNotEmpty) city,
          if (country.isNotEmpty && country != city) country,
        ].join('، ');
        if (label.isNotEmpty) {
          _cityName = label;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_kCityName, label);
          notifyListeners();
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[PRAYER] Reverse geocode skipped: $e');
    }
  }

  // Get next prayer and time remaining
  Prayer? get nextPrayer {
    if (_effectiveTimes.isEmpty) return null;
    final now = DateTime.now();
    for (final p in _orderedPrayers) {
      final t = _effectiveTimes[p];
      if (t != null && t.isAfter(now)) {
        return p;
      }
    }
    return Prayer.none;
  }

  String get nextPrayerName {
    final next = nextPrayer;
    if (next == null || next == Prayer.none) {
      return prayerNames[Prayer.fajr] ?? '';
    }
    return prayerNames[next] ?? '';
  }

  DateTime? get nextPrayerTime {
    final next = nextPrayer;
    if (next == null) return null;
    if (next == Prayer.none) {
      return _getTomorrowFajr();
    }
    return _effectiveTimes[next];
  }

  DateTime? _getTomorrowFajr() {
    if (_lastLat == null || _lastLng == null) return null;
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final coordinates = Coordinates(_lastLat!, _lastLng!);
    final params = buildAdhanParams(_method, _madhab);
    final raw =
        PrayerTimes(coordinates, DateComponents.from(tomorrow), params).fajr;
    return raw.add(Duration(minutes: getOffsetMinutes(Prayer.fajr)));
  }

  Duration? get timeUntilNextPrayer {
    final nextTime = nextPrayerTime;
    if (nextTime == null) return null;
    final now = DateTime.now();
    if (nextTime.isBefore(now)) return null;
    return nextTime.difference(now);
  }

  String get formattedTimeUntilNextPrayer {
    final duration = timeUntilNextPrayer;
    if (duration == null) return '';

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    final hourLabel = hours == 1
        ? 'سَاعَةٍ'
        : hours == 2
            ? 'سَاعَتَيْنِ'
            : (hours >= 3 && hours <= 10)
                ? '$hours سَاعَاتٍ'
                : '$hours سَاعَةً';
    final minLabel = minutes == 1
        ? 'دَقِيقَةٍ'
        : minutes == 2
            ? 'دَقِيقَتَيْنِ'
            : (minutes >= 3 && minutes <= 10)
                ? '$minutes دَقَائِقَ'
                : '$minutes دَقِيقَةً';

    if (hours > 0 && minutes > 0) {
      return '$hourLabel وَ $minLabel';
    }
    if (hours > 0) {
      return hourLabel;
    }
    return minLabel;
  }

  // Initialize service
  Future<void> initialize() async {
    await _loadSettings();
    if (_effectiveTimes.isNotEmpty) return;
    await _loadCachedLocationAndTimes();
    await fetchPrayerTimes();
    _setupRefreshTimer();
  }

  Future<void> _loadSettings() async {
    if (_prefsLoaded) return;
    final prefs = await SharedPreferences.getInstance();
    _useAutoMethod = prefs.getBool(_kMethodAuto) ?? true;
    _isManualLocation = prefs.getBool(_kManualLocation) ?? false;
    _cityName = prefs.getString(_kCityName);
    _method = PrayerCalcMethod.fromId(prefs.getString(_kMethodId));
    _madhab = (prefs.getBool(_kMadhabHanafi) ?? false)
        ? Madhab.hanafi
        : Madhab.shafi;
    final offsetsRaw = prefs.getString(_kOffsetsJson);
    if (offsetsRaw != null && offsetsRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(offsetsRaw);
        if (decoded is Map) {
          for (final p in _orderedPrayers) {
            final v = decoded[p.name];
            if (v is int) {
              _minuteOffsets[p] = v.clamp(-10, 10);
            }
          }
        }
      } catch (_) {
        // Ignorer un JSON corrompu
      }
    }
    _prefsLoaded = true;
  }

  /// يتيح قراءة إعدادات الصلاة المحفوظة من خارج الخدمة (مثل `NotificationService`).
  static Future<({
    PrayerCalcMethod method,
    Madhab madhab,
    Map<Prayer, int> offsets,
  })> loadPersistedConfig(double lat, double lng) async {
    final prefs = await SharedPreferences.getInstance();
    final useAuto = prefs.getBool(_kMethodAuto) ?? true;
    final method = useAuto
        ? PrayerCalcMethod.detectFromCoordinates(lat, lng)
        : PrayerCalcMethod.fromId(prefs.getString(_kMethodId));
    final madhab = (prefs.getBool(_kMadhabHanafi) ?? false)
        ? Madhab.hanafi
        : Madhab.shafi;
    final offsets = <Prayer, int>{};
    final offsetsRaw = prefs.getString(_kOffsetsJson);
    if (offsetsRaw != null && offsetsRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(offsetsRaw);
        if (decoded is Map) {
          for (final p in _orderedPrayers) {
            final v = decoded[p.name];
            if (v is int) offsets[p] = v.clamp(-10, 10);
          }
        }
      } catch (_) {
        // Ignorer
      }
    }
    return (method: method, madhab: madhab, offsets: offsets);
  }

  Future<void> setCalculationMethod(
    PrayerCalcMethod? method, {
    bool auto = false,
  }) async {
    await _loadSettings();
    final prefs = await SharedPreferences.getInstance();
    _useAutoMethod = auto;
    await prefs.setBool(_kMethodAuto, auto);
    if (!auto && method != null) {
      _method = method;
      await prefs.setString(_kMethodId, method.id);
    } else if (_lastLat != null && _lastLng != null) {
      _method = PrayerCalcMethod.detectFromCoordinates(_lastLat!, _lastLng!);
      await prefs.setString(_kMethodId, _method.id);
    }
    await _recalculateWithCurrentCoords(forceApiRefresh: true);
  }

  Future<void> setMadhab(Madhab madhab) async {
    await _loadSettings();
    _madhab = madhab;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kMadhabHanafi, madhab == Madhab.hanafi);
    await _recalculateWithCurrentCoords(forceApiRefresh: true);
  }

  Future<void> setMinuteOffset(Prayer prayer, int minutes) async {
    await _loadSettings();
    final clamped = minutes.clamp(-10, 10);
    _minuteOffsets[prayer] = clamped;
    final prefs = await SharedPreferences.getInstance();
    final map = <String, int>{
      for (final p in _orderedPrayers) p.name: getOffsetMinutes(p),
    };
    await prefs.setString(_kOffsetsJson, jsonEncode(map));
    await _recalculateWithCurrentCoords(forceApiRefresh: false);
  }

  Future<void> resetAllOffsets() async {
    await _loadSettings();
    _minuteOffsets.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kOffsetsJson);
    await _recalculateWithCurrentCoords(forceApiRefresh: false);
  }

  Future<void> _recalculateWithCurrentCoords({
    required bool forceApiRefresh,
  }) async {
    if (_lastLat == null || _lastLng == null) {
      notifyListeners();
      return;
    }
    _calculateLocalBackup(_lastLat!, _lastLng!);
    notifyListeners();
    if (forceApiRefresh) {
      await _fetchAlAdhanOrKeepBackup(_lastLat!, _lastLng!, force: true);
    } else {
      // Met à jour aussi les horaires API en cache s'ils correspondent à aujourd'hui.
      await _tryApplyCachedApiTimes(_lastLat!, _lastLng!);
    }
    NotificationService().reschedulePrayerNotifications();
    notifyListeners();
  }

  String _todayKey([DateTime? dt]) {
    final now = dt ?? DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _loadCachedLocationAndTimes() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble(_kLat);
    final lng = prefs.getDouble(_kLng);
    if (lat != null && lng != null) {
      _lastLat = lat;
      _lastLng = lng;
      if (_useAutoMethod) {
        _method = PrayerCalcMethod.detectFromCoordinates(lat, lng);
      }
      _calculateLocalBackup(lat, lng);
      await _tryApplyCachedApiTimes(lat, lng);
    }
  }

  Future<void> fetchPrayerTimes({bool forceGps = false}) async {
    await _loadSettings();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    if (_isManualLocation &&
        !forceGps &&
        _lastLat != null &&
        _lastLng != null) {
      _calculateLocalBackup(_lastLat!, _lastLng!);
      notifyListeners();
      await _fetchAlAdhanOrKeepBackup(_lastLat!, _lastLng!, force: false);
      NotificationService().reschedulePrayerNotifications();
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (_effectiveTimes.isEmpty) {
            _errorMessage =
                'الرَّجَاءُ السَّمَاحُ بِالْوُصُولِ إِلَى الْمَوْقِعِ';
          }
          _isLoading = false;
          notifyListeners();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (_effectiveTimes.isEmpty) {
          _errorMessage =
              'الْمَوْقِعُ مَحْظُورٌ. يُرْجَى تَفْعِيلُهُ مِنَ الْإِعْدَادَاتِ';
        }
        _isLoading = false;
        notifyListeners();
        return;
      }

      _position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );

      final lat = _position!.latitude;
      final lng = _position!.longitude;
      _lastLat = lat;
      _lastLng = lng;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_kLat, lat);
      await prefs.setDouble(_kLng, lng);

      if (_useAutoMethod) {
        _method = PrayerCalcMethod.detectFromCoordinates(lat, lng);
        await prefs.setString(_kMethodId, _method.id);
      }

      // 1. Calcul local immédiat (backup instantané hors ligne)
      _calculateLocalBackup(lat, lng);
      notifyListeners();

      // 2. Appel AlAdhan API (principal) avec cache journalier et repli silencieux
      await _fetchAlAdhanOrKeepBackup(lat, lng, force: false);
      unawaited(_resolveCityNameSilently(lat, lng));
      NotificationService().reschedulePrayerNotifications();
    } catch (e) {
      if (_effectiveTimes.isEmpty) {
        _errorMessage = 'تَعَذَّرَ الْحُصُولُ عَلَى الْمَوْقِعِ';
      }
      debugPrint('Prayer times error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Option A améliorée : calcul local hors ligne 100 % autonome (backup).
  void _calculateLocalBackup(double latitude, double longitude) {
    _lastLat = latitude;
    _lastLng = longitude;
    final coordinates = Coordinates(latitude, longitude);
    final params = buildAdhanParams(_method, _madhab);
    final date = DateComponents.from(DateTime.now());
    final pt = PrayerTimes(coordinates, date, params);
    _prayerTimes = pt;
    _effectiveTimes = {
      Prayer.fajr: pt.fajr.add(Duration(minutes: getOffsetMinutes(Prayer.fajr))),
      Prayer.sunrise:
          pt.sunrise.add(Duration(minutes: getOffsetMinutes(Prayer.sunrise))),
      Prayer.dhuhr:
          pt.dhuhr.add(Duration(minutes: getOffsetMinutes(Prayer.dhuhr))),
      Prayer.asr: pt.asr.add(Duration(minutes: getOffsetMinutes(Prayer.asr))),
      Prayer.maghrib:
          pt.maghrib.add(Duration(minutes: getOffsetMinutes(Prayer.maghrib))),
      Prayer.isha: pt.isha.add(Duration(minutes: getOffsetMinutes(Prayer.isha))),
    };
    _source = PrayerTimesSource.localAdhan;
  }

  DateTime? _parseHm(String? raw, DateTime baseDay) {
    if (raw == null || raw.isEmpty) return null;
    final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(raw);
    if (match == null) return null;
    final h = int.tryParse(match.group(1)!);
    final m = int.tryParse(match.group(2)!);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return DateTime(baseDay.year, baseDay.month, baseDay.day, h, m);
  }

  bool _applyApiTimingsMap(
    Map<String, dynamic> timings, {
    required PrayerTimesSource source,
  }) {
    final now = DateTime.now();
    final map = <Prayer, DateTime>{};
    final mapping = <Prayer, String>{
      Prayer.fajr: 'Fajr',
      Prayer.sunrise: 'Sunrise',
      Prayer.dhuhr: 'Dhuhr',
      Prayer.asr: 'Asr',
      Prayer.maghrib: 'Maghrib',
      Prayer.isha: 'Isha',
    };
    for (final entry in mapping.entries) {
      final baseTime = _parseHm(timings[entry.value]?.toString(), now);
      if (baseTime == null) return false;
      map[entry.key] = baseTime.add(
        Duration(minutes: getOffsetMinutes(entry.key)),
      );
    }
    _effectiveTimes = map;
    _source = source;
    return true;
  }

  Future<bool> _tryApplyCachedApiTimes(double lat, double lng) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kApiCacheJson);
    if (raw == null || raw.isEmpty) return false;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return false;
      if (decoded['date'] != _todayKey()) return false;
      if (decoded['methodId'] != _method.id) return false;
      if (decoded['school'] != (_madhab == Madhab.hanafi ? 1 : 0)) {
        return false;
      }
      final cLat = (decoded['lat'] as num?)?.toDouble();
      final cLng = (decoded['lng'] as num?)?.toDouble();
      if (cLat == null ||
          cLng == null ||
          (cLat - lat).abs() > 0.08 ||
          (cLng - lng).abs() > 0.08) {
        return false;
      }
      final timings = decoded['timings'];
      if (timings is! Map) return false;
      return _applyApiTimingsMap(
        Map<String, dynamic>.from(timings),
        source: PrayerTimesSource.alAdhanCache,
      );
    } catch (_) {
      return false;
    }
  }

  /// Option B : récupère les horaires depuis AlAdhan API (gratuit, sans clé)
  /// et conserve automatiquement le calcul local `adhan` en cas d'échec.
  Future<void> _fetchAlAdhanOrKeepBackup(
    double lat,
    double lng, {
    required bool force,
  }) async {
    if (!force && await _tryApplyCachedApiTimes(lat, lng)) {
      return;
    }
    try {
      final now = DateTime.now();
      final d = now.day.toString().padLeft(2, '0');
      final m = now.month.toString().padLeft(2, '0');
      final y = now.year.toString().padLeft(4, '0');
      final school = _madhab == Madhab.hanafi ? 1 : 0;

      final queryParams = <String, dynamic>{
        'latitude': lat,
        'longitude': lng,
        'method': _method.alAdhanMethodId,
        'school': school,
        if (_method.customMethodSettings != null)
          'methodSettings': _method.customMethodSettings,
      };
      final response = await _dio.get<dynamic>(
        'https://api.aladhan.com/v1/timings/$d-$m-$y',
        queryParameters: queryParams,
      );

      final data = response.data;
      if (data is Map &&
          data['data'] is Map &&
          (data['data'] as Map)['timings'] is Map) {
        final rawTimings = Map<String, dynamic>.from(
          (data['data'] as Map)['timings'] as Map,
        );
        final applied = _applyApiTimingsMap(
          rawTimings,
          source: PrayerTimesSource.alAdhanApi,
        );
        if (applied) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(
            _kApiCacheJson,
            jsonEncode({
              'date': _todayKey(now),
              'lat': lat,
              'lng': lng,
              'methodId': _method.id,
              'school': school,
              'timings': {
                'Fajr': rawTimings['Fajr'],
                'Sunrise': rawTimings['Sunrise'],
                'Dhuhr': rawTimings['Dhuhr'],
                'Asr': rawTimings['Asr'],
                'Maghrib': rawTimings['Maghrib'],
                'Isha': rawTimings['Isha'],
              },
            }),
          );
          if (kDebugMode) {
            debugPrint(
              '[PRAYER] AlAdhan API OK method=${_method.id} (${_method.alAdhanMethodId}) school=$school',
            );
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[PRAYER] AlAdhan API unavailable, keeping adhan backup: $e');
      }
      // Repli silencieux sur le calcul local `adhan` déjà actif.
    }
  }

  // Get time for a specific prayer
  DateTime? getTimeForPrayer(Prayer prayer) {
    return _effectiveTimes[prayer];
  }

  // Format prayer time as HH:mm
  String formatPrayerTime(Prayer prayer) {
    final time = getTimeForPrayer(prayer);
    if (time == null) return '--:--';
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  void _setupRefreshTimer() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      notifyListeners();
      final now = DateTime.now();
      if (now.hour == 0 && now.minute == 0) {
        fetchPrayerTimes();
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}
