import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/favorites/domain/repositories/favorites_repository.dart";

/// Emits The Signed In User's Uid, Or Null After Signing Out.
class WatchSignedInUserUseCase implements StreamUseCase<String?, NoParams> {
  WatchSignedInUserUseCase(this._repository);

  final FavoritesRepository _repository;

  @override
  Stream<AppResult<String?>> call(NoParams params) =>
      _repository.watchSignedInUser();
}
