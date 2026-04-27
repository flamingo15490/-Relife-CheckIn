import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/dimension_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/checkin_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/task_tile.dart';

class CheckinScreen extends StatelessWidget {
  const CheckinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dimProvider = context.watch<DimensionProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final checkinProvider = context.watch<CheckinProvider>();
    final userProvider = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('今日打卡')),
      body: RefreshIndicator(
        onRefresh: () async {
          await checkinProvider.loadCheckins();
          await userProvider.loadUserStats();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: dimProvider.dimensions.map((dim) {
            final dimTasks =
                taskProvider.tasksByDimension(dim.id ?? 0);
            if (dimTasks.isEmpty) return const SizedBox.shrink();
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                title: Row(
                  children: [
                    Icon(dim.iconData,
                        color: dim.colorValue, size: 20),
                    const SizedBox(width: 8),
                    Text(dim.name),
                  ],
                ),
                initiallyExpanded: true,
                children: dimTasks.map((task) => TaskTile(
                  task: task,
                  dimensionColor: dim.colorValue,
                  dimensionName: dim.name,
                  isChecked: checkinProvider
                      .isTaskCheckedToday(task.id ?? 0),
                  onCheckin: () async {
                    await checkinProvider.checkin(
                        task.id!, task.xpReward,
                        task.pointsReward, dim.id!);
                    await userProvider.addXpAndPoints(
                        task.xpReward, task.pointsReward);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              '${task.name} +${task.xpReward} XP'),
                          duration:
                              const Duration(seconds: 1),
                        ),
                      );
                    }
                  },
                )).toList(),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
