import 'dart:math';

class XpEngine {
  static const double baseXp = 100;

  static int xpForLevel(int level) {
    if (level <= 1) return 0;
    return (baseXp * pow(level - 1, 1.5)).round();
  }

  static int xpToNextLevel(int currentLevel) {
    return xpForLevel(currentLevel + 1) - xpForLevel(currentLevel);
  }

  static double levelProgress(int totalXp, int currentLevel) {
    final currentLevelXp = xpForLevel(currentLevel);
    final nextLevelXp = xpForLevel(currentLevel + 1);
    if (nextLevelXp <= currentLevelXp) return 1.0;
    return (totalXp - currentLevelXp) / (nextLevelXp - currentLevelXp);
  }

  static int levelFromXp(int totalXp) {
    int level = 1;
    while (xpForLevel(level + 1) <= totalXp) {
      level++;
    }
    return level;
  }

  static double streakMultiplier(int streakDays) {
    if (streakDays >= 30) return 3.0;
    if (streakDays >= 7) return 2.0;
    if (streakDays >= 3) return 1.5;
    return 1.0;
  }

  static int rewardWithBonus(int baseReward, int streakDays) {
    return (baseReward * streakMultiplier(streakDays)).round();
  }
}
