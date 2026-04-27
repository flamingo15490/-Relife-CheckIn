class CheckIn {
  final int? id;
  final int taskId;
  final int dimensionId;
  final String checkinDate;
  final int xpEarned;
  final int pointsEarned;
  final int streakBonusXp;
  final String? createdAt;

  const CheckIn({
    this.id,
    required this.taskId,
    this.dimensionId = 0,
    required this.checkinDate,
    required this.xpEarned,
    required this.pointsEarned,
    this.streakBonusXp = 0,
    this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'task_id': taskId,
        'dimension_id': dimensionId,
        'checkin_date': checkinDate,
        'xp_earned': xpEarned,
        'points_earned': pointsEarned,
        'streak_bonus_xp': streakBonusXp,
        'created_at': createdAt,
      };

  factory CheckIn.fromMap(Map<String, dynamic> map) => CheckIn(
        id: map['id'] as int?,
        taskId: map['task_id'] as int,
        dimensionId: map['dimension_id'] as int? ?? 0,
        checkinDate: map['checkin_date'] as String,
        xpEarned: map['xp_earned'] as int,
        pointsEarned: map['points_earned'] as int,
        streakBonusXp: map['streak_bonus_xp'] as int? ?? 0,
        createdAt: map['created_at'] as String?,
      );
}
