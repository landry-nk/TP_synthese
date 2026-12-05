import 'package:flutter/foundation.dart';

import '../models/player_goal.dart';
import '../services/database_service.dart';

class GoalsProvider extends ChangeNotifier {
  GoalsProvider(this._database) {
    loadFuture = load();
  }

  final DatabaseService _database;
  List<PlayerGoal> _goals = [];
  bool isLoading = true;
  String? error;
  late Future<void> loadFuture;

  List<PlayerGoal> get goals => List.unmodifiable(_goals);

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      _goals = await _database.getGoals();
    } catch (exception) {
      error = 'Impossible de charger les objectifs.';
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

  Future<PlayerGoal> saveGoal(PlayerGoal goal) async {
    final id = await _database.saveGoal(goal);
    final saved = goal.copyWith(id: id);
    _goals.removeWhere((item) => item.id == saved.id);
    _goals.add(saved);
    notifyListeners();
    return saved;
  }

  Future<void> deleteGoal(PlayerGoal goal) async {
    await _database.deleteGoal(goal.id);
    _goals.removeWhere((item) => item.id == goal.id);
    notifyListeners();
  }
}
