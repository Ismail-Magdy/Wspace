import "dart:async";

import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/favorites/domain/use_cases/clear_saved_favorites_use_case.dart";
import "package:wspace/features/favorites/domain/use_cases/set_favorite_use_case.dart";
import "package:wspace/features/favorites/domain/use_cases/watch_favorites_use_case.dart";
import "package:wspace/features/favorites/domain/use_cases/watch_signed_in_user_use_case.dart";
import "package:wspace/features/favorites/presentation/cubit/favorites_state.dart";

/// One For The Whole App, So Every Heart Shows The Same State. It Follows
/// The Signed In Account: Favorites Load On Sign In And Are Cleared, Along
/// With Their Copy On The Device, On Sign Out.
class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit(
    this._watchSignedInUser,
    this._watchFavorites,
    this._setFavorite,
    this._clearSavedFavorites,
  ) : super(const FavoritesSignedOut());

  final WatchSignedInUserUseCase _watchSignedInUser;
  final WatchFavoritesUseCase _watchFavorites;
  final SetFavoriteUseCase _setFavorite;
  final ClearSavedFavoritesUseCase _clearSavedFavorites;

  StreamSubscription<AppResult<String?>>? _userSubscription;
  StreamSubscription<AppResult<List<String>>>? _favoritesSubscription;
  String? _uid;

  static const String _toggleFailedMessage = "معرفناش نحدّث المفضلة، جرّب تاني";

  void start() {
    _userSubscription ??= _watchSignedInUser(const NoParams())
        .listen(_onUserChanged);
  }

  void _onUserChanged(AppResult<String?> result) {
    final uid = switch (result) {
      AppSuccess(:final data) => data,
      AppFailure() => null,
    };
    if (uid == _uid) {
      return;
    }
    final previousUid = _uid;
    _uid = uid;
    unawaited(_favoritesSubscription?.cancel());
    _favoritesSubscription = null;

    if (uid == null) {
      emit(const FavoritesSignedOut());
      if (previousUid != null) {
        unawaited(_clearSavedFavorites(previousUid));
      }
      return;
    }

    emit(FavoritesReady(uid: uid, ids: const []));
    _favoritesSubscription = _watchFavorites(uid).listen((result) {
      final current = state;
      // A Failed Update Keeps The Last Known Favorites
      if (result is AppSuccess<List<String>> &&
          current is FavoritesReady &&
          current.uid == uid) {
        emit(current.copyWith(ids: result.data));
      }
    });
  }

  /// Flips [workspaceId] Right Away, Then Saves It. If The Server Rejects
  /// The Change, The Heart Flips Back And A Message Is Reported.
  Future<void> toggle(String workspaceId) async {
    final current = state;
    if (current is! FavoritesReady) {
      return;
    }
    final makeFavorite = !current.contains(workspaceId);
    final ids = _apply(current.ids, workspaceId, makeFavorite);
    emit(current.copyWith(ids: ids));

    final result = await _setFavorite(
      SetFavoriteParams(
        uid: current.uid,
        workspaceId: workspaceId,
        isFavorite: makeFavorite,
        favorites: ids,
      ),
    );
    final latest = state;
    if (isClosed ||
        result is! AppFailure ||
        latest is! FavoritesReady ||
        latest.uid != current.uid ||
        latest.contains(workspaceId) != makeFavorite) {
      return;
    }
    emit(
      latest.copyWith(
        ids: _apply(latest.ids, workspaceId, !makeFavorite),
        failedToggles: latest.failedToggles + 1,
        failureMessage: _toggleFailedMessage,
      ),
    );
  }

  static List<String> _apply(
    List<String> ids,
    String workspaceId,
    bool isFavorite,
  ) {
    final others = ids.where((id) => id != workspaceId);
    return isFavorite ? [workspaceId, ...others] : others.toList();
  }

  @override
  Future<void> close() async {
    await _userSubscription?.cancel();
    await _favoritesSubscription?.cancel();
    return super.close();
  }
}
