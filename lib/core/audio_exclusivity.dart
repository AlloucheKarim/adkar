/// منسّق بسيط يمنع تشغيل التلاوة والبث الإذاعي للقرآن في وقت واحد.
class AudioExclusivity {
  AudioExclusivity._();

  static Object? _activeOwner;
  static Future<void> Function()? _activeStopper;

  /// يوقف أي مصدر صوت آخر نشط قبل تسجيل المصدر الحالي.
  static Future<void> claim(
    Object owner,
    Future<void> Function() stopCurrent,
  ) async {
    if (_activeOwner != null && !identical(_activeOwner, owner)) {
      final prevStopper = _activeStopper;
      _activeOwner = null;
      _activeStopper = null;
      if (prevStopper != null) {
        try {
          await prevStopper();
        } catch (_) {}
      }
    }
    _activeOwner = owner;
    _activeStopper = stopCurrent;
  }

  /// يحرّر الحجز عند إيقاف المصدر أو التخلص منه.
  static void release(Object owner) {
    if (identical(_activeOwner, owner)) {
      _activeOwner = null;
      _activeStopper = null;
    }
  }
}
