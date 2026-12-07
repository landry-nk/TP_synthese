import 'package:hoopslife_synthese/models/auth_user.dart';
import 'package:hoopslife_synthese/models/daily_log.dart';
import 'package:hoopslife_synthese/models/player_goal.dart';
import 'package:hoopslife_synthese/models/sport_event.dart';
import 'package:hoopslife_synthese/models/weather_snapshot.dart';
import 'package:hoopslife_synthese/services/auth_service.dart';
import 'package:hoopslife_synthese/services/database_service.dart';
import 'package:hoopslife_synthese/services/weather_service.dart';

class FakeDatabaseService implements DatabaseService {
  final List<AccountRecord> accounts = [];
  List<SportEvent> events = [];
  List<PlayerGoal> goals = [];
  DailyLog? dailyLog;
  bool shouldFail = false;
  int _nextEventId = 1;
  int _nextGoalId = 1;
  int _nextAccountId = 1;

  void _checkFailure() {
    if (shouldFail) throw StateError('Database unavailable');
  }

  @override
  Future<AccountRecord?> findAccountByEmail(String email) async {
    _checkFailure();
    for (final account in accounts) {
      if (account.user.email.toLowerCase() == email.trim().toLowerCase()) {
        return account;
      }
    }
    return null;
  }

  @override
  Future<int> createAccount(AccountRecord account) async {
    _checkFailure();
    final id = _nextAccountId++;
    accounts.add(
      AccountRecord(
        user: AuthUser(
          id: id,
          displayName: account.user.displayName,
          email: account.user.email,
        ),
        passwordHash: account.passwordHash,
        salt: account.salt,
      ),
    );
    return id;
  }

  @override
  Future<List<SportEvent>> getEvents() async {
    _checkFailure();
    return List.of(events);
  }

  @override
  Future<int> saveEvent(SportEvent event) async {
    _checkFailure();
    final id = event.id == 0 ? _nextEventId++ : event.id;
    events.removeWhere((item) => item.id == id);
    events.add(event.copyWith(id: id));
    return id;
  }

  @override
  Future<void> deleteEvent(int id) async {
    _checkFailure();
    events.removeWhere((item) => item.id == id);
  }

  @override
  Future<DailyLog?> getDailyLog(DateTime date) async {
    _checkFailure();
    return dailyLog;
  }

  @override
  Future<void> saveDailyLog(DailyLog log) async {
    _checkFailure();
    dailyLog = log;
  }

  @override
  Future<List<PlayerGoal>> getGoals() async {
    _checkFailure();
    return List.of(goals);
  }

  @override
  Future<int> saveGoal(PlayerGoal goal) async {
    _checkFailure();
    final id = goal.id == 0 ? _nextGoalId++ : goal.id;
    goals.removeWhere((item) => item.id == id);
    goals.add(goal.copyWith(id: id));
    return id;
  }

  @override
  Future<void> deleteGoal(int id) async {
    _checkFailure();
    goals.removeWhere((item) => item.id == id);
  }
}

class FakeWeatherService implements WeatherService {
  FakeWeatherService({
    this.snapshot = const WeatherSnapshot(
      city: 'Montréal',
      temperatureC: 20,
      weatherCode: 0,
      windSpeedKmh: 8,
    ),
    this.shouldFail = false,
  });

  final WeatherSnapshot snapshot;
  final bool shouldFail;

  @override
  Future<WeatherSnapshot> fetchCurrent(String city) async {
    if (shouldFail) throw StateError('Weather unavailable');
    return snapshot;
  }
}

class FakeAuthService implements AuthService {
  FakeAuthService({this.user});

  AuthUser? user;

  @override
  AuthUser? get currentUser => user;

  @override
  Future<AuthUser> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    user = AuthUser(id: 1, displayName: displayName, email: email);
    return user!;
  }

  @override
  Future<AuthUser> login({required String email, required String password}) async {
    user = AuthUser(id: 1, displayName: 'Alex', email: email);
    return user!;
  }

  @override
  Future<void> logout() async {
    user = null;
  }
}
