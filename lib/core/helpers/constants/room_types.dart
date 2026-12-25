/// Room Types Stored In `rooms.roomType` By The Admin App.
abstract class RoomTypes {
  static const String shared = "shared";
  static const String private = "private";
  static const String meeting = "meeting";

  static String label(String type) => switch (type) {
    shared => "مساحة مشتركة",
    meeting => "قاعة اجتماعات",
    _ => "غرفة خاصة",
  };

  /// Shared Rooms Are Booked By The Seat; Others Are Booked Whole.
  static bool isBookedBySeat(String type) => type == shared;
}
