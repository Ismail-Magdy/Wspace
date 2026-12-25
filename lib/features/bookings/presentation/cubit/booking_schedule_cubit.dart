import "dart:async";

import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/extensions/date_time_extension.dart";
import "package:wspace/core/routing/route_arguments.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_target.dart";
import "package:wspace/features/bookings/domain/use_cases/check_booking_profile_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/get_booking_target_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/get_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/reschedule_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/watch_room_occupancy_use_case.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_schedule_state.dart";

/// Picks A Day, Start Hour, And Duration For A New Booking Or A Reschedule.
/// The Taken Hours Of The Chosen Day Update Live, So A Time Someone Else
/// Just Booked Turns Unavailable Without Leaving The Screen.
class BookingScheduleCubit extends Cubit<BookingScheduleState> {
  BookingScheduleCubit(
    this._getTarget,
    this._getBooking,
    this._watchOccupancy,
    this._reschedule,
    this._checkProfile, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const BookingScheduleLoading());

  final GetBookingTargetUseCase _getTarget;
  final GetBookingUseCase _getBooking;
  final WatchRoomOccupancyUseCase _watchOccupancy;
  final RescheduleBookingUseCase _reschedule;
  final CheckBookingProfileUseCase _checkProfile;
  final DateTime Function() _clock;

  StreamSubscription<AppResult<Map<int, List<String>>>>? _occupancySubscription;

  static const String _slotLost =
      "الميعاد اللي اخترته اتحجز دلوقتي، اختار ميعاد تاني";
  static const String _durationShortened =
      "جزء من المدة اللي اخترتها اتحجز، فقللناها للمتاح";

  Future<void> load(BookingScheduleArgs args) async {
    emit(const BookingScheduleLoading());

    // A New Booking Waits For A Complete Profile. If The Check Itself
    // Fails, Confirming Checks Again Before Anything Is Written.
    if (!args.isReschedule) {
      final profile = await _checkProfile(const NoParams());
      if (isClosed) {
        return;
      }
      if (profile case AppSuccess(data: false)) {
        return emit(const BookingScheduleNeedsProfile());
      }
    }

    Booking? booking;
    final code = args.bookingId;
    if (code != null) {
      final result = await _getBooking(code);
      if (isClosed) {
        return;
      }
      switch (result) {
        case AppFailure(:final failure):
          return _fail(failure);
        case AppSuccess(:final data) when !data.canChangeAt(_clock()):
          return emit(
            const BookingScheduleFailure("مينفعش تغيّر موعد الحجز ده"),
          );
        case AppSuccess(:final data):
          booking = data;
      }
    }

    final result = await _getTarget(
      GetBookingTargetParams(
        workspaceId: booking?.workspaceId ?? args.workspaceId,
        roomId: booking?.roomId ?? args.roomId,
      ),
    );
    if (isClosed) {
      return;
    }
    switch (result) {
      case AppFailure(:final failure):
        _fail(failure);
      case AppSuccess(:final data):
        _start(data, booking);
    }
  }

  void _start(BookingTarget target, Booking? booking) {
    final now = _clock();
    final today = now.startOfDay;
    final dates = [
      for (var i = 0; i < AppConstants.bookingWindowDays; i++)
        DateTime(today.year, today.month, today.day + i),
    ];
    final bookedDay = booking?.startTime.startOfDay;
    final hasBookedDay =
        bookedDay != null && dates.any((date) => date.isSameDay(bookedDay));
    final firstOpenDay = dates.firstWhere(
      (date) =>
          target.isOpenOn(date) &&
          DateTime(
            date.year,
            date.month,
            date.day,
            target.closeHour - 1,
          ).isAfter(now),
      orElse: () => dates.first,
    );

    emit(
      BookingScheduleLoaded(
        target: target,
        booking: booking,
        dates: dates,
        now: now,
        selectedDate: hasBookedDay ? bookedDay : firstOpenDay,
        startHour: hasBookedDay ? booking?.startTime.hour : null,
        durationHours: booking?.durationHours ?? 1,
      ),
    );
    _watchSelectedDay();
  }

