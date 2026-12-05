import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'services/database_service.dart';
import 'services/auth_service.dart';
import 'services/local_auth_service.dart';
import 'services/open_meteo_weather_service.dart';
import 'services/preferences_service.dart';
import 'services/sqlite_database_service.dart';
import 'services/weather_service.dart';

final getIt = GetIt.instance;

Future<void> setupLocator() async {
  if (getIt.isRegistered<DatabaseService>()) return;
  final preferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<PreferencesService>(
    () => PreferencesService(preferences),
  );
  getIt.registerLazySingleton<DatabaseService>(
    () => SqliteDatabaseService(getIt<PreferencesService>()),
  );
  getIt.registerLazySingleton<AuthService>(
    () => LocalAuthService(getIt<DatabaseService>(), getIt<PreferencesService>()),
  );
  getIt.registerLazySingleton<http.Client>(http.Client.new);
  getIt.registerLazySingleton<WeatherService>(
    () => OpenMeteoWeatherService(getIt<http.Client>()),
  );
}

Future<void> resetLocator() => getIt.reset();
