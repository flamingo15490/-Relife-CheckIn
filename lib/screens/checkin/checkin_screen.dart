import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/dimension_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/checkin_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/shop_provider.dart';
import '../../providers/achievement_provider.dart';
import '../../core/services/widget_updater.dart';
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

                    final totalCheckins =
                        checkinProvider.checkins.length;
                    final dates = checkinProvider.checkins
                        .map((c) => c.checkinDate)
                        .toSet()
                        .toList()
                      ..sort((a, b) => b.compareTo(a));
                    int streak = 0;
                    final f = DateFormat('yyyy-MM-dd');
                    final today = f.format(DateTime.now());
                    final yesterday = f.format(DateTime.now()
                        .subtract(const Duration(days: 1)));
                    if (dates.isNotEmpty &&
                        (dates.first == today ||
                            dates.first == yesterday)) {
                      streak = 1;
                      final start =
                          dates.first == today
                              ? DateTime.now()
                              : DateTime.now()
                                  .subtract(const Duration(days: 1));
                      for (int i = 1; i < dates.length; i++) {
                        if (dates[i] ==
                            f.format(start.subtract(
                                Duration(days: i)))) {
                          streak++;
                        } else {
                          break;
                        }
                      }
                    }

                    final todayDims = checkinProvider.checkins
                        .where((c) => c.checkinDate == today)
                        .map((c) => c.dimensionId)
                        .toSet();
                    final allDims =
                        dimProvider.dimensions.every(
                            (d) =>
                                todayDims.contains(d.id));

                    final achProvider = context
                        .read<AchievementProvider>();
                    final shop = context
                        .read<ShopProvider>();
                    final newBadge =
                        await achProvider.checkAndAward(
                      totalCheckins: totalCheckins,
                      currentStreak: streak,
                      totalXp:
                          userProvider.stats.totalXp,
                      currentLevel:
                          userProvider.stats.currentLevel,
                      allDimsCheckedToday: allDims,
                      hasRedemption:
                          shop.redemptions.isNotEmpty,
                    );

                    WidgetUpdater.instance.update(
                      level:
                          userProvider.stats.currentLevel,
                      totalXp: userProvider.stats.totalXp,
                      todayXp: checkinProvider.checkins
                          .where((c) =>
                              c.checkinDate == today)
                          .fold(
                              0,
                              (sum, c) =>
                                  sum + c.xpEarned),
                      streak: streak,
                    );

                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        SnackBar(
                          content: Text(
                              '${task.name} +${task.xpReward} XP'),
                          duration: const Duration(
                              seconds: 5),
                          action: SnackBarAction(
                            label: '撤销',
                            onPressed: () async {
                              final xp = checkinProvider
                                      .lastXp ??
                                  0;
                              final pts = checkinProvider
                                      .lastPoints ??
                                  0;
                              await checkinProvider
                                  .undoLastCheckin();
                              await userProvider
                                  .subtractXpAndPoints(
                                      xp, pts);
                            },
                          ),
                        ),
                      );
                      if (newBadge != null) {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('成就解锁！'),
                            content: Column(
                              mainAxisSize:
                                  MainAxisSize.min,
                              children: [
                                const Icon(
                                    Icons.emoji_events,
                                    color: Colors.amber,
                                    size: 56),
                                const SizedBox(
                                    height: 12),
                                Text(
                                  newBadge.name,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleLarge,
                                ),
                                const SizedBox(
                                    height: 8),
                                Text(
                                  newBadge.description,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodyMedium,
                                  textAlign:
                                      TextAlign.center,
                                ),
                              ],
                            ),
                            actions: [
                              FilledButton(
                                onPressed: () =>
                                    Navigator.pop(ctx),
                                child: const Text('太棒了！'),
                              ),
                            ],
                          ),
                        );
                      }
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
