import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/firebase_error_handler.dart";
import "package:wspace/core/helpers/shared_reference_helpers/session_helper.dart";
import "package:wspace/features/onboarding/domain/repositories/onboarding_repository.dart";

class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._sessionHelper);

  final SessionHelper _sessionHelper;

  @override
  Future<AppResult<void>> markOnboardingSeen() async {
    try {
      await _sessionHelper.markOnboardingSeen();
      return const AppSuccess(null);
    } on Object catch (error) {
      return AppFailure(FirebaseErrorHandler.handle(error));
    }
  }
}
