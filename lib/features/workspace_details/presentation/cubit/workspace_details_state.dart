import "package:wspace/features/workspace_details/domain/entities/room.dart";
import "package:wspace/features/workspace_details/domain/entities/room_filter.dart";
import "package:wspace/features/workspace_details/domain/entities/workspace_details.dart";

sealed class WorkspaceDetailsState {
  const WorkspaceDetailsState();
}

class WorkspaceDetailsLoading extends WorkspaceDetailsState {
  const WorkspaceDetailsLoading();
}

class WorkspaceDetailsLoaded extends WorkspaceDetailsState {
  WorkspaceDetailsLoaded({
    required this.workspace,
    required this.rooms,
    required this.filter,
  }) : visibleRooms = rooms.where((room) => filter.matches(room.type)).toList();

  final WorkspaceDetails workspace;
  final List<Room> rooms;
  final RoomFilter filter;
  final List<Room> visibleRooms;

  WorkspaceDetailsLoaded withFilter(RoomFilter filter) =>
      WorkspaceDetailsLoaded(
        workspace: workspace,
        rooms: rooms,
        filter: filter,
      );
}

class WorkspaceDetailsFailure extends WorkspaceDetailsState {
  const WorkspaceDetailsFailure(this.message, {required this.isOffline});

  final String message;
  final bool isOffline;
}
