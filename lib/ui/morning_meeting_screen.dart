import 'package:flutter/material.dart';
import '../app_controller.dart';
import '../l10n.dart';
import '../l10n_extra.dart';
import '../logic.dart';
import '../models.dart';
import 'dialogs_alarms.dart';
import 'dialogs_backup.dart';
import 'dialogs_expelled.dart';
import 'dialogs_groups.dart';
import 'dialogs_language.dart';
import 'dialogs_pdf.dart';
import 'dialogs_settings.dart';
import 'dialogs_students.dart';
import 'group_section.dart';
import 'roll_call_dialog.dart';
import 'ui_helpers.dart';

class MorningMeetingScreen extends StatefulWidget {
  final AppController controller;
  const MorningMeetingScreen({super.key, required this.controller});
  @override
  State<MorningMeetingScreen> createState() => _MorningMeetingScreenState();
}

class _MorningMeetingScreenState extends State<MorningMeetingScreen> {
  AppController get c => widget.controller;
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  bool _watchExpanded = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: c.selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      c.setSelectedDate(picked);
      refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = c.settings.languageCode;
    final rtl = isRtlLanguage(lang);
    final bg = Color(c.settings.appBgColor);
    final cardColor = Color.lerp(bg, Colors.white, 0.55)!;
    final counts = c.dailyCounts();
    final map = c.attendanceForSelectedDate();
    final now = DateTime.now();

    final gift = <String>[], backup = <String>[], noGift = <String>[], insuf = <String>[];
    for (final s in c.activeStudents) {
      final st = c.giftStatusFor(s, now);
      final n = c.preferredName(s);
      if (st == GiftStatus.gift) {
        gift.add(n);
      } else if (st == GiftStatus.backup) {
        backup.add(n);
      } else if (st == GiftStatus.noGift) {
        noGift.add(n);
      } else {
        insuf.add(n);
      }
    }
    String fmt(List<String> l) => l.isEmpty ? tr(lang, 'noData') : l.join(', ');

    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          foregroundColor: Colors.black87,
          elevation: 0,
          title: Row(
            children: [
              if (c.settings.schoolLogoBase64.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: buildLogoWidget(c.settings.schoolLogoBase64, 32),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      c.settings.schoolName.trim().isNotEmpty
                          ? c.settings.schoolName.trim()
                          : tr(lang, 'appTitle'),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16),
                    ),
                    if (c.settings.managerName.trim().isNotEmpty)
                      Text(
                        c.settings.managerName.trim(),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.language),
              onPressed: () => openLanguageDialog(context, c, refresh),
            ),
            IconButton(
              icon: const Icon(Icons.alarm),
              onPressed: () => showAlarmsDialog(context),
            ),
            IconButton(
              icon: const Icon(Icons.person_off_outlined),
              onPressed: () => openExpelledDialog(context, c, refresh),
            ),
            IconButton(
              icon: const Icon(Icons.cloud_upload_outlined),
              onPressed: () => openBackupDialog(context, c, refresh),
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => openSettingsDialog(context, c, refresh),
            ),
            IconButton(
              icon: const Icon(Icons.print),
              onPressed: () => openPdfDialog(context, c),
            ),
            IconButton(
              icon: const Icon(Icons.folder_outlined),
              onPressed: () => openManageGroupsDialog(context, c, refresh),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => openAddStudentDialog(context, c, refresh),
          child: const Text('+', style: TextStyle(fontSize: 26)),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: cardColor,
                elevation: 0,
                child: InkWell(
                  onTap: () => setState(() => _watchExpanded = !_watchExpanded),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                tr(lang, 'whoToWatch'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            Icon(_watchExpanded ? Icons.expand_less : Icons.expand_more),
                          ],
                        ),
                        if (_watchExpanded) ...[
                          const SizedBox(height: 6),
                          _line(Colors.green, '${tr(lang, 'giftEligible')}: ${fmt(gift)}'),
                          _line(Colors.amber.shade700, '${tr(lang, 'backupList')}: ${fmt(backup)}'),
                          _line(Colors.red, '${tr(lang, 'atRisk')}: ${fmt(noGift)}'),
                          _line(Colors.grey, '${tr(lang, 'insufficientData')}: ${fmt(insuf)}'),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                color: cardColor,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.chevron_left),
                            onPressed: () {
                              c.setSelectedDate(c.selectedDate.subtract(const Duration(days: 1)));
                              refresh();
                            },
                          ),
                          Expanded(
                            child: TextButton.icon(
                              onPressed: _pickDate,
                              icon: const Icon(Icons.calendar_today, size: 18),
                              label: Text(
                                formatDate(c.selectedDate),
                                style: const TextStyle(fontSize: 15),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.chevron_right),
                            onPressed: () {
                              c.setSelectedDate(c.selectedDate.add(const Duration(days: 1)));
                              refresh();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 14,
                        runSpacing: 4,
                        alignment: WrapAlignment.center,
                        children: [
                          Text('${tr(lang, 'present')}: ${counts['present'] ?? 0}'),
                          Text('${tr(lang, 'absent')}: ${counts['absent'] ?? 0}'),
                          Text('${tr(lang, 'excused')}: ${counts['excused'] ?? 0}'),
                          Text('${tr(lang, 'unmarked')}: ${counts['unmarked'] ?? 0}'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: trExtra(lang, 'searchStudent'),
                  filled: true,
                  fillColor: cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 12),
              if (c.activeStudents.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(tr(lang, 'noStudentsYet'), textAlign: TextAlign.center),
                )
              else
                ...c.sortedGroups.map(
                  (g) => GroupSection(
                    c: c,
                    group: g,
                    lang: lang,
                    map: map,
                    now: now,
                    query: _query,
                    refresh: refresh,
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => openFinishRollCallDialog(context, c),
                icon: const Icon(Icons.check_circle_outline),
                label: Text(trExtra(lang, 'finishRollCall')),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _line(Color col, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 6),
              child: Icon(Icons.circle, size: 10, color: col),
            ),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
          ],
        ),
      );
}

