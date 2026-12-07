import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hoopslife_synthese/services/open_meteo_weather_service.dart';
import 'package:http/http.dart' as http;

class QueueHttpClient extends http.BaseClient {
  QueueHttpClient(this.responses);

  final List<http.Response> responses;
  final List<http.Request> requests = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request as http.Request);
    if (responses.isEmpty) throw StateError('No fake response configured');
    final response = responses.removeAt(0);
    return http.StreamedResponse(
      Stream.value(utf8.encode(response.body)),
      response.statusCode,
      headers: {
        ...response.headers,
        'content-type': 'application/json; charset=utf-8',
      },
    );
  }
}

void main() {
  test('geocodes a city and fetches its current weather', () async {
    final client = QueueHttpClient([
      http.Response(
        jsonEncode({
          'results': [
            {'name': 'Montréal', 'latitude': 45.5, 'longitude': -73.6},
          ],
        }),
        200,
      ),
      http.Response(
        jsonEncode({
          'current': {
            'temperature_2m': 18.5,
            'weather_code': 1,
            'wind_speed_10m': 6,
          },
        }),
        200,
      ),
    ]);

    final weather = await OpenMeteoWeatherService(client).fetchCurrent('Montréal');

    expect(weather.city, 'Montréal');
    expect(weather.temperatureC, 18.5);
    expect(weather.weatherCode, 1);
    expect(client.requests, hasLength(2));
    expect(client.requests.first.url.host, 'geocoding-api.open-meteo.com');
    expect(client.requests.last.url.host, 'api.open-meteo.com');
  });

  test('reports failed geocoding and missing cities', () async {
    final failedClient = QueueHttpClient([http.Response('{}', 503)]);
    await expectLater(
      OpenMeteoWeatherService(failedClient).fetchCurrent('Montréal'),
      throwsException,
    );

    final missingClient = QueueHttpClient([
      http.Response(jsonEncode({'results': []}), 200),
    ]);
    await expectLater(
      OpenMeteoWeatherService(missingClient).fetchCurrent('Ville inconnue'),
      throwsStateError,
    );
  });

  test('reports a forecast API failure', () async {
    final client = QueueHttpClient([
      http.Response(
        jsonEncode({
          'results': [
            {'name': 'Montréal', 'latitude': 45.5, 'longitude': -73.6},
          ],
        }),
        200,
      ),
      http.Response('{}', 500),
    ]);

    await expectLater(
      OpenMeteoWeatherService(client).fetchCurrent('Montréal'),
      throwsException,
    );
  });
}
