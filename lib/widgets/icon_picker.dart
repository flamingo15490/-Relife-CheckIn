import 'package:flutter/material.dart';

class IconPicker extends StatelessWidget {
  final String? selectedIcon;
  final ValueChanged<String> onSelected;

  const IconPicker({
    super.key,
    required this.selectedIcon,
    required this.onSelected,
  });

  static const _icons = <String, IconData>{
    'science': Icons.science,
    'menu_book': Icons.menu_book,
    'directions_run': Icons.directions_run,
    'record_voice_over': Icons.record_voice_over,
    'star': Icons.star,
    'favorite': Icons.favorite,
    'school': Icons.school,
    'computer': Icons.computer,
    'music_note': Icons.music_note,
    'palette': Icons.palette,
    'code': Icons.code,
    'language': Icons.language,
    'psychology': Icons.psychology,
    'nature': Icons.nature,
    'self_improvement': Icons.self_improvement,
    'fitness_center': Icons.fitness_center,
    'sports_esports': Icons.sports_esports,
    'brush': Icons.brush,
    'camera_alt': Icons.camera_alt,
    'lightbulb': Icons.lightbulb,
  };

  static IconData iconFor(String key) => _icons[key] ?? Icons.star;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _icons.entries.map((entry) {
        final isSelected = selectedIcon == entry.key;
        return GestureDetector(
          onTap: () => onSelected(entry.key),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? Border.all(color: theme.colorScheme.primary, width: 2)
                  : null,
            ),
            child: Icon(
              entry.value,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        );
      }).toList(),
    );
  }
}
