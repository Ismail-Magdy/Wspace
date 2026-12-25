import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/core/firebase/firestore_parsing.dart";
import "package:wspace/features/profile/domain/entities/user_profile.dart";

abstract class UserProfileModel {
  /// Reads users/{uid}, Falling Back To The Sign In Account For The Name And
  /// Photo, And To [defaultNotifications] Until The Switch Is Saved.
  static UserProfile fromMap(
    String uid,
    Map<String, dynamic>? map, {
    required String email,
    required String? displayName,
    required String? authPhotoUrl,
    required bool canChangePassword,
    required bool defaultNotifications,
  }) {
    final data = map ?? const <String, dynamic>{};
    final name = FirestoreParsing.string(data[FirebaseConstants.fieldName]);
    final photo = FirestoreParsing.string(
      data[FirebaseConstants.fieldPhotoUrl],
    );
    final storedEmail = FirestoreParsing.string(
      data[FirebaseConstants.fieldEmail],
    );
    final notifications = data[FirebaseConstants.fieldNotificationsEnabled];
    final fallbackPhoto = authPhotoUrl ?? "";

    return UserProfile(
      uid: uid,
      name: name.isNotEmpty ? name : (displayName ?? "").trim(),
      email: email.isNotEmpty ? email : storedEmail,
      phone: FirestoreParsing.string(data[FirebaseConstants.fieldPhone]),
      governorate: FirestoreParsing.string(
        data[FirebaseConstants.fieldGovernorate],
      ),
      photoUrl: photo.isNotEmpty
          ? photo
          : (fallbackPhoto.isNotEmpty ? fallbackPhoto : null),
      points: FirestoreParsing.integer(data[FirebaseConstants.fieldPoints]),
      notificationsEnabled: notifications is bool
          ? notifications
          : defaultNotifications,
      canChangePassword: canChangePassword,
    );
  }
}
