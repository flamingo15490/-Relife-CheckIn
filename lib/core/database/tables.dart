class CreateTableSql {
  static const dimensions = '''
    CREATE TABLE dimensions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      icon TEXT NOT NULL DEFAULT 'star',
      color INTEGER NOT NULL DEFAULT 4279864898,
      sort_order INTEGER NOT NULL DEFAULT 0
    )
  ''';

  static const tasks = '''
    CREATE TABLE tasks (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      dimension_id INTEGER NOT NULL,
      name TEXT NOT NULL,
      description TEXT,
      xp_reward INTEGER NOT NULL DEFAULT 10,
      points_reward INTEGER NOT NULL DEFAULT 10,
      is_active INTEGER NOT NULL DEFAULT 1,
      FOREIGN KEY (dimension_id) REFERENCES dimensions(id)
    )
  ''';

  static const checkins = '''
    CREATE TABLE checkins (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      task_id INTEGER NOT NULL,
      dimension_id INTEGER NOT NULL DEFAULT 0,
      checkin_date TEXT NOT NULL,
      xp_earned INTEGER NOT NULL,
      points_earned INTEGER NOT NULL,
      streak_bonus_xp INTEGER NOT NULL DEFAULT 0,
      created_at TEXT,
      FOREIGN KEY (task_id) REFERENCES tasks(id)
    )
  ''';

  static const userStats = '''
    CREATE TABLE user_stats (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      total_xp INTEGER NOT NULL DEFAULT 0,
      current_level INTEGER NOT NULL DEFAULT 1,
      total_points INTEGER NOT NULL DEFAULT 0,
      points_balance INTEGER NOT NULL DEFAULT 0
    )
  ''';

  static const shopItems = '''
    CREATE TABLE shop_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      description TEXT,
      point_cost INTEGER NOT NULL,
      required_level INTEGER NOT NULL DEFAULT 1,
      is_active INTEGER NOT NULL DEFAULT 1
    )
  ''';

  static const settings = '''
    CREATE TABLE settings (
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )
  ''';

  static const achievements = '''
    CREATE TABLE achievements (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      key TEXT NOT NULL UNIQUE,
      name TEXT NOT NULL,
      description TEXT NOT NULL,
      icon TEXT NOT NULL DEFAULT 'emoji_events',
      condition_xp INTEGER NOT NULL DEFAULT 0,
      condition_streak INTEGER NOT NULL DEFAULT 0,
      condition_all_dims INTEGER NOT NULL DEFAULT 0,
      condition_level INTEGER NOT NULL DEFAULT 0,
      condition_first_redemption INTEGER NOT NULL DEFAULT 0,
      condition_checkins INTEGER NOT NULL DEFAULT 0
    )
  ''';

  static const userAchievements = '''
    CREATE TABLE user_achievements (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      achievement_id INTEGER NOT NULL,
      earned_at TEXT NOT NULL,
      FOREIGN KEY (achievement_id) REFERENCES achievements(id)
    )
  ''';

  static const redemptions = '''
    CREATE TABLE redemptions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      shop_item_id INTEGER NOT NULL,
      points_spent INTEGER NOT NULL,
      redeemed_at TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'completed',
      FOREIGN KEY (shop_item_id) REFERENCES shop_items(id)
    )
  ''';
}
