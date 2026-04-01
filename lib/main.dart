import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:katalog_app/core/theme/app_theme.dart';
// import 'core/theme/app_colors.dart';
import 'shared/splash_page.dart';

/// ─────────────────────────────────────────────
/// KATALOG APP — Entry Point
/// Phase 1: Theme + Splash + Scaffold shell
/// ─────────────────────────────────────────────
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const KatalogApp());
}

class KatalogApp extends StatelessWidget {
  const KatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Katalog',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashPage(),
    );
  }
}