import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/auth/domain/entities/sign_up_data.dart";
import "package:wspace/features/auth/domain/repositories/auth_repository.dart";

class SignUpWithEmailUseCase implements UseCase<void, SignUpData> {
  SignUpWithEmailUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<AppResult<void>> call(SignUpData params) {
    return _repository.signUpWithEmail(params);
  }
}
