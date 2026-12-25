import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/core/firebase/firestore_parsing.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/constants/room_types.dart";
import "package:wspace/core/helpers/extensions/string_extension.dart";
import "package:wspace/features/bookings/domain/entities/booking_target.dart";

/// Builds A [BookingTarget] From The Workspace And Room Documents.
abstract class BookingTargetModel {
  static const int _defaultOpenHour = 9;
  static const int _defaultCloseHour = 23;
  static const double _defaultRating = 5;

  /// Off Days Are Stored As Arabic Day Names By The Admin App.
  static const Map<String, int> _weekdays = {
    "الإثنين": DateTime.monday,
    "الثلاثاء": DateTime.tuesday,
    "الأربعاء": DateTime.wednesday,
    "الخميس": DateTime.thursday,
    "الجمعة": DateTime.friday,
    "السبت": DateTime.saturday,
    "الأحد": DateTime.sunday,
  };

  static BookingTarget fromMaps({
    required String workspaceId,
    required Map<String, dynamic>? workspace,
    required String roomId,
    required Map<String, dynamic>? room,
    required DateTime now,
  }) {
    if (workspace == null ||
        room == null ||
        !FirestoreParsing.boolean(workspace[FirebaseConstants.fieldIsActive]) ||
        !FirestoreParsing.boolean(room[FirebaseConstants.fieldIsActive])) {
      throw const NotFoundFailure(
        "الغرفة دي مش متاحة للحجز حالياً",
        code: "room-unavailable",
      );
    }

    String text(Map<String, dynamic> map, String key) =>
        FirestoreParsing.string(map[key]);
    final gallery = FirestoreParsing.stringList(
      workspace[FirebaseConstants.fieldGalleryUrls],
    );
    final (openHour, closeHour) = _hours(
      text(workspace, FirebaseConstants.fieldOpenTime).minutesOfDay,
      text(workspace, FirebaseConstants.fieldCloseTime).minutesOfDay,
    );
    final rawType = text(room, FirebaseConstants.fieldRoomType);
    final type = rawType.isEmpty ? RoomTypes.shared : rawType;
    final capacity = FirestoreParsing.integer(
      room[FirebaseConstants.fieldCapacity],
    );

    return BookingTarget(
      workspaceId: workspaceId,
      workspaceName: text(workspace, FirebaseConstants.fieldName),
      workspaceImageUrl: gallery.isNotEmpty
          ? gallery.first
          : text(workspace, FirebaseConstants.fieldLogoUrl),
      workspaceLocation: [
        text(workspace, FirebaseConstants.fieldGovernorate),
        text(workspace, FirebaseConstants.fieldCity),
        text(workspace, FirebaseConstants.fieldAddress),
      ].where((part) => part.isNotEmpty).join("، "),
      workspaceRating: FirestoreParsing.number(
        workspace[FirebaseConstants.fieldRating],
        fallback: _defaultRating,
      ),
      openHour: openHour,
      closeHour: closeHour,
      offWeekdays: FirestoreParsing.stringList(
        workspace[FirebaseConstants.fieldOffDays],
      ).map((day) => _weekdays[day.trim()]).nonNulls.toSet(),
      roomId: roomId,
      roomName: text(room, FirebaseConstants.fieldName),
      roomType: type,
      seatLimit: RoomTypes.isBookedBySeat(type) && capacity > 1 ? capacity : 1,
      hourlyPrice: currentHourlyPrice(room, now),
    );
  }

  /// The Room Price With Its Discount When Active And Lower, The Same Rule
  /// The Security Rules Check.
  static double currentHourlyPrice(Map<String, dynamic> room, DateTime now) {
    final regular = FirestoreParsing.number(
      room[FirebaseConstants.fieldHourlyPrice],
    );
    final discounted = FirestoreParsing.number(
      room[FirebaseConstants.fieldDiscountedHourlyPrice],
    );
    final until = FirestoreParsing.dateTime(
      room[FirebaseConstants.fieldDiscountValidUntil],
    );
    final isActive =
        discounted > 0 &&
        discounted < regular &&
        (until == null || until.isAfter(now));
    return isActive ? discounted : regular;
  }

  /// Whole Bookable Hours. A Close Time At Or Before The Open Time Means The
  /// Workspace Stays Open Past Midnight, So Bookings Run Until Midnight.
  static (int, int) _hours(int? openMinutes, int? closeMinutes) {
    const perHour = AppConstants.minutesPerHour;
    if (openMinutes == null || closeMinutes == null) {
      return (_defaultOpenHour, _defaultCloseHour);
    }
    final open = (openMinutes / perHour).ceil();
    final close = closeMinutes <= openMinutes
        ? AppConstants.hoursPerDay
        : closeMinutes ~/ perHour;
    return close > open ? (open, close) : (_defaultOpenHour, _defaultCloseHour);
  }
}
