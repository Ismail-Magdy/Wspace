extension DateTimeExtension on DateTime {
  String get toArabicDate {
    const months = [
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
    return "$day ${months[month - 1]} $year";
  }

  String get toArabicTime {
    final period = hour >= 12 ? "م" : "ص";
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    final minuteStr = minute.toString().padLeft(2, "0");
    return "$hour12:$minuteStr $period";
  }

  String get toArabicDateTime => "$toArabicDate - $toArabicTime";
}
