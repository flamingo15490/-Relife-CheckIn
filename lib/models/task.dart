class Task {
  final int? id;
  final int dimensionId;
  final String name;
  final String? description;
  final int xpReward;
  final int pointsReward;
  final bool isActive;

  const Task({
    this.id,
    required this.dimensionId,
    required this.name,
    this.description,
    this.xpReward = 10,
    this.pointsReward = 10,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() => {
        'dimension_id': dimensionId,
        'name': name,
        'description': description,
        'xp_reward': xpReward,
        'points_reward': pointsReward,
        'is_active': isActive ? 1 : 0,
      };

  factory Task.fromMap(Map<String, dynamic> map) => Task(
        id: map['id'] as int?,
        dimensionId: map['dimension_id'] as int,
        name: map['name'] as String,
        description: map['description'] as String?,
        xpReward: map['xp_reward'] as int? ?? 10,
        pointsReward: map['points_reward'] as int? ?? 10,
        isActive: (map['is_active'] as int? ?? 1) == 1,
      );
}
