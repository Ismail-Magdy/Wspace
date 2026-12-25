import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/profile/domain/use_cases/log_out_use_case.dart";
import "package:wspace/features/profile/presentation/cubit/logout_state.dart";

class LogoutCubit extends Cubit<LogoutState> {
  LogoutCubit(this._logOut) : super(const LogoutIdle());

  final LogOutUseCase _logOut;

  Future<void> logOut() async {
    if (state is LogoutInProgress || state is LogoutDone) {
      return;
    }
    emit(const LogoutInProgress());
    final result = await _logOut(const NoParams());
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      AppSuccess() => const LogoutDone(),
      AppFailure(:final failure) => LogoutIdle(error: failure.message),
    });
  }
}
