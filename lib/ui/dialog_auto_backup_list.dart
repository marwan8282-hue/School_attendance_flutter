import 'package:flutter/material.dart';
import '../app_controller.dart';
import '../auto_backup.dart';
import '../l10n.dart';
import 'ui_helpers.dart';

Future<void> showAutoBackupListDialog(
  BuildContext context,
  AppController c,
  VoidCallback refresh,
) async {
  final lang = c.settings.languageCode;
  final entries = await AutoBackupService.list();

  if (!context.mounted) return;
  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) {
        return AlertDialog(
          title: const Text('Auto-backups'),
          content: SizedBox(
            width: 440,
            height: 380,
            child: entries.isEmpty
                ? const Center(
                    child: Text(
                      'No auto-backups yet.\nThey are created automatically when you tap "Save & Finish" in Finish Roll Call.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                  )
                : ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (_, i) {
                      final e = entries[i];
                      final dt = e.modifiedAt;
                      final label =
                          '${dt.year.toString().padLeft(4, '0')}-'
                          '${dt.month.toString().padLeft(2, '0')}-'
                          '${dt.day.toString().padLeft(2, '0')} '
                          '${dt.hour.toString().padLeft(2, '0')}:'
                          '${dt.minute.toString().padLeft(2, '0')}';
                      final sizeKb = (e.sizeBytes / 1024).toStringAsFixed(1);
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.history),
                        title: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        subtitle: Text('$sizeKb KB', style: const TextStyle(fontSize: 11)),
                        trailing: TextButton(
                          onPressed: () async {
                            final ok = await showConfirmDialog(
                              ctx,
                              lang,
                              'Restore auto-backup',
                              'Replace ALL current data with this backup from $label?\n\nThis cannot be undone.',
                            );
                            if (!ok) return;
                            final raw = await AutoBackupService.read(e.path);
                            if (raw == null || raw.isEmpty) return;
                            final restored = await c.restoreBackup(raw);
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            refresh();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    restored
                                        ? 'Auto-backup restored successfully'
                                        : 'Invalid auto-backup file',
                                  ),
                                ),
                              );
                            }
                          },
                          child: const Text('Restore'),
                        ),
                      );
                    },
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
