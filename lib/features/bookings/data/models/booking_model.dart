import "package:cloud_firestore/cloud_firestore.dart";
import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/core/firebase/firestore_parsing.dart";
import "package:wspace/core/helpers/constants/room_types.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_draft.dart";
import "package:wspace/features/bookings/domain/entities/booking_schedule.dart";
import "package:wspace/features/bookings/domain/entities/booking_status.dart";

abstract class BookingModel {
  static const double _defaultRating = 5;

  static Booking fromMap(String id, Map<String, dynamic> map) {
    String text(String key) => FirestoreParsing.string(map[key]);
    double number(String key) => FirestoreParsing.number(map[key]);
    final code = text(FirebaseConstants.fieldBookingCode);
    final start =
        FirestoreParsing.dateTime(map[FirebaseConstants.fieldStartTime]) ??
        DateTime.fromMillisecondsSinceEpoch(0);
    final end = FirestoreParsing.dateTime(map[FirebaseConstants.fieldEndTime]);
    var duration = FirestoreParsing.integer(
      map[FirebaseConstants.fieldDurationHours],
    );
    if (duration < 1 && end != null) {
      duration = end.difference(start).inHours;
    }
    final total = number(FirebaseConstants.fieldTotalPrice);
    final finalPrice = number(FirebaseConstants.fieldFinalPrice);
    final type = text(FirebaseConstants.fieldRoomType);
    final seatLimit = FirestoreParsing.integer(
      map[FirebaseConstants.fieldSeatLimit],
    );

    return Booking(
      code: code.isEmpty ? id : code,
      workspaceId: text(FirebaseConstants.fieldWorkspaceId),
      workspaceName: text(FirebaseConstants.fieldWorkspaceName),
      workspaceImageUrl: text(FirebaseConstants.fieldWorkspaceImageUrl),
      workspaceLocation: text(FirebaseConstants.fieldWorkspaceLocation),
      workspaceRating: FirestoreParsing.number(
        map[FirebaseConstants.fieldWorkspaceRating],
        fallback: _defaultRating,
      ),
      roomId: text(FirebaseConstants.fieldRoomId),
      roomName: text(FirebaseConstants.fieldRoomName),
      roomType: type.isEmpty ? RoomTypes.shared : type,
      startTime: start,
      durationHours: duration < 1 ? 1 : duration,
      hourlyPrice: number(FirebaseConstants.fieldHourlyPrice),
      totalPrice: total > 0 ? total : finalPrice,
      discountAmount: number(FirebaseConstants.fieldDiscountAmount),
      promoCode: text(FirebaseConstants.fieldPromoCode),
      finalPrice: finalPrice > 0 || total == 0 ? finalPrice : total,
      status: parseStatus(text(FirebaseConstants.fieldStatus)),
      paymentStatus: parsePayment(text(FirebaseConstants.fieldPaymentStatus)),
      slotIds: FirestoreParsing.stringList(map[FirebaseConstants.fieldSlotIds]),
      seatLimit: seatLimit < 1 ? 1 : seatLimit,
    );
  }

  /// Tolerates The Older Names "waiting" And "declined".
  static BookingStatus parseStatus(String value) =>
      switch (value.toLowerCase()) {
        FirebaseConstants.statusConfirmed => BookingStatus.confirmed,
        FirebaseConstants.statusCompleted => BookingStatus.completed,
        FirebaseConstants.statusCancelled ||
        "canceled" ||
        "declined" => BookingStatus.cancelled,
        _ => BookingStatus.pending,
      };

  static PaymentStatus parsePayment(String value) =>
      switch (value.toLowerCase()) {
        FirebaseConstants.paymentPaid => PaymentStatus.paid,
        FirebaseConstants.paymentRefunded => PaymentStatus.refunded,
        _ => PaymentStatus.unpaid,
      };

  static String statusValue(BookingStatus status) => switch (status) {
    BookingStatus.pending => FirebaseConstants.statusPending,
    BookingStatus.confirmed => FirebaseConstants.statusConfirmed,
    BookingStatus.completed => FirebaseConstants.statusCompleted,
    BookingStatus.cancelled => FirebaseConstants.statusCancelled,
  };

  /// A New Booking. Field Names Match What The Admin App Reads, And The
  /// Security Rules Check Every One Of Them.
  static Map<String, dynamic> toNewMap({
    required String code,
    required BookingDraft draft,
    required String userId,
    required String userName,
    required String userEmail,
    required String userPhone,
  }) {
    final target = draft.target;
    final schedule = draft.schedule;
    return {
      FirebaseConstants.fieldBookingCode: code,
      FirebaseConstants.fieldUserId: userId,
      FirebaseConstants.fieldUserName: userName,
      FirebaseConstants.fieldUserEmail: userEmail,
      FirebaseConstants.fieldUserPhone: userPhone,
      FirebaseConstants.fieldWorkspaceId: target.workspaceId,
      FirebaseConstants.fieldWorkspaceName: target.workspaceName,
      FirebaseConstants.fieldWorkspaceImageUrl: target.workspaceImageUrl,
      FirebaseConstants.fieldWorkspaceLocation: target.workspaceLocation,
      FirebaseConstants.fieldWorkspaceRating: target.workspaceRating,
      FirebaseConstants.fieldRoomId: target.roomId,
      FirebaseConstants.fieldRoomName: target.roomName,
      FirebaseConstants.fieldRoomType: target.roomType,
      FirebaseConstants.fieldSeatLimit: target.seatLimit,
      ...scheduleFields(schedule),
      FirebaseConstants.fieldHourlyPrice: target.hourlyPrice,
      FirebaseConstants.fieldTotalPrice: draft.totalPrice,
      FirebaseConstants.fieldDiscountAmount: draft.discountAmount,
      FirebaseConstants.fieldPromoCode: draft.promo?.code ?? "",
      FirebaseConstants.fieldFinalPrice: draft.finalPrice,
      FirebaseConstants.fieldStatus: FirebaseConstants.statusPending,
      FirebaseConstants.fieldPaymentStatus: FirebaseConstants.paymentUnpaid,
      FirebaseConstants.fieldCreatedAt: FieldValue.serverTimestamp(),
      FirebaseConstants.fieldUpdatedAt: FieldValue.serverTimestamp(),
    };
  }

  static Map<String, dynamic> scheduleFields(BookingSchedule schedule) => {
    FirebaseConstants.fieldStartTime: Timestamp.fromDate(schedule.startTime),
    FirebaseConstants.fieldEndTime: Timestamp.fromDate(schedule.endTime),
    FirebaseConstants.fieldDateKey: schedule.dateKey,
    FirebaseConstants.fieldStartHour: schedule.startHour,
    FirebaseConstants.fieldDurationHours: schedule.durationHours,
    FirebaseConstants.fieldSlotIds: schedule.slotIds,
  };
}
