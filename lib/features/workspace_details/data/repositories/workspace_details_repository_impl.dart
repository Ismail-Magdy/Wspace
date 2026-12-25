import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/firebase_error_handler.dart";
import "package:wspace/features/workspace_details/data/data_sources/workspace_details_remote_data_source.dart";
import "package:wspace/features/workspace_details/domain/entities/room.dart";
import "package:wspace/features/workspace_details/domain/entities/workspace_details.dart";
import "package:wspace/features/workspace_details/domain/repositories/workspace_details_repository.dart";

class WorkspaceDetailsRepositoryImpl implements WorkspaceDetailsRepository {
  WorkspaceDetailsRepositoryImpl(this._remoteDataSource);

  final WorkspaceDetailsRemoteDataSource _remoteDataSource;

  @override
  Future<AppResult<WorkspaceDetails>> getWorkspace(String workspaceId) async {
    try {
      final model = await _remoteDataSource.fetchWorkspace(workspaceId);
      return AppSuccess(model.toEntity());
    } on Object catch (error) {
      return AppFailure(FirebaseErrorHandler.handle(error));
    }
  }

  @override
  Future<AppResult<List<Room>>> getRooms(String workspaceId) async {
    try {
      final models = await _remoteDataSource.fetchActiveRooms(workspaceId);
      final rooms =
          models
              .map((model) => model.toEntity())
              .where((room) => room.name.isNotEmpty)
              .toList()
            ..sort((a, b) => a.hourlyPrice.compareTo(b.hourlyPrice));
      return AppSuccess(rooms);
    } on Object catch (error) {
      return AppFailure(FirebaseErrorHandler.handle(error));
    }
  }
}
