import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class Storage {
  static const String keyGroups = 'groups_json';
  static const String keyStudents = 'students_json';
  static const String keyAttendance = 'attendance_json';
  static const String keySettings = 'settings_json';
  static const String keySeedDone = 'seed_done';


  Future<SharedPreferences> _prefs() async {
    return await SharedPreferences.getInstance().timeout(
      const Duration(seconds: 5),
    );
  }

  Future<List<Group>> loadGroups() async {
    try {
      final p = await _prefs();
      final raw = p.getString(keyGroups);
      final decoded = decodeJson(raw);
      if (decoded is List) {
        final list = decoded
            .whereType<Map>()
            .map((e) => Group.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        return list;
      }
    } catch (_) {}
    return [];
  }

  Future<void> saveGroups(List<Group> groups) async {
    try {
      final p = await _prefs();
      final list = groups.map((g) => g.toJson()).toList();
      await p.setString(keyGroups, encodeJson(list));
    } catch (_) {}
  }

  Future<List<Student>> loadStudents() async {
    try {
      final p = await _prefs();
      final raw = p.getString(keyStudents);
      final decoded = decodeJson(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => Student.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> saveStudents(List<Student> students) async {
    try {
      final p = await _prefs();
      final list = students.map((s) => s.toJson()).toList();
      await p.setString(keyStudents, encodeJson(list));
    } catch (_) {}
  }

  Future<List<AttendanceRecord>> loadAttendance() async {
    try {
      final p = await _prefs();
      final raw = p.getString(keyAttendance);
      final decoded = decodeJson(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => AttendanceRecord.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      // Migrate from old map-of-dates format if present: {"2026-12-20": {"studentId": "present"}}
      if (decoded is Map) {
        final migrated = <AttendanceRecord>[];
        decoded.forEach((dateKey, value) {
          if (value is Map) {
            value.forEach((sid, st) {
              final statusStr = st.toString().toLowerCase();
              AttendanceStatus status = AttendanceStatus.present;
              if (statusStr == 'absent') status = AttendanceStatus.absent;
              if (statusStr == 'excused') status = AttendanceStatus.excused;
              migrated.add(
                AttendanceRecord(
                  studentId: sid.toString(),
                  date: dateKey.toString(),
                  status: status,
                ),
              );
            });
          }
        });
        return migrated;
      }
    } catch (_) {}
    return [];
  }

  Future<void> saveAttendance(List<AttendanceRecord> records) async {
    try {
      final p = await _prefs();
      final list = records.map((r) => r.toJson()).toList();
      await p.setString(keyAttendance, encodeJson(list));
    } catch (_) {}
  }

  Future<AppSettings> loadSettings() async {
    try {
      final p = await _prefs();
      final raw = p.getString(keySettings);
      final decoded = decodeJson(raw);
      if (decoded is Map) {
        final s = AppSettings.fromJson(Map<String, dynamic>.from(decoded));
        final lang = p.getString('app_language');
        if (lang != null && lang.isNotEmpty) {
          s.languageCode = lang;
        }
        return s;
      }
      final s = AppSettings();
      final lang = p.getString('app_language');
      if (lang != null && lang.isNotEmpty) {
        s.languageCode = lang;
      }
      return s;
    } catch (_) {
      return AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    try {
      final p = await _prefs();
      await p.setString(keySettings, encodeJson(settings.toJson()));
      await p.setString('app_language', settings.languageCode);
    } catch (_) {}
  }

  Future<String> exportBackupJson({
    required List<Group> groups,
    required List<Student> students,
    required List<AttendanceRecord> attendance,
    required AppSettings settings,
  }) async {
    final payload = {
      'schema': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'groups': groups.map((g) => g.toJson()).toList(),
      'students': students.map((s) => s.toJson()).toList(),
      'attendance': attendance.map((a) => a.toJson()).toList(),
      'settings': settings.toJson(),
    };
    return encodeJson(payload);
  }

  Future<bool> restoreFromBackupJson(String raw) async {
    final decoded = decodeJson(raw);
    if (decoded is! Map) return false;
    try {
      final map = Map<String, dynamic>.from(decoded);
      final groupsList = (map['groups'] is List)
          ? (map['groups'] as List)
              .whereType<Map>()
              .map((e) => Group.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : <Group>[];
      final studentsList = (map['students'] is List)
          ? (map['students'] as List)
              .whereType<Map>()
              .map((e) => Student.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : <Student>[];
      final attendanceList = (map['attendance'] is List)
          ? (map['attendance'] as List)
              .whereType<Map>()
              .map((e) => AttendanceRecord.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : <AttendanceRecord>[];
      final settingsObj = (map['settings'] is Map)
          ? AppSettings.fromJson(Map<String, dynamic>.from(map['settings'] as Map))
          : AppSettings();

      await saveGroups(groupsList);
      await saveStudents(studentsList);
      await saveAttendance(attendanceList);
      await saveSettings(settingsObj);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isSeedDone() async {
    try {
      final p = await _prefs();
      return p.getBool(keySeedDone) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> setSeedDone(bool v) async {
    try {
      final p = await _prefs();
      await p.setBool(keySeedDone, v);
    } catch (_) {}
  }
}
