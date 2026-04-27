import 'package:flutter/material.dart';

class CheckinHeatmap extends StatelessWidget {
  final Map<int, int> weekdayCounts;

  const CheckinHeatmap({super.key, required this.weekdayCounts});

  static const _labels = ['一', '二', '三', '四', '五', '六', '日'];

  Color _cellColor(int count, ColorScheme colors) {
    if (count == 0) return colors.surfaceContainerHighest;
    if (count <= 2) return colors.primaryContainer;
    if (count <= 4) return colors.primary.withValues(alpha: 0.6);
    return colors.primary;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxCount = weekdayCounts.values.fold(0, (a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('本周打卡热力图', style: theme.textTheme.titleSmall),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(7, (i) {
            final count = weekdayCounts[i + 1] ?? 0;
            final today = DateTime.now().weekday;
            return Column(
              children: [
                Text(
                  _labels[i],
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: i + 1 == today
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline,
                    fontWeight:
                        i + 1 == today ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _cellColor(count, theme.colorScheme),
                    borderRadius: BorderRadius.circular(8),
                    border: i + 1 == today
                        ? Border.all(
                            color: theme.colorScheme.primary, width: 2)
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    count.toString(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: count > 2
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
        if (maxCount == 0)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              '本周还没有打卡记录',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
          ),
      ],
    );
  }
}
