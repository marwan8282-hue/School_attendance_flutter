import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../app_controller.dart';
import '../l10n.dart';
import 'dialog_auto_backup_list.dart';

Future<void> openBackupDialog(
  BuildContext context,
  AppController c,
  VoidCallback refresh,
) async {
  final lang = c.settings.languageCode;

  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(tr(lang, 'backupRestore')),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.save_alt, color: Colors.teal),
              title: Text(tr(lang, 'exportBackup')),
              onTap: () async {
                try {
                  final data = await c.exportBackup();
                  final bytes = Uint8List.fromList(utf8.encode(data));
                  final date = DateTime.now().toIso8601String().split('T').first;
                  await FilePicker.saveFile(
                    dialogTitle: 'Save Backup JSON',
                    fileName: 'attendance_backup_$date.json',
                    bytes: bytes,
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Backup saved successfully')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Save failed: $e')),
                    );
                  }
                }
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.restore, color: Colors.orange),
              title: Text(tr(lang, 'restoreBackup')),
              onTap: () async {
                try {
                  final files = await FilePicker.pickFiles(
                    dialogTitle: 'Choose Backup JSON',
                    type: FileType.custom,
                    allowedExtensions: ['json'],
                  );
                  if (files == null || files.isEmpty) return;
                  final file = files.first;
                  final bytes = await file.readAsBytes();
                  final raw = utf8.decode(bytes);
                  final ok = await c.restoreBackup(raw);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  refresh();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(ok ? 'Backup restored successfully' : 'Invalid backup file'),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Restore failed: $e')),
                    );
                  }
                }
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.history, color: Colors.teal),
              title: const Text('Auto-backups (local)'),
              subtitle: const Text('Saved automatically on Finish Roll Call'),
              onTap: () {
                Navigator.of(ctx).pop();
                showAutoBackupListDialog(context, c, refresh);
              },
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
