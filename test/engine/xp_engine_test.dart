import 'package:flutter_test/flutter_test.dart';
import 'package:visualized_life/core/engine/xp_engine.dart';

void main() {
  group('xpForLevel', () {
    test('level 1 requires 0 XP', () {
      expect(XpEngine.xpForLevel(1), 0);
    });
    test('level 2 requires 100 XP', () {
      expect(XpEngine.xpForLevel(2), 100);
    });
    test('level 3 requires ~283 XP', () {
      expect(XpEngine.xpForLevel(3), 283);
    });
  });

  group('levelFromXp', () {
    test('0 XP is level 1', () {
      expect(XpEngine.levelFromXp(0), 1);
    });
    test('99 XP is level 1', () {
      expect(XpEngine.levelFromXp(99), 1);
    });
    test('100 XP is level 2', () {
      expect(XpEngine.levelFromXp(100), 2);
    });
    test('283 XP is level 3', () {
      expect(XpEngine.levelFromXp(283), 3);
    });
  });

  group('levelProgress', () {
    test('at level start, progress is 0', () {
      expect(XpEngine.levelProgress(0, 1), closeTo(0.0, 0.01));
    });
    test('at level 2 with 150 XP, progress is ~0.273', () {
      expect(XpEngine.levelProgress(150, 2), closeTo(0.273, 0.01));
    });
  });

  group('streakMultiplier', () {
    test('1 day = 1x', () {
      expect(XpEngine.streakMultiplier(1), 1.0);
    });
    test('3 days = 1.5x', () {
      expect(XpEngine.streakMultiplier(3), 1.5);
    });
    test('7 days = 2x', () {
      expect(XpEngine.streakMultiplier(7), 2.0);
    });
    test('30 days = 3x', () {
      expect(XpEngine.streakMultiplier(30), 3.0);
    });
  });

  group('rewardWithBonus', () {
    test('15 XP with 7-day streak = 30', () {
      expect(XpEngine.rewardWithBonus(15, 7), 30);
    });
    test('10 XP with 1-day streak = 10', () {
      expect(XpEngine.rewardWithBonus(10, 1), 10);
    });
  });
}
