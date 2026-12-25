import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'models.dart';
import 'logic.dart';
import 'l10n.dart';
import 'pdf_common.dart';
export 'pdf_reports_part2.dart';

Future<void> printStudentNamesPdf({
  required List<Group> groups,
  required List<Student> students,
  required AppSettings settings,
  String? groupIdFilter,
}) async {
  final lang = pdfLang(settings);
  final body = <pw.Widget>[];
  final active = students.where((s) => s.status == StudentStatus.active).toList();
  final sorted = [...groups]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  for (final g in sorted) {
    if (groupIdFilter != null && groupIdFilter.isNotEmpty && g.id != groupIdFilter) continue;
    final inG = active.where((s) => s.groupId == g.id).toList()
      ..sort((a, b) => prefName(a, lang).toLowerCase().compareTo(prefName(b, lang).toLowerCase()));
    body.add(pw.Padding(
      padding: const pw.EdgeInsets.only(top: 8, bottom: 4),
      child: pTxt(g.name, st: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
    ));
    for (final s in inG) {
      body.add(pw.Padding(
        padding: const pw.EdgeInsets.only(left: 10, bottom: 6),
        child: nameBlock(s, lang: lang),
      ));
    }
  }
  if (body.isEmpty) body.add(pTxt(tr(lang, 'noStudentsYet')));
  final doc = await buildPdf(settings: settings, title: tr(lang, 'studentNamesTitle'), body: body);
  await Printing.layoutPdf(onLayout: (_) async => doc.save());
}

Future<void> printAttendanceDateRangePdf({
  required List<Group> groups,
  required List<Student> students,
  required List<AttendanceRecord> attendance,
  required DateTime start,
  required DateTime end,
  required AppSettings settings,
  String? groupIdFilter,
}) async {
  final lang = pdfLang(settings);
  final startStr = formatDate(start);
  final endStr = formatDate(end);
  final body = <pw.Widget>[];
  final active = students.where((s) => s.status == StudentStatus.active).toList();
  final sorted = [...groups]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  body.add(pTxt('$startStr  -  $endStr', st: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)));
  body.add(pw.SizedBox(height: 8));

  for (final g in sorted) {
    if (groupIdFilter != null && groupIdFilter.isNotEmpty && g.id != groupIdFilter) continue;
    final inG = active.where((s) => s.groupId == g.id).toList();
    if (inG.isEmpty) continue;
    body.add(pw.Padding(
      padding: const pw.EdgeInsets.only(top: 10, bottom: 4),
      child: pTxt(g.name, st: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
    ));
    for (final s in inG) {
      int p = 0, a = 0, e = 0;
      final entries = <String>[];
      for (final r in attendance) {
        if (r.studentId != s.id) continue;
        if (r.date.compareTo(startStr) < 0 || r.date.compareTo(endStr) > 0) continue;
        if (r.status == AttendanceStatus.present) p++;
        if (r.status == AttendanceStatus.absent) a++;
        if (r.status == AttendanceStatus.excused) e++;
        entries.add('${r.date}: ${tr(lang, r.status.name)}');
      }
      body.add(pw.Padding(
        padding: const pw.EdgeInsets.only(left: 10, bottom: 8),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            nameBlock(s, lang: lang),
            pTxt('${tr(lang, 'present')}: $p  ${tr(lang, 'absent')}: $a  ${tr(lang, 'excused')}: $e  ${tr(lang, 'daysOffLabel')}: ${a + e}',
                st: const pw.TextStyle(fontSize: 10, color: PdfColors.blueGrey800)),
            if (entries.isEmpty)
              pTxt(tr(lang, 'noRecordedAttendance'), st: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600))
            else
              pTxt(entries.join(' | '), st: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
          ],
        ),
      ));
    }
  }
  final doc = await buildPdf(settings: settings, title: tr(lang, 'attendanceReportTitle'), body: body);
  await Printing.layoutPdf(onLayout: (_) async => doc.save());
}
