import 'package:flutter/material.dart';

class Dimension {
  final int? id;
  final String name;
  final String icon;
  final int color;
  final int sortOrder;

  const Dimension({
    this.id,
    required this.name,
    this.icon = 'star',
    this.color = 0xFF1976D2,
    this.sortOrder = 0,
  });

  Color get colorValue => Color(color);

  IconData get iconData => switch (icon) {
        'science' => Icons.science,
        'menu_book' => Icons.menu_book,
        'directions_run' => Icons.directions_run,
        'record_voice_over' => Icons.record_voice_over,
        _ => Icons.star,
      };

  Map<String, dynamic> toMap() => {
        'name': name,
        'icon': icon,
        'color': color,
        'sort_order': sortOrder,
      };

  factory Dimension.fromMap(Map<String, dynamic> map) => Dimension(
        id: map['id'] as int?,
        name: map['name'] as String,
        icon: map['icon'] as String? ?? 'star',
        color: map['color'] as int? ?? 0xFF1976D2,
        sortOrder: map['sort_order'] as int? ?? 0,
      );

  Dimension copyWith({
    int? id,
    String? name,
    String? icon,
    int? color,
    int? sortOrder,
  }) =>
      Dimension(
        id: id ?? this.id,
        name: name ?? this.name,
        icon: icon ?? this.icon,
        color: color ?? this.color,
        sortOrder: sortOrder ?? this.sortOrder,
      );
}
