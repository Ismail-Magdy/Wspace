import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/splash/domain/entities/startup_destination.dart";
import "package:wspace/features/splash/domain/use_cases/get_startup_destination_use_case.dart";
import "package:wspace/features/splash/presentation/cubit/splash_state.dart";

class SplashCubit extends Cubit<SplashState> {
  SplashCubit(this._getStartupDestinationUseCase)
    : super(const SplashInitial());

  final GetStartupDestinationUseCase _getStartupDestinationUseCase;

  Future<void> resolveDestination() async {
    final result = await _getStartupDestinationUseCase(const NoParams());

    if (isClosed) {
      return;
    }

    // If The Session Cannot Be Read, Login Is The Safe Place To Recover From
    final destination = switch (result) {
      AppSuccess(:final data) => data,
      AppFailure() => StartupDestination.auth,
    };

    emit(SplashResolved(destination));
  }
}
