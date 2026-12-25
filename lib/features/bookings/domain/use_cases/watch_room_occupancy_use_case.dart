import "package:equatable/equatable.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/bookings/domain/repositories/booking_repository.dart";

class WatchRoomOccupancyParams extends Equatable {
  const WatchRoomOccupancyParams({
    required this.workspaceId,
    required this.roomId,
    required this.date,
  });

  final String workspaceId;
  final String roomId;
  final DateTime date;

  @override
  List<Object?> get props => [workspaceId, roomId, date];
}

class WatchRoomOccupancyUseCase
    implements StreamUseCase<Map<int, List<String>>, WatchRoomOccupancyParams> {
  WatchRoomOccupancyUseCase(this._repository);

  final BookingRepository _repository;

  @override
  Stream<AppResult<Map<int, List<String>>>> call(
    WatchRoomOccupancyParams params,
  ) {
    return _repository.watchOccupancy(
      workspaceId: params.workspaceId,
      roomId: params.roomId,
      date: params.date,
    );
  }
}
