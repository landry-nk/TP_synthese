import 'package:flutter_test/flutter_test.dart';
import 'package:hoopslife_synthese/models/player_goal.dart';
import 'package:hoopslife_synthese/models/sport_event.dart';
import 'package:hoopslife_synthese/providers/auth_provider.dart';
import 'package:hoopslife_synthese/providers/events_provider.dart';
import 'package:hoopslife_synthese/providers/goals_provider.dart';
import 'package:hoopslife_synthese/providers/settings_provider.dart';
import 'package:hoopslife_synthese/providers/tracking_provider.dart';
import 'package:hoopslife_synthese/providers/weather_provider.dart';
import 'package:hoopslife_synthese/services/preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../mocks/fake_services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeDatabaseService database;
  late PreferencesService preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    database = FakeDatabaseService();
    preferences = PreferencesService(await SharedPreferences.getInstance());
  });

  test('EventsProvider loads, filters, saves, deletes, and restores events', () async {
    final provider = EventsProvider(database, preferences);
    var notifications = 0;
    provider.addListener(() => notifications++);
    await provider.loadFuture;
    expect(provider.isLoading, isFalse);
    expect(provider.events, isEmpty);

    final event = SportEvent(
      id: 0,
      title: 'Match contre les Lions',
      type: EventType.match,
      startsAt: DateTime(2026, 12, 9),
      location: 'Centre sportif',
    );
    final saved = await provider.saveEvent(event);
    expect(saved.id, 1);
    await provider.setSearchQuery('lions');
    expect(provider.filteredEvents, hasLength(1));
    await provider.setSearchQuery('introuvable');
    expect(provider.filteredEvents, isEmpty);
    await provider.setSearchQuery('');
    await provider.deleteEvent(saved);
    expect(provider.events, isEmpty);
    await provider.restoreEvent(saved);
    expect(provider.events, hasLength(1));
    expect(notifications, greaterThan(0));
    provider.dispose();
  });

  test('EventsProvider exposes recoverable load errors', () async {
    database.shouldFail = true;
    final provider = EventsProvider(database, preferences);
    await provider.loadFuture;
    expect(provider.error, isNotNull);
    database.shouldFail = false;
    await provider.retry();
    expect(provider.error, isNull);
    provider.dispose();
  });

  test('TrackingProvider persists hydration and sleep with input guards', () async {
    final provider = TrackingProvider(database);
    await provider.loadFuture;
    expect(provider.log.waterMl, 0);
    await provider.addWater(250);
    await provider.setSleepHours(7.5);
    expect(provider.log.waterMl, 250);
    expect(provider.log.sleepHours, 7.5);
    await expectLater(provider.addWater(0), throwsArgumentError);
    await expectLater(provider.setSleepHours(25), throwsArgumentError);
    await expectLater(provider.setSleepHours(double.nan), throwsArgumentError);
    provider.dispose();
  });

  test('TrackingProvider recovers from database errors', () async {
    database.shouldFail = true;
    final provider = TrackingProvider(database);
    await provider.loadFuture;
    expect(provider.error, isNotNull);
    database.shouldFail = false;
    await provider.retry();
    expect(provider.error, isNull);
    provider.dispose();
  });

  test('GoalsProvider saves, updates, deletes, and retries', () async {
    final provider = GoalsProvider(database);
    await provider.loadFuture;
    final goal = PlayerGoal(
      id: 0,
      title: 'Lancers francs',
      currentValue: 20,
      targetValue: 70,
      unit: '%',
      dueDate: DateTime(2027, 1, 31),
    );
    final saved = await provider.saveGoal(goal);
    expect(saved.id, 1);
    expect(provider.goals.single.title, 'Lancers francs');
    await provider.saveGoal(saved.copyWith(currentValue: 35));
    expect(provider.goals.single.currentValue, 35);
    await provider.deleteGoal(saved);
    expect(provider.goals, isEmpty);
    provider.dispose();

    database.shouldFail = true;
    final failedProvider = GoalsProvider(database);
    await failedProvider.loadFuture;
    expect(failedProvider.error, isNotNull);
    database.shouldFail = false;
    await failedProvider.retry();
    expect(failedProvider.error, isNull);
    failedProvider.dispose();
  });

  test('SettingsProvider validates and persists settings', () async {
    final provider = SettingsProvider(preferences);
    var notifications = 0;
    provider.addListener(() => notifications++);
    await provider.toggleTheme(true);
    await provider.updateCity('  Québec  ');
    await provider.updateWaterTarget(2500);
    expect(provider.isDarkMode, isTrue);
    expect(provider.city, 'Québec');
    expect(provider.dailyWaterTarget, 2500);
    await expectLater(provider.updateCity('  '), throwsArgumentError);
    await expectLater(provider.updateWaterTarget(100), throwsArgumentError);
    expect(notifications, greaterThanOrEqualTo(3));
    provider.dispose();
  });

  test('AuthProvider signs in, reports state, and signs out', () async {
    final auth = FakeAuthService();
    final provider = AuthProvider(auth);
    var notifications = 0;
    provider.addListener(() => notifications++);

    await provider.register(
      displayName: 'Alex',
      email: 'alex@example.com',
      password: 'basketball123',
    );
    expect(provider.isAuthenticated, isTrue);
    expect(provider.user?.displayName, 'Alex');

    await provider.logout();
    expect(provider.isAuthenticated, isFalse);
    expect(notifications, greaterThan(0));
    provider.dispose();
  });

  test('WeatherProvider caches city queries and refreshes', () async {
    final provider = WeatherProvider(FakeWeatherService());
    final first = provider.load('Montréal');
    final same = provider.load('Montréal');
    expect(identical(first, same), isTrue);
    expect((await first).city, 'Montréal');
    provider.refresh();
    expect((await provider.future!).city, 'Montréal');
    provider.dispose();
  });
}
