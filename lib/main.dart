import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'core/theme.dart';
import 'features/onboarding/splash_screen.dart';
import 'core/prayer_service.dart';
import 'core/gratitude_service.dart';
import 'core/progress_service.dart';
import 'core/notification_service.dart';
import 'features/quran_audio/presentation/widgets/global_sticky_audio_player.dart';
import 'features/quran_sync/services/background_sync_scheduler.dart';

final GlobalKey<NavigatorState> _appNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.adhkars.app.channel.audio',
      androidNotificationChannelName: 'تلاوة القرآن الكريم',
      androidNotificationIcon: 'mipmap/launcher_icon',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    );
  } catch (e) {
    if (kDebugMode) {
      debugPrint('JustAudioBackground init skipped: $e');
    }
  }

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
      navigatorKey: _appNavigatorKey,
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
      builder: (context, child) {
        return Stack(
          children: [
            ?child,
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GlobalStickyAudioPlayer(navigatorKey: _appNavigatorKey),
            ),
          ],
        );
      },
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
