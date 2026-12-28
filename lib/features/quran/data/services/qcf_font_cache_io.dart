import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<File> _fontFile(String variant, int pageNumber) async {
  final dir = await getApplicationDocumentsDirectory();
  return File(p.join(dir.path, 'qcf_fonts', variant, 'p$pageNumber.ttf'));
}

Future<Uint8List?> readCachedQcfFont(String variant, int pageNumber) async {
  try {
    final file = await _fontFile(variant, pageNumber);
    if (await file.exists()) {
      final bytes = await file.readAsBytes();
      if (bytes.length > 1000) return bytes;
    }
  } catch (_) {}
  return null;
}

Future<void> writeCachedQcfFont(
  String variant,
  int pageNumber,
  Uint8List bytes,
) async {
  try {
    final file = await _fontFile(variant, pageNumber);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
  } catch (_) {}
}
