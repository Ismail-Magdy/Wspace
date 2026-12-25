import "package:cloud_firestore/cloud_firestore.dart";
import "package:wspace/core/firebase/firebase_constants.dart";

class UserModel {
  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    this.photoUrl,
  });

  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String? photoUrl;

  /// A New Profile Always Starts With Zero Points And A Server Timestamp.
  /// The Security Rules Enforce Both.
  Map<String, dynamic> toNewUserMap() {
    return {
      FirebaseConstants.fieldUid: uid,
      FirebaseConstants.fieldName: name,
      FirebaseConstants.fieldEmail: email,
      FirebaseConstants.fieldPhone: phone,
      FirebaseConstants.fieldPhotoUrl: photoUrl,
      FirebaseConstants.fieldPoints: 0,
      FirebaseConstants.fieldCreatedAt: FieldValue.serverTimestamp(),
    };
  }
}
