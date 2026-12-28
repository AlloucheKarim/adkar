import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme.dart';
import 'features/onboarding/splash_screen.dart';
import 'core/prayer_service.dart';
import 'core/gratitude_service.dart';
import 'core/progress_service.dart';
import 'core/notification_service.dart';
import 'features/quran_sync/services/background_sync_scheduler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services in background to avoid blocking the Splash Screen
  PrayerService().initialize();
  GratitudeService().initialize();
  ProgressService().initialize();
  NotificationService().initialize();
  BackgroundSyncScheduler.initializeAndSchedule();

  runApp(const ProviderScope(child: AdhkarsApp()));
}

class AdhkarsApp extends StatelessWidget {
  const AdhkarsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'أَذْكَارُ الْمُسْلِمَةِ',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      scrollBehavior: const _AppScrollBehavior(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar', '')],
      locale: const Locale('ar', ''),
      home: const SplashScreen(),
    );
  }
}

/// يسمح بالسحب السلس باللمس أو الفأرة أو لوحة اللمس لتقليب صفحات المصحف.
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
      };
}
