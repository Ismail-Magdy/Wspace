sealed class OnboardingState {
  const OnboardingState(this.pageIndex);
  final int pageIndex;
}

class OnboardingInProgress extends OnboardingState {
  const OnboardingInProgress(super.pageIndex);
}

class OnboardingCompleted extends OnboardingState {
  const OnboardingCompleted(super.pageIndex);
}
