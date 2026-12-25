import "package:equatable/equatable.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_schedule.dart";
import "package:wspace/features/bookings/domain/repositories/booking_repository.dart";

class RescheduleBookingParams extends Equatable {
  const RescheduleBookingParams({
    required this.booking,
    required this.schedule,
  });

  final Booking booking;
  final BookingSchedule schedule;

  @override
  List<Object?> get props => [booking, schedule];
}

class RescheduleBookingUseCase
    implements UseCase<void, RescheduleBookingParams> {
  RescheduleBookingUseCase(this._repository);

  final BookingRepository _repository;

  @override
  Future<AppResult<void>> call(RescheduleBookingParams params) {
    return _repository.rescheduleBooking(
      booking: params.booking,
      schedule: params.schedule,
    );
  }
}
