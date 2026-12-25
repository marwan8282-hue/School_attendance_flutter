import 'package:flutter/foundation.dart';
import 'models.dart';
import 'logic.dart';
import 'storage.dart';
import 'alarms.dart';

class AppController extends ChangeNotifier {
  final Storage _storage = Storage();

  bool loading = true;
  AppSettings settings = AppSettings();
  List<Group> groups = [];
  List<Student> students = [];
  List<AttendanceRecord> attendance = [];
  DateTime selectedDate = DateTime.now();

  Future<void> init() async {
    try {
      groups = await _storage.loadGroups();
      students = await _storage.loadStudents();
      attendance = await _storage.loadAttendance();
      settings = await _storage.loadSettings();
      final seedDone = await _storage.isSeedDone();
      if (groups.isEmpty && students.isEmpty && !seedDone) {
        await _seedSampleData();
        await _storage.setSeedDone(true);
      }
    } catch (_) {
      groups = [];
      students = [];
      attendance = [];
      settings = AppSettings();
    } finally {
      loading = false;
      AlarmService.init();
      AlarmService.reschedule();
      notifyListeners();
    }
  }

  Future<void> _seedSampleData() async {
    groups = [
      const Group(id: 'g1', name: 'Group 7-9', sortOrder: 1),
      const Group(id: 'g2', name: 'Group 10-11', sortOrder: 2),
      const Group(id: 'g3', name: 'Group 12-13', sortOrder: 3),
    ];
    final now = DateTime.now().millisecondsSinceEpoch;
    students = [
      Student(id: 's1', nameEn: 'Ahmed', nameAr: 'أحمد', nameKo: '아흐메드', groupId: 'g1', status: StudentStatus.active, enrolledAt: now),
      Student(id: 's2', nameEn: 'Sara', nameAr: 'سارة', nameKo: '사라', groupId: 'g1', status: StudentStatus.active, enrolledAt: now),
      Student(id: 's3', nameEn: 'Omar', nameAr: 'عمر', nameKo: '오마르', groupId: 'g2', status: StudentStatus.active, enrolledAt: now),
      Student(id: 's4', nameEn: 'Mina', nameAr: 'مينا', nameKo: '미나', groupId: 'g3', status: StudentStatus.active, enrolledAt: now),
    ];
    await _storage.saveGroups(groups);
    await _storage.saveStudents(students);
  }

  Future<void> reload() async {
    groups = await _storage.loadGroups();
    students = await _storage.loadStudents();
    attendance = await _storage.loadAttendance();
    settings = await _storage.loadSettings();
    notifyListeners();
  }

  List<Student> get activeStudents =>
      students.where((s) => s.status == StudentStatus.active).toList();

  List<Student> get expelledStudents =>
      students.where((s) => s.status == StudentStatus.expelled).toList();

  List<Group> get sortedGroups {
    final list = [...groups];
    list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return list;
  }

  List<Student> activeStudentsInGroup(String groupId) {
    final list = activeStudents.where((s) => s.groupId == groupId).toList();
    list.sort((a, b) => preferredName(a).toLowerCase().compareTo(preferredName(b).toLowerCase()));
    return list;
  }

  String preferredName(Student s) {
    final lang = settings.languageCode;
    if (lang == 'ar' && s.nameAr.trim().isNotEmpty) return s.nameAr.trim();
    if (lang == 'ko' && s.nameKo.trim().isNotEmpty) return s.nameKo.trim();
    if (s.nameEn.trim().isNotEmpty) return s.nameEn.trim();
    if (s.nameAr.trim().isNotEmpty) return s.nameAr.trim();
    if (s.nameKo.trim().isNotEmpty) return s.nameKo.trim();
    return '';
  }

  String secondaryNames(Student s) {
    final primary = preferredName(s);
    final parts = <String>[];
    if (s.nameEn.trim().isNotEmpty && s.nameEn.trim() != primary) parts.add(s.nameEn.trim());
    if (s.nameAr.trim().isNotEmpty && s.nameAr.trim() != primary) parts.add(s.nameAr.trim());
    if (s.nameKo.trim().isNotEmpty && s.nameKo.trim() != primary) parts.add(s.nameKo.trim());
    return parts.join(' | ');
  }

  void setSelectedDate(DateTime d) {
    selectedDate = d;
    notifyListeners();
  }

  Map<String, AttendanceStatus> attendanceForSelectedDate() {
    final dateStr = formatDate(selectedDate);
    final map = <String, AttendanceStatus>{};
    for (final r in attendance) {
      if (r.date == dateStr) map[r.studentId] = r.status;
    }
    return map;
  }

  Map<String, int> dailyCounts() {
    final map = attendanceForSelectedDate();
    int present = 0, absent = 0, excused = 0, unmarked = 0;
    for (final s in activeStudents) {
      final st = map[s.id];
      if (st == AttendanceStatus.present) present++;
      else if (st == AttendanceStatus.absent) absent++;
      else if (st == AttendanceStatus.excused) excused++;
      else unmarked++;
    }
    return {'present': present, 'absent': absent, 'excused': excused, 'unmarked': unmarked};
  }

  Future<void> markAttendance(String studentId, AttendanceStatus status) async {
    final dateStr = formatDate(selectedDate);
    final idx = attendance.indexWhere((r) => r.studentId == studentId && r.date == dateStr);
    if (idx >= 0 && attendance[idx].status == status) {
      attendance.removeAt(idx); // tapping same status unmarks it
    } else {
      attendance.removeWhere((r) => r.studentId == studentId && r.date == dateStr);
      attendance.add(AttendanceRecord(studentId: studentId, date: dateStr, status: status));
    }
    notifyListeners();
    await _storage.saveAttendance(attendance);
  }

