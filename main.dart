// lib/main.dart
// ✅ APP KA MAIN ENTRY POINT

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart'; // flutterfire configure se generate hoga
import 'services/firebase_config_service.dart';
import 'services/sports_service.dart';
import 'services/ad_service.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase init
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // AdMob init
  await AdService.initialize();

  // Screen orientation - portrait + landscape (player ke liye)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FirebaseConfigService()),
        ChangeNotifierProvider(create: (_) => SportsService()),
        ChangeNotifierProvider(create: (_) => AdService()),
      ],
      child: const SportsApp(),
    ),
  );
}

class SportsApp extends StatelessWidget {
  const SportsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<FirebaseConfigService>(
      builder: (context, configService, _) {
        // Firebase se color theme load karo
        final config = configService.config;
        final primaryColor = _hexToColor(config.primaryColor);
        final accentColor = _hexToColor(config.accentColor);

        return MaterialApp(
          title: config.appName,
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: primaryColor,
            primaryColor: accentColor,
            colorScheme: ColorScheme.dark(
              primary: accentColor,
              secondary: accentColor,
              surface: _hexToColor('#16213e'),
              background: primaryColor,
            ),
            appBarTheme: AppBarTheme(
              backgroundColor: primaryColor,
              elevation: 0,
              centerTitle: true,
              titleTextStyle: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            cardTheme: CardTheme(
              color: _hexToColor('#16213e'),
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }

  Color _hexToColor(String hex) {
    try {
      hex = hex.replaceAll('#', '');
      if (hex.length == 6) hex = 'FF$hex';
      return Color(int.parse(hex, radix: 16));
    } catch (_) {
      return const Color(0xFF1a1a2e);
    }
  }
}
