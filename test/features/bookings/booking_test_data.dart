import "package:wspace/core/helpers/constants/room_types.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_draft.dart";
import "package:wspace/features/bookings/domain/entities/booking_schedule.dart";
import "package:wspace/features/bookings/domain/entities/booking_status.dart";
import "package:wspace/features/bookings/domain/entities/booking_target.dart";

/// A Friday Morning, Before The Test Workspace Opens.
final DateTime testNow = DateTime(2027, 1, 1, 8);

BookingTarget target({
  int openHour = 9,
  int closeHour = 13,
  int seatLimit = 1,
  double hourlyPrice = 50,
  Set<int> offWeekdays = const {},
  String roomType = RoomTypes.private,
}) => BookingTarget(
  workspaceId: "w1",
  workspaceName: "مساحة بنها",
  workspaceImageUrl: "",
  workspaceLocation: "القليوبية، بنها",
  workspaceRating: 4.5,
  openHour: openHour,
  closeHour: closeHour,
  offWeekdays: offWeekdays,
  roomId: "r1",
  roomName: "غرفة 1",
  roomType: roomType,
  seatLimit: seatLimit,
  hourlyPrice: hourlyPrice,
);

BookingSchedule schedule({
  int startHour = 10,
  int duration = 2,
  DateTime? date,
}) => BookingSchedule(
  date: date ?? DateTime(2027, 1, 1),
  startHour: startHour,
  durationHours: duration,
);

BookingDraft draft({BookingTarget? forTarget, BookingSchedule? at}) =>
    BookingDraft(target: forTarget ?? target(), schedule: at ?? schedule());

Booking booking({
  String code = "WSP-12345",
  BookingStatus status = BookingStatus.pending,
  PaymentStatus payment = PaymentStatus.unpaid,
  DateTime? start,
  int duration = 2,
  double discount = 0,
}) {
  final startTime = start ?? DateTime(2027, 1, 1, 10);
  final when = BookingSchedule(
    date: DateTime(startTime.year, startTime.month, startTime.day),
    startHour: startTime.hour,
    durationHours: duration,
  );
  return Booking(
    code: code,
    workspaceId: "w1",
    workspaceName: "مساحة بنها",
    workspaceImageUrl: "",
    workspaceLocation: "القليوبية، بنها",
    workspaceRating: 4.5,
    roomId: "r1",
    roomName: "غرفة 1",
    roomType: RoomTypes.private,
    startTime: startTime,
    durationHours: duration,
    hourlyPrice: 50,
    totalPrice: 50.0 * duration,
    discountAmount: discount,
    promoCode: discount > 0 ? "SAVE" : "",
    finalPrice: 50.0 * duration - discount,
    status: status,
    paymentStatus: payment,
    slotIds: when.slotIds,
    seatLimit: 1,
  );
}
