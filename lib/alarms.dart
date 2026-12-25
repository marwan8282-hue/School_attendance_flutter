import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'alarm_model.dart';
import 'models.dart';

class AlarmService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _inited = false;
  static const String _key = 'alarms_json';

  static Future<List<int>> loadSchoolDays() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString('settings_json');
      if (raw != null && raw.isNotEmpty) {
        final decoded = decodeJson(raw);
        if (decoded is Map) {
          final s = AppSettings.fromJson(Map<String, dynamic>.from(decoded));
          if (s.schoolDays.isNotEmpty) return s.schoolDays;
        }
      }
    } catch (_) {}
    return [1, 2, 3, 4];
  }

  static Future<void> init() async {
    if (_inited || kIsWeb) return;
    try {
      tzdata.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        try { tz.setLocalLocation(tz.getLocation('Asia/Beirut')); } catch (_) {}
      }
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(android: android);
      await _plugin.initialize(settings: settings);
      try {
        await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
      } catch (_) {}
      await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(
        const AndroidNotificationChannel('alarm_channel', 'Alarms', description: 'Alarm notifications', importance: Importance.max, playSound: true, enableVibration: true),
      );
      await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(
        const AndroidNotificationChannel('notif_channel', 'Notifications', description: 'Regular notifications', importance: Importance.defaultImportance, playSound: true),
      );
      _inited = true;
    } catch (_) {}
  }

  static Future<List<AlarmItem>> loadAlarms() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_key);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<Map>().map((e) => AlarmItem.fromJson(Map<String, dynamic>.from(e))).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<void> saveAlarms(List<AlarmItem> alarms) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_key, jsonEncode(alarms.map((a) => a.toJson()).toList()));
    } catch (_) {}
    await reschedule();
  }

  static Future<void> reschedule() async {
    if (kIsWeb) return;
    await init();
    if (!_inited) return;
    try {
      await _plugin.cancelAll();
      final alarms = await loadAlarms();
      final schoolDays = await loadSchoolDays();
      for (final a in alarms) {
        if (!a.enabled) continue;
        final parts = a.time.split(':');
        final h = int.tryParse(parts[0]) ?? 8;
        final m = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
        final base = (a.id.hashCode & 0x07ffffff) * 10;
        if (a.isDailyMonThu) {
          for (final wd in schoolDays) {
            await _scheduleDaily(base + wd, wd, a, h, m);
          }
        } else {
          await _scheduleOnce(base + 5, a, h, m);
        }
      }
    } catch (_) {}
  }

  static Future<void> _scheduleDaily(int id, int weekday, AlarmItem a, int h, int m) async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, h, m);
      while (when.weekday != weekday || when.isBefore(now)) {
        when = when.add(const Duration(days: 1));
      }
      await _schedule(id, a, when, DateTimeComponents.dayOfWeekAndTime);
    } catch (_) {}
  }

  static Future<void> _scheduleOnce(int id, AlarmItem a, int h, int m) async {
    try {
      final dp = a.date.split('-');
      if (dp.length != 3) return;
      final y = int.tryParse(dp[0]) ?? 2000;
      final mo = int.tryParse(dp[1]) ?? 1;
      final d = int.tryParse(dp[2]) ?? 1;
      final when = tz.TZDateTime(tz.local, y, mo, d, h, m);
      if (when.isBefore(tz.TZDateTime.now(tz.local))) return;
      await _schedule(id, a, when, DateTimeComponents.dateAndTime);
    } catch (_) {}
  }

  static Future<void> _schedule(int id, AlarmItem a, tz.TZDateTime when, DateTimeComponents? match) async {
    try {
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          a.sound == 'alarm' ? 'alarm_channel' : 'notif_channel',
          a.sound == 'alarm' ? 'Alarms' : 'Notifications',
          channelDescription: 'Attendance alarms',
          importance: a.sound == 'alarm' ? Importance.max : Importance.defaultImportance,
          priority: a.sound == 'alarm' ? Priority.max : Priority.defaultPriority,
          playSound: true,
          enableVibration: true,
          category: a.sound == 'alarm' ? AndroidNotificationCategory.alarm : AndroidNotificationCategory.reminder,
        ),
      );
      try {
        await _plugin.zonedSchedule(id: id, title: a.title, body: a.title, scheduledDate: when, notificationDetails: details, androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, matchDateTimeComponents: match);
      } catch (_) {
        await _plugin.zonedSchedule(id: id, title: a.title, body: a.title, scheduledDate: when, notificationDetails: details, androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle, matchDateTimeComponents: match);
      }
    } catch (_) {}
  }

  static Future<void> showTestNotification() async {
    if (kIsWeb) return;
    await init();
    if (!_inited) return;
    try {
      final when = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5));
      final a = AlarmItem(id: 'test', title: 'Test Alarm', time: '00:00', isDailyMonThu: true, sound: 'alarm');
      await _schedule(888888, a, when, null);
    } catch (_) {}
  }
}
