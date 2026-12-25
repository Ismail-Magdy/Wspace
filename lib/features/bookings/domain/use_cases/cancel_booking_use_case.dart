import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/repositories/booking_repository.dart";

class CancelBookingUseCase implements UseCase<void, Booking> {
  CancelBookingUseCase(this._repository);

  final BookingRepository _repository;

  @override
  Future<AppResult<void>> call(Booking booking) {
    return _repository.cancelBooking(booking);
  }
}
