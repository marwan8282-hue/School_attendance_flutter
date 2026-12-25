import 'package:flutter/material.dart';
import '../app_controller.dart';
import '../l10n.dart';
import '../models.dart';
import 'dialogs_groups.dart';
import 'dialogs_students.dart';
import 'student_card.dart';

class GroupSection extends StatefulWidget {
  final AppController c;
  final Group group;
  final String lang;
  final Map<String, AttendanceStatus> map;
  final DateTime now;
  final String query;
  final VoidCallback refresh;

  const GroupSection({
    super.key,
    required this.c,
    required this.group,
    required this.lang,
    required this.map,
    required this.now,
    required this.query,
    required this.refresh,
  });

  @override
  State<GroupSection> createState() => _GroupSectionState();
}

class _GroupSectionState extends State<GroupSection> {
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final g = widget.group;
    final rawQ = widget.query.trim();
    final q = rawQ.toLowerCase();
    var list = c.activeStudentsInGroup(g.id);
    if (q.isNotEmpty) {
      list = list.where((s) {
        return s.nameEn.toLowerCase().contains(q) ||
            s.nameAr.contains(rawQ) ||
            s.nameKo.contains(rawQ);
      }).toList();
    }
    final collapsed = _collapsed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _collapsed = !_collapsed),
                  child: Row(
                    children: [
                      Icon(collapsed ? Icons.expand_more : Icons.expand_less),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          g.name,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text('(${list.length})', style: const TextStyle(color: Colors.black54)),
                    ],
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => openAddStudentDialog(
                  context,
                  c,
                  widget.refresh,
                  preselectedGroupId: g.id,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.list),
                onPressed: () => openGroupStudentsDialog(context, c, g),
              ),
            ],
          ),
        ),
        if (!collapsed) ...[
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Text(
                tr(widget.lang, 'noStudentsYet'),
                style: const TextStyle(color: Colors.black54),
              ),
            )
          else
            ...list.map((s) => buildStudentCard(
                  context: context,
                  c: c,
                  s: s,
                  lang: widget.lang,
                  status: widget.map[s.id],
                  now: widget.now,
                  refresh: widget.refresh,
                )),
        ],
        const SizedBox(height: 8),
      ],
    );
  }
}
