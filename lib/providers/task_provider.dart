import 'package:flutter/material.dart';
import '../core/database/database_helper.dart';
import '../models/task.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  bool _isLoading = false;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;

  List<Task> tasksByDimension(int dimensionId) =>
      _tasks.where((t) => t.dimensionId == dimensionId && t.isActive).toList();

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query('tasks');
    _tasks = maps.map((m) => Task.fromMap(m)).toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    final db = await DatabaseHelper.instance.database;
    final id = await db.insert('tasks', task.toMap());
    _tasks.add(Task(
        id: id,
        dimensionId: task.dimensionId,
        name: task.name,
        description: task.description,
        xpReward: task.xpReward,
        pointsReward: task.pointsReward,
        isActive: task.isActive));
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    final db = await DatabaseHelper.instance.database;
    await db.update('tasks', task.toMap(),
        where: 'id = ?', whereArgs: [task.id]);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index >= 0) {
      _tasks[index] = task;
      notifyListeners();
    }
  }

  Future<void> deleteTask(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
