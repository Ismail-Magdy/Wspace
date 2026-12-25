import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/workspace.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/favorites/domain/repositories/favorites_repository.dart";

/// The Active Workspaces Among The Given Ids, Keyed By Id. Missing Or
/// Hidden Workspaces Are Left Out.
class GetFavoriteWorkspacesUseCase
    implements UseCase<Map<String, Workspace>, List<String>> {
  GetFavoriteWorkspacesUseCase(this._repository);

  final FavoritesRepository _repository;

  @override
  Future<AppResult<Map<String, Workspace>>> call(List<String> ids) async {
    if (ids.isEmpty) {
      return const AppSuccess({});
    }
    return _repository.getWorkspaces(ids);
  }
}
