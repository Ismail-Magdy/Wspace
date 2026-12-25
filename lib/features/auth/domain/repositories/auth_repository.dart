import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/features/auth/domain/entities/auth_user.dart";
import "package:wspace/features/auth/domain/entities/sign_up_data.dart";

abstract class AuthRepository {
  Future<AppResult<AuthUser>> signInWithEmail({
    required String email,
    required String password,
  });

  /// Creates The Account And Its Profile, Then Sends The Verification Email.
  /// The New User Stays Signed In So The Email Can Be Resent.
  Future<AppResult<void>> signUpWithEmail(SignUpData data);

  Future<AppResult<AuthUser>> signInWithGoogle();

  Future<AppResult<void>> sendEmailVerification();

  Future<AppResult<void>> sendPasswordResetEmail(String email);

  Future<AppResult<void>> signOut();
}
