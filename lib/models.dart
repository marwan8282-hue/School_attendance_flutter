import 'dart:convert';

enum StudentStatus { active, expelled }
enum AttendanceStatus { present, absent, excused }
enum GiftStatus { gift, backup, noGift, insufficient }

class Group {
  final String id;
  final String name;
  final int sortOrder;

  const Group({required this.id, required this.name, required this.sortOrder});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'sortOrder': sortOrder};

  factory Group.fromJson(Map<String, dynamic> j) => Group(
        id: (j['id'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        sortOrder: int.tryParse('${j['sortOrder']}') ?? 0,
      );
}

class Student {
  final String id;
  final String nameEn;
  final String nameAr;
  final String nameKo;
  final String groupId;
  final StudentStatus status;
  final int enrolledAt;
  final String photoBase64;
  final String parentPhone;

  const Student({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.nameKo,
    required this.groupId,
    required this.status,
    required this.enrolledAt,
    this.photoBase64 = '',
    this.parentPhone = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameEn': nameEn,
        'nameAr': nameAr,
        'nameKo': nameKo,
        'groupId': groupId,
        'status': status.name,
        'enrolledAt': enrolledAt,
        'photoBase64': photoBase64,
        'parentPhone': parentPhone,
      };

  factory Student.fromJson(Map<String, dynamic> j) {
    StudentStatus st = StudentStatus.active;
    final s = (j['status'] ?? 'active').toString().toLowerCase();
    if (s == 'expelled') st = StudentStatus.expelled;
    return Student(
      id: (j['id'] ?? '').toString(),
      nameEn: (j['nameEn'] ?? '').toString(),
      nameAr: (j['nameAr'] ?? '').toString(),
      nameKo: (j['nameKo'] ?? '').toString(),
      groupId: (j['groupId'] ?? '').toString(),
      status: st,
      enrolledAt: int.tryParse('${j['enrolledAt']}') ?? DateTime.now().millisecondsSinceEpoch,
      photoBase64: (j['photoBase64'] ?? '').toString(),
      parentPhone: (j['parentPhone'] ?? '').toString(),
    );
  }
}

class AttendanceRecord {
  final String studentId;
  final String date;
  final AttendanceStatus status;

  const AttendanceRecord({required this.studentId, required this.date, required this.status});

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'date': date,
        'status': status.name,
      };

  factory AttendanceRecord.fromJson(Map<String, dynamic> j) {
    AttendanceStatus st = AttendanceStatus.present;
    final s = (j['status'] ?? 'present').toString().toLowerCase();
    if (s == 'absent') st = AttendanceStatus.absent;
    if (s == 'excused') st = AttendanceStatus.excused;
    return AttendanceRecord(
      studentId: (j['studentId'] ?? '').toString(),
      date: (j['date'] ?? '').toString(),
      status: st,
    );
  }
}

class AppSettings {
  String schoolName;
  String managerName;
  int appBgColor;
  String schoolLogoBase64;
  String languageCode;
  int expulsionThreshold;
  List<int> schoolDays;

  AppSettings({
    this.schoolName = '',
    this.managerName = '',
    this.appBgColor = 0xFFECEFF1,
    this.schoolLogoBase64 = '',
    this.languageCode = 'en',
    this.expulsionThreshold = 4,
    List<int>? schoolDays,
  }) : schoolDays = schoolDays ?? [1, 2, 3, 4];

  Map<String, dynamic> toJson() => {
        'schoolName': schoolName,
        'managerName': managerName,
        'appBgColor': appBgColor,
        'schoolLogoBase64': schoolLogoBase64,
        'languageCode': languageCode,
        'expulsionThreshold': expulsionThreshold,
        'schoolDays': schoolDays,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    List<int> days = [1, 2, 3, 4];
    final rawDays = j['schoolDays'];
    if (rawDays is List && rawDays.isNotEmpty) {
      final parsed = <int>[];
      for (final d in rawDays) {
        final n = int.tryParse('$d');
        if (n != null && n >= 1 && n <= 7) parsed.add(n);
      }
      if (parsed.isNotEmpty) days = parsed;
    }
    return AppSettings(
      schoolName: (j['schoolName'] ?? '').toString(),
      managerName: (j['managerName'] ?? '').toString(),
      appBgColor: int.tryParse('${j['appBgColor']}') ?? 0xFFECEFF1,
      schoolLogoBase64: (j['schoolLogoBase64'] ?? '').toString(),
      languageCode: (j['languageCode'] ?? 'en').toString(),
      expulsionThreshold: int.tryParse('${j['expulsionThreshold']}') ?? 4,
      schoolDays: days,
    );
  }
}

String encodeJson(Object? value) => jsonEncode(value);

dynamic decodeJson(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  try {
    return jsonDecode(raw);
  } catch (_) {
    return null;
  }
}
