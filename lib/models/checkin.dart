class CheckIn {
  final int? id;
  final int taskId;
  final String checkinDate;
  final int xpEarned;
  final int pointsEarned;
  final int streakBonusXp;

  const CheckIn({
    this.id,
    required this.taskId,
    required this.checkinDate,
    required this.xpEarned,
    required this.pointsEarned,
    this.streakBonusXp = 0,
  });

  Map<String, dynamic> toMap() => {
        'task_id': taskId,
        'checkin_date': checkinDate,
        'xp_earned': xpEarned,
        'points_earned': pointsEarned,
        'streak_bonus_xp': streakBonusXp,
      };

  factory CheckIn.fromMap(Map<String, dynamic> map) => CheckIn(
        id: map['id'] as int?,
        taskId: map['task_id'] as int,
        checkinDate: map['checkin_date'] as String,
        xpEarned: map['xp_earned'] as int,
        pointsEarned: map['points_earned'] as int,
        streakBonusXp: map['streak_bonus_xp'] as int? ?? 0,
      );
}
