import '../models/daily_log.dart';
import '../models/auth_user.dart';
import '../models/player_goal.dart';
import '../models/sport_event.dart';

abstract class DatabaseService {
  Future<AccountRecord?> findAccountByEmail(String email);
  Future<int> createAccount(AccountRecord account);
  Future<List<SportEvent>> getEvents();
  Future<int> saveEvent(SportEvent event);
  Future<void> deleteEvent(int id);
  Future<DailyLog?> getDailyLog(DateTime date);
  Future<void> saveDailyLog(DailyLog log);
  Future<List<PlayerGoal>> getGoals();
  Future<int> saveGoal(PlayerGoal goal);
  Future<void> deleteGoal(int id);
}
