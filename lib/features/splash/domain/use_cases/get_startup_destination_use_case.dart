import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/splash/domain/entities/session_status.dart";
import "package:wspace/features/splash/domain/entities/startup_destination.dart";
import "package:wspace/features/splash/domain/repositories/splash_repository.dart";

class GetStartupDestinationUseCase
    implements UseCase<StartupDestination, NoParams> {
  GetStartupDestinationUseCase(this._repository);

  final SplashRepository _repository;

  @override
  Future<AppResult<StartupDestination>> call(NoParams params) async {
    final result = await _repository.getSessionStatus();

    return switch (result) {
      AppSuccess(:final data) => AppSuccess(_destinationFor(data)),
      AppFailure(:final failure) => AppFailure(failure),
    };
  }

  /// A Verified Session Always Wins, Even If The Onboarding Flag Was Lost
  /// (For Example After Reinstalling On iOS, Where The Session Survives).
  StartupDestination _destinationFor(SessionStatus status) {
    if (status.isLoggedIn && status.isEmailVerified) {
      return .home;
    }

    if (!status.hasSeenOnboarding) {
      return .onboarding;
    }

    return .auth;
  }
}
