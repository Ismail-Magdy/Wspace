import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/onboarding/domain/repositories/onboarding_repository.dart";

class CompleteOnboardingUseCase implements UseCase<void, NoParams> {
  CompleteOnboardingUseCase(this._repository);

  final OnboardingRepository _repository;

  @override
  Future<AppResult<void>> call(NoParams params) {
    return _repository.markOnboardingSeen();
  }
}
