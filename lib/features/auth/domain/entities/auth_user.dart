import "package:equatable/equatable.dart";

class AuthUser extends Equatable {
  const AuthUser({
    required this.uid,
    required this.email,
    required this.isEmailVerified,
  });

  final String uid;
  final String email;
  final bool isEmailVerified;

  @override
  List<Object?> get props => [uid, email, isEmailVerified];
}
