import 'package:flutter/material.dart';
import '../app_controller.dart';
import '../logic.dart';
import '../l10n.dart';
import '../pdf_reports.dart';

Future<void> openPdfDialog(
  BuildContext context,
  AppController c,
) async {
  final lang = c.settings.languageCode;
  DateTime start = DateTime.now().subtract(const Duration(days: 7));
  DateTime end = DateTime.now();
  DateTime dailyDate = c.selectedDate;
  DateTime monthDate = DateTime.now();
  String groupFilter = '';

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        return AlertDialog(
          title: Text(tr(lang, 'pdfReports')),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    value: groupFilter,
                    decoration: InputDecoration(labelText: tr(lang, 'group')),
                    items: [
                      DropdownMenuItem(value: '', child: Text(tr(lang, 'allGroups'))),
                      ...c.sortedGroups.map((g) => DropdownMenuItem(value: g.id, child: Text(g.name))),
                    ],
                    onChanged: (v) => setDialogState(() => groupFilter = v ?? ''),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () async {
                      await printStudentNamesPdf(
                        groups: c.groups,
                        students: c.students,
                        settings: c.settings,
                        groupIdFilter: groupFilter.isEmpty ? null : groupFilter,
                      );
                    },
                    child: Text(tr(lang, 'studentNamesPdf')),
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: start,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2035),
                            );
                            if (picked != null) setDialogState(() => start = picked);
                          },
                          child: Text('${tr(lang, 'startDate')}: ${formatDate(start)}'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: end,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2035),
                            );
                            if (picked != null) setDialogState(() => end = picked);
                          },
                          child: Text('${tr(lang, 'endDate')}: ${formatDate(end)}'),
                        ),
                      ),
                    ],
                  ),
                  if (start.isAfter(end))
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        tr(lang, 'startAfterEnd'),
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: start.isAfter(end)
                        ? null
                        : () async {
                            await printAttendanceDateRangePdf(
                              groups: c.groups,
                              students: c.students,
                              attendance: c.attendance,
                              start: start,
                              end: end,
                              settings: c.settings,
                              groupIdFilter: groupFilter.isEmpty ? null : groupFilter,
                            );
                          },
                    child: Text(tr(lang, 'attendanceReportPdf')),
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: dailyDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2035),
                            );
                            if (picked != null) setDialogState(() => dailyDate = picked);
                          },
                          child: Text(formatDate(dailyDate)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () async {
                          await printDailyAbsenteePdf(
                            groups: c.groups,
                            students: c.students,
                            attendance: c.attendance,
                            date: dailyDate,
                            settings: c.settings,
                          );
                        },
                        child: Text(tr(lang, 'dailyAbsenteePdf')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: monthDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2035),
                            );
                            if (picked != null) setDialogState(() => monthDate = picked);
                          },
                          child: Text(currentMonthPrefix(monthDate)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () async {
                          await printMonthlyGiftPdf(
                            groups: c.groups,
                            students: c.students,
                            attendance: c.attendance,
                            monthDate: monthDate,
                            settings: c.settings,
                            groupIdFilter: groupFilter.isEmpty ? null : groupFilter,
                          );
                        },
                        child: Text(tr(lang, 'monthlyGiftPdf')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(tr(lang, 'close')),
            ),
          ],
        );
      },
    ),
  );
}

