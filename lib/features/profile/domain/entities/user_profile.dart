import "package:equatable/equatable.dart";
import "package:wspace/core/helpers/constants/profile_requirements.dart";

class UserProfile extends Equatable {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.governorate,
    required this.photoUrl,
    required this.points,
    required this.notificationsEnabled,
    required this.canChangePassword,
  });

  final String uid;
  final String name;
  final String email;

  /// Empty When Not Set Yet, As With Many Google Accounts.
  final String phone;
  final String governorate;
  final String? photoUrl;
  final int points;
  final bool notificationsEnabled;

  /// Only Accounts With A Password Can Reset It; Google Accounts Cannot.
  final bool canChangePassword;

  bool get isCompleteForBooking => ProfileRequirements.isComplete(
    name: name,
    phone: phone,
    governorate: governorate,
  );

  UserProfile copyWith({bool? notificationsEnabled}) {
    return UserProfile(
      uid: uid,
      name: name,
      email: email,
      phone: phone,
      governorate: governorate,
      photoUrl: photoUrl,
      points: points,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      canChangePassword: canChangePassword,
    );
  }

  @override
  List<Object?> get props => [
    uid,
    name,
    email,
    phone,
    governorate,
    photoUrl,
    points,
    notificationsEnabled,
    canChangePassword,
  ];
}
