import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../core/services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final db = DatabaseHelper.instance;
    final enabled = await db.getSetting('reminder_enabled');
    final time = await db.getSetting('reminder_time');
    if (!mounted) return;
    setState(() {
      _reminderEnabled = enabled == '1';
      if (time != null) {
        final parts = time.split(':');
        _reminderTime = TimeOfDay(
            hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      }
      _loaded = true;
    });
  }

  Future<void> _toggleReminder(bool value) async {
    await DatabaseHelper.instance
        .setSetting('reminder_enabled', value ? '1' : '0');
    if (value) {
      await NotificationService.instance
          .scheduleDailyReminder(_reminderTime.hour, _reminderTime.minute);
    } else {
      await NotificationService.instance.cancelReminder();
    }
    setState(() => _reminderEnabled = value);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked == null) return;
    await DatabaseHelper.instance.setSetting(
        'reminder_time',
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}');
    setState(() => _reminderTime = picked);
    if (_reminderEnabled) {
      await NotificationService.instance
          .scheduleDailyReminder(picked.hour, picked.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('每日打卡提醒',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('启用提醒'),
                    value: _reminderEnabled,
                    onChanged: _toggleReminder,
                  ),
                  ListTile(
                    title: const Text('提醒时间'),
                    trailing: Text(
                      _reminderTime.format(context),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    onTap: _reminderEnabled ? _pickTime : null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
