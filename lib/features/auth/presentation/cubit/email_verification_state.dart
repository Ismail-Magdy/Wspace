sealed class EmailVerificationState {
  const EmailVerificationState();
}

class EmailVerificationIdle extends EmailVerificationState {
  const EmailVerificationIdle();
}

class EmailVerificationResending extends EmailVerificationState {
  const EmailVerificationResending();
}

/// The Link Was Resent. Resending Stays Disabled During The Cooldown.
class EmailVerificationResent extends EmailVerificationState {
  const EmailVerificationResent();
}

class EmailVerificationResendFailure extends EmailVerificationState {
  const EmailVerificationResendFailure(this.message);
  final String message;
}

class EmailVerificationSigningOut extends EmailVerificationState {
  const EmailVerificationSigningOut();
}

class EmailVerificationSignedOut extends EmailVerificationState {
  const EmailVerificationSignedOut();
}
