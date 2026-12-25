import "package:equatable/equatable.dart";

/// The Workspace And Room Being Booked, With What Pricing And Availability
/// Need.
class BookingTarget extends Equatable {
  const BookingTarget({
    required this.workspaceId,
    required this.workspaceName,
    required this.workspaceImageUrl,
    required this.workspaceLocation,
    required this.workspaceRating,
    required this.openHour,
    required this.closeHour,
    required this.offWeekdays,
    required this.roomId,
    required this.roomName,
    required this.roomType,
    required this.seatLimit,
    required this.hourlyPrice,
  });

  final String workspaceId;
  final String workspaceName;
  final String workspaceImageUrl;
  final String workspaceLocation;
  final double workspaceRating;

  /// First Bookable Hour (0-23).
  final int openHour;

  /// Hour The Workspace Closes (1-24). The Last Slot Starts One Hour Before.
  final int closeHour;

  /// `DateTime.weekday` Values The Workspace Is Closed On.
  final Set<int> offWeekdays;
  final String roomId;
  final String roomName;
  final String roomType;

  /// Bookings That Can Share One Hour: The Seats Of A Shared Room, Or One
  /// For A Room Booked Whole.
  final int seatLimit;

  /// The Price Per Hour Right Now, With Any Active Room Discount Applied.
  final double hourlyPrice;

  bool isOpenOn(DateTime date) => !offWeekdays.contains(date.weekday);

  @override
  List<Object?> get props => [
    workspaceId,
    workspaceName,
    workspaceImageUrl,
    workspaceLocation,
    workspaceRating,
    openHour,
    closeHour,
    offWeekdays,
    roomId,
    roomName,
    roomType,
    seatLimit,
    hourlyPrice,
  ];
}
