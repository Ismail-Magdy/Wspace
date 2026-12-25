import "package:mocktail/mocktail.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/apply_promo_code_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/check_booking_profile_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/create_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/get_booking_target_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/get_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/reschedule_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/watch_room_occupancy_use_case.dart";

class MockGetTarget extends Mock implements GetBookingTargetUseCase {}

class MockGetBooking extends Mock implements GetBookingUseCase {}

class MockWatchOccupancy extends Mock implements WatchRoomOccupancyUseCase {}

class MockReschedule extends Mock implements RescheduleBookingUseCase {}

class MockApplyPromo extends Mock implements ApplyPromoCodeUseCase {}

class MockCreateBooking extends Mock implements CreateBookingUseCase {}

class MockCheckProfile extends Mock implements CheckBookingProfileUseCase {}

/// A Profile Check That Passes, Or Reports Missing Data When [isComplete]
/// Is False.
MockCheckProfile profileCheck({bool isComplete = true}) {
  final check = MockCheckProfile();
  when(() => check(const NoParams()))
      .thenAnswer((_) async => AppSuccess(isComplete));
  return check;
}
