import "package:wspace/features/profile/domain/entities/user_profile.dart";

/// A Placeholder Profile Drawn By The Skeleton While The Real One Loads.
abstract class ProfileSkeletonData {
  static const UserProfile profile = UserProfile(
    uid: "skeleton",
    name: "اسم المستخدم هنا",
    email: "user.name@email.com",
    phone: "01000000000",
    governorate: "القاهرة",
    photoUrl: null,
    points: 50,
    notificationsEnabled: true,
    canChangePassword: true,
  );
}
