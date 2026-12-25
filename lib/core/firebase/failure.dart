sealed class Failure {
  const Failure(this.message, {this.code});
  final String message;
  final String? code;
}

class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});
}

class PermissionFailure extends Failure {
  const PermissionFailure(super.message, {super.code});
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, {super.code});
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.code});
}

class TimeoutFailure extends Failure {
  const TimeoutFailure(super.message, {super.code});
}

/// The Data Changed Since It Was Shown, Such As A Time Slot Someone Else
/// Just Booked.
class ConflictFailure extends Failure {
  const ConflictFailure(super.message, {super.code});
}

/// Input Was Checked And Rejected, Such As An Expired Promo Code.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code});
}

class UnknownFailure extends Failure {
  const UnknownFailure(super.message, {super.code});
}
