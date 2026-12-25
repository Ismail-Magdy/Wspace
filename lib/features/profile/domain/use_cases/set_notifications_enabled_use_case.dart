import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/profile/domain/repositories/profile_repository.dart";

class SetNotificationsEnabledUseCase implements UseCase<void, bool> {
  SetNotificationsEnabledUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<AppResult<void>> call(bool isEnabled) =>
      _repository.setNotificationsEnabled(isEnabled);
}
