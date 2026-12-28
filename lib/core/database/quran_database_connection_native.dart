import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Ouvre la base SQLite privée de l'application (`quran.sqlite`) sur Android, iOS et Desktop.
QueryExecutor openQuranDatabaseConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'quran.sqlite'));
    return NativeDatabase.createInBackground(
      file,
      setup: (rawDb) {
        // Optimisations SQLite sûres pour lecture hors ligne et écritures transactionnelles.
        rawDb.execute('PRAGMA journal_mode = WAL;');
        rawDb.execute('PRAGMA foreign_keys = ON;');
        rawDb.execute('PRAGMA synchronous = NORMAL;');
      },
    );
  });
}
