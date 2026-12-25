import "package:equatable/equatable.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_draft.dart";
import "package:wspace/features/bookings/domain/entities/booking_schedule.dart";
import "package:wspace/features/bookings/domain/entities/booking_status.dart";
import "package:wspace/features/bookings/domain/entities/booking_target.dart";
import "package:wspace/features/bookings/domain/slot_availability.dart";

sealed class BookingScheduleState extends Equatable {
  const BookingScheduleState();

  @override
  List<Object?> get props => [];
}

class BookingScheduleLoading extends BookingScheduleState {
  const BookingScheduleLoading();
}

/// The Profile Lacks Data A Booking Needs, So The User Completes It First.
class BookingScheduleNeedsProfile extends BookingScheduleState {
  const BookingScheduleNeedsProfile();
}

class BookingScheduleFailure extends BookingScheduleState {
  const BookingScheduleFailure(this.message, {this.isOffline = false});

  final String message;
  final bool isOffline;

  @override
  List<Object?> get props => [message, isOffline];
}

class BookingScheduleLoaded extends BookingScheduleState {
  const BookingScheduleLoaded({
    required this.target,
    required this.dates,
    required this.selectedDate,
    required this.now,
    required this.durationHours,
    this.booking,
    this.occupancy,
    this.startHour,
    this.isSubmitting = false,
    this.message,
  });

  final BookingTarget target;

  /// The Booking Being Moved, Or Null For A New One.
  final Booking? booking;
  final List<DateTime> dates;
  final DateTime selectedDate;
  final DateTime now;

  /// Null While The Selected Day Is Loading.
  final Map<int, List<String>>? occupancy;
  final int? startHour;
  final int durationHours;
  final bool isSubmitting;

  /// Shown Once In A Snack Bar, Such As A Slot Taken While Choosing.
  final String? message;

  bool get isReschedule => booking != null;

  /// A Paid Booking Keeps Its Duration, Since The Amount Is Already Paid.
  bool get isDurationLocked => booking?.isPaid ?? false;

  /// A Moved Booking Keeps The Price It Was Booked At.
  double get hourlyPrice => booking?.hourlyPrice ?? target.hourlyPrice;

  double get totalPrice => hourlyPrice * durationHours;

  SlotAvailability? get availability {
    final hours = occupancy;
    return hours == null
        ? null
        : SlotAvailability(
            target: target,
            date: selectedDate,
            occupancy: hours,
            now: now,
            ignoredBookingCode: booking?.code,
          );
  }

  /// Longest Duration Bookable From The Chosen Hour.
  int get maxDuration {
    final hour = startHour;
    return hour == null ? 0 : availability?.maxDurationFrom(hour) ?? 0;
  }

  BookingSchedule? get schedule {
    final hour = startHour;
    return hour == null
        ? null
        : BookingSchedule(
            date: selectedDate,
            startHour: hour,
            durationHours: durationHours,
          );
  }

  bool get isUnchanged {
    final old = booking?.schedule;
    return old != null && old == schedule;
  }

  bool get canContinue {
    final hour = startHour;
    return hour != null &&
        !isSubmitting &&
        !isUnchanged &&
        (availability?.fits(hour, durationHours) ?? false);
  }

  BookingDraft? get draft {
    final chosen = schedule;
    return chosen == null || !canContinue
        ? null
        : BookingDraft(target: target, schedule: chosen);
  }

  BookingScheduleLoaded copyWith({
    DateTime? selectedDate,
    Map<int, List<String>>? occupancy,
    bool clearOccupancy = false,
    int? startHour,
    bool clearStartHour = false,
    int? durationHours,
    bool? isSubmitting,
    String? message,
  }) {
    return BookingScheduleLoaded(
      target: target,
      booking: booking,
      dates: dates,
      now: now,
      selectedDate: selectedDate ?? this.selectedDate,
      occupancy: clearOccupancy ? null : occupancy ?? this.occupancy,
      startHour: clearStartHour ? null : startHour ?? this.startHour,
      durationHours: durationHours ?? this.durationHours,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
    target,
    booking,
    dates,
    selectedDate,
    now,
    occupancy,
    startHour,
    durationHours,
    isSubmitting,
    message,
  ];
}

class BookingRescheduled extends BookingScheduleState {
  const BookingRescheduled({required this.schedule, required this.status});

  final BookingSchedule schedule;
  final BookingStatus status;

  @override
  List<Object?> get props => [schedule, status];
}
