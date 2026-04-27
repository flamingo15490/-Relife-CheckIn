import 'package:flutter/material.dart';
import '../models/dimension.dart';

class DimensionCard extends StatelessWidget {
  final Dimension dimension;
  final bool isCheckedInToday;
  final double progress;

  const DimensionCard({
    super.key,
    required this.dimension,
    this.isCheckedInToday = false,
    this.progress = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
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
                if (isCheckedInToday)
                  Icon(Icons.check_circle,
                      color: dimension.colorValue, size: 18),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 6,
                color: dimension.colorValue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
