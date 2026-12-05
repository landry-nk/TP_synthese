import 'package:flutter/foundation.dart';

import '../models/sport_event.dart';
import '../services/database_service.dart';
import '../services/preferences_service.dart';

class EventsProvider extends ChangeNotifier {
  EventsProvider(this._database, this._preferences) {
    searchQuery = _preferences.lastSearch;
    loadFuture = load();
  }

  final DatabaseService _database;
  final PreferencesService _preferences;

  List<SportEvent> _events = [];
  bool isLoading = true;
  String? error;
  String searchQuery = '';
  late Future<void> loadFuture;

  List<SportEvent> get events => List.unmodifiable(_events);

  List<SportEvent> get filteredEvents {
    final query = searchQuery.trim().toLowerCase();
    final filtered = _events.where((event) {
      return query.isEmpty ||
          event.title.toLowerCase().contains(query) ||
          event.location.toLowerCase().contains(query) ||
          event.type.name.toLowerCase().contains(query);
    }).toList();
    filtered.sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return filtered;
  }

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      _events = await _database.getEvents();
    } catch (exception) {
      error = 'Impossible de charger les événements. Réessaie.';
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

  Future<void> setSearchQuery(String value) async {
    searchQuery = value;
    notifyListeners();
    await _preferences.setLastSearch(value);
  }

  Future<SportEvent> saveEvent(SportEvent event) async {
    final id = await _database.saveEvent(event);
    final saved = event.copyWith(id: id);
    _events.removeWhere((item) => item.id == saved.id);
    _events.add(saved);
    _events.sort((a, b) => a.startsAt.compareTo(b.startsAt));
    notifyListeners();
    return saved;
  }

  Future<void> deleteEvent(SportEvent event) async {
    await _database.deleteEvent(event.id);
    _events.removeWhere((item) => item.id == event.id);
    notifyListeners();
  }

  Future<void> restoreEvent(SportEvent event) async {
    await _database.saveEvent(event);
    _events.add(event);
    _events.sort((a, b) => a.startsAt.compareTo(b.startsAt));
    notifyListeners();
  }
}
