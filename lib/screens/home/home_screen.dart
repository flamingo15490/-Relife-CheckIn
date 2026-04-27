import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/engine/xp_engine.dart';
import '../../providers/dimension_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/checkin_provider.dart';
import '../../providers/achievement_provider.dart';
import '../../widgets/level_progress_bar.dart';
import '../../widgets/dimension_card.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/achievement_badge.dart';
import '../../core/services/widget_updater.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userStats = context.watch<UserProvider>();
    final dimProvider = context.watch<DimensionProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final checkinProvider = context.watch<CheckinProvider>();
    final achProvider = context.watch<AchievementProvider>();

    final today = DateTime.now().toIso8601String().substring(0, 10);
    final todayCheckins = checkinProvider.checkins
        .where((c) => c.checkinDate == today);
    final todayXp = todayCheckins.fold(0, (sum, c) => sum + c.xpEarned);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetUpdater.instance.update(
        level: userStats.stats.currentLevel,
        totalXp: userStats.stats.totalXp,
        todayXp: todayXp,
        streak: 0,
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('人生打卡系统'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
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
            ...dimProvider.dimensions.map((dim) {
              final dimXp = checkinProvider.dimensionXp(dim.id ?? 0);
              final dimLevel = XpEngine.levelFromXp(dimXp);
              final dimProgress = XpEngine.levelProgress(dimXp, dimLevel);
              final xpToNext = XpEngine.xpToNextLevel(dimLevel);
              final checked = dim.id != null && taskProvider
                  .tasks
                  .where((t) => t.dimensionId == dim.id)
                  .any((t) => checkinProvider
                      .isTaskCheckedToday(t.id ?? 0));

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: DimensionCard(
                  dimension: dim,
                  isCheckedInToday: checked,
                  level: dimLevel,
                  progress: dimProgress,
                  currentXp: dimXp,
                  xpToNext: xpToNext,
                ),
              );
            }),
            const SizedBox(height: 24),
            Text('成就徽章',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (achProvider.achievements.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: Text('暂无成就数据')),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: achProvider.achievements.length,
                itemBuilder: (context, index) {
                  final ach =
                      achProvider.achievements[index];
                  return AchievementBadge(
                    achievement: ach,
                    isEarned:
                        achProvider.isEarned(ach.id ?? 0),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
