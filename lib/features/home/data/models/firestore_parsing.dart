import "package:cloud_firestore/cloud_firestore.dart";

/// Readers That Never Throw On Missing Or Wrong-Type Fields, Because Any
/// Client Or Admin Tool Can Write These Documents.
abstract class FirestoreParsing {
  static String string(Object? value) => value is String ? value.trim() : "";

  static double number(Object? value, {double fallback = 0}) =>
      value is num ? value.toDouble() : fallback;

  static int integer(Object? value) => value is num ? value.toInt() : 0;

  static bool boolean(Object? value) => value is bool && value;

  static List<String> stringList(Object? value) => value is List
      ? value.whereType<String>().where((item) => item.isNotEmpty).toList()
      : const [];

  static DateTime? dateTime(Object? value) => switch (value) {
    Timestamp() => value.toDate(),
    DateTime() => value,
    _ => null,
  };
}
