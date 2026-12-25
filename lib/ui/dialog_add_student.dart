import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../app_controller.dart';
import '../l10n.dart';
import 'ui_helpers.dart';

Future<void> openAddStudentDialog(
  BuildContext context,
  AppController c,
  VoidCallback refresh, {
  String? preselectedGroupId,
}) async {
  final lang = c.settings.languageCode;
  final enCtrl = TextEditingController();
  final arCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final koCtrl = TextEditingController();
  String? selectedGroupId = preselectedGroupId ??
      (c.sortedGroups.isNotEmpty ? c.sortedGroups.first.id : null);
  String photoBase64 = '';

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(tr(lang, 'addStudent')),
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
                  onChanged: (v) => setDialogState(() => selectedGroupId = v),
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
              if (selectedGroupId == null) return;
              if (enCtrl.text.trim().isEmpty &&
                  arCtrl.text.trim().isEmpty &&
                  koCtrl.text.trim().isEmpty) {
                return;
              }
              await c.addStudent(
                nameEn: enCtrl.text,
                nameAr: arCtrl.text,
                nameKo: koCtrl.text,
                groupId: selectedGroupId!,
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