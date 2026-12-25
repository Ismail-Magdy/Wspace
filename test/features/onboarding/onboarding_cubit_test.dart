import "package:bloc_test/bloc_test.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/onboarding/domain/use_cases/complete_onboarding_use_case.dart";
import "package:wspace/features/onboarding/presentation/cubit/onboarding_cubit.dart";
import "package:wspace/features/onboarding/presentation/cubit/onboarding_state.dart";

class MockCompleteOnboardingUseCase extends Mock
    implements CompleteOnboardingUseCase {}

void main() {
  late MockCompleteOnboardingUseCase useCase;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    useCase = MockCompleteOnboardingUseCase();
    when(() => useCase(any())).thenAnswer((_) async => const AppSuccess(null));
  });

  blocTest<OnboardingCubit, OnboardingState>(
    "emits the new page index when the page changes",
    build: () => OnboardingCubit(useCase),
    act: (cubit) => cubit.changePage(1),
    expect: () => [
      isA<OnboardingInProgress>().having(
        (state) => state.pageIndex,
        "pageIndex",
        1,
      ),
    ],
  );

  blocTest<OnboardingCubit, OnboardingState>(
    "saves the onboarding flag and completes",
    build: () => OnboardingCubit(useCase),
    act: (cubit) => cubit.completeOnboarding(),
    expect: () => [isA<OnboardingCompleted>()],
    verify: (_) => verify(() => useCase(any())).called(1),
  );

  blocTest<OnboardingCubit, OnboardingState>(
    "saves the flag only once on repeated taps",
    build: () => OnboardingCubit(useCase),
    act: (cubit) {
      cubit.completeOnboarding();
      cubit.completeOnboarding();
    },
    expect: () => [isA<OnboardingCompleted>()],
    verify: (_) => verify(() => useCase(any())).called(1),
  );

  blocTest<OnboardingCubit, OnboardingState>(
    "still completes when saving the flag fails",
    build: () {
      when(() => useCase(any()))
          .thenAnswer((_) async => const AppFailure(UnknownFailure("error")));
      return OnboardingCubit(useCase);
    },
    act: (cubit) => cubit.completeOnboarding(),
    expect: () => [isA<OnboardingCompleted>()],
  );
}
