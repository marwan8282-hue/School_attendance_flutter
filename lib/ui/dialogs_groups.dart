import 'package:flutter/material.dart';
import '../app_controller.dart';
import '../l10n.dart';
import '../models.dart';
import 'ui_helpers.dart';

Future<void> openManageGroupsDialog(
  BuildContext context,
  AppController c,
  VoidCallback refresh,
) async {
  final lang = c.settings.languageCode;
  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        final groups = c.sortedGroups;
        return AlertDialog(
          title: Text(tr(lang, 'manageGroups')),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...groups.map((g) => ListTile(
                        title: Text(g.name),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () async {
                                final ctrl = TextEditingController(text: g.name);
                                final newName = await showDialog<String>(
                                  context: ctx,
                                  builder: (dctx) => AlertDialog(
                                    title: Text(tr(lang, 'groupName')),
                                    content: TextField(controller: ctrl),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.of(dctx).pop(),
                                        child: Text(tr(lang, 'cancel')),
                                      ),
                                      FilledButton(
                                        onPressed: () => Navigator.of(dctx).pop(ctrl.text),
                                        child: Text(tr(lang, 'save')),
                                      ),
                                    ],
                                  ),
                                );
                                if (newName != null && newName.trim().isNotEmpty) {
                                  await c.renameGroup(g, newName);
                                  setDialogState(() {});
                                  refresh();
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                if (groups.length <= 1) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    const SnackBar(content: Text('Cannot delete the last group')),
                                  );
                                  return;
                                }
                                final hasStudents = c.groupHasStudents(g.id);
                                final target = groups.firstWhere((x) => x.id != g.id);
                                final msg = hasStudents
                                    ? 'Delete "${g.name}" and move its students to "${target.name}"?'
                                    : 'Delete "${g.name}"?';
                                final ok = await showConfirmDialog(ctx, lang, tr(lang, 'delete'), msg);
                                if (!ok) return;
                                if (hasStudents) {
                                  final toMove = c.students.where((s) => s.groupId == g.id).toList();
                                  for (final s in toMove) {
                                    await c.updateStudent(
                                      s,
                                      nameEn: s.nameEn,
                                      nameAr: s.nameAr,
                                      nameKo: s.nameKo,
                                      groupId: target.id,
                                    );
                                  }
                                }
                                await c.deleteGroup(g);
                                setDialogState(() {});
                                refresh();
                              },
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton.icon(
                      onPressed: () async {
                        final ctrl = TextEditingController();
                        final newName = await showDialog<String>(
                          context: ctx,
                          builder: (dctx) => AlertDialog(
                            title: Text(tr(lang, 'addGroup')),
                            content: TextField(
                              controller: ctrl,
                              decoration: InputDecoration(labelText: tr(lang, 'groupName')),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(dctx).pop(),
                                child: Text(tr(lang, 'cancel')),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.of(dctx).pop(ctrl.text),
                                child: Text(tr(lang, 'save')),
                              ),
                            ],
                          ),
                        );
                        if (newName != null && newName.trim().isNotEmpty) {
                          await c.addGroup(newName);
                          setDialogState(() {});
                          refresh();
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: Text(tr(lang, 'addGroup')),
                    ),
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

Future<void> openGroupStudentsDialog(
  BuildContext context,
  AppController c,
  Group group,
) async {
  final lang = c.settings.languageCode;
  final list = c.activeStudentsInGroup(group.id);
  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(group.name),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (list.isEmpty)
                Text(tr(lang, 'noStudentsYet'))
              else
                ...list.map((s) {
                  final p = c.preferredName(s);
                  final sec = c.secondaryNames(s);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p, style: const TextStyle(fontWeight: FontWeight.w600)),
                        if (sec.isNotEmpty)
                          Text(sec, style: const TextStyle(fontSize: 12, color: Colors.black54)),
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
    ),
  );
}

