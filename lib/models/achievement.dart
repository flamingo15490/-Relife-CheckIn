class Achievement {
  final int? id;
  final String key;
  final String name;
  final String description;
  final String icon;
  final int conditionXp;
  final int conditionStreak;
  final int conditionAllDims;
  final int conditionLevel;
  final int conditionFirstRedemption;
  final int conditionCheckins;

  const Achievement({
    this.id,
    required this.key,
    required this.name,
    required this.description,
    this.icon = 'emoji_events',
    this.conditionXp = 0,
    this.conditionStreak = 0,
    this.conditionAllDims = 0,
    this.conditionLevel = 0,
    this.conditionFirstRedemption = 0,
    this.conditionCheckins = 0,
  });

  Map<String, dynamic> toMap() => {
        'key': key,
        'name': name,
        'description': description,
        'icon': icon,
        'condition_xp': conditionXp,
        'condition_streak': conditionStreak,
        'condition_all_dims': conditionAllDims,
        'condition_level': conditionLevel,
        'condition_first_redemption': conditionFirstRedemption,
        'condition_checkins': conditionCheckins,
      };

  factory Achievement.fromMap(Map<String, dynamic> map) => Achievement(
        id: map['id'] as int?,
        key: map['key'] as String,
        name: map['name'] as String,
        description: map['description'] as String,
        icon: map['icon'] as String? ?? 'emoji_events',
        conditionXp: map['condition_xp'] as int? ?? 0,
        conditionStreak: map['condition_streak'] as int? ?? 0,
        conditionAllDims: map['condition_all_dims'] as int? ?? 0,
        conditionLevel: map['condition_level'] as int? ?? 0,
        conditionFirstRedemption:
            map['condition_first_redemption'] as int? ?? 0,
        conditionCheckins: map['condition_checkins'] as int? ?? 0,
      );
}

class UserAchievement {
  final int? id;
  final int achievementId;
  final String earnedAt;

  const UserAchievement({
    this.id,
    required this.achievementId,
    required this.earnedAt,
  });

  Map<String, dynamic> toMap() => {
        'achievement_id': achievementId,
        'earned_at': earnedAt,
      };

  factory UserAchievement.fromMap(Map<String, dynamic> map) =>
      UserAchievement(
        id: map['id'] as int?,
        achievementId: map['achievement_id'] as int,
        earnedAt: map['earned_at'] as String,
      );
}
