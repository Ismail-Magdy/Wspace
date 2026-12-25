import "package:equatable/equatable.dart";
import "package:wspace/features/bookings/domain/entities/booking_schedule.dart";
import "package:wspace/features/bookings/domain/entities/booking_status.dart";

class Booking extends Equatable {
  const Booking({
    required this.code,
    required this.workspaceId,
    required this.workspaceName,
    required this.workspaceImageUrl,
    required this.workspaceLocation,
    required this.workspaceRating,
    required this.roomId,
    required this.roomName,
    required this.roomType,
    required this.startTime,
    required this.durationHours,
    required this.hourlyPrice,
    required this.totalPrice,
    required this.discountAmount,
    required this.promoCode,
    required this.finalPrice,
    required this.status,
    required this.paymentStatus,
    required this.slotIds,
    required this.seatLimit,
  });

  /// The Booking Code, Like "WSP-48291". Also The Document Id.
  final String code;
  final String workspaceId;
  final String workspaceName;
  final String workspaceImageUrl;
  final String workspaceLocation;
  final double workspaceRating;
  final String roomId;
  final String roomName;
  final String roomType;
  final DateTime startTime;
  final int durationHours;
  final double hourlyPrice;
  final double totalPrice;
  final double discountAmount;
  final String promoCode;
  final double finalPrice;
  final BookingStatus status;
  final PaymentStatus paymentStatus;
  final List<String> slotIds;

  /// Bookings That Can Share One Hour Of The Room, Fixed At Booking Time.
  final int seatLimit;

  DateTime get endTime => startTime.add(Duration(hours: durationHours));

  bool get isPaid => paymentStatus == PaymentStatus.paid;

  BookingSchedule get schedule => BookingSchedule(
    date: DateTime(startTime.year, startTime.month, startTime.day),
    startHour: startTime.hour,
    durationHours: durationHours,
  );

  /// Upcoming Bookings Show In The First Tab; Everything Else Is Past.
  bool isUpcomingAt(DateTime now) => status.isActive && endTime.isAfter(now);

  /// Reschedule And Cancel Are Allowed Until The Booking Starts.
  bool canChangeAt(DateTime now) => status.isActive && startTime.isAfter(now);

  /// A Confirmed, Paid Booking Stays Confirmed When Moved; Anything Else
  /// Goes Back To The Admin For Confirmation.
  BookingStatus get statusAfterReschedule =>
      status == BookingStatus.confirmed && isPaid
      ? BookingStatus.confirmed
      : BookingStatus.pending;

  @override
  List<Object?> get props => [
    code,
    workspaceId,
    workspaceName,
    workspaceImageUrl,
    workspaceLocation,
    workspaceRating,
    roomId,
    roomName,
    roomType,
    startTime,
    durationHours,
    hourlyPrice,
    totalPrice,
    discountAmount,
    promoCode,
    finalPrice,
    status,
    paymentStatus,
    slotIds,
    seatLimit,
  ];
}
