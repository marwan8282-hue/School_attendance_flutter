import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'models.dart';
import 'l10n.dart';

bool hasAr(String t) => RegExp(r'[\u0600-\u06FF]').hasMatch(t);
bool hasKo(String t) => RegExp(r'[\uAC00-\uD7AF\u1100-\u11FF\u3130-\u318F]').hasMatch(t);

String pdfLang(AppSettings s) {
  final c = s.languageCode;
  if (c == 'ar' || c == 'ko') return c;
  return 'en';
}

pw.Font? _regR, _regB, _arR, _arB, _koR, _koB;

Future<pw.Font> _loadFont(String path) async {
  final data = await rootBundle.load(path);
  return pw.Font.ttf(data);
}

pw.Widget pTxt(String s, {pw.TextStyle? st}) {
  final isAr = hasAr(s);
  final isKo = hasKo(s);
  final isBold = st?.fontWeight == pw.FontWeight.bold;

  pw.Font? font;
  if (isAr) {
    font = isBold ? _arB : _arR;
  } else if (isKo) {
    font = isBold ? _koB : _koR;
  } else {
    font = isBold ? _regB : _regR;
  }

  final style = (st ?? const pw.TextStyle()).copyWith(
    font: font,
    fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
  );

  final textWidget = pw.Text(
    s,
    style: style,
    textDirection: isAr ? pw.TextDirection.rtl : pw.TextDirection.ltr,
    textAlign: isAr ? pw.TextAlign.right : pw.TextAlign.left,
  );

  if (isAr) {
    return pw.SizedBox(
      width: double.infinity,
      child: pw.Align(
        alignment: pw.Alignment.centerRight,
        child: textWidget,
      ),
    );
  }
  return textWidget;
}

pw.MemoryImage? logoImg(String b) {
  if (b.trim().isEmpty) return null;
  try {
    final x = base64Decode(b);
    return x.isEmpty ? null : pw.MemoryImage(Uint8List.fromList(x));
  } catch (_) {
    return null;
  }
}

String prefName(Student s, String lang) {
  if (lang == 'ar' && s.nameAr.trim().isNotEmpty) return s.nameAr.trim();
  if (lang == 'ko' && s.nameKo.trim().isNotEmpty) return s.nameKo.trim();
  if (s.nameEn.trim().isNotEmpty) return s.nameEn.trim();
  if (s.nameAr.trim().isNotEmpty) return s.nameAr.trim();
  if (s.nameKo.trim().isNotEmpty) return s.nameKo.trim();
  return '';
}

String giftLbl(String lang, GiftStatus st) {
  if (st == GiftStatus.gift) return tr(lang, 'gift');
  if (st == GiftStatus.backup) return tr(lang, 'backup');
  if (st == GiftStatus.noGift) return tr(lang, 'noGift');
  return tr(lang, 'insufficientData');
}

pw.Widget nameBlock(Student s, {String lang = 'en'}) {
  final en = s.nameEn.trim();
  final ar = s.nameAr.trim();
  final ko = s.nameKo.trim();
  final order = <String>[];

  if (lang == 'ar') {
    if (ar.isNotEmpty) order.add(ar);
    if (en.isNotEmpty) order.add(en);
    if (ko.isNotEmpty) order.add(ko);
  } else if (lang == 'ko') {
    if (ko.isNotEmpty) order.add(ko);
    if (en.isNotEmpty) order.add(en);
    if (ar.isNotEmpty) order.add(ar);
  } else {
    if (en.isNotEmpty) order.add(en);
    if (ar.isNotEmpty) order.add(ar);
    if (ko.isNotEmpty) order.add(ko);
  }

  return pw.Column(
    crossAxisAlignment:
        lang == 'ar' ? pw.CrossAxisAlignment.end : pw.CrossAxisAlignment.start,
    children: [
      for (int i = 0; i < order.length; i++)
        pTxt(
          order[i],
          st: i == 0
              ? pw.TextStyle(fontSize: 12.5, fontWeight: pw.FontWeight.bold)
              : const pw.TextStyle(fontSize: 10.5, color: PdfColors.grey800),
        ),
    ],
  );
}

Future<pw.Document> buildPdf({
  required AppSettings settings,
  required String title,
  required List<pw.Widget> body,
}) async {
  final regR = await _loadFont('assets/fonts/NotoSans-Regular.ttf');
  final regB = await _loadFont('assets/fonts/NotoSans-Bold.ttf');
  final arR = await _loadFont('assets/fonts/Amiri-Regular.ttf');
  final arB = await _loadFont('assets/fonts/Amiri-Bold.ttf');
  final koR = await _loadFont('assets/fonts/NanumGothic-Regular.ttf');
  final koB = await _loadFont('assets/fonts/NanumGothic-Bold.ttf');

  _regR = regR;
  _regB = regB;
  _arR = arR;
  _arB = arB;
  _koR = koR;
  _koB = koB;

  final logo = logoImg(settings.schoolLogoBase64);
  final lang = pdfLang(settings);
  final d = pw.Document();

  d.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(28),
    theme: pw.ThemeData.withFont(
      base: regR,
      bold: regB,
      fontFallback: [arR, koR],
    ),
    build: (ctx) => [
      if (logo != null ||
          settings.schoolName.trim().isNotEmpty ||
          settings.managerName.trim().isNotEmpty) ...[
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            if (logo != null)
              pw.Padding(
                padding: const pw.EdgeInsets.only(right: 12),
                child: pw.Image(logo, width: 44, height: 44),
              ),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: lang == 'ar'
                    ? pw.CrossAxisAlignment.end
                    : pw.CrossAxisAlignment.start,
                children: [
                  if (settings.schoolName.trim().isNotEmpty)
                    pTxt(
                      settings.schoolName.trim(),
                      st: pw.TextStyle(
                        fontSize: 15,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  if (settings.managerName.trim().isNotEmpty)
                    pTxt(
                      settings.managerName.trim(),
                      st: const pw.TextStyle(
                        fontSize: 11,
                        color: PdfColors.grey700,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Divider(),
        pw.SizedBox(height: 8),
      ],
      pTxt(
        title,
        st: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
      ),
      pw.SizedBox(height: 14),
      ...body,
    ],
  ));
  return d;
}
