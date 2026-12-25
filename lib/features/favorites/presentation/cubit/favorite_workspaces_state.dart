import "package:equatable/equatable.dart";
import "package:wspace/core/firebase/workspace.dart";

sealed class FavoriteWorkspacesState extends Equatable {
  const FavoriteWorkspacesState();
}

final class FavoriteWorkspacesLoading extends FavoriteWorkspacesState {
  const FavoriteWorkspacesLoading();

  @override
  List<Object?> get props => [];
}

final class FavoriteWorkspacesLoaded extends FavoriteWorkspacesState {
  const FavoriteWorkspacesLoaded(this.workspaces);

  final List<Workspace> workspaces;

  @override
  List<Object?> get props => [workspaces];
}

final class FavoriteWorkspacesFailure extends FavoriteWorkspacesState {
  const FavoriteWorkspacesFailure({required this.isOffline});

  final bool isOffline;

  @override
  List<Object?> get props => [isOffline];
}
