import 'package:flutter/material.dart';
import '../models/dimension.dart';

class DimensionCard extends StatelessWidget {
  final Dimension dimension;
  final bool isCheckedInToday;
  final int level;
  final double progress;
  final int currentXp;
  final int xpToNext;

  const DimensionCard({
    super.key,
    required this.dimension,
    this.isCheckedInToday = false,
    this.level = 1,
    this.progress = 0.0,
    this.currentXp = 0,
    this.xpToNext = 100,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(dimension.iconData,
                    color: dimension.colorValue, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(dimension.name,
                      style: theme.textTheme.titleSmall,
                      overflow: TextOverflow.ellipsis),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: dimension.colorValue.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Lv.$level',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: dimension.colorValue,
                    ),
                  ),
                ),
                if (isCheckedInToday) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.check_circle,
                      color: dimension.colorValue, size: 18),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 6,
                      color: dimension.colorValue,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$currentXp / $xpToNext XP',
                  style: theme.textTheme.labelSmall
                      ?.copyWith(color: dimension.colorValue),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
