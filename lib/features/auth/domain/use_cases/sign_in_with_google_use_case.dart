import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/auth/domain/entities/auth_user.dart";
import "package:wspace/features/auth/domain/repositories/auth_repository.dart";

class SignInWithGoogleUseCase implements UseCase<AuthUser, NoParams> {
  SignInWithGoogleUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<AppResult<AuthUser>> call(NoParams params) {
    return _repository.signInWithGoogle();
  }
}
