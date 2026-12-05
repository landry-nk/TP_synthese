import 'package:flutter/foundation.dart';

import '../models/daily_log.dart';
import '../services/database_service.dart';

class TrackingProvider extends ChangeNotifier {
  TrackingProvider(this._database) {
    loadFuture = load();
  }

  final DatabaseService _database;
  DailyLog? _log;
  bool isLoading = true;
  String? error;
  late Future<void> loadFuture;

  DailyLog get log => _log ?? DailyLog(date: DateTime.now());

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      _log = await _database.getDailyLog(DateTime.now());
    } catch (exception) {
      error = 'Impossible de charger le suivi du jour.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() {
    loadFuture = load();
    notifyListeners();
    return loadFuture;
  }

  Future<void> addWater(int millilitres) async {
    if (millilitres <= 0) throw ArgumentError.value(millilitres, 'millilitres');
    final next = log.copyWith(waterMl: log.waterMl + millilitres);
    await _database.saveDailyLog(next);
    _log = next;
    notifyListeners();
  }

  Future<void> setSleepHours(double hours) async {
    if (!hours.isFinite || hours < 0 || hours > 24) {
      throw ArgumentError.value(hours, 'hours');
    }
    final next = log.copyWith(sleepHours: hours);
    await _database.saveDailyLog(next);
    _log = next;
    notifyListeners();
  }
}
