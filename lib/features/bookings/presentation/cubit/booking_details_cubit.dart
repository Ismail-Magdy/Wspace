import "dart:async";

import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/use_cases/cancel_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/watch_booking_use_case.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_details_state.dart";

class BookingDetailsCubit extends Cubit<BookingDetailsState> {
  BookingDetailsCubit(
    this._watchBooking,
    this._cancelBooking, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const BookingDetailsLoading());

  final WatchBookingUseCase _watchBooking;
  final CancelBookingUseCase _cancelBooking;
  final DateTime Function() _clock;

  StreamSubscription<AppResult<Booking>>? _subscription;

  void watch(String code) {
    unawaited(_subscription?.cancel());
    emit(const BookingDetailsLoading());
    _subscription = _watchBooking(code).listen((result) {
      if (isClosed) {
        return;
      }
      final current = state;
      emit(switch (result) {
        AppSuccess(:final data) when current is BookingDetailsLoaded =>
          current.copyWith(booking: data, cancelError: current.cancelError),
        AppSuccess(:final data) => BookingDetailsLoaded(
          booking: data,
          now: _clock(),
        ),
        AppFailure(:final failure) => BookingDetailsFailure(
          failure.message,
          isOffline: failure is NetworkFailure,
        ),
      });
    });
  }

  Future<void> cancel() async {
    final current = state;
    if (current is! BookingDetailsLoaded ||
        current.cancelPhase == CancelPhase.cancelling ||
        !current.canChange) {
      return;
    }

    emit(current.copyWith(cancelPhase: CancelPhase.cancelling));
    final result = await _cancelBooking(current.booking);
    if (isClosed) {
      return;
    }
    final latest = state;
    if (latest is! BookingDetailsLoaded) {
      return;
    }
    emit(switch (result) {
      AppSuccess() => latest.copyWith(cancelPhase: CancelPhase.done),
      AppFailure(:final failure) => latest.copyWith(
        cancelPhase: CancelPhase.idle,
        cancelError: failure.message,
      ),
    });
  }

  /// Back To Idle After The Cancel Dialog Closes.
  void resetCancel() {
    final current = state;
    if (current is BookingDetailsLoaded &&
        current.cancelPhase != CancelPhase.cancelling) {
      emit(current.copyWith(cancelPhase: CancelPhase.idle));
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
