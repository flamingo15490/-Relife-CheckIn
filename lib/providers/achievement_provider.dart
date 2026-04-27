import 'package:flutter/material.dart';
import '../core/database/database_helper.dart';
import '../models/achievement.dart';

class AchievementProvider extends ChangeNotifier {
  List<Achievement> _achievements = [];
  final Set<int> _earnedIds = {};
  bool _isLoading = false;

  List<Achievement> get achievements => _achievements;
  Set<int> get earnedIds => _earnedIds;
  bool get isLoading => _isLoading;

  bool isEarned(int achievementId) => _earnedIds.contains(achievementId);

  Future<void> loadAchievements() async {
    _isLoading = true;
    notifyListeners();
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query('achievements');
    _achievements = maps.map((m) => Achievement.fromMap(m)).toList();
    final earnedMaps = await db.query('user_achievements');
    _earnedIds.clear();
    for (final m in earnedMaps) {
      _earnedIds.add(m['achievement_id'] as int);
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<Achievement?> checkAndAward({
    required int totalCheckins,
    required int currentStreak,
    required int totalXp,
    required int currentLevel,
    required bool allDimsCheckedToday,
    required bool hasRedemption,
  }) async {
    final db = await DatabaseHelper.instance.database;
    for (final a in _achievements) {
      if (_earnedIds.contains(a.id)) continue;
      bool earned = false;
      if (a.conditionCheckins > 0 && totalCheckins >= a.conditionCheckins) {
        earned = true;
      }
      if (a.conditionStreak > 0 && currentStreak >= a.conditionStreak) {
        earned = true;
      }
      if (a.conditionXp > 0 && totalXp >= a.conditionXp) {
        earned = true;
      }
      if (a.conditionLevel > 0 && currentLevel >= a.conditionLevel) {
        earned = true;
      }
      if (a.conditionAllDims > 0 && allDimsCheckedToday) {
        earned = true;
      }
      if (a.conditionFirstRedemption > 0 && hasRedemption) {
        earned = true;
      }
      if (earned) {
        await db.insert('user_achievements', {
          'achievement_id': a.id,
          'earned_at': DateTime.now().toIso8601String(),
        });
        _earnedIds.add(a.id!);
        notifyListeners();
        return a;
      }
    }
    return null;
  }
}