  void selectDate(DateTime date) {
    final current = state;
    if (current is! BookingScheduleLoaded ||
        current.selectedDate.isSameDay(date)) {
      return;
    }
    final booked = current.booking?.startTime;
    final backToBookedDay = booked != null && booked.isSameDay(date);
    emit(
      current.copyWith(
        selectedDate: date.startOfDay,
        clearOccupancy: true,
        startHour: backToBookedDay ? booked.hour : null,
        clearStartHour: !backToBookedDay,
      ),
    );
    _watchSelectedDay();
  }

  void selectStartHour(int hour) {
    final current = state;
    if (current is! BookingScheduleLoaded ||
        !(current.availability?.canStartAt(hour) ?? false)) {
      return;
    }
    final max = current.availability!.maxDurationFrom(hour);
    final duration = current.isDurationLocked
        ? current.durationHours
        : current.durationHours.clamp(1, max);
    emit(current.copyWith(startHour: hour, durationHours: duration));
  }

  void selectDuration(int hours) {
    final current = state;
    if (current is! BookingScheduleLoaded || current.isDurationLocked) {
      return;
    }
    final hour = current.startHour;
    if (hour != null && hours > current.maxDuration) {
      return;
    }
    emit(current.copyWith(durationHours: hours));
  }

  Future<void> submitReschedule() async {
    final current = state;
    if (current is! BookingScheduleLoaded) {
      return;
    }
    final booking = current.booking;
    final schedule = current.schedule;
    if (booking == null || schedule == null || !current.canContinue) {
      return;
    }

    emit(current.copyWith(isSubmitting: true));
    final result = await _reschedule(
      RescheduleBookingParams(booking: booking, schedule: schedule),
    );
    if (isClosed) {
      return;
    }
    final latest = state;
    switch (result) {
      case AppSuccess():
        emit(
          BookingRescheduled(
            schedule: schedule,
            status: booking.statusAfterReschedule,
          ),
        );
        // The Day's Hours Are No Longer Needed
        unawaited(_occupancySubscription?.cancel());
      case AppFailure(:final failure) when latest is BookingScheduleLoaded:
        emit(latest.copyWith(isSubmitting: false, message: failure.message));
      case AppFailure():
        break;
    }
  }

  void _watchSelectedDay() {
    final current = state;
    if (current is! BookingScheduleLoaded) {
      return;
    }
    final date = current.selectedDate;
    unawaited(_occupancySubscription?.cancel());
    _occupancySubscription =
        _watchOccupancy(
          WatchRoomOccupancyParams(
            workspaceId: current.target.workspaceId,
            roomId: current.target.roomId,
            date: date,
          ),
        ).listen((result) {
          final latest = state;
          if (isClosed ||
              latest is! BookingScheduleLoaded ||
              !latest.selectedDate.isSameDay(date)) {
            return;
          }
          switch (result) {
            case AppSuccess(:final data):
              _applyOccupancy(latest, data);
            case AppFailure(:final failure):
              // Keep What Is Shown; Without Data, Nothing Can Be Picked
              emit(
                latest.copyWith(
                  occupancy: latest.occupancy ?? const {},
                  message: failure.message,
                ),
              );
          }
        });
  }

  /// Keeps The Choice Valid When Other Bookings Arrive.
  void _applyOccupancy(
    BookingScheduleLoaded current,
    Map<int, List<String>> occupancy,
  ) {
    final updated = current.copyWith(occupancy: occupancy);
    final hour = updated.startHour;
    if (hour == null ||
        updated.availability!.fits(hour, updated.durationHours)) {
      return emit(updated);
    }
    final max = updated.maxDuration;
    if (max >= 1 && !updated.isDurationLocked) {
      return emit(
        updated.copyWith(durationHours: max, message: _durationShortened),
      );
    }
    emit(updated.copyWith(clearStartHour: true, message: _slotLost));
  }

  void _fail(Failure failure) {
    emit(
      BookingScheduleFailure(
        failure.message,
        isOffline: failure is NetworkFailure,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _occupancySubscription?.cancel();
    return super.close();
  }
}
