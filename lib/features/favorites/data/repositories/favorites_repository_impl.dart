import "dart:async";

import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/firebase_error_handler.dart";
import "package:wspace/core/firebase/workspace.dart";
import "package:wspace/features/favorites/data/data_sources/favorites_local_data_source.dart";
import "package:wspace/features/favorites/data/data_sources/favorites_remote_data_source.dart";
import "package:wspace/features/favorites/domain/repositories/favorites_repository.dart";

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl(this._remoteDataSource, this._localDataSource);

  final FavoritesRemoteDataSource _remoteDataSource;
  final FavoritesLocalDataSource _localDataSource;

  @override
  Stream<AppResult<String?>> watchSignedInUser() =>
      _wrap(_remoteDataSource.watchUserId());

  @override
  Stream<AppResult<List<String>>> watchFavorites(String uid) async* {
    yield AppSuccess(_localDataSource.read(uid));
    yield* _wrap(
      _remoteDataSource.watchFavoriteIds(uid).asyncMap((ids) async {
        await _localDataSource.write(uid, ids);
        return ids;
      }),
    );
  }

  @override
  Future<AppResult<void>> setFavorite({
    required String uid,
    required String workspaceId,
    required bool isFavorite,
    required List<String> favorites,
  }) => _guard(() async {
    await _localDataSource.write(uid, favorites);
    await _remoteDataSource.setFavorite(uid, workspaceId, isFavorite);
  });

  @override
  Future<AppResult<void>> clearSavedFavorites(String uid) =>
      _guard(() => _localDataSource.clear(uid));

  @override
  Future<AppResult<Map<String, Workspace>>> getWorkspaces(List<String> ids) =>
      _guard(() => _remoteDataSource.fetchWorkspaces(ids));

  Future<AppResult<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return AppSuccess(await action());
    } on Object catch (error) {
      return AppFailure(FirebaseErrorHandler.handle(error));
    }
  }

  Stream<AppResult<T>> _wrap<T>(Stream<T> stream) => stream
      .map<AppResult<T>>(AppSuccess.new)
      .transform(
        StreamTransformer<AppResult<T>, AppResult<T>>.fromHandlers(
          handleError: (error, stackTrace, sink) =>
              sink.add(AppFailure(FirebaseErrorHandler.handle(error))),
        ),
      );
}
