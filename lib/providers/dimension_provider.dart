import 'package:flutter/material.dart';
import '../core/database/database_helper.dart';
import '../models/dimension.dart';

class DimensionProvider extends ChangeNotifier {
  List<Dimension> _dimensions = [];
  bool _isLoading = false;

  List<Dimension> get dimensions => _dimensions;
  bool get isLoading => _isLoading;

  Future<void> loadDimensions() async {
    _isLoading = true;
    notifyListeners();
    final db = await DatabaseHelper.instance.database;
    final maps = await db.query('dimensions', orderBy: 'sort_order');
    _dimensions = maps.map((m) => Dimension.fromMap(m)).toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addDimension(Dimension dimension) async {
    final db = await DatabaseHelper.instance.database;
    final id = await db.insert('dimensions', dimension.toMap());
    _dimensions.add(dimension.copyWith(id: id));
    notifyListeners();
  }

  Future<void> updateDimension(Dimension dimension) async {
    final db = await DatabaseHelper.instance.database;
    await db.update('dimensions', dimension.toMap(),
        where: 'id = ?', whereArgs: [dimension.id]);
    final index = _dimensions.indexWhere((d) => d.id == dimension.id);
    if (index >= 0) {
      _dimensions[index] = dimension;
      notifyListeners();
    }
  }

  Future<void> deleteDimension(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('tasks', where: 'dimension_id = ?', whereArgs: [id]);
    await db.delete('dimensions', where: 'id = ?', whereArgs: [id]);
    _dimensions.removeWhere((d) => d.id == id);
    notifyListeners();
  }
}
