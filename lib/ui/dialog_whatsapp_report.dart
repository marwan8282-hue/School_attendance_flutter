import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_controller.dart';
import '../l10n.dart';
import '../logic.dart';
import '../models.dart';

Future<void> showWhatsAppReportDialog(
  BuildContext context,
  AppController c,
  Student s,
) async {
  final lang = c.settings.languageCode;
  if (s.parentPhone.trim().isEmpty) {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('No phone number'),
        content: const Text('Please add a parent phone number in Edit Student first.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(tr(lang, 'close')),
          ),
        ],
      ),
    );
    return;
  }

  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Send report for ${c.preferredName(s)}'),
      content: const SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Choose report period:'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            Navigator.of(ctx).pop();
            await _buildAndSend(context, c, s, ReportPeriod.today);
          },
          child: const Text('Today'),
        ),
        TextButton(
          onPressed: () async {
            Navigator.of(ctx).pop();
            await _buildAndSend(context, c, s, ReportPeriod.thisWeek);
          },
          child: const Text('This Week'),
        ),
        TextButton(
          onPressed: () async {
            Navigator.of(ctx).pop();
            await _buildAndSend(context, c, s, ReportPeriod.thisMonth);
          },
          child: const Text('This Month'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(tr(lang, 'cancel')),
        ),
      ],
    ),
  );
}

enum ReportPeriod { today, thisWeek, thisMonth }

Future<void> _buildAndSend(
  BuildContext context,
  AppController c,
  Student s,
  ReportPeriod period,
) async {
  final lang = c.settings.languageCode;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  DateTime start;
  DateTime end;
  String periodLabel;

  if (period == ReportPeriod.today) {
    start = today;
    end = today;
    periodLabel = 'Today';
  } else if (period == ReportPeriod.thisWeek) {
    // Monday of current week (or according to schoolDays)
    int diff = now.weekday - DateTime.monday;
    if (diff < 0) diff += 7;
    start = today.subtract(Duration(days: diff));
    end = today;
    periodLabel = 'This Week';
  } else {
    start = DateTime(now.year, now.month, 1);
    end = today;
    periodLabel = 'This Month';
  }

  final startStr = formatDate(start);
  final endStr = formatDate(end);

  final records = c.attendance
      .where((r) => r.studentId == s.id && r.date.compareTo(startStr) >= 0 && r.date.compareTo(endStr) <= 0)
      .toList()
    ..sort((a, b) => a.date.compareTo(b.date));

  final present = <String>[];
  final absent = <String>[];
  final excused = <String>[];
  for (final r in records) {
    if (r.status == AttendanceStatus.present) present.add(r.date);
    if (r.status == AttendanceStatus.absent) absent.add(r.date);
    if (r.status == AttendanceStatus.excused) excused.add(r.date);
  }

  final studentName = c.preferredName(s);
  final schoolName = c.settings.schoolName.trim();

  final buffer = StringBuffer();
  if (schoolName.isNotEmpty) buffer.writeln(schoolName);
  buffer.writeln('$studentName - $periodLabel');
  buffer.writeln('$startStr to $endStr');
  buffer.writeln('');
  buffer.writeln('Present (${present.length}): ${present.isEmpty ? '-' : present.join(', ')}');
  buffer.writeln('Absent (${absent.length}): ${absent.isEmpty ? '-' : absent.join(', ')}');
  buffer.writeln('Excused (${excused.length}): ${excused.isEmpty ? '-' : excused.join(', ')}');
  buffer.writeln('');
  buffer.writeln('Days off: ${absent.length + excused.length}');

  final message = buffer.toString();
  final encoded = Uri.encodeComponent(message);

  // Clean phone: remove spaces, dashes, parens; remove leading +
  String cleanPhone = s.parentPhone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
  if (cleanPhone.startsWith('+')) cleanPhone = cleanPhone.substring(1);

  // Ask: WhatsApp or SMS
  if (!context.mounted) return;
  await showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Send via'),
      content: Text(message, style: const TextStyle(fontSize: 12)),
      actions: [
        TextButton(
          onPressed: () async {
            Navigator.of(ctx).pop();
            final uri = Uri.parse('https://wa.me/$cleanPhone?text=$encoded');
            try {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            } catch (_) {}
          },
          child: const Text('WhatsApp'),
        ),
        TextButton(
          onPressed: () async {
            Navigator.of(ctx).pop();
            final uri = Uri.parse('sms:${s.parentPhone}?body=$encoded');
            try {
              await launchUrl(uri);
            } catch (_) {}
          },
          child: const Text('SMS'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(tr(lang, 'cancel')),
        ),
      ],
    ),
  );
}
