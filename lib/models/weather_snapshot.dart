class WeatherSnapshot {
  const WeatherSnapshot({
    required this.city,
    required this.temperatureC,
    required this.weatherCode,
    required this.windSpeedKmh,
  });

  final String city;
  final double temperatureC;
  final int weatherCode;
  final double windSpeedKmh;

  String get description {
    if (weatherCode == 0) return 'Ciel dégagé';
    if (weatherCode <= 3) return 'Partiellement nuageux';
    if (weatherCode <= 48) return 'Brouillard';
    if (weatherCode <= 67 || (weatherCode >= 80 && weatherCode <= 82)) {
      return 'Pluie';
    }
    if (weatherCode >= 71 && weatherCode <= 77) return 'Neige';
    if (weatherCode >= 95) return 'Orage';
    return 'Conditions variables';
  }

  factory WeatherSnapshot.fromMap(Map<String, Object?> map) {
    final current = map['current']! as Map<String, dynamic>;
    final city = map['city']! as String;
    return WeatherSnapshot(
      city: city,
      temperatureC: (current['temperature_2m']! as num).toDouble(),
      weatherCode: current['weather_code']! as int,
      windSpeedKmh: (current['wind_speed_10m']! as num).toDouble(),
    );
  }
}
