sealed class SignInState {
  const SignInState();
}

class SignInInitial extends SignInState {
  const SignInInitial();
}

class SignInLoading extends SignInState {
  const SignInLoading();
}

class SignInGoogleLoading extends SignInState {
  const SignInGoogleLoading();
}

class SignInSuccess extends SignInState {
  const SignInSuccess();
}

class SignInEmailNotVerified extends SignInState {
  const SignInEmailNotVerified();
}

class SignInFailure extends SignInState {
  const SignInFailure(this.message);
  final String message;
}
