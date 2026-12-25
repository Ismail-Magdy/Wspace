import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/repositories/booking_repository.dart";

class WatchMyBookingsUseCase implements StreamUseCase<List<Booking>, NoParams> {
  WatchMyBookingsUseCase(this._repository);

  final BookingRepository _repository;

  @override
  Stream<AppResult<List<Booking>>> call(NoParams params) {
    return _repository.watchMyBookings();
  }
}
