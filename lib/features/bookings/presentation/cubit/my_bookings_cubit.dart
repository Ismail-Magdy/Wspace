import "dart:async";

import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/use_cases/watch_my_bookings_use_case.dart";
import "package:wspace/features/bookings/presentation/cubit/my_bookings_state.dart";

/// The User's Bookings, Kept Live, So A Cancel Or An Admin Decision Moves
/// A Card Between The Tabs Right Away.
class MyBookingsCubit extends Cubit<MyBookingsState> {
  MyBookingsCubit(this._watchMyBookings, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const MyBookingsLoading());

  final WatchMyBookingsUseCase _watchMyBookings;
  final DateTime Function() _clock;

  StreamSubscription<AppResult<List<Booking>>>? _subscription;

  void start() {
    unawaited(_subscription?.cancel());
    if (state is! MyBookingsLoaded) {
      emit(const MyBookingsLoading());
    }
    _subscription = _watchMyBookings(const NoParams()).listen((result) {
      if (isClosed) {
        return;
      }
      emit(switch (result) {
        AppSuccess(:final data) => MyBookingsLoaded(
          bookings: data,
          now: _clock(),
        ),
        AppFailure(:final failure) => MyBookingsFailure(
          failure.message,
          isOffline: failure is NetworkFailure,
        ),
      });
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
