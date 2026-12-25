import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/features/bookings/domain/entities/booking_target.dart";

/// Which Start Hours And Durations Are Free On One Day, From The Codes Of
/// The Bookings Already Holding Each Hour.
class SlotAvailability {
  const SlotAvailability({
    required this.target,
    required this.date,
    required this.occupancy,
    required this.now,
    this.ignoredBookingCode,
  });

  final BookingTarget target;

  /// The Day At Midnight.
  final DateTime date;

  /// Hour To The Codes Of The Bookings Holding It.
  final Map<int, List<String>> occupancy;
  final DateTime now;

  /// The Booking Being Rescheduled; Its Own Hours Count As Free.
  final String? ignoredBookingCode;

  List<int> get startHours => [
    for (var hour = target.openHour; hour < target.closeHour; hour++) hour,
  ];

  bool isHourFree(int hour) {
    final holders = (occupancy[hour] ?? const <String>[]).where(
      (code) => code != ignoredBookingCode,
    );
    return holders.length < target.seatLimit;
  }

  bool canStartAt(int hour) {
    final start = DateTime(date.year, date.month, date.day, hour);
    return target.isOpenOn(date) &&
        hour >= target.openHour &&
        hour < target.closeHour &&
        start.isAfter(now) &&
        isHourFree(hour);
  }

  /// Longest Booking From [hour] Before A Taken Hour Or Closing Time. Zero
  /// When It Cannot Start There.
  int maxDurationFrom(int hour) {
    if (!canStartAt(hour)) {
      return 0;
    }
    var duration = 0;
    while (duration < AppConstants.maxBookingHours &&
        hour + duration < target.closeHour &&
        isHourFree(hour + duration)) {
      duration++;
    }
    return duration;
  }

  bool fits(int startHour, int durationHours) =>
      durationHours >= 1 && maxDurationFrom(startHour) >= durationHours;
}
