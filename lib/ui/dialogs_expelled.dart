import 'package:flutter/material.dart';
import '../app_controller.dart';
import '../l10n.dart';
import 'ui_helpers.dart';

Future<void> openExpelledDialog(
  BuildContext context,
  AppController c,
  VoidCallback refresh,
) async {
  final lang = c.settings.languageCode;
  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        final list = c.expelledStudents;
        return AlertDialog(
          title: Text(tr(lang, 'expelledStudents')),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (list.isEmpty)
                    Text(tr(lang, 'noData'))
                  else
                    ...list.map((s) {
                      final p = c.preferredName(s);
                      final sec = c.secondaryNames(s);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(p),
                        subtitle: sec.isNotEmpty ? Text(sec) : null,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () async {
                                await c.restoreStudent(s);
                                setDialogState(() {});
                                refresh();
                              },
                              child: Text(tr(lang, 'restore')),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () async {
                                final ok = await showConfirmDialog(
                                  ctx,
                                  lang,
                                  tr(lang, 'delete'),
                                  tr(lang, 'deleteConfirm'),
                                );
                                if (ok) {
                                  await c.deleteStudent(s);
                                  setDialogState(() {});
                                  refresh();
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    }),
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
