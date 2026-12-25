import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_draft.dart";
import "package:wspace/features/bookings/domain/entities/booking_schedule.dart";
import "package:wspace/features/bookings/domain/entities/booking_target.dart";
import "package:wspace/features/bookings/domain/entities/promo_code.dart";

abstract class BookingRepository {
  Future<AppResult<BookingTarget>> getTarget({
    required String workspaceId,
    required String roomId,
  });

  /// Hour To The Codes Of The Bookings Holding It On [date], Updating Live
  /// As Other Users Book.
  Stream<AppResult<Map<int, List<String>>>> watchOccupancy({
    required String workspaceId,
    required String roomId,
    required DateTime date,
  });

  /// Whether The User's Name, Phone, And Governorate Are Set, Which A
  /// Booking Needs.
  Future<AppResult<bool>> isProfileComplete();

  /// Null When No Promo Code Has This Text.
  Future<AppResult<PromoCode?>> findPromoCode(String code);

  /// Writes The Booking And Holds Its Hours In One Transaction, Failing With
  /// A Conflict When An Hour Was Taken Meanwhile.
  Future<AppResult<Booking>> createBooking(BookingDraft draft);

  Future<AppResult<Booking>> getBooking(String code);

  Future<AppResult<void>> rescheduleBooking({
    required Booking booking,
    required BookingSchedule schedule,
  });

  Future<AppResult<void>> cancelBooking(Booking booking);

  /// The User's Bookings, Newest Start First, Updating Live.
  Stream<AppResult<List<Booking>>> watchMyBookings();

  Stream<AppResult<Booking>> watchBooking(String code);
}
