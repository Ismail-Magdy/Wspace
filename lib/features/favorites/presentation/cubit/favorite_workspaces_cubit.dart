import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/firebase/workspace.dart";
import "package:wspace/features/favorites/domain/use_cases/get_favorite_workspaces_use_case.dart";
import "package:wspace/features/favorites/presentation/cubit/favorite_workspaces_state.dart";

/// The Cards Of The Favorites Tab. Each Workspace Is Fetched Once, So A
/// Removed Heart Takes Its Card Away Instantly, And Only New Favorites Are
/// Read From Firestore.
class FavoriteWorkspacesCubit extends Cubit<FavoriteWorkspacesState> {
  FavoriteWorkspacesCubit(this._getFavoriteWorkspaces)
    : super(const FavoriteWorkspacesLoading());

  final GetFavoriteWorkspacesUseCase _getFavoriteWorkspaces;

  /// Null Marks A Favorite Whose Workspace Was Removed Or Hidden.
  final Map<String, Workspace?> _known = {};
  List<String> _ids = const [];

  List<Workspace> get _visible => [for (final id in _ids) ?_known[id]];

  /// Shows The Workspaces Of [ids], In Their Order.
  Future<void> show(List<String> ids) async {
    _ids = ids;
    final missing = [
      for (final id in ids)
        if (!_known.containsKey(id)) id,
    ];
    if (missing.isEmpty) {
      emit(FavoriteWorkspacesLoaded(_visible));
      return;
    }
    await _fetch(missing);
  }

  /// Reads Every Favorite Again, Keeping The Cards On Screen Meanwhile.
  Future<void> refresh() => _fetch(_ids, isRefresh: true);

  Future<void> _fetch(List<String> ids, {bool isRefresh = false}) async {
    final current = state;
    final hasCards =
        current is FavoriteWorkspacesLoaded && current.workspaces.isNotEmpty;
    if (!hasCards) {
      emit(const FavoriteWorkspacesLoading());
    }

    final result = await _getFavoriteWorkspaces(ids);
    if (isClosed) {
      return;
    }
    switch (result) {
      case AppSuccess(:final data):
        if (isRefresh) {
          _known.clear();
        }
        for (final id in ids) {
          _known[id] = data[id];
        }
        emit(FavoriteWorkspacesLoaded(_visible));
      case AppFailure(:final failure):
        // Cards Already Shown Stay; New Ones Are Tried Again Next Time
        if (state is FavoriteWorkspacesLoaded && hasCards) {
          emit(FavoriteWorkspacesLoaded(_visible));
        } else {
          emit(FavoriteWorkspacesFailure(isOffline: failure is NetworkFailure));
        }
    }
  }
}
