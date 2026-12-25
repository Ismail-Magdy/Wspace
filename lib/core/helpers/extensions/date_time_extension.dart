extension DateTimeExtension on DateTime {
  static const List<String> _months = [
    "يناير",
    "فبراير",
    "مارس",
    "أبريل",
    "مايو",
    "يونيو",
    "يوليو",
    "أغسطس",
    "سبتمبر",
    "أكتوبر",
    "نوفمبر",
    "ديسمبر",
  ];

  static const List<String> _weekdays = [
    "الإثنين",
    "الثلاثاء",
    "الأربعاء",
    "الخميس",
    "الجمعة",
    "السبت",
    "الأحد",
  ];

  String get arabicMonthName => _months[month - 1];

  String get arabicWeekdayName => _weekdays[weekday - 1];

  String get toArabicDate => "$day $arabicMonthName $year";

  String get toArabicTime {
    final period = hour >= 12 ? "م" : "ص";
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    final minuteStr = minute.toString().padLeft(2, "0");
    return "$hour12:$minuteStr $period";
  }

  String get toArabicDateTime => "$toArabicDate - $toArabicTime";

  /// Like "الخميس، 25 ديسمبر 2026".
  String get toArabicDayAndDate => "$arabicWeekdayName، $toArabicDate";

  /// "2026-12-25": The Day A Booking Belongs To, Used In Slot Ids.
  String get dateKey {
    final mm = month.toString().padLeft(2, "0");
    final dd = day.toString().padLeft(2, "0");
    return "$year-$mm-$dd";
  }

  DateTime get startOfDay => DateTime(year, month, day);

  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;
}
