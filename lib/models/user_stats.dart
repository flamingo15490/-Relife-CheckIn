class UserStats {
  final int? id;
  final int totalXp;
  final int currentLevel;
  final int totalPoints;
  final int pointsBalance;

  const UserStats({
    this.id,
    this.totalXp = 0,
    this.currentLevel = 1,
    this.totalPoints = 0,
    this.pointsBalance = 0,
  });

  Map<String, dynamic> toMap() => {
        'total_xp': totalXp,
        'current_level': currentLevel,
        'total_points': totalPoints,
        'points_balance': pointsBalance,
      };

  factory UserStats.fromMap(Map<String, dynamic> map) => UserStats(
        id: map['id'] as int?,
        totalXp: map['total_xp'] as int? ?? 0,
        currentLevel: map['current_level'] as int? ?? 1,
        totalPoints: map['total_points'] as int? ?? 0,
        pointsBalance: map['points_balance'] as int? ?? 0,
      );
}
