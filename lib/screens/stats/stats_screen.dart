import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/checkin_provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/achievement_provider.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/xp_trend_chart.dart';
import '../../widgets/checkin_heatmap.dart';
import '../../widgets/achievement_badge.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  int _computeStreak(List<String> dates) {
    if (dates.isEmpty) return 0;
    final dateFormat = DateFormat('yyyy-MM-dd');
    final sorted = dates.toSet().toList()
      ..sort((a, b) => b.compareTo(a));
    final today = dateFormat.format(DateTime.now());
    final yesterday =
        dateFormat.format(DateTime.now().subtract(const Duration(days: 1)));
    if (sorted.first != today && sorted.first != yesterday) return 0;
    int streak = 1;
    final startDate = sorted.first == today
        ? DateTime.now()
        : DateTime.now().subtract(const Duration(days: 1));
    for (int i = 1; i < sorted.length; i++) {
      final expected =
          dateFormat.format(startDate.subtract(Duration(days: i)));
      if (sorted[i] == expected) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  Map<String, int> _last7DaysXp(List<dynamic> checkins) {
    final dateFormat = DateFormat('MM/dd');
    final Map<String, int> result = {};
    for (int i = 6; i >= 0; i--) {
      final date = DateTime.now().subtract(Duration(days: i));
      final key = dateFormat.format(date);
      result[key] = 0;
    }
    final fullFormat = DateFormat('yyyy-MM-dd');
    final now = DateTime.now();
    for (final c in checkins) {
      final d = fullFormat.parse(c.checkinDate);
      if (d.isAfter(now.subtract(const Duration(days: 7)))) {
        final key = dateFormat.format(d);
        result[key] = (result[key] ?? 0) + (c.xpEarned as int);
      }
    }
    return result;
  }

  Map<int, int> _thisWeekCounts(List<dynamic> checkins) {
    final result = <int, int>{};
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final fullFormat = DateFormat('yyyy-MM-dd');
    for (final c in checkins) {
      final d = fullFormat.parse(c.checkinDate);
      if (!d.isBefore(monday) && !d.isAfter(now)) {
        result[d.weekday] = (result[d.weekday] ?? 0) + 1;
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final checkinProvider = context.watch<CheckinProvider>();
    final userProvider = context.watch<UserProvider>();
    final achProvider = context.watch<AchievementProvider>();
    final checkins = checkinProvider.checkins;

    final totalCheckins = checkins.length;
    final streak = _computeStreak(
        checkins.map((c) => c.checkinDate).toList());
    final totalXp = userProvider.stats.totalXp;
    final totalPoints = userProvider.stats.totalPoints;
    final dailyXp = _last7DaysXp(checkins);
    final weekdayCounts = _thisWeekCounts(checkins);

    return Scaffold(
      appBar: AppBar(
        title: const Text('数据统计'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.check_circle,
                  label: '总打卡',
                  value: totalCheckins.toString(),
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.local_fire_department,
                  label: '连续天数',
                  value: '$streak 天',
                  color: theme.colorScheme.tertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.stars,
                  label: '总 XP',
                  value: totalXp.toString(),
                  color: theme.colorScheme.secondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.redeem,
                  label: '总积分',
                  value: totalPoints.toString(),
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: CheckinHeatmap(weekdayCounts: weekdayCounts),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('近7天 XP 趋势',
                      style: theme.textTheme.titleSmall),
                  const SizedBox(height: 12),
                  XpTrendChart(dailyXp: dailyXp),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('成就徽章', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          if (achProvider.achievements.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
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
                final ach = achProvider.achievements[index];
                return AchievementBadge(
                  achievement: ach,
                  isEarned: achProvider.isEarned(ach.id ?? 0),
                );
              },
            ),
        ],
      ),
    );
  }
}
