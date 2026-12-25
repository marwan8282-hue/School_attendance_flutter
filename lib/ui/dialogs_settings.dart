import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../app_controller.dart';
import '../l10n.dart';
import '../models.dart';
import '../pin_lock.dart';
import 'settings_sections.dart';
import 'ui_helpers.dart';

Future<void> openSettingsDialog(
  BuildContext context,
  AppController c,
  VoidCallback refresh,
) async {
  final lang = c.settings.languageCode;
  final schoolCtrl = TextEditingController(text: c.settings.schoolName);
  final managerCtrl = TextEditingController(text: c.settings.managerName);
  final thresholdCtrl = TextEditingController(text: c.settings.expulsionThreshold.toString());
  int selectedBg = c.settings.appBgColor;
  String logoBase64 = c.settings.schoolLogoBase64;
  List<int> selectedDays = [...c.settings.schoolDays];
  bool hasPin = await PinService.hasPin();

  const presets = <int>[
    0xFFCFD8DC,
    0xFFBBDEFB,
    0xFFC8E6C9,
    0xFFFFE0B2,
    0xFFE1BEE7,
  ];

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(tr(lang, 'settings')),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(controller: schoolCtrl, decoration: InputDecoration(labelText: tr(lang, 'schoolName'))),
                TextField(controller: managerCtrl, decoration: InputDecoration(labelText: tr(lang, 'managerName'))),
                TextField(controller: thresholdCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: tr(lang, 'expulsionWarning'))),
                const SizedBox(height: 10),
                const Text('School Days', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final d in [1, 2, 3, 4, 5, 6, 7])
                      FilterChip(
                        label: Text(d == 1 ? 'Mon' : d == 2 ? 'Tue' : d == 3 ? 'Wed' : d == 4 ? 'Thu' : d == 5 ? 'Fri' : d == 6 ? 'Sat' : 'Sun'),
                        selected: selectedDays.contains(d),
                        onSelected: (v) {
                          setDialogState(() {
                            if (v) {
                              if (!selectedDays.contains(d)) selectedDays.add(d);
                            } else {
                              selectedDays.remove(d);
                            }
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(tr(lang, 'background'), style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: presets.map((col) {
                    final isSel = col == selectedBg;
                    return InkWell(
                      onTap: () => setDialogState(() => selectedBg = col),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Color(col),
                          shape: BoxShape.circle,
                          border: Border.all(color: isSel ? Colors.teal : Colors.grey.shade600, width: isSel ? 3 : 1),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 256, maxHeight: 256, imageQuality: 80);
                        if (picked != null) {
                          final bytes = await picked.readAsBytes();
                          logoBase64 = base64Encode(bytes);
                          setDialogState(() {});
                        }
                      },
                      icon: const Icon(Icons.image),
                      label: Text(tr(lang, 'chooseLogo')),
                    ),
                    if (logoBase64.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => setDialogState(() => logoBase64 = ''),
                        child: Text(tr(lang, 'removeLogo')),
                      ),
                    ],
                  ],
                ),
                if (logoBase64.isNotEmpty)
                  Padding(padding: const EdgeInsets.only(top: 6), child: buildLogoWidget(logoBase64, 48)),
                ClearDataSection(
                  c: c,
                  lang: lang,
                  onCleared: () {
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    refresh();
                  },
                ),
                LockSection(hasPin: hasPin, setHasPin: (v) => setDialogState(() => hasPin = v)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(tr(lang, 'cancel'))),
          FilledButton(
            onPressed: () async {
              final newThreshold = int.tryParse(thresholdCtrl.text.trim()) ?? 4;
              final s = AppSettings(
                schoolName: schoolCtrl.text.trim(),
                managerName: managerCtrl.text.trim(),
                appBgColor: selectedBg,
                schoolLogoBase64: logoBase64,
                languageCode: c.settings.languageCode,
                expulsionThreshold: newThreshold < 1 ? 1 : newThreshold,
                schoolDays: selectedDays.isEmpty ? [1, 2, 3, 4] : selectedDays,
              );
              await c.updateSettings(s);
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
