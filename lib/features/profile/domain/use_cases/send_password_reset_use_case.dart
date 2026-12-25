import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/profile/domain/repositories/profile_repository.dart";

/// Returns The Address The Link Was Sent To.
class SendPasswordResetUseCase implements UseCase<String, NoParams> {
  SendPasswordResetUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<AppResult<String>> call(NoParams params) =>
      _repository.sendPasswordReset();
}
