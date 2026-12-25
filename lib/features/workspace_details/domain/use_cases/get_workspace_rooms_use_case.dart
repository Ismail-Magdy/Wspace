import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/workspace_details/domain/entities/room.dart";
import "package:wspace/features/workspace_details/domain/repositories/workspace_details_repository.dart";

class GetWorkspaceRoomsUseCase implements UseCase<List<Room>, String> {
  GetWorkspaceRoomsUseCase(this._repository);

  final WorkspaceDetailsRepository _repository;

  @override
  Future<AppResult<List<Room>>> call(String workspaceId) {
    return _repository.getRooms(workspaceId);
  }
}
