import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:provider/provider.dart';

import 'locator.dart';
import 'pages/app_shell.dart';
import 'pages/auth_page.dart';
import 'providers/events_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/goals_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/tracking_provider.dart';
import 'providers/weather_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;
  await setupLocator();
  runApp(const HoopsLifeApp());
}

class HoopsLifeApp extends StatelessWidget {
  const HoopsLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(getIt())),
        ChangeNotifierProvider(create: (_) => SettingsProvider(getIt())),
      ],
      child: const _HoopsLifeMaterialApp(),
    );
  }
}

class _HoopsLifeMaterialApp extends StatelessWidget {
  const _HoopsLifeMaterialApp();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    const seedColor = Color(0xFFF06B3C);
    final lightScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      surface: const Color(0xFFF7F5F1),
    );
    final darkScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );
    return MaterialApp(
      title: 'HoopsLife',
      debugShowCheckedModeBanner: false,
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        scaffoldBackgroundColor: const Color(0xFFF7F5F1),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F5F1),
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: darkScheme,
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      home: auth.isAuthenticated
          ? const _AuthenticatedProviders()
          : const AuthPage(),
    );
  }
}

class _AuthenticatedProviders extends StatelessWidget {
  const _AuthenticatedProviders();

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => EventsProvider(getIt(), getIt())),
      ChangeNotifierProvider(create: (_) => TrackingProvider(getIt())),
      ChangeNotifierProvider(create: (_) => GoalsProvider(getIt())),
      ChangeNotifierProvider(create: (_) => WeatherProvider(getIt())),
    ],
    child: const AppShell(),
  );
}
