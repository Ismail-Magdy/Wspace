import "package:equatable/equatable.dart";

class SessionStatus extends Equatable {
  const SessionStatus({
    required this.hasSeenOnboarding,
    required this.isLoggedIn,
    required this.isEmailVerified,
  });

  final bool hasSeenOnboarding;
  final bool isLoggedIn;
  final bool isEmailVerified;

  @override
  List<Object?> get props => [hasSeenOnboarding, isLoggedIn, isEmailVerified];
}
