import 'package:shared_preferences/shared_preferences.dart';
import '../models/participation_record.dart';

class StorageService {
  static const String historyKey = 'participation_history';
  static const String totalPointsKey = 'total_points';

  static Future<void> saveParticipation(ParticipationRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(historyKey) ?? [];

    history.add(record.toJson());

    await prefs.setStringList(historyKey, history);

    final currentPoints = prefs.getInt(totalPointsKey) ?? 0;
    await prefs.setInt(totalPointsKey, currentPoints + record.points);
  }

  static Future<List<ParticipationRecord>> getParticipationHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(historyKey) ?? [];

    return history
        .map((item) => ParticipationRecord.fromJson(item))
        .toList()
        .reversed
        .toList();
  }

  static Future<int> getTotalPoints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(totalPointsKey) ?? 0;
  }
}