  int daysOffThisMonth(Student s, DateTime monthDate) => countDaysOffThisMonth(
        records: attendance, studentId: s.id, monthDate: monthDate, enrolledAt: s.enrolledAt, schoolDays: settings.schoolDays);

  int markedSchoolDaysThisMonth(Student s, DateTime monthDate) => countMarkedSchoolDaysThisMonth(
        records: attendance, studentId: s.id, monthDate: monthDate, enrolledAt: s.enrolledAt, schoolDays: settings.schoolDays);

  GiftStatus giftStatusFor(Student s, DateTime monthDate) =>
      getGiftStatus(daysOffThisMonth(s, monthDate), markedSchoolDaysThisMonth(s, monthDate));

  bool isExpulsionRisk(Student s) => hasExpulsionRisk(
        records: attendance, studentId: s.id, today: DateTime.now(), threshold: settings.expulsionThreshold, schoolDays: settings.schoolDays);

  Future<void> addGroup(String name) async {
    final maxOrder = groups.fold<int>(0, (m, g) => g.sortOrder > m ? g.sortOrder : m);
    groups.add(Group(id: 'g_${DateTime.now().microsecondsSinceEpoch}', name: name.trim(), sortOrder: maxOrder + 1));
    notifyListeners();
    await _storage.saveGroups(groups);
  }

  Future<void> renameGroup(Group g, String newName) async {
    final i = groups.indexWhere((x) => x.id == g.id);
    if (i >= 0) {
      groups[i] = Group(id: g.id, name: newName.trim(), sortOrder: g.sortOrder);
      notifyListeners();
      await _storage.saveGroups(groups);
    }
  }

  bool groupHasStudents(String groupId) => students.any((s) => s.groupId == groupId);

  Future<void> deleteGroup(Group g) async {
    groups.removeWhere((x) => x.id == g.id);
    notifyListeners();
    await _storage.saveGroups(groups);
  }

  Future<void> addStudent({
    required String nameEn,
    required String nameAr,
    required String nameKo,
    required String groupId,
    String? photoBase64,
    String? parentPhone,
  }) async {
    students.add(Student(
      id: 's_${DateTime.now().microsecondsSinceEpoch}',
      nameEn: nameEn.trim(),
      nameAr: nameAr.trim(),
      nameKo: nameKo.trim(),
      groupId: groupId,
      status: StudentStatus.active,
      enrolledAt: DateTime.now().millisecondsSinceEpoch,
      photoBase64: photoBase64 ?? '',
      parentPhone: parentPhone ?? '',
    ));
    notifyListeners();
    await _storage.saveStudents(students);
  }

  Future<void> updateStudent(
    Student s, {
    required String nameEn,
    required String nameAr,
    required String nameKo,
    required String groupId,
    String? photoBase64,
    String? parentPhone,
  }) async {
    final i = students.indexWhere((x) => x.id == s.id);
    if (i >= 0) {
      students[i] = Student(
        id: s.id,
        nameEn: nameEn.trim(),
        nameAr: nameAr.trim(),
        nameKo: nameKo.trim(),
        groupId: groupId,
        status: s.status,
        enrolledAt: s.enrolledAt,
        photoBase64: photoBase64 ?? s.photoBase64,
        parentPhone: parentPhone ?? s.parentPhone,
      );
      notifyListeners();
      await _storage.saveStudents(students);
    }
  }

  Future<void> expelStudent(Student s) async {
    final i = students.indexWhere((x) => x.id == s.id);
    if (i >= 0) {
      students[i] = Student(
        id: s.id, nameEn: s.nameEn, nameAr: s.nameAr, nameKo: s.nameKo,
        groupId: s.groupId, status: StudentStatus.expelled,
        enrolledAt: s.enrolledAt, photoBase64: s.photoBase64,
        parentPhone: s.parentPhone,
      );
      notifyListeners();
      await _storage.saveStudents(students);
    }
  }

  Future<void> restoreStudent(Student s) async {
    final i = students.indexWhere((x) => x.id == s.id);
    if (i >= 0) {
      students[i] = Student(
        id: s.id, nameEn: s.nameEn, nameAr: s.nameAr, nameKo: s.nameKo,
        groupId: s.groupId, status: StudentStatus.active,
        enrolledAt: s.enrolledAt, photoBase64: s.photoBase64,
        parentPhone: s.parentPhone,
      );
      notifyListeners();
      await _storage.saveStudents(students);
    }
  }

  Future<void> deleteStudent(Student s) async {
    students.removeWhere((x) => x.id == s.id);
    attendance.removeWhere((r) => r.studentId == s.id);
    notifyListeners();
    await _storage.saveStudents(students);
    await _storage.saveAttendance(attendance);
  }

  Future<void> updateSettings(AppSettings s) async {
    settings = s;
    notifyListeners();
    await _storage.saveSettings(settings);
    await AlarmService.reschedule();
  }

  Future<void> setLanguage(String code) async {
    settings.languageCode = code;
    notifyListeners();
    await _storage.saveSettings(settings);
  }

  Future<String> exportBackup() => _storage.exportBackupJson(
        groups: groups, students: students, attendance: attendance, settings: settings);

  Future<bool> restoreBackup(String raw) async {
    final ok = await _storage.restoreFromBackupJson(raw);
    if (ok) await reload();
    return ok;
  }

  Future<void> clearAllData() async {
    groups = [];
    students = [];
    attendance = [];
    notifyListeners();
    await _storage.saveGroups(groups);
    await _storage.saveStudents(students);
    await _storage.saveAttendance(attendance);
    await _storage.setSeedDone(true);
  }
}

