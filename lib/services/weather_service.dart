import '../models/weather_snapshot.dart';

abstract class WeatherService {
  Future<WeatherSnapshot> fetchCurrent(String city);
}
