import "package:wspace/core/helpers/constants/room_types.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_status.dart";
import "package:wspace/features/bookings/domain/entities/booking_target.dart";

/// Stand-In Content Drawn As Bones While The Real Data Loads.
abstract class BookingSkeletonData {
  static const BookingTarget target = BookingTarget(
    workspaceId: "",
    workspaceName: "اسم مساحة العمل",
    workspaceImageUrl: "",
    workspaceLocation: "المحافظة، المدينة",
    workspaceRating: 5,
    openHour: 9,
    closeHour: 21,
    offWeekdays: {},
    roomId: "",
    roomName: "اسم الغرفة",
    roomType: RoomTypes.private,
    seatLimit: 1,
    hourlyPrice: 50,
  );

  static Booking booking(int index) => Booking(
    code: "WSP-0000$index",
    workspaceId: "",
    workspaceName: "اسم مساحة العمل",
    workspaceImageUrl: "",
    workspaceLocation: "المحافظة، المدينة",
    workspaceRating: 5,
    roomId: "",
    roomName: "اسم الغرفة",
    roomType: RoomTypes.private,
    startTime: DateTime(2026),
    durationHours: 2,
    hourlyPrice: 50,
    totalPrice: 100,
    discountAmount: 0,
    promoCode: "",
    finalPrice: 100,
    status: BookingStatus.pending,
    paymentStatus: PaymentStatus.unpaid,
    slotIds: const [],
    seatLimit: 1,
  );
}
