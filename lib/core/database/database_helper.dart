import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'tables.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    if (_database == null) throw Exception('Failed to initialize database');
    return _database!;
  }

  Future<Database?> _initDatabase() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'visualized_life.db');
      return await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
      );
    } catch (e) {
      debugPrint('Database init error: $e');
      return null;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute(CreateTableSql.dimensions);
    await db.execute(CreateTableSql.tasks);
    await db.execute(CreateTableSql.checkins);
    await db.execute(CreateTableSql.userStats);
    await db.execute(CreateTableSql.shopItems);
    await db.execute(CreateTableSql.redemptions);
    await _insertSeedData(db);
  }

  Future<void> _insertSeedData(Database db) async {
    await db.insert('dimensions', {
      'name': '科研', 'icon': 'science', 'color': 0xFF1976D2, 'sort_order': 0,
    });
    await db.insert('dimensions', {
      'name': '学习', 'icon': 'menu_book', 'color': 0xFF388E3C, 'sort_order': 1,
    });
    await db.insert('dimensions', {
      'name': '运动', 'icon': 'directions_run', 'color': 0xFFF57C00, 'sort_order': 2,
    });
    await db.insert('dimensions', {
      'name': '表达', 'icon': 'record_voice_over', 'color': 0xFF7B1FA2, 'sort_order': 3,
    });
    await db.insert('tasks', {
      'dimension_id': 1, 'name': '阅读文献', 'xp_reward': 15, 'points_reward': 10,
    });
    await db.insert('tasks', {
      'dimension_id': 1, 'name': '实验记录', 'xp_reward': 20, 'points_reward': 15,
    });
    await db.insert('tasks', {
      'dimension_id': 2, 'name': '课程学习', 'xp_reward': 15, 'points_reward': 10,
    });
    await db.insert('tasks', {
      'dimension_id': 2, 'name': '笔记整理', 'xp_reward': 10, 'points_reward': 10,
    });
    await db.insert('tasks', {
      'dimension_id': 3, 'name': '有氧运动', 'xp_reward': 20, 'points_reward': 15,
    });
    await db.insert('tasks', {
      'dimension_id': 3, 'name': '力量训练', 'xp_reward': 25, 'points_reward': 15,
    });
    await db.insert('tasks', {
      'dimension_id': 4, 'name': '写作输出', 'xp_reward': 20, 'points_reward': 15,
    });
    await db.insert('tasks', {
      'dimension_id': 4, 'name': '交流分享', 'xp_reward': 15, 'points_reward': 10,
    });
    await db.insert('shop_items', {
      'name': '一杯奶茶', 'description': '奖励自己一杯奶茶', 'point_cost': 100, 'required_level': 1,
    });
    await db.insert('shop_items', {
      'name': '买一本书', 'description': '任意挑选一本喜欢的书', 'point_cost': 300, 'required_level': 2,
    });
    await db.insert('shop_items', {
      'name': '电影票', 'description': '去看一场电影', 'point_cost': 400, 'required_level': 3,
    });
    await db.insert('shop_items', {
      'name': '一顿大餐', 'description': '好好吃一顿', 'point_cost': 500, 'required_level': 3,
    });
    await db.insert('shop_items', {
      'name': '周末短途游', 'description': '来一次说走就走的旅行', 'point_cost': 1500, 'required_level': 5,
    });
    await db.insert('user_stats', {
      'total_xp': 0, 'current_level': 1, 'total_points': 0, 'points_balance': 0,
    });
  }
}
