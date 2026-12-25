import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/profile/domain/entities/user_profile.dart";
import "package:wspace/features/profile/domain/repositories/profile_repository.dart";

class WatchProfileUseCase implements StreamUseCase<UserProfile, NoParams> {
  WatchProfileUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Stream<AppResult<UserProfile>> call(NoParams params) =>
      _repository.watchProfile();
}
