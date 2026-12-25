import "package:equatable/equatable.dart";

class SignUpData extends Equatable {
  const SignUpData({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });

  final String name;
  final String email;
  final String phone;
  final String password;

  @override
  List<Object?> get props => [name, email, phone, password];
}
