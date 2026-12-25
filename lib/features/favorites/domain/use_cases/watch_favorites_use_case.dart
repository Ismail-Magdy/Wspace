import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/favorites/domain/repositories/favorites_repository.dart";

/// The User's Favorite Workspace Ids, Newest First. Takes The Uid.
class WatchFavoritesUseCase implements StreamUseCase<List<String>, String> {
  WatchFavoritesUseCase(this._repository);

  final FavoritesRepository _repository;

  @override
  Stream<AppResult<List<String>>> call(String uid) =>
      _repository.watchFavorites(uid);
}
