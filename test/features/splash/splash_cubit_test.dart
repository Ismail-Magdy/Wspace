import "package:bloc_test/bloc_test.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/splash/domain/entities/startup_destination.dart";
import "package:wspace/features/splash/domain/use_cases/get_startup_destination_use_case.dart";
import "package:wspace/features/splash/presentation/cubit/splash_cubit.dart";
import "package:wspace/features/splash/presentation/cubit/splash_state.dart";

class MockGetStartupDestinationUseCase extends Mock
    implements GetStartupDestinationUseCase {}

void main() {
  late MockGetStartupDestinationUseCase useCase;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() => useCase = MockGetStartupDestinationUseCase());

  blocTest<SplashCubit, SplashState>(
    "emits the resolved destination",
    build: () {
      when(() => useCase(any()))
          .thenAnswer((_) async => const AppSuccess(StartupDestination.home));
      return SplashCubit(useCase);
    },
    act: (cubit) => cubit.resolveDestination(),
    expect: () => [
      isA<SplashResolved>().having(
        (state) => state.destination,
        "destination",
        StartupDestination.home,
      ),
    ],
  );

  blocTest<SplashCubit, SplashState>(
    "falls back to auth when the session cannot be read",
    build: () {
      when(() => useCase(any()))
          .thenAnswer((_) async => const AppFailure(UnknownFailure("error")));
      return SplashCubit(useCase);
    },
    act: (cubit) => cubit.resolveDestination(),
    expect: () => [
      isA<SplashResolved>().having(
        (state) => state.destination,
        "destination",
        StartupDestination.auth,
      ),
    ],
  );
}
