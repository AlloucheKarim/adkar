import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';

/// Connexion Drift pour le navigateur (Chrome / Web) afin d'éviter toute
/// dépendance à `dart:ffi` (`drift/native.dart`) lors des tests sur Web.
QueryExecutor openQuranDatabaseConnection() {
  return LazyDatabase(() async {
    final result = await WasmDatabase.open(
      databaseName: 'adhkar_elmuslima_quran',
      sqlite3Uri: Uri.parse('sqlite3.wasm'),
      driftWorkerUri: Uri.parse('drift_worker.js'),
    );
    return result.resolvedExecutor;
  });
}
