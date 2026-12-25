import "package:equatable/equatable.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/bookings/domain/entities/booking_target.dart";
import "package:wspace/features/bookings/domain/repositories/booking_repository.dart";

class GetBookingTargetParams extends Equatable {
  const GetBookingTargetParams({
    required this.workspaceId,
    required this.roomId,
  });

  final String workspaceId;
  final String roomId;

  @override
  List<Object?> get props => [workspaceId, roomId];
}

class GetBookingTargetUseCase
    implements UseCase<BookingTarget, GetBookingTargetParams> {
  GetBookingTargetUseCase(this._repository);

  final BookingRepository _repository;

  @override
  Future<AppResult<BookingTarget>> call(GetBookingTargetParams params) {
    return _repository.getTarget(
      workspaceId: params.workspaceId,
      roomId: params.roomId,
    );
  }
}
