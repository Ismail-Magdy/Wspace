import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/auth/domain/repositories/auth_repository.dart";

class SendPasswordResetEmailUseCase implements UseCase<void, String> {
  SendPasswordResetEmailUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<AppResult<void>> call(String email) {
    return _repository.sendPasswordResetEmail(email);
  }
}
