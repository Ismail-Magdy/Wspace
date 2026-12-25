import "package:wspace/core/firebase/app_result.dart";

abstract class OnboardingRepository {
  Future<AppResult<void>> markOnboardingSeen();
}
