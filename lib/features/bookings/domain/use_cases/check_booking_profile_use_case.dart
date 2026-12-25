import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/bookings/domain/repositories/booking_repository.dart";

/// A Booking Needs The User's Name, A Valid Phone, And A Governorate.
/// Google Accounts Often Start Without Them.
class CheckBookingProfileUseCase implements UseCase<bool, NoParams> {
  CheckBookingProfileUseCase(this._repository);

  final BookingRepository _repository;

  /// The Failure Code Of A Booking Refused For Missing Profile Data.
  static const String incompleteProfileCode = "profile-incomplete";

  @override
  Future<AppResult<bool>> call(NoParams params) =>
      _repository.isProfileComplete();
}
