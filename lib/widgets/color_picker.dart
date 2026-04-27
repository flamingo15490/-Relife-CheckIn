import 'package:flutter/material.dart';

class ColorPicker extends StatelessWidget {
  final int selectedColor;
  final ValueChanged<int> onSelected;

  const ColorPicker({
    super.key,
    required this.selectedColor,
    required this.onSelected,
  });

  static const _colors = [
    0xFF1976D2,
    0xFF388E3C,
    0xFFF57C00,
    0xFF7B1FA2,
    0xFFD32F2F,
    0xFF00838F,
    0xFF6D4C41,
    0xFFC2185B,
    0xFF455A64,
    0xFF0097A7,
    0xFF5C6BC0,
    0xFFF9A825,
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _colors.map((color) {
        final isSelected = selectedColor == color;
        return GestureDetector(
          onTap: () => onSelected(color),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Color(color),
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: Colors.white, width: 3)
                  : null,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                          color: Color(color).withValues(alpha: 0.5),
                          blurRadius: 8,
                          spreadRadius: 1)
                    ]
                  : null,
            ),
            child: isSelected
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : null,
          ),
        );
      }).toList(),
    );
  }
}
