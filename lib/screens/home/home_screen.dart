import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/dimension_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/checkin_provider.dart';
import '../../widgets/level_progress_bar.dart';
import '../../widgets/dimension_card.dart';
import '../../widgets/stat_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userStats = context.watch<UserProvider>();
    final dimProvider = context.watch<DimensionProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final checkinProvider = context.watch<CheckinProvider>();

    final today = DateTime.now().toIso8601String().substring(0, 10);
    final todayCheckins = checkinProvider.checkins
        .where((c) => c.checkinDate == today);
    final todayXp = todayCheckins.fold(0, (sum, c) => sum + c.xpEarned);

    return Scaffold(
      appBar: AppBar(title: const Text('VisualizedLife')),
      body: RefreshIndicator(
        onRefresh: () async {
          await userStats.loadUserStats();
          await dimProvider.loadDimensions();
          await checkinProvider.loadCheckins();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            LevelProgressBar(
              level: userStats.stats.currentLevel,
              progress: userStats.levelProgress,
              currentXp: userStats.stats.totalXp,
              xpToNext: userStats.xpToNextLevel,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: '今日 XP',
                    value: '$todayXp',
                    icon: Icons.flash_on,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    label: '可用积分',
                    value: '${userStats.stats.pointsBalance}',
                    icon: Icons.monetization_on,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    label: '总 XP',
                    value: '${userStats.stats.totalXp}',
                    icon: Icons.trending_up,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('维度进度',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...dimProvider.dimensions.map((dim) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: DimensionCard(
                    dimension: dim,
                    isCheckedInToday: dim.id != null && taskProvider
                        .tasks
                        .where((t) => t.dimensionId == dim.id)
                        .any((t) => checkinProvider
                            .isTaskCheckedToday(t.id ?? 0)),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
