extension StringExtension on String? {
  bool get isNullOrEmpty => this == null || this!.trim().isEmpty;

  bool get isNotNullOrEmpty => !isNullOrEmpty;

  /// Minutes Since Midnight For A Clock Text Like "09:30 PM", As The Admin
  /// App Stores Working Hours. Null When The Text Is Not A Valid Time.
  int? get minutesOfDay {
    final match = RegExp(
      r"^\s*(\d{1,2}):(\d{2})\s*([AaPp][Mm])\s*$",
    ).firstMatch(this ?? "");
    if (match == null) {
      return null;
    }
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    const hoursPerHalfDay = 12;
    const minutesPerHour = 60;
    if (hour < 1 || hour > hoursPerHalfDay || minute >= minutesPerHour) {
      return null;
    }
    final isPm = match.group(3)!.toUpperCase() == "PM";
    final hour24 = (hour % hoursPerHalfDay) + (isPm ? hoursPerHalfDay : 0);
    return hour24 * minutesPerHour + minute;
  }
}
