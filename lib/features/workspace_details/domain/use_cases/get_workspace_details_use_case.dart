import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/workspace_details/domain/entities/workspace_details.dart";
import "package:wspace/features/workspace_details/domain/repositories/workspace_details_repository.dart";

class GetWorkspaceDetailsUseCase implements UseCase<WorkspaceDetails, String> {
  GetWorkspaceDetailsUseCase(this._repository);

  final WorkspaceDetailsRepository _repository;

  @override
  Future<AppResult<WorkspaceDetails>> call(String workspaceId) {
    return _repository.getWorkspace(workspaceId);
  }
}
