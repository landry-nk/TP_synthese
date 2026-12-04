import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_snapshot.dart';
import 'weather_service.dart';

class OpenMeteoWeatherService implements WeatherService {
  OpenMeteoWeatherService(this._client);

  final http.Client _client;

  @override
  Future<WeatherSnapshot> fetchCurrent(String city) async {
    final locationUri = Uri.https(
      'geocoding-api.open-meteo.com',
      '/v1/search',
      {'name': city, 'count': '1', 'language': 'fr', 'format': 'json'},
    );
    final locationResponse = await _client.get(locationUri);
    if (locationResponse.statusCode != 200) {
      throw Exception('Le service de localisation est indisponible.');
    }

    final locationData =
        jsonDecode(locationResponse.body) as Map<String, dynamic>;
    final results = locationData['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) {
      throw StateError('Ville introuvable : $city');
    }
    final location = results.first as Map<String, dynamic>;
    final forecastUri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': '${location['latitude']}',
        'longitude': '${location['longitude']}',
        'current': 'temperature_2m,weather_code,wind_speed_10m',
        'timezone': 'auto',
      },
    );
    final forecastResponse = await _client.get(forecastUri);
    if (forecastResponse.statusCode != 200) {
      throw Exception('La météo est momentanément indisponible.');
    }
    final forecast = jsonDecode(forecastResponse.body) as Map<String, dynamic>;
    return WeatherSnapshot.fromMap({
      'city': location['name'] as String,
      'current': forecast['current'] as Map<String, dynamic>,
    });
  }
}
