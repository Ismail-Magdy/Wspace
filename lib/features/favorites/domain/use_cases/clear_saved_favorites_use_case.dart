import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/favorites/domain/repositories/favorites_repository.dart";

/// Removes An Account's Favorites From The Device. Takes The Uid.
class ClearSavedFavoritesUseCase implements UseCase<void, String> {
  ClearSavedFavoritesUseCase(this._repository);

  final FavoritesRepository _repository;

  @override
  Future<AppResult<void>> call(String uid) =>
      _repository.clearSavedFavorites(uid);
}
