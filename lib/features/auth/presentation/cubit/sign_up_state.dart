sealed class SignUpState {
  const SignUpState();
}

class SignUpInitial extends SignUpState {
  const SignUpInitial();
}

class SignUpLoading extends SignUpState {
  const SignUpLoading();
}

class SignUpGoogleLoading extends SignUpState {
  const SignUpGoogleLoading();
}

class SignUpVerificationSent extends SignUpState {
  const SignUpVerificationSent(this.email);
  final String email;
}

class SignUpGoogleSuccess extends SignUpState {
  const SignUpGoogleSuccess();
}

class SignUpFailure extends SignUpState {
  const SignUpFailure(this.message);
  final String message;
}
