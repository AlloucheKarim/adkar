import 'package:dio/dio.dart';

import '../errors/quran_exceptions.dart';

/// Client HTTP vers le backend serverless proxy (Cloudflare Workers).
///
/// IMPORTANT :
/// - Aucun secret `QF_CLIENT_SECRET` n'est jamais présent dans Flutter.
/// - L'URL est injectée au build/run via `--dart-define=QURAN_PROXY_BASE_URL=...`.
class QuranApiClient {
  static const String _envBaseUrl = String.fromEnvironment(
    'QURAN_PROXY_BASE_URL',
    defaultValue: '',
  );
  static const String _envAppKey = String.fromEnvironment(
    'QURAN_PROXY_APP_KEY',
    defaultValue: '',
  );

  final Dio _dio;
  final String baseUrl;

  QuranApiClient({
    Dio? dio,
    String? baseUrlOverride,
    String? appKeyOverride,
  }) : baseUrl = (baseUrlOverride ?? _envBaseUrl).trim().replaceAll(RegExp(r'/+$'), ''),
       _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 45),
               sendTimeout: const Duration(seconds: 15),
               headers: {
                 'Accept': 'application/json',
                 if ((appKeyOverride ?? _envAppKey).trim().isNotEmpty)
                   'X-App-Key': (appKeyOverride ?? _envAppKey).trim(),
               },
             ),
           );

  bool get isConfigured => baseUrl.isNotEmpty;

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
    Duration? receiveTimeout,
    CancelToken? cancelToken,
  }) async {
    if (!isConfigured) {
      throw const QuranNotConfiguredException();
    }

    final cleanPath = path.startsWith('/') ? path : '/$path';
    final url = '$baseUrl$cleanPath';

    try {
      final response = await _dio.get<dynamic>(
        url,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: receiveTimeout == null
            ? null
            : Options(receiveTimeout: receiveTimeout),
      );
      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      }
      if (response.data is Map) {
        return Map<String, dynamic>.from(response.data as Map);
      }
      throw const QuranApiException('Réponse JSON inattendue du serveur.');
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Télécharge un fichier snapshot JSON (URL signée / CDN retournée par Content Sync).
  Future<dynamic> fetchExternalJson(
    String absoluteUrl, {
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        absoluteUrl,
        cancelToken: cancelToken,
        options: Options(receiveTimeout: const Duration(minutes: 2)),
      );
      return response.data;
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  /// Télécharge un fichier audio vers le stockage privé local.
  Future<void> downloadFile(
    String absoluteUrl,
    String targetFilePath, {
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      await _dio.download(
        absoluteUrl,
        targetFilePath,
        onReceiveProgress: onProgress,
        cancelToken: cancelToken,
        options: Options(
          receiveTimeout: const Duration(minutes: 10),
          followRedirects: true,
        ),
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  QuranException _mapDioException(DioException e) {
    final status = e.response?.statusCode;
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return QuranOfflineException(
        'Impossible de joindre le serveur (${e.message ?? 'hors ligne'}).',
      );
    }
    if (status == 401 || status == 403) {
      return QuranAuthException(
        'Accès refusé par le serveur Quran Foundation (HTTP $status).',
        statusCode: status,
        cause: e,
      );
    }
    if (status == 429) {
      final retryHeader = e.response?.headers.value('Retry-After');
      final retrySeconds = retryHeader != null ? int.tryParse(retryHeader) : null;
      return QuranRateLimitException(
        'Limite de requêtes atteinte. Réessayez dans un instant.',
        retryAfter: retrySeconds != null ? Duration(seconds: retrySeconds) : null,
        cause: e,
      );
    }
    if (status == 503) {
      return const QuranNotConfiguredException(
        'Le backend proxy Quran Foundation n\'a pas encore ses clés API configurées.',
      );
    }
    return QuranApiException(
      'Erreur API Quran Foundation${status != null ? ' (HTTP $status)' : ''}.',
      statusCode: status,
      cause: e,
    );
  }
}
