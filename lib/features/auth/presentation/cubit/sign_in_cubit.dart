import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/firebase_error_handler.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_in_with_email_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_in_with_google_use_case.dart";
import "package:wspace/features/auth/presentation/cubit/sign_in_state.dart";

class SignInCubit extends Cubit<SignInState> {
  SignInCubit(this._signInWithEmailUseCase, this._signInWithGoogleUseCase)
    : super(const SignInInitial());

  final SignInWithEmailUseCase _signInWithEmailUseCase;
  final SignInWithGoogleUseCase _signInWithGoogleUseCase;

  bool get _isBusy => state is SignInLoading || state is SignInGoogleLoading;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (_isBusy) {
      return;
    }
    emit(const SignInLoading());

    final result = await _signInWithEmailUseCase(
      SignInWithEmailParams(email: email.trim(), password: password),
    );
    if (isClosed) {
      return;
    }

    emit(switch (result) {
      AppSuccess(:final data) when data.isEmailVerified =>
        const SignInSuccess(),
      AppSuccess() => const SignInEmailNotVerified(),
      AppFailure(:final failure) => SignInFailure(failure.message),
    });
  }

  Future<void> signInWithGoogle() async {
    if (_isBusy) {
      return;
    }
    emit(const SignInGoogleLoading());

    final result = await _signInWithGoogleUseCase(const NoParams());
    if (isClosed) {
      return;
    }

    emit(switch (result) {
      AppSuccess() => const SignInSuccess(),
      AppFailure(:final failure)
          when failure.code == FirebaseErrorHandler.signInCanceledCode =>
        const SignInInitial(),
      AppFailure(:final failure) => SignInFailure(failure.message),
    });
  }
}
