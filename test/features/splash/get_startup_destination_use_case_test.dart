import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/splash/domain/entities/session_status.dart";
import "package:wspace/features/splash/domain/entities/startup_destination.dart";
import "package:wspace/features/splash/domain/repositories/splash_repository.dart";
import "package:wspace/features/splash/domain/use_cases/get_startup_destination_use_case.dart";

class MockSplashRepository extends Mock implements SplashRepository {}

void main() {
  late MockSplashRepository repository;
  late GetStartupDestinationUseCase useCase;

  setUp(() {
    repository = MockSplashRepository();
    useCase = GetStartupDestinationUseCase(repository);
  });

  Future<StartupDestination?> destinationFor(SessionStatus status) async {
    when(() => repository.getSessionStatus())
        .thenAnswer((_) async => AppSuccess(status));

    final result = await useCase(const NoParams());
    return switch (result) {
      AppSuccess(:final data) => data,
      AppFailure() => null,
    };
  }

  test("returns onboarding on first launch", () async {
    final destination = await destinationFor(
      const SessionStatus(
        hasSeenOnboarding: false,
        isLoggedIn: false,
        isEmailVerified: false,
      ),
    );

    expect(destination, StartupDestination.onboarding);
  });

  test("returns auth when onboarding is seen and user is logged out", () async {
    final destination = await destinationFor(
      const SessionStatus(
        hasSeenOnboarding: true,
        isLoggedIn: false,
        isEmailVerified: false,
      ),
    );

    expect(destination, StartupDestination.auth);
  });

  test("returns auth when the logged in user email is not verified", () async {
    final destination = await destinationFor(
      const SessionStatus(
        hasSeenOnboarding: true,
        isLoggedIn: true,
        isEmailVerified: false,
      ),
    );

    expect(destination, StartupDestination.auth);
  });

  test("returns home when the user is logged in and verified", () async {
    final destination = await destinationFor(
      const SessionStatus(
        hasSeenOnboarding: true,
        isLoggedIn: true,
        isEmailVerified: true,
      ),
    );

    expect(destination, StartupDestination.home);
  });

  test(
    "returns home for a verified session even without the onboarding flag",
    () async {
      final destination = await destinationFor(
        const SessionStatus(
          hasSeenOnboarding: false,
          isLoggedIn: true,
          isEmailVerified: true,
        ),
      );

      expect(destination, StartupDestination.home);
    },
  );

  test("returns the repository failure", () async {
    const failure = UnknownFailure("error");
    when(() => repository.getSessionStatus())
        .thenAnswer((_) async => const AppFailure(failure));

    final result = await useCase(const NoParams());

    expect(result, isA<AppFailure<StartupDestination>>());
  });
}
