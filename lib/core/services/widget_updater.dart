import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

class WidgetUpdater {
  WidgetUpdater._();
  static final WidgetUpdater instance = WidgetUpdater._();

  Future<void> update({
    required int level,
    required int totalXp,
    required int todayXp,
    required int streak,
  }) async {
    try {
      await HomeWidget.saveWidgetData('widget_level', level.toString());
      await HomeWidget.saveWidgetData('widget_total_xp', totalXp.toString());
      await HomeWidget.saveWidgetData('widget_today_xp', todayXp.toString());
      await HomeWidget.saveWidgetData('widget_streak', streak.toString());
      await HomeWidget.updateWidget(
        androidName: 'VisualizedLifeWidgetReceiver',
      );
    } catch (e) {
      debugPrint('Widget update failed: $e');
    }
  }
}
