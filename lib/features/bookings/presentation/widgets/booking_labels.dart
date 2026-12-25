import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/extensions/date_time_extension.dart";
import "package:wspace/core/helpers/extensions/int_extension.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_schedule.dart";
import "package:wspace/features/bookings/domain/entities/booking_status.dart";

abstract class BookingLabels {
  /// "9:00 ص" For An Hour Of The Day.
  static String hour(int hour) =>
      DateTime.utc(0)
          .add(Duration(hours: hour % AppConstants.hoursPerDay))
          .toArabicTime;

  /// "9:00 ص - 11:00 ص".
  static String timeRange(DateTime start, DateTime end) =>
      "${start.toArabicTime} - ${end.toArabicTime}";

  static String scheduleTime(BookingSchedule schedule) =>
      timeRange(schedule.startTime, schedule.endTime);

  static String duration(int hours) => hours.toArabicHoursText;

  static String status(BookingStatus status) => switch (status) {
    BookingStatus.pending => "قيد الانتظار",
    BookingStatus.confirmed => "مؤكد",
    BookingStatus.completed => "مكتمل",
    BookingStatus.cancelled => "ملغي",
  };

  /// An Active Booking Whose Time Has Passed Reads As Ended Until The Admin
  /// Marks It.
  static String displayStatus(Booking booking, DateTime now) =>
      booking.status.isActive && !booking.endTime.isAfter(now)
      ? "منتهي"
      : status(booking.status);

  static String payment(PaymentStatus status) => switch (status) {
    PaymentStatus.unpaid => "لم يتم الدفع",
    PaymentStatus.paid => "مدفوع",
    PaymentStatus.refunded => "مسترد",
  };
}
