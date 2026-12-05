import 'package:flutter/foundation.dart';

import '../models/weather_snapshot.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  WeatherProvider(this._service);

  final WeatherService _service;

  Future<WeatherSnapshot>? future;
  String _city = '';

  Future<WeatherSnapshot> load(String city) {
    if (future != null && city == _city) return future!;
    _city = city;
    future = _service.fetchCurrent(city);
    return future!;
  }

  void refresh() {
    if (_city.isEmpty) return;
    future = _service.fetchCurrent(_city);
    notifyListeners();
  }
}
