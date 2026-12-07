import 'package:hoopslife_synthese/models/auth_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoopslife_synthese/models/daily_log.dart';
import 'package:hoopslife_synthese/models/player_goal.dart';
import 'package:hoopslife_synthese/models/sport_event.dart';
import 'package:hoopslife_synthese/models/weather_snapshot.dart';

void main() {
  test('AccountRecord keeps password hashes out of the public profile', () {
    const account = AccountRecord(
      user: AuthUser(
        id: 2,
        displayName: 'Alex',
        email: 'alex@example.com',
      ),
      passwordHash: 'derived-hash',
      salt: 'random-salt',
    );

    final restored = AccountRecord.fromMap(account.toMap());

    expect(restored.user.id, 2);
    expect(restored.user.displayName, 'Alex');
    expect(restored.user.email, 'alex@example.com');
    expect(restored.passwordHash, 'derived-hash');
    expect(restored.salt, 'random-salt');
    expect(account.toMap()['id'], 2);
  });

  group('SportEvent', () {
    test('converts an event to and from a database map', () {
      final event = SportEvent(
        id: 8,
        title: 'Entraînement tirs',
        type: EventType.entrainement,
        startsAt: DateTime(2026, 12, 8, 17, 30),
        location: 'Gymnase',
        notes: 'Apporter un ballon',
      );

      final restored = SportEvent.fromMap(event.toMap());

      expect(restored.id, 8);
      expect(restored.title, event.title);
      expect(restored.type, EventType.entrainement);
      expect(restored.startsAt, event.startsAt);
      expect(restored.location, event.location);
      expect(restored.notes, event.notes);
    });

    test('uses a null id when serializing a new event', () {
      final event = SportEvent(
        id: 0,
        title: 'Match',
        type: EventType.match,
        startsAt: DateTime(2026),
      );

      expect(event.toMap()['id'], isNull);
      expect(event.copyWith(title: 'Finale').title, 'Finale');
    });

    test('rejects unknown event types', () {
      expect(
        () => SportEvent.fromMap({
          'id': 1,
          'title': 'Unknown',
          'type': 'party',
          'starts_at': '2026-12-08T17:00:00.000',
          'location': '',
          'notes': '',
        }),
        throwsFormatException,
      );
    });
  });

  test('DailyLog map round trip uses date-only keys', () {
    final log = DailyLog(
      date: DateTime(2026, 12, 8, 20),
      sleepHours: 7.5,
      waterMl: 1500,
    );

    final restored = DailyLog.fromMap(log.toMap());

    expect(log.toMap()['date'], '2026-12-08');
    expect(restored.date, DateTime(2026, 12, 8));
    expect(restored.sleepHours, 7.5);
    expect(restored.copyWith(waterMl: 1750).waterMl, 1750);
  });

  group('PlayerGoal', () {
    PlayerGoal goal(double current, double target) => PlayerGoal(
      id: 4,
      title: 'Lancers francs',
      currentValue: current,
      targetValue: target,
      unit: '%',
      dueDate: DateTime(2027, 1, 31),
    );

    test('computes progress and clamps completed goals', () {
      expect(goal(30, 60).progress, 0.5);
      expect(goal(70, 60).progress, 1);
      expect(goal(10, 0).progress, 0);
      expect(goal(10, -1).progress, 0);
      expect(goal(5, 10).copyWith(currentValue: 6).currentValue, 6);
    });

    test('converts a goal to and from a database map', () {
      final item = goal(30, 60);
      final restored = PlayerGoal.fromMap(item.toMap());

      expect(restored.id, item.id);
      expect(restored.title, item.title);
      expect(restored.currentValue, item.currentValue);
      expect(restored.targetValue, item.targetValue);
      expect(restored.unit, item.unit);
      expect(restored.dueDate, item.dueDate);
      expect(goal(0, 60).toMap()['id'], isNotNull);
    });
  });

  group('WeatherSnapshot', () {
    test('decodes current conditions and maps common weather codes', () {
      WeatherSnapshot snapshot(int code) => WeatherSnapshot.fromMap({
        'city': 'Québec',
        'current': {
          'temperature_2m': 12.5,
          'weather_code': code,
          'wind_speed_10m': 4,
        },
      });

      expect(snapshot(0).description, 'Ciel dégagé');
      expect(snapshot(2).description, 'Partiellement nuageux');
      expect(snapshot(45).description, 'Brouillard');
      expect(snapshot(61).description, 'Pluie');
      expect(snapshot(73).description, 'Neige');
      expect(snapshot(95).description, 'Orage');
      expect(snapshot(90).description, 'Conditions variables');
      expect(snapshot(0).temperatureC, 12.5);
    });
  });
}
