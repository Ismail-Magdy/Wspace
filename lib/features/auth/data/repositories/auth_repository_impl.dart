import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/firebase_error_handler.dart";
import "package:wspace/features/auth/data/data_sources/auth_remote_data_source.dart";
import "package:wspace/features/auth/domain/entities/auth_user.dart";
import "package:wspace/features/auth/domain/entities/sign_up_data.dart";
import "package:wspace/features/auth/domain/repositories/auth_repository.dart";

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<AppResult<AuthUser>> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _guard(
      () => _remoteDataSource.signInWithEmail(email: email, password: password),
    );
  }

  @override
  Future<AppResult<void>> signUpWithEmail(SignUpData data) {
    return _guard(() => _remoteDataSource.signUpWithEmail(data));
  }

  @override
  Future<AppResult<AuthUser>> signInWithGoogle() {
    return _guard(_remoteDataSource.signInWithGoogle);
  }

  @override
  Future<AppResult<void>> sendEmailVerification() {
    return _guard(_remoteDataSource.sendEmailVerification);
  }

  @override
  Future<AppResult<void>> sendPasswordResetEmail(String email) {
    return _guard(() => _remoteDataSource.sendPasswordResetEmail(email));
  }

  @override
  Future<AppResult<void>> signOut() {
    return _guard(_remoteDataSource.signOut);
  }

  Future<AppResult<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return AppSuccess(await action());
    } on Object catch (error) {
      return AppFailure(FirebaseErrorHandler.handle(error));
    }
  }
}
