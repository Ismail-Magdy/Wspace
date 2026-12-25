import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/features/auth/domain/use_cases/send_password_reset_email_use_case.dart";
import "package:wspace/features/auth/presentation/cubit/forgot_password_state.dart";

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._sendPasswordResetEmailUseCase)
    : super(const ForgotPasswordInitial());

  final SendPasswordResetEmailUseCase _sendPasswordResetEmailUseCase;

  Future<void> sendResetLink(String email) async {
    if (state is ForgotPasswordLoading) {
      return;
    }
    emit(const ForgotPasswordLoading());

    final result = await _sendPasswordResetEmailUseCase(email.trim());
    if (isClosed) {
      return;
    }

    emit(switch (result) {
      AppSuccess() => const ForgotPasswordSuccess(),
      AppFailure(:final failure) => ForgotPasswordFailure(failure.message),
    });
  }
}
