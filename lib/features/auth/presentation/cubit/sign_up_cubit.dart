import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/firebase_error_handler.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/auth/domain/entities/sign_up_data.dart";
import "package:wspace/features/auth/domain/use_cases/sign_in_with_google_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_up_with_email_use_case.dart";
import "package:wspace/features/auth/presentation/cubit/sign_up_state.dart";

class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit(this._signUpWithEmailUseCase, this._signInWithGoogleUseCase)
    : super(const SignUpInitial());

  final SignUpWithEmailUseCase _signUpWithEmailUseCase;
  final SignInWithGoogleUseCase _signInWithGoogleUseCase;

  bool get _isBusy => state is SignUpLoading || state is SignUpGoogleLoading;

  Future<void> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    if (_isBusy) {
      return;
    }
    emit(const SignUpLoading());

    final trimmedEmail = email.trim();
    final result = await _signUpWithEmailUseCase(
      SignUpData(
        name: name.trim(),
        email: trimmedEmail,
        phone: phone.trim(),
        password: password,
      ),
    );
    if (isClosed) {
      return;
    }

    emit(switch (result) {
      AppSuccess() => SignUpVerificationSent(trimmedEmail),
      AppFailure(:final failure) => SignUpFailure(failure.message),
    });
  }

  Future<void> signInWithGoogle() async {
    if (_isBusy) {
      return;
    }
    emit(const SignUpGoogleLoading());

    final result = await _signInWithGoogleUseCase(const NoParams());
    if (isClosed) {
      return;
    }

    emit(switch (result) {
      AppSuccess() => const SignUpGoogleSuccess(),
      AppFailure(:final failure)
          when failure.code == FirebaseErrorHandler.signInCanceledCode =>
        const SignUpInitial(),
      AppFailure(:final failure) => SignUpFailure(failure.message),
    });
  }
}
