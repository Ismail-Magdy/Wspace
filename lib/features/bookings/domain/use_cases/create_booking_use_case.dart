import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_draft.dart";
import "package:wspace/features/bookings/domain/repositories/booking_repository.dart";

class CreateBookingUseCase implements UseCase<Booking, BookingDraft> {
  CreateBookingUseCase(this._repository);

  final BookingRepository _repository;

  @override
  Future<AppResult<Booking>> call(BookingDraft draft) {
    return _repository.createBooking(draft);
  }
}
