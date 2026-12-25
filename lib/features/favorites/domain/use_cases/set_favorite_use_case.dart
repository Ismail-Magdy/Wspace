import "package:equatable/equatable.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/favorites/domain/repositories/favorites_repository.dart";

class SetFavoriteParams extends Equatable {
  const SetFavoriteParams({
    required this.uid,
    required this.workspaceId,
    required this.isFavorite,
    required this.favorites,
  });

  final String uid;
  final String workspaceId;
  final bool isFavorite;

  /// The Whole List After This Change, Saved On The Device.
  final List<String> favorites;

  @override
  List<Object?> get props => [uid, workspaceId, isFavorite, favorites];
}

class SetFavoriteUseCase implements UseCase<void, SetFavoriteParams> {
  SetFavoriteUseCase(this._repository);

  final FavoritesRepository _repository;

  @override
  Future<AppResult<void>> call(SetFavoriteParams params) =>
      _repository.setFavorite(
        uid: params.uid,
        workspaceId: params.workspaceId,
        isFavorite: params.isFavorite,
        favorites: params.favorites,
      );
}
