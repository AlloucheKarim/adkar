import 'dart:typed_data';

/// Stub Web : les polices QCF sont gardées en mémoire (et dans le cache HTTP du navigateur).
Future<Uint8List?> readCachedQcfFont(String variant, int pageNumber) async =>
    null;

Future<void> writeCachedQcfFont(
  String variant,
  int pageNumber,
  Uint8List bytes,
) async {}
