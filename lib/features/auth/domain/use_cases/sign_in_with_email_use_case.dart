import "package:equatable/equatable.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/auth/domain/entities/auth_user.dart";
import "package:wspace/features/auth/domain/repositories/auth_repository.dart";

class SignInWithEmailParams extends Equatable {
  const SignInWithEmailParams({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class SignInWithEmailUseCase
    implements UseCase<AuthUser, SignInWithEmailParams> {
  SignInWithEmailUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<AppResult<AuthUser>> call(SignInWithEmailParams params) {
    return _repository.signInWithEmail(
      email: params.email,
      password: params.password,
    );
  }
}
