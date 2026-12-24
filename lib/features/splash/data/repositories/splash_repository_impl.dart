import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/firebase/firebase_error_handler.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/shared_reference_helpers/session_helper.dart";
import "package:wspace/features/splash/domain/entities/session_status.dart";
import "package:wspace/features/splash/domain/repositories/splash_repository.dart";

class SplashRepositoryImpl implements SplashRepository {
  SplashRepositoryImpl(this._sessionHelper);

  final SessionHelper _sessionHelper;

  @override
  Future<AppResult<SessionStatus>> getSessionStatus() async {
    try {
      if (_sessionHelper.isLoggedIn && !_sessionHelper.isEmailVerified) {
        await _refreshUnverifiedUser();
      }

      return AppSuccess(
        SessionStatus(
          hasSeenOnboarding: _sessionHelper.hasSeenOnboarding,
          isLoggedIn: _sessionHelper.isLoggedIn,
          isEmailVerified: _sessionHelper.isEmailVerified,
        ),
      );
    } on Object catch (error) {
      return AppFailure(FirebaseErrorHandler.handle(error));
    }
  }

  /// The Cached User May Be Stale: The Email Could Have Been Verified From
  /// The Link Outside The App. Offline Or Slow Refreshes Keep The Cached User,
  /// While A Disabled Or Deleted Account Is Signed Out.
  Future<void> _refreshUnverifiedUser() async {
    try {
      await _sessionHelper.reloadCurrentUser().timeout(
        AppConstants.sessionRefreshTimeout,
      );
    } on Object catch (error) {
      if (FirebaseErrorHandler.handle(error) is AuthFailure) {
        await _sessionHelper.signOut();
      }
    }
  }
}
