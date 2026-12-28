/// Hiérarchie d'erreurs typées pour le module Coran d'Adhkar Elmuslima.
sealed class QuranException implements Exception {
  final String message;
  final Object? cause;
  const QuranException(this.message, {this.cause});

  @override
  String toString() => '$runtimeType: $message';
}

class QuranNotConfiguredException extends QuranException {
  const QuranNotConfiguredException([
    super.message =
        'Le serveur Quran Foundation n\'est pas encore configuré (QURAN_PROXY_BASE_URL manquant).',
  ]);
}

class QuranOfflineException extends QuranException {
  const QuranOfflineException([
    super.message = 'Connexion Internet indisponible.',
  ]);
}

class QuranAuthException extends QuranException {
  final int? statusCode;
  const QuranAuthException(super.message, {this.statusCode, super.cause});
}

class QuranRateLimitException extends QuranException {
  final Duration? retryAfter;
  const QuranRateLimitException(super.message, {this.retryAfter, super.cause});
}

class QuranApiException extends QuranException {
  final int? statusCode;
  const QuranApiException(super.message, {this.statusCode, super.cause});
}

class QuranSyncException extends QuranException {
  const QuranSyncException(super.message, {super.cause});
}

class QuranDataIntegrityException extends QuranException {
  const QuranDataIntegrityException(super.message, {super.cause});
}

class QuranAudioException extends QuranException {
  const QuranAudioException(super.message, {super.cause});
}

class QuranStorageException extends QuranException {
  const QuranStorageException(super.message, {super.cause});
}
