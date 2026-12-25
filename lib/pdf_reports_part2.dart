import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'models.dart';
import 'logic.dart';
import 'l10n.dart';
import 'pdf_common.dart';

Future<void> printDailyAbsenteePdf({
  required List<Group> groups,
  required List<Student> students,
  required List<AttendanceRecord> attendance,
  required DateTime date,
  required AppSettings settings,
}) async {
  final lang = pdfLang(settings);
  final dateStr = formatDate(date);
  final active = students.where((s) => s.status == StudentStatus.active).toList();
  final day = <String, AttendanceStatus>{};
  for (final r in attendance) {
    if (r.date == dateStr) day[r.studentId] = r.status;
  }
  int p = 0, a = 0, e = 0, u = 0;
  final abs = <Student>[];
  final exc = <Student>[];
  for (final s in active) {
    final st = day[s.id];
    if (st == AttendanceStatus.present) p++;
    else if (st == AttendanceStatus.absent) { a++; abs.add(s); }
    else if (st == AttendanceStatus.excused) { e++; exc.add(s); }
    else u++;
  }
  final body = <pw.Widget>[
    pTxt(dateStr, st: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
    pw.SizedBox(height: 6),
    pTxt('${tr(lang, 'present')}: $p  ${tr(lang, 'absent')}: $a  ${tr(lang, 'excused')}: $e  ${tr(lang, 'unmarked')}: $u'),
    pw.SizedBox(height: 12),
    pTxt(tr(lang, 'absent'), st: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
    pw.SizedBox(height: 4),
    if (abs.isEmpty) pTxt(tr(lang, 'noData')) else ...abs.map((s) => pw.Padding(padding: const pw.EdgeInsets.only(bottom: 4), child: nameBlock(s, lang: lang))),
    pw.SizedBox(height: 12),
    pTxt(tr(lang, 'excused'), st: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
    pw.SizedBox(height: 4),
    if (exc.isEmpty) pTxt(tr(lang, 'noData')) else ...exc.map((s) => pw.Padding(padding: const pw.EdgeInsets.only(bottom: 4), child: nameBlock(s, lang: lang))),
  ];
  final doc = await buildPdf(settings: settings, title: tr(lang, 'dailyAbsenteeTitle'), body: body);
  await Printing.layoutPdf(onLayout: (_) async => doc.save());
}

Future<void> printMonthlyGiftPdf({
  required List<Group> groups,
  required List<Student> students,
  required List<AttendanceRecord> attendance,
  required DateTime monthDate,
  required AppSettings settings,
  String? groupIdFilter,
}) async {
  final lang = pdfLang(settings);
  final active = students.where((s) => s.status == StudentStatus.active).toList();
  final sorted = [...groups]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  final gift = <String>[], back = <String>[], none = <String>[];
  final body = <pw.Widget>[
    pTxt(currentMonthPrefix(monthDate), st: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
    pw.SizedBox(height: 8),
  ];

  for (final g in sorted) {
    if (groupIdFilter != null && groupIdFilter.isNotEmpty && g.id != groupIdFilter) continue;
    final inG = active.where((s) => s.groupId == g.id).toList();
    if (inG.isEmpty) continue;
    body.add(pw.Padding(
      padding: const pw.EdgeInsets.only(top: 8, bottom: 4),
      child: pTxt(g.name, st: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
    ));
    for (final s in inG) {
      final days = countDaysOffThisMonth(records: attendance, studentId: s.id, monthDate: monthDate, enrolledAt: s.enrolledAt, schoolDays: settings.schoolDays);
      final marked = countMarkedSchoolDaysThisMonth(records: attendance, studentId: s.id, monthDate: monthDate, enrolledAt: s.enrolledAt, schoolDays: settings.schoolDays);
      final st = getGiftStatus(days, marked);
      final nm = prefName(s, lang);
      if (st == GiftStatus.gift) gift.add(nm);
      if (st == GiftStatus.backup) back.add(nm);
      if (st == GiftStatus.noGift) none.add(nm);
      body.add(pw.Padding(
        padding: const pw.EdgeInsets.only(left: 10, bottom: 6),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            nameBlock(s, lang: lang),
            pTxt('${tr(lang, 'daysOffLabel')}: $days  |  ${giftLbl(lang, st)}',
                st: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800)),
          ],
        ),
      ));
    }
  }

  body.add(pw.SizedBox(height: 12));
  body.add(pw.Divider());
  body.add(pw.SizedBox(height: 8));
  body.add(pTxt('${tr(lang, 'giftEligible')}: ${gift.isEmpty ? tr(lang, 'noData') : gift.join(', ')}'));
  body.add(pTxt('${tr(lang, 'backupList')}: ${back.isEmpty ? tr(lang, 'noData') : back.join(', ')}'));
  body.add(pTxt('${tr(lang, 'atRisk')}: ${none.isEmpty ? tr(lang, 'noData') : none.join(', ')}'));

  final doc = await buildPdf(settings: settings, title: tr(lang, 'monthlyGiftTitle'), body: body);
  await Printing.layoutPdf(onLayout: (_) async => doc.save());
}
