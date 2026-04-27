import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/database/database_helper.dart';
import '../core/engine/xp_engine.dart';
import '../models/checkin.dart';

class CheckinProvider extends ChangeNotifier {
  List<CheckIn> _checkins = [];
  Set<String> _todayCheckedTaskIds = {};
  bool _isLoading = false;

  List<CheckIn> get checkins => _checkins;
  Set<String> get todayCheckedTaskIds => _todayCheckedTaskIds;
  bool get isLoading => _isLoading;

  String get _today => DateFormat('yyyy-MM-dd').format(DateTime.now());

  Future<void> loadCheckins() async {
    _isLoading = true;
    notifyListeners();
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query('checkins', orderBy: 'checkin_date DESC');
    _checkins = maps.map((m) => CheckIn.fromMap(m)).toList();
    _computeTodayChecked();
    _isLoading = false;
    notifyListeners();
  }

  void _computeTodayChecked() {
    _todayCheckedTaskIds = _checkins
        .where((c) => c.checkinDate == _today)
        .map((c) => c.taskId.toString())
        .toSet();
  }

  bool isTaskCheckedToday(int taskId) =>
      _todayCheckedTaskIds.contains(taskId.toString());

  Future<int> streakForDimension(int dimensionId) async {
    final db = await DatabaseHelper.instance.database;
    final maps = await db.rawQuery('''
      SELECT DISTINCT c.checkin_date FROM checkins c
      JOIN tasks t ON c.task_id = t.id
      WHERE t.dimension_id = ?
      ORDER BY c.checkin_date DESC
    ''', [dimensionId]);
    final dates = maps.map((m) => m['checkin_date'] as String).toList();
    final dateFormat = DateFormat('yyyy-MM-dd');
    if (dates.isEmpty) return 1;
    final yesterday = dateFormat.format(
        DateTime.now().subtract(const Duration(days: 1)));
    if (dates.first != yesterday) return 1;
    int streak = 1;
    for (int i = 1; i < dates.length; i++) {
      final expected = dateFormat.format(
          DateTime.now().subtract(Duration(days: i + 1)));
      if (dates[i] == expected) {
        streak++;
      } else {
        break;
      }
    }
    return streak + 1;
  }

  Future<void> checkin(int taskId, int baseXp, int basePoints,
      int dimensionId) async {
    final streak = await streakForDimension(dimensionId);
    final effectiveXp = XpEngine.rewardWithBonus(baseXp, streak);
    final effectivePoints = XpEngine.rewardWithBonus(basePoints, streak);
    final bonusXp = effectiveXp - baseXp;

    final checkin = CheckIn(
      taskId: taskId,
      checkinDate: _today,
      xpEarned: effectiveXp,
      pointsEarned: effectivePoints,
      streakBonusXp: bonusXp,
    );

    final db = await DatabaseHelper.instance.database;
    final id = await db.insert('checkins', checkin.toMap());
    _checkins.insert(
        0,
        CheckIn(
          id: id,
          taskId: taskId,
          checkinDate: _today,
          xpEarned: effectiveXp,
          pointsEarned: effectivePoints,
          streakBonusXp: bonusXp,
        ));
    _todayCheckedTaskIds.add(taskId.toString());
    notifyListeners();
  }
}
