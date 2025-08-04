import 'package:beatify/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audio_service/audio_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'providers/player_provider.dart';
import 'pages/login_page.dart';
import 'pages/player_page.dart';
import 'services/audio_background_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PlayerProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

Future<void> requestNotificationPermission() async {
  if (await Permission.notification.isDenied) {
    await Permission.notification.request();
  }
}

Future<void> requestBatteryOptimization() async {
  if (!await Permission.ignoreBatteryOptimizations.isGranted) {
    await Permission.ignoreBatteryOptimizations.request();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ✅ Ejecutar permisos e inicialización de AudioService después de que la UI esté lista
    Future.microtask(() async {
      await requestNotificationPermission();
      await requestBatteryOptimization();

      try {
        final audioHandler = await AudioService.init(
          builder: () => AudioPlayerHandler(),
          config: AudioServiceConfig(
            androidNotificationChannelId: 'com.beatify.audio',
            androidNotificationChannelName: 'Beatify Playback',
            androidNotificationOngoing: true,
            androidStopForegroundOnPause: false,
          ),
        );
        navigatorKey.currentState?.context.read<PlayerProvider>().init(audioHandler);
      } catch (e) {
        debugPrint("❌ Error inicializando AudioService: $e");
      }
    });

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          title: 'Beatify',
          theme: themeProvider.themeData,
          home: LoginPage(),
          routes: {
            '/player': (context) {
              final playerProvider = context.read<PlayerProvider>();
              if (playerProvider.controller == null) {
                return const Scaffold(
                  body: Center(child: Text("No hay video en reproducción")),
                );
              }
              return PlayerPage.reuseController(
                existingController: playerProvider.controller!,
                userId: 1,
              );
            },
          },
        );
      },
    );
  }
}
