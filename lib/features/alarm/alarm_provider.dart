import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'alarm_model.dart';

class AlarmProvider extends ChangeNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  List<AlarmModel> _alarms = [];

  List<AlarmModel> get alarms => List.unmodifiable(_alarms);

  // ─── Init ──────────────────────────────────────────────────────────────────

  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
    await _loadAlarms();
  }

  // ─── CRUD ──────────────────────────────────────────────────────────────────

  Future<void> addAlarm(AlarmModel alarm) async {
    _alarms.add(alarm);
    await _scheduleNotification(alarm);
    await _save();
    notifyListeners();
  }

  Future<void> updateAlarm(AlarmModel updated) async {
    final idx = _alarms.indexWhere((a) => a.id == updated.id);
    if (idx == -1) return;
    await _cancelNotification(updated.id);
    _alarms[idx] = updated;
    if (updated.isEnabled) await _scheduleNotification(updated);
    await _save();
    notifyListeners();
  }

  Future<void> deleteAlarm(String id) async {
    await _cancelNotification(id);
    _alarms.removeWhere((a) => a.id == id);
    await _save();
    notifyListeners();
  }

  Future<void> toggleAlarm(String id) async {
    final idx = _alarms.indexWhere((a) => a.id == id);
    if (idx == -1) return;
    final alarm = _alarms[idx];
    final updated = alarm.copyWith(isEnabled: !alarm.isEnabled);
    await _cancelNotification(id);
    if (updated.isEnabled) await _scheduleNotification(updated);
    _alarms[idx] = updated;
    await _save();
    notifyListeners();
  }

  // ─── Notifications ─────────────────────────────────────────────────────────

  Future<void> _scheduleNotification(AlarmModel alarm) async {
    if (!alarm.isEnabled) return;

    final id = alarm.id.hashCode.abs() % 100000;
    final label =
        alarm.label.isNotEmpty ? alarm.label : 'Kadak Alarm';

    const androidDetails = AndroidNotificationDetails(
      'kadak_alarm_channel',
      'Alarms',
      channelDescription: 'Kadak Utility alarm notifications',
      importance: Importance.max,
      priority: Priority.max,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      sound: RawResourceAndroidNotificationSound('alarm'),
      enableVibration: true,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final now = DateTime.now();
    var scheduled = DateTime(
        now.year, now.month, now.day, alarm.hour, alarm.minute, 0);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.show(
      id,
      '⏰ $label',
      '${alarm.timeLabel} — Kadak Utility',
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
    );
  }

  Future<void> _cancelNotification(String id) async {
    await _plugin.cancel(id.hashCode.abs() % 100000);
  }

  // ─── Persistence ───────────────────────────────────────────────────────────

  Future<void> _loadAlarms() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('alarms');
    if (raw != null) {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      _alarms = list.map(AlarmModel.fromJson).toList();
      notifyListeners();
    }
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('alarms', jsonEncode(_alarms.map((a) => a.toJson()).toList()));
  }
}
