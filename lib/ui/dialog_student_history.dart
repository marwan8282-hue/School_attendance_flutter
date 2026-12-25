import 'package:flutter/material.dart';
import '../app_controller.dart';
import '../l10n.dart';
import '../models.dart';
import 'ui_helpers.dart';

Future<void> showStudentHistoryDialog(
  BuildContext context,
  AppController c,
  Student s,
) async {
  final lang = c.settings.languageCode;
  final records = c.attendance.where((r) => r.studentId == s.id).toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  int p = 0, a = 0, e = 0;
  for (final r in records) {
    if (r.status == AttendanceStatus.present) p++;
    if (r.status == AttendanceStatus.absent) a++;
    if (r.status == AttendanceStatus.excused) e++;
  }

  final now = DateTime.now();
  final daysOffMonth = c.daysOffThisMonth(s, now);
  final primary = c.preferredName(s);
  final secondary = c.secondaryNames(s);

  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Row(
        children: [
          buildAvatarWidget(s.photoBase64, 36),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  primary.isEmpty ? '-' : primary,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                if (secondary.isNotEmpty)
                  Text(
                    secondary,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
              ],
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 400,
        height: 420,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${tr(lang, 'present')}: $p   ${tr(lang, 'absent')}: $a   ${tr(lang, 'excused')}: $e',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              '${tr(lang, 'daysOffLabel')}: $daysOffMonth',
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            const Divider(),
            Expanded(
              child: records.isEmpty
                  ? Center(child: Text(tr(lang, 'noRecordedAttendance')))
                  : ListView.builder(
                      itemCount: records.length,
                      itemBuilder: (_, i) {
                        final r = records[i];
                        Color col;
                        String lbl;
                        if (r.status == AttendanceStatus.present) {
                          col = Colors.green;
                          lbl = tr(lang, 'present');
                        } else if (r.status == AttendanceStatus.absent) {
                          col = Colors.red;
                          lbl = tr(lang, 'absent');
                        } else {
                          col = Colors.amber.shade800;
                          lbl = tr(lang, 'excused');
                        }
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  r.date,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: col.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: col),
                                ),
                                child: Text(
                                  lbl,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: col,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(tr(lang, 'close')),
        ),
      ],
    ),
  );
}
