const Map<String, Map<String, String>> _extra = {
  'en': {
    'searchStudent': 'Search student by name...',
    'finishRollCall': 'Finish Roll Call',
    'rollCallSummary': 'Roll Call Summary',
    'saveAndFinish': 'Save & Finish',
    'savedRollCall': 'Roll call saved for this day.',
    'printDailyNow': 'Print Daily Report PDF',
    'photo': 'Photo',
    'remove': 'Remove',
    'expand': 'Show list',
    'collapse': 'Hide list',
    'quickPrint': 'Quick PDF',
  },
  'ar': {
    'searchStudent': 'ابحث عن طالب بالاسم...',
    'finishRollCall': 'إنهاء التفقد',
    'rollCallSummary': 'ملخص التفقد اليومي',
    'saveAndFinish': 'حفظ وإنهاء',
    'savedRollCall': 'تم حفظ سجل الدوام لهذا اليوم.',
    'printDailyNow': 'طباعة تقرير الغياب اليومي PDF',
    'photo': 'صورة',
    'remove': 'إزالة',
    'expand': 'عرض القائمة',
    'collapse': 'إخفاء القائمة',
    'quickPrint': 'طباعة سريعة PDF',
  },
  'ko': {
    'searchStudent': '이름으로 학생 검색...',
    'finishRollCall': '출석 마치기',
    'rollCallSummary': '출석 요약',
    'saveAndFinish': '저장 및 완료',
    'savedRollCall': '오늘 출석이 저장되었습니다.',
    'printDailyNow': '일일 보고서 PDF 인쇄',
    'photo': '사진',
    'remove': '제거',
    'expand': '목록 보기',
    'collapse': '목록 숨기기',
    'quickPrint': '빠른 PDF',
  },
};

String trExtra(String lang, String key) {
  final t = _extra[lang] ?? _extra['en']!;
  return t[key] ?? _extra['en']![key] ?? key;
}
