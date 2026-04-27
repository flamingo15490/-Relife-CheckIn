import 'package:flutter/material.dart';

class LevelProgressBar extends StatelessWidget {
  final int level;
  final double progress;
  final int currentXp;
  final int xpToNext;

  const LevelProgressBar({
    super.key,
    required this.level,
    required this.progress,
    required this.currentXp,
    required this.xpToNext,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Lv.$level', style: theme.textTheme.headlineMedium),
                Text('$currentXp / $xpToNext XP',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.primary)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 12,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
