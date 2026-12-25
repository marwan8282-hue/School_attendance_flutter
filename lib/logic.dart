import 'models.dart';

const List<int> defaultSchoolDays = [1, 2, 3, 4];

bool isSchoolDay(DateTime date, {List<int> schoolDays = defaultSchoolDays}) {
  final days = schoolDays.isEmpty ? defaultSchoolDays : schoolDays;
  return days.contains(date.weekday);
}

String formatDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String currentMonthPrefix(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '$y-$m';
}

DateTime parseDate(String s) {
  final parts = s.split('-');
  if (parts.length != 3) return DateTime.now();
  return DateTime(
    int.tryParse(parts[0]) ?? DateTime.now().year,
    int.tryParse(parts[1]) ?? DateTime.now().month,
    int.tryParse(parts[2]) ?? DateTime.now().day,
  );
}

int countMarkedSchoolDaysThisMonth({
  required List<AttendanceRecord> records,
  required String studentId,
  required DateTime monthDate,
  required int enrolledAt,
  List<int> schoolDays = defaultSchoolDays,
}) {
  final prefix = currentMonthPrefix(monthDate);
  final enrolled = DateTime.fromMillisecondsSinceEpoch(enrolledAt);
  final enrolledDay = DateTime(enrolled.year, enrolled.month, enrolled.day);
  final seen = <String>{};
  for (final r in records) {
    if (r.studentId != studentId) continue;
    if (!r.date.startsWith(prefix)) continue;
    final d = parseDate(r.date);
    if (!isSchoolDay(d, schoolDays: schoolDays)) continue;
    if (d.isBefore(enrolledDay)) continue;
    seen.add(r.date);
  }
  return seen.length;
}

int countDaysOffThisMonth({
  required List<AttendanceRecord> records,
  required String studentId,
  required DateTime monthDate,
  required int enrolledAt,
  List<int> schoolDays = defaultSchoolDays,
}) {
  final prefix = currentMonthPrefix(monthDate);
  final enrolled = DateTime.fromMillisecondsSinceEpoch(enrolledAt);
  final enrolledDay = DateTime(enrolled.year, enrolled.month, enrolled.day);
  final seen = <String>{};
  for (final r in records) {
    if (r.studentId != studentId) continue;
    if (!r.date.startsWith(prefix)) continue;
    if (r.status != AttendanceStatus.absent && r.status != AttendanceStatus.excused) continue;
    final d = parseDate(r.date);
    if (!isSchoolDay(d, schoolDays: schoolDays)) continue;
    if (d.isBefore(enrolledDay)) continue;
    seen.add(r.date);
  }
  return seen.length;
}

GiftStatus getGiftStatus(int daysOff, int markedSchoolDays) {
  if (markedSchoolDays < 3) return GiftStatus.insufficient;
  if (daysOff <= 1) return GiftStatus.gift;
  if (daysOff == 2) return GiftStatus.backup;
  return GiftStatus.noGift;
}

bool hasExpulsionRisk({
  required List<AttendanceRecord> records,
  required String studentId,
  required DateTime today,
  required int threshold,
  List<int> schoolDays = defaultSchoolDays,
}) {
  if (threshold <= 0) return false;

  final byDate = <String, AttendanceStatus>{};
  for (final r in records) {
    if (r.studentId == studentId) {
      byDate[r.date] = r.status;
    }
  }

  final days = <DateTime>[];
  DateTime cursor = DateTime(today.year, today.month, today.day);
  int guard = 0;
  while (days.length < threshold + 2 && guard < 120) {
    guard++;
    if (isSchoolDay(cursor, schoolDays: schoolDays)) {
      days.add(cursor);
    }
    cursor = cursor.subtract(const Duration(days: 1));
  }

  int index = 0;
  if (days.isNotEmpty && formatDate(days.first) == formatDate(today)) {
    final todayKey = formatDate(today);
    if (!byDate.containsKey(todayKey)) {
      index = 1;
    }
  }

  int streak = 0;
  for (int i = index; i < days.length; i++) {
    final key = formatDate(days[i]);
    final st = byDate[key];
    if (st == AttendanceStatus.absent) {
      streak++;
      if (streak >= threshold) return true;
    } else {
      break;
    }
  }
  return false;
}
