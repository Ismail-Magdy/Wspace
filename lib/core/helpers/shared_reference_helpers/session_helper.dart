import "package:firebase_auth/firebase_auth.dart";
import "package:wspace/core/helpers/constants/storage_keys.dart";
import "package:wspace/core/helpers/shared_reference_helpers/shared_pref_helper.dart";

class SessionHelper {
  SessionHelper(this._firebaseAuth, this._sharedPrefHelper);

  final FirebaseAuth _firebaseAuth;
  final SharedPrefHelper _sharedPrefHelper;

  bool get isLoggedIn => _firebaseAuth.currentUser != null;

  User? get currentUser => _firebaseAuth.currentUser;

  bool get isEmailVerified => _firebaseAuth.currentUser?.emailVerified ?? false;

  bool get hasSeenOnboarding =>
      _sharedPrefHelper.getBool(StorageKeys.hasSeenOnboarding);

  Future<void> markOnboardingSeen() async {
    await _sharedPrefHelper.setBool(StorageKeys.hasSeenOnboarding, true);
  }

  /// Refreshes The Cached User From The Server, So Changes Made Elsewhere
  /// (Email Verified, Account Disabled Or Deleted) Are Picked Up.
  Future<void> reloadCurrentUser() async {
    await _firebaseAuth.currentUser?.reload();
  }

  Future<void> signOut() => _firebaseAuth.signOut();

  Stream<bool> get sessionExpired =>
      _firebaseAuth.authStateChanges().map((user) => user == null);
}
