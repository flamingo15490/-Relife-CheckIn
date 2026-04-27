import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final Color dimensionColor;
  final String dimensionName;
  final bool isChecked;
  final VoidCallback onCheckin;

  const TaskTile({
    super.key,
    required this.task,
    required this.dimensionColor,
    required this.dimensionName,
    required this.isChecked,
    required this.onCheckin,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: isChecked,
          onChanged: isChecked ? null : (_) => onCheckin(),
          activeColor: dimensionColor,
        ),
        title: Text(
          task.name,
          style: TextStyle(
            decoration: isChecked ? TextDecoration.lineThrough : null,
            color: isChecked ? Colors.grey : null,
          ),
        ),
        subtitle: Row(
          children: [
            _Tag(label: '+${task.xpReward} XP', color: Colors.blue),
            const SizedBox(width: 8),
            _Tag(label: '+${task.pointsReward} 积分', color: Colors.orange),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: dimensionColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(dimensionName,
              style: TextStyle(color: dimensionColor, fontSize: 12)),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;

  const _Tag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 11)),
    );
  }
}
