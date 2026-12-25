import "dart:async";

import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/features/auth/domain/use_cases/send_email_verification_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_out_use_case.dart";
import "package:wspace/features/auth/presentation/cubit/email_verification_state.dart";

/// Drives The Verification Notice: The Unverified User Stays Signed In Only
/// So The Link Can Be Resent, And Is Signed Out When The Notice Is Closed.
class EmailVerificationCubit extends Cubit<EmailVerificationState> {
  EmailVerificationCubit(
    this._sendEmailVerificationUseCase,
    this._signOutUseCase,
  ) : super(const EmailVerificationIdle());

  final SendEmailVerificationUseCase _sendEmailVerificationUseCase;
  final SignOutUseCase _signOutUseCase;
  Timer? _cooldownTimer;

  bool get canResend =>
      state is EmailVerificationIdle || state is EmailVerificationResendFailure;

  Future<void> resend() async {
    if (!canResend) {
      return;
    }
    emit(const EmailVerificationResending());

    final result = await _sendEmailVerificationUseCase(const NoParams());
    if (isClosed || state is! EmailVerificationResending) {
      return;
    }

    switch (result) {
      case AppSuccess():
        emit(const EmailVerificationResent());
        _cooldownTimer = Timer(AppConstants.verificationResendCooldown, () {
          if (!isClosed && state is EmailVerificationResent) {
            emit(const EmailVerificationIdle());
          }
        });
      case AppFailure(:final failure):
        emit(EmailVerificationResendFailure(failure.message));
    }
  }

  Future<void> signOut() async {
    if (state is EmailVerificationSigningOut ||
        state is EmailVerificationSignedOut) {
      return;
    }
    _cooldownTimer?.cancel();
    emit(const EmailVerificationSigningOut());

    // Closing The Notice Is Never Blocked, Even If Signing Out Fails
    await _signOutUseCase(const NoParams());
    if (isClosed) {
      return;
    }
    emit(const EmailVerificationSignedOut());
  }

  @override
  Future<void> close() {
    _cooldownTimer?.cancel();
    return super.close();
  }
}
