import "package:wspace/core/helpers/constants/room_types.dart";

/// Chips Above The Room List. Filtering Runs On The Device.
enum RoomFilter {
  all(null),
  privateOffices(RoomTypes.private),
  meetingRooms(RoomTypes.meeting),
  sharedSpaces(RoomTypes.shared);

  const RoomFilter(this.roomType);

  final String? roomType;

  bool matches(String type) => roomType == null || roomType == type;
}
