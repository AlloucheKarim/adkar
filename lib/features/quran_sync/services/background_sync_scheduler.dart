import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

import '../../../core/database/quran_database.dart';
import '../../../core/network/connectivity_service.dart';
import '../../../core/network/quran_api_client.dart';
import '../../quran/data/datasources/quran_local_datasource.dart';
import '../../quran/data/datasources/quran_remote_datasource.dart';
import 'content_sync_service.dart';

const String kQuranPeriodicSyncTaskName = 'adhkar_elmuslima_quran_sync';

@pragma('vm:entry-point')
void quranBackgroundSyncDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != kQuranPeriodicSyncTaskName) return true;
    final db = QuranDatabase();
    try {
      final api = QuranApiClient();
      if (!api.isConfigured) return true;
      final service = ContentSyncService(
        remote: QuranRemoteDataSource(api),
        local: QuranLocalDataSource(db),
        connectivity: ConnectivityService(),
      );
      const spec = SyncResourceSpec(
        includeQuranCore: true,
        wordByWordTranslationIds: [806],
      );
      if (await service.shouldSync(spec)) {
        await service.sync(spec);
      }
      service.dispose();
      return true;
    } catch (e) {
      debugPrint('Quran background sync failed: $e');
      return false;
    } finally {
      await db.close();
    }
  });
}

/// Planification opportuniste de la synchronisation (au moins tous les 7 jours
/// lorsque l'OS et la connexion le permettent ; aucune heure exacte promise).
class BackgroundSyncScheduler {
  const BackgroundSyncScheduler._();

  static Future<void> initializeAndSchedule() async {
    if (kIsWeb) return;
    if (!Platform.isAndroid && !Platform.isIOS) return;

    try {
      await Workmanager().initialize(quranBackgroundSyncDispatcher);
      if (Platform.isAndroid) {
        await Workmanager().registerPeriodicTask(
          kQuranPeriodicSyncTaskName,
          kQuranPeriodicSyncTaskName,
          frequency: const Duration(days: 3),
          constraints: Constraints(
            networkType: NetworkType.connected,
            requiresBatteryNotLow: true,
          ),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        );
      }
    } catch (e) {
      debugPrint('BackgroundSyncScheduler init skipped: $e');
    }
  }
}
