class AlarmItem {
  final String id;
  String title;
  String time; // "HH:mm"
  bool isDailyMonThu;
  String date; // "yyyy-MM-dd" for special events
  String sound; // 'alarm' or 'notification'
  bool enabled;

  AlarmItem({
    required this.id,
    required this.title,
    required this.time,
    required this.isDailyMonThu,
    this.date = '',
    this.sound = 'alarm',
    this.enabled = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'time': time,
        'isDailyMonThu': isDailyMonThu,
        'date': date,
        'sound': sound,
        'enabled': enabled,
      };

  factory AlarmItem.fromJson(Map<String, dynamic> j) => AlarmItem(
        id: (j['id'] ?? '').toString(),
        title: (j['title'] ?? 'Alarm').toString(),
        time: (j['time'] ?? '08:00').toString(),
        isDailyMonThu: j['isDailyMonThu'] == true,
        date: (j['date'] ?? '').toString(),
        sound: (j['sound'] ?? 'alarm').toString(),
        enabled: j['enabled'] != false,
      );
}
