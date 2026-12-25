import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/onboarding/domain/use_cases/complete_onboarding_use_case.dart";
import "package:wspace/features/onboarding/presentation/cubit/onboarding_state.dart";

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._completeOnboardingUseCase)
    : super(const OnboardingInProgress(0));

  final CompleteOnboardingUseCase _completeOnboardingUseCase;
  bool _isCompleting = false;

  void changePage(int pageIndex) {
    if (_isCompleting) {
      return;
    }
    emit(OnboardingInProgress(pageIndex));
  }

  /// Saving The Flag Can Only Fail If Local Storage Fails, And Then Onboarding
  /// Simply Shows Again Next Launch, So The User Is Never Blocked Here.
  Future<void> completeOnboarding() async {
    if (_isCompleting) {
      return;
    }
    _isCompleting = true;

    await _completeOnboardingUseCase(const NoParams());

    if (isClosed) {
      return;
    }
    emit(OnboardingCompleted(state.pageIndex));
  }
}
