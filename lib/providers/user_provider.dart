import 'package:flutter/material.dart';
import '../core/database/database_helper.dart';
import '../core/engine/xp_engine.dart';
import '../models/user_stats.dart';

class UserProvider extends ChangeNotifier {
  UserStats _stats = const UserStats();
  bool _isLoading = false;

  UserStats get stats => _stats;
  bool get isLoading => _isLoading;

  double get levelProgress =>
      XpEngine.levelProgress(_stats.totalXp, _stats.currentLevel);
  int get xpToNextLevel => XpEngine.xpToNextLevel(_stats.currentLevel);

  Future<void> loadUserStats() async {
    _isLoading = true;
    notifyListeners();
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query('user_stats', limit: 1);
    if (maps.isNotEmpty) {
      _stats = UserStats.fromMap(maps.first);
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addXpAndPoints(int xp, int points) async {
    final newTotalXp = _stats.totalXp + xp;
    final newLevel = XpEngine.levelFromXp(newTotalXp);
    final newTotalPoints = _stats.totalPoints + points;
    final newBalance = _stats.pointsBalance + points;
    _stats = UserStats(
      id: _stats.id,
      totalXp: newTotalXp,
      currentLevel: newLevel,
      totalPoints: newTotalPoints,
      pointsBalance: newBalance,
    );
    final db = await DatabaseHelper.instance.database;
    if (_stats.id != null) {
      await db.update(
          'user_stats',
          {
            'total_xp': newTotalXp,
            'current_level': newLevel,
            'total_points': newTotalPoints,
            'points_balance': newBalance
          },
          where: 'id = ?',
          whereArgs: [_stats.id]);
    } else {
      final id = await db.insert('user_stats', {
        'total_xp': newTotalXp,
        'current_level': newLevel,
        'total_points': newTotalPoints,
        'points_balance': newBalance,
      });
      _stats = UserStats(
        id: id,
        totalXp: newTotalXp,
        currentLevel: newLevel,
        totalPoints: newTotalPoints,
        pointsBalance: newBalance,
      );
    }
    notifyListeners();
  }

  Future<void> subtractXpAndPoints(int xp, int points) async {
    final newTotalXp = _stats.totalXp - xp;
    final newLevel = XpEngine.levelFromXp(newTotalXp);
    final newTotalPoints = _stats.totalPoints - points;
    final newBalance = _stats.pointsBalance - points;
    _stats = UserStats(
      id: _stats.id,
      totalXp: newTotalXp,
      currentLevel: newLevel,
      totalPoints: newTotalPoints,
      pointsBalance: newBalance,
    );
    final db = await DatabaseHelper.instance.database;
    if (_stats.id != null) {
      await db.update(
          'user_stats',
          {
            'total_xp': newTotalXp,
            'current_level': newLevel,
            'total_points': newTotalPoints,
            'points_balance': newBalance,
          },
          where: 'id = ?',
          whereArgs: [_stats.id]);
    }
    notifyListeners();
  }

  Future<void> spendPoints(int amount) async {
    final newBalance = _stats.pointsBalance - amount;
    _stats = UserStats(
      id: _stats.id,
      totalXp: _stats.totalXp,
      currentLevel: _stats.currentLevel,
      totalPoints: _stats.totalPoints,
      pointsBalance: newBalance,
    );
    final db = await DatabaseHelper.instance.database;
    await db.update('user_stats', {'points_balance': newBalance},
        where: 'id = ?', whereArgs: [_stats.id]);
    notifyListeners();
  }
}
