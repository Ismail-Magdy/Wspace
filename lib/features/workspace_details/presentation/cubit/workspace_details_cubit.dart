import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/features/workspace_details/domain/entities/room_filter.dart";
import "package:wspace/features/workspace_details/domain/use_cases/get_workspace_details_use_case.dart";
import "package:wspace/features/workspace_details/domain/use_cases/get_workspace_rooms_use_case.dart";
import "package:wspace/features/workspace_details/presentation/cubit/workspace_details_state.dart";

class WorkspaceDetailsCubit extends Cubit<WorkspaceDetailsState> {
  WorkspaceDetailsCubit(this._getWorkspace, this._getRooms)
    : super(const WorkspaceDetailsLoading());

  final GetWorkspaceDetailsUseCase _getWorkspace;
  final GetWorkspaceRoomsUseCase _getRooms;

  Future<void> load(String workspaceId) async {
    emit(const WorkspaceDetailsLoading());
    final (workspace, rooms) = await (
      _getWorkspace(workspaceId),
      _getRooms(workspaceId),
    ).wait;
    if (isClosed) {
      return;
    }

    emit(switch ((workspace, rooms)) {
      (AppSuccess(data: final details), AppSuccess(data: final list)) =>
        WorkspaceDetailsLoaded(
          workspace: details,
          rooms: list,
          filter: RoomFilter.all,
        ),
      (AppFailure(:final failure), _) ||
      (_, AppFailure(:final failure)) => WorkspaceDetailsFailure(
        failure.message,
        isOffline: failure is NetworkFailure,
      ),
    });
  }

  void selectFilter(RoomFilter filter) {
    final current = state;
    if (current is WorkspaceDetailsLoaded && current.filter != filter) {
      emit(current.withFilter(filter));
    }
  }
}
