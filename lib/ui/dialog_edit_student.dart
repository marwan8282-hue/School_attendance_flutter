import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../app_controller.dart';
import '../l10n.dart';
import '../models.dart';
import 'ui_helpers.dart';

Future<void> openEditStudentDialog(
  BuildContext context,
  AppController c,
  Student student,
  VoidCallback refresh,
) async {
  final lang = c.settings.languageCode;
  final enCtrl = TextEditingController(text: student.nameEn);
  final arCtrl = TextEditingController(text: student.nameAr);
  final koCtrl = TextEditingController(text: student.nameKo);
  final phoneCtrl = TextEditingController(text: student.parentPhone);

  String selectedGroupId = student.groupId;
  String photoBase64 = student.photoBase64;

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(tr(lang, 'editStudent')),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    buildAvatarWidget(photoBase64, 56),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await ImagePicker().pickImage(
                                source: ImageSource.gallery,
                                maxWidth: 256,
                                maxHeight: 256,
                                imageQuality: 80,
                              );
                              if (picked != null) {
                                final bytes = await picked.readAsBytes();
                                setDialogState(() => photoBase64 = base64Encode(bytes));
                              }
                            },
                            icon: const Icon(Icons.photo_camera, size: 18),
                            label: const Text('Photo'),
                          ),
                          if (photoBase64.isNotEmpty)
                            TextButton(
                              onPressed: () => setDialogState(() => photoBase64 = ''),
                              child: const Text('Remove'),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: enCtrl,
                  decoration: InputDecoration(labelText: tr(lang, 'englishName')),
                ),
                TextField(
                  controller: arCtrl,
                  decoration: InputDecoration(labelText: tr(lang, 'arabicName')),
                ),
                TextField(
                  controller: koCtrl,
                  decoration: InputDecoration(labelText: tr(lang, 'koreanName')),
                ),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Parent Phone (WhatsApp)',
                    hintText: '+96170123456',
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: selectedGroupId,
                  decoration: InputDecoration(labelText: tr(lang, 'group')),
                  items: c.sortedGroups
                      .map((g) => DropdownMenuItem(value: g.id, child: Text(g.name)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedGroupId = v ?? selectedGroupId),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(tr(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () async {
              await c.updateStudent(
                student,
                nameEn: enCtrl.text,
                nameAr: arCtrl.text,
                nameKo: koCtrl.text,
                groupId: selectedGroupId,
                photoBase64: photoBase64,
                parentPhone: phoneCtrl.text,
              );
              if (ctx.mounted) Navigator.of(ctx).pop();
              refresh();
            },
            child: Text(tr(lang, 'save')),
          ),
        ],
      ),
    ),
  );
}
