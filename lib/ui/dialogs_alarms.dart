import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../alarm_model.dart';
import '../alarms.dart';
import 'dialog_alarm_edit.dart';
import 'ui_helpers.dart';

Future<void> showAlarmsDialog(BuildContext context) async {
  List<AlarmItem> alarms = await AlarmService.loadAlarms();

  if (!context.mounted) return;
  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) {
        Future<void> refresh() async {
          alarms = await AlarmService.loadAlarms();
          setSt(() {});
        }

        Future<void> addEdit(AlarmItem? existing, bool daily) async {
          final result = await showAlarmEditDialog(
            ctx,
            existing: existing,
            defaultDaily: daily,
          );
          if (result == null) return;
          if (existing == null) {
            alarms.add(result);
          } else {
            final i = alarms.indexWhere((a) => a.id == existing.id);
            if (i >= 0) alarms[i] = result;
          }
          await AlarmService.saveAlarms(alarms);
          await refresh();
        }

        Future<void> del(AlarmItem a) async {
          final ok = await showConfirmDialog(
            ctx,
            'en',
            'Delete Alarm',
            'Delete "${a.title}"?',
          );
          if (!ok) return;
          alarms.removeWhere((x) => x.id == a.id);
          await AlarmService.saveAlarms(alarms);
          await refresh();
        }

        final daily = alarms.where((a) => a.isDailyMonThu).toList();
        final special = alarms.where((a) => !a.isDailyMonThu).toList();

        Widget alarmTile(AlarmItem a) {
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              title: Text(a.title),
              subtitle: Text(
                a.isDailyMonThu
                    ? 'Mon–Thu at ${a.time}'
                    : '${a.date} at ${a.time}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    value: a.enabled,
                    onChanged: (v) async {
                      a.enabled = v;
                      await AlarmService.saveAlarms(alarms);
                      await refresh();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => addEdit(a, a.isDailyMonThu),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => del(a),
                  ),
                ],
              ),
            ),
          );
        }

        return AlertDialog(
          title: const Text('Alarms & Notifications'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (kIsWeb)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Notifications only work on the Android phone.',
                        style: TextStyle(fontSize: 12, color: Colors.orange),
                      ),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => AlarmService.showTestNotification(),
                    icon: const Icon(Icons.notifications_active),
                    label: const Text('Test Alarm (5 seconds)'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Daily (Mon–Thu)',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => addEdit(null, true),
                        icon: const Icon(Icons.add),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                  if (daily.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Text('No daily alarms.', style: TextStyle(color: Colors.black54)),
                    )
                  else
                    ...daily.map(alarmTile),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Special Events',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => addEdit(null, false),
                        icon: const Icon(Icons.add),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                  if (special.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Text('No special events.', style: TextStyle(color: Colors.black54)),
                    )
                  else
                    ...special.map(alarmTile),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    ),
  );
}
