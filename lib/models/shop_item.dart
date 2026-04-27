class ShopItem {
  final int? id;
  final String name;
  final String? description;
  final int pointCost;
  final int requiredLevel;
  final bool isActive;

  const ShopItem({
    this.id,
    required this.name,
    this.description,
    required this.pointCost,
    this.requiredLevel = 1,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'point_cost': pointCost,
        'required_level': requiredLevel,
        'is_active': isActive ? 1 : 0,
      };

  factory ShopItem.fromMap(Map<String, dynamic> map) => ShopItem(
        id: map['id'] as int?,
        name: map['name'] as String,
        description: map['description'] as String?,
        pointCost: map['point_cost'] as int,
        requiredLevel: map['required_level'] as int? ?? 1,
        isActive: (map['is_active'] as int? ?? 1) == 1,
      );

  ShopItem copyWith({
    int? id,
    String? name,
    String? description,
    int? pointCost,
    int? requiredLevel,
    bool? isActive,
  }) =>
      ShopItem(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        pointCost: pointCost ?? this.pointCost,
        requiredLevel: requiredLevel ?? this.requiredLevel,
        isActive: isActive ?? this.isActive,
      );
}
