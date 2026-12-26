import 'package:flutter/material.dart';
import '../app_controller.dart';
import '../auto_backup.dart';
import '../l10n.dart';
import '../l10n_extra.dart';
import '../logic.dart';
import '../pdf_reports.dart';

Future<void> openFinishRollCallDialog(
  BuildContext context,
  AppController c,
) async {
  final lang = c.settings.languageCode;
  final counts = c.dailyCounts();
  final dateStr = formatDate(c.selectedDate);

  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(trExtra(lang, 'rollCallSummary')),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dateStr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            Text('${tr(lang, 'present')}: ${counts['present'] ?? 0}'),
            Text('${tr(lang, 'absent')}: ${counts['absent'] ?? 0}'),
            Text('${tr(lang, 'excused')}: ${counts['excused'] ?? 0}'),
            Text('${tr(lang, 'unmarked')}: ${counts['unmarked'] ?? 0}'),
            const SizedBox(height: 10),
            Text(
              trExtra(lang, 'savedRollCall'),
              style: const TextStyle(color: Colors.teal, fontSize: 12),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(tr(lang, 'cancel')),
        ),
        TextButton.icon(
          onPressed: () async {
            await printDailyAbsenteePdf(
              groups: c.groups,
              students: c.students,
              attendance: c.attendance,
              date: c.selectedDate,
              settings: c.settings,
            );
          },
          icon: const Icon(Icons.print, size: 18),
          label: Text(trExtra(lang, 'printDailyNow')),
        ),
        FilledButton(
          onPressed: () async {
            try {
              final data = await c.exportBackup();
              await AutoBackupService.save(data);
            } catch (_) {}
            if (ctx.mounted) Navigator.of(ctx).pop();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(trExtra(lang, 'savedRollCall'))),
              );
            }
          },
          child: Text(trExtra(lang, 'saveAndFinish')),
        ),
      ],
    ),
  );
}
