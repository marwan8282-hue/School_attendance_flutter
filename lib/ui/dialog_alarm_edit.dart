import 'package:flutter/material.dart';
import '../alarm_model.dart';

Future<AlarmItem?> showAlarmEditDialog(
  BuildContext context, {
  AlarmItem? existing,
  required bool defaultDaily,
}) async {
  final titleCtrl = TextEditingController(text: existing?.title ?? '');
  String time = existing?.time ?? '08:00';
  bool daily = existing?.isDailyMonThu ?? defaultDaily;
  String date = existing?.date ?? '';
  String sound = existing?.sound ?? 'alarm';
  bool enabled = existing?.enabled ?? true;

  Future<String?> pickTime(BuildContext ctx) async {
    final p = time.split(':');
    final picked = await showTimePicker(
      context: ctx,
      initialTime: TimeOfDay(
        hour: int.tryParse(p[0]) ?? 8,
        minute: int.tryParse(p.length > 1 ? p[1] : '0') ?? 0,
      ),
    );
    if (picked == null) return null;
    return '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
  }

  Future<String?> pickDate(BuildContext ctx) async {
    DateTime initial = DateTime.now();
    if (date.isNotEmpty) {
      final p = date.split('-');
      if (p.length == 3) {
        initial = DateTime(
          int.tryParse(p[0]) ?? initial.year,
          int.tryParse(p[1]) ?? initial.month,
          int.tryParse(p[2]) ?? initial.day,
        );
      }
    }
    final picked = await showDatePicker(
      context: ctx,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return null;
    return '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
  }

  final result = await showDialog<AlarmItem>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => AlertDialog(
        title: Text(existing == null ? 'Add Alarm' : 'Edit Alarm'),
        content: SizedBox(
          width: 380,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Alarm name'),
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Time'),
                  trailing: Text(time, style: const TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () async {
                    final v = await pickTime(ctx);
                    if (v != null) setSt(() => time = v);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Repeat Mon–Thu (Daily)'),
                  value: daily,
                  onChanged: (v) => setSt(() => daily = v),
                ),
                if (!daily)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Event date'),
                    trailing: Text(
                      date.isEmpty ? 'Select date' : date,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onTap: () async {
                      final v = await pickDate(ctx);
                      if (v != null) setSt(() => date = v);
                    },
                  ),
                const SizedBox(height: 8),
                const Text('Sound', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Alarm'),
                      selected: sound == 'alarm',
                      onSelected: (_) => setSt(() => sound = 'alarm'),
                    ),
                    ChoiceChip(
                      label: const Text('Notification'),
                      selected: sound == 'notification',
                      onSelected: (_) => setSt(() => sound = 'notification'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Enabled'),
                  value: enabled,
                  onChanged: (v) => setSt(() => enabled = v),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final title = titleCtrl.text.trim().isEmpty ? 'Alarm' : titleCtrl.text.trim();
              if (!daily && date.isEmpty) return;
              final id = existing?.id ?? 'a_${DateTime.now().microsecondsSinceEpoch}';
              Navigator.of(ctx).pop(AlarmItem(
                id: id,
                title: title,
                time: time,
                isDailyMonThu: daily,
                date: daily ? '' : date,
                sound: sound,
                enabled: enabled,
              ));
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
  return result;
}
