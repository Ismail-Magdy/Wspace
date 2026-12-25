import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/features/workspace_details/domain/entities/room.dart";
import "package:wspace/features/workspace_details/domain/entities/workspace_details.dart";

abstract class WorkspaceDetailsRepository {
  Future<AppResult<WorkspaceDetails>> getWorkspace(String workspaceId);

  /// Active Rooms, Cheapest First.
  Future<AppResult<List<Room>>> getRooms(String workspaceId);
}
