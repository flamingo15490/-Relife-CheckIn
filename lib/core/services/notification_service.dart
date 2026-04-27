import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  Future<void> scheduleDailyReminder(int hour, int minute) async {
    await cancelReminder();
    const androidDetails = AndroidNotificationDetails(
      'daily_reminder',
      '每日打卡提醒',
      channelDescription: '每天固定时间提醒打卡',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.periodicallyShow(
      id: 0,
      title: '人生打卡系统',
      body: '今天打卡了吗？坚持就是胜利！',
      repeatInterval: RepeatInterval.daily,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexact,
    );
  }

  Future<void> cancelReminder() async {
    await _plugin.cancel(id: 0);
  }
}
