extension IntExtension on int {
  static const int _pairCount = 2;
  static const int _pluralLimit = 10;

  /// Arabic Hour Counts: "ساعة", "ساعتين", "3 ساعات", "11 ساعة".
  String get toArabicHoursText => switch (this) {
    1 => "ساعة",
    _pairCount => "ساعتين",
    <= _pluralLimit => "$this ساعات",
    _ => "$this ساعة",
  };
}
