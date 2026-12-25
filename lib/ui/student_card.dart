import 'package:flutter/material.dart';
import '../app_controller.dart';
import '../logic.dart';
import '../l10n.dart';
import '../models.dart';
import 'dialog_whatsapp_report.dart';

import 'dialog_student_history.dart';
import 'dialogs_students.dart';
import 'ui_helpers.dart';

Widget buildStudentCard({
  required BuildContext context,
  required AppController c,
  required Student s,
  required String lang,
  required AttendanceStatus? status,
  required DateTime now,
  required VoidCallback refresh,
}) {
  final primary = c.preferredName(s);
  final secondary = c.secondaryNames(s);
  final daysOff = c.daysOffThisMonth(s, now);
  final marked = c.markedSchoolDaysThisMonth(s, now);
  final giftStatus = getGiftStatus(daysOff, marked);
  final atRisk = c.isExpulsionRisk(s);
  final bg = Color(c.settings.appBgColor);
  final cardColor = Color.lerp(bg, Colors.white, 0.55)!;

  String statusText;
  Color statusColor;
  switch (giftStatus) {
    case GiftStatus.gift:
      statusText = tr(lang, 'gift');
      statusColor = Colors.green.shade700;
      break;
    case GiftStatus.backup:
      statusText = tr(lang, 'backup');
      statusColor = Colors.amber.shade800;
      break;
    case GiftStatus.noGift:
      statusText = tr(lang, 'noGift');
      statusColor = Colors.red.shade700;
      break;
    case GiftStatus.insufficient:
      statusText = tr(lang, 'newInsufficient');
      statusColor = Colors.grey.shade700;
      break;
  }

  return Card(
    margin: const EdgeInsets.symmetric(vertical: 4),
    color: cardColor,
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => showStudentHistoryDialog(context, c, s),
                  child: Row(
                    children: [
                      buildAvatarWidget(s.photoBase64, 44),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              primary.isEmpty ? '-' : primary,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            if (secondary.isNotEmpty)
                              Text(
                                secondary,
                                style: const TextStyle(fontSize: 12, color: Colors.black54),
                              ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Text(
                                  '${tr(lang, 'daysOffLabel')}: $daysOff',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  statusText,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: statusColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            if (atRisk)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '⚠ ${tr(lang, 'expulsionRisk')}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.red.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (val) async {
                  if (val == 'edit') {
                    openEditStudentDialog(context, c, s, refresh);
                  } else if (val == 'expel') {
                    final ok = await showConfirmDialog(
                      context,
                      lang,
                      tr(lang, 'expel'),
                      tr(lang, 'expelConfirm'),
                    );
                    if (ok) {
                      await c.expelStudent(s);
                      refresh();
                    }
                  } else if (val == 'delete') {
                    final ok = await showConfirmDialog(
                      context,
                      lang,
                      tr(lang, 'delete'),
                      tr(lang, 'deleteConfirm'),
                    );
                    if (ok) {
                      await c.deleteStudent(s);
                      refresh();
                    }
                  } else if (val == 'whatsapp') {
                    showWhatsAppReportDialog(context, c, s);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'whatsapp',
                    child: Row(
                      children: [
                        const Icon(Icons.chat, size: 18, color: Colors.green),
                        const SizedBox(width: 6),
                        const Text('Send Report (WhatsApp)'),
                      ],
                    ),
                  ),
                  PopupMenuItem(value: 'edit', child: Text(tr(lang, 'edit'))),
                  PopupMenuItem(value: 'expel', child: Text(tr(lang, 'expel'))),
                  PopupMenuItem(value: 'delete', child: Text(tr(lang, 'delete'))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              attendanceButton(
                label: 'P',
                selected: status == AttendanceStatus.present,
                selectedColor: Colors.green,
                onTap: () async {
                  await c.markAttendance(s.id, AttendanceStatus.present);
                  refresh();
                },
              ),
              const SizedBox(width: 8),
              attendanceButton(
                label: 'A',
                selected: status == AttendanceStatus.absent,
                selectedColor: Colors.red,
                onTap: () async {
                  await c.markAttendance(s.id, AttendanceStatus.absent);
                  refresh();
                },
              ),
              const SizedBox(width: 8),
              attendanceButton(
                label: 'E',
                selected: status == AttendanceStatus.excused,
                selectedColor: Colors.amber,
                textColorWhenSelected: Colors.black,
                onTap: () async {
                  await c.markAttendance(s.id, AttendanceStatus.excused);
                  refresh();
                },
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

