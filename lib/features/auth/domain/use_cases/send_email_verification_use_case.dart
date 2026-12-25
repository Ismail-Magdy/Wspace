import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/auth/domain/repositories/auth_repository.dart";

class SendEmailVerificationUseCase implements UseCase<void, NoParams> {
  SendEmailVerificationUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<AppResult<void>> call(NoParams params) {
    return _repository.sendEmailVerification();
  }
}
