import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:google_sign_in/google_sign_in.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/features/auth/data/models/user_model.dart";
import "package:wspace/features/auth/domain/entities/auth_user.dart";
import "package:wspace/features/auth/domain/entities/sign_up_data.dart";

abstract class AuthRemoteDataSource {
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<void> signUpWithEmail(SignUpData data);

  Future<AuthUser> signInWithGoogle();

  Future<void> sendEmailVerification();

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._auth, this._firestore, this._googleSignIn);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;
  Future<void>? _googleInitialization;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirebaseConstants.usersCollection);

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    // The Cached Verification Flag Can Be Stale After Clicking The Email Link
    await credential.user!.reload();
    return _toAuthUser(_auth.currentUser ?? credential.user!);
  }

  @override
  Future<void> signUpWithEmail(SignUpData data) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: data.email,
      password: data.password,
    );
    final user = credential.user!;

    try {
      await user.updateDisplayName(data.name);
      await _users
          .doc(user.uid)
          .set(
            UserModel(
              uid: user.uid,
              name: data.name,
              email: user.email ?? data.email,
              phone: data.phone,
            ).toNewUserMap(),
          );
    } on Object {
      await _discardHalfRegisteredUser(user);
      rethrow;
    }

    try {
      await user.sendEmailVerification();
    } on Object {
      // The Account Is Ready, And The Verification Dialog Offers A Resend
    }
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    await _ensureGoogleInitialized();
    final account = await _googleSignIn.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const AuthFailure(
        "تعذر تسجيل الدخول بجوجل، يرجى المحاولة مرة أخرى",
      );
    }

    final credential = await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
    final user = credential.user!;

    try {
      await _createProfileIfMissing(user, fallbackName: account.displayName);
    } on Object {
      // Without A Profile The App Cannot Work, So The Sign In Is Undone.
      // The Profile Is Created On The Next Attempt.
      await signOut();
      rethrow;
    }

    return _toAuthUser(user);
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: "no-current-user");
    }
    await user.sendEmailVerification();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    try {
      // Clears The Google Session So The Picker Shows Again Next Time
      await _ensureGoogleInitialized();
      await _googleSignIn.signOut();
    } on Object {
      // Nothing To Clear When The User Did Not Use Google
    }
  }

  /// Initializes Google Sign In Once. A Failed Attempt Is Retried Next Time.
  Future<void> _ensureGoogleInitialized() {
    return _googleInitialization ??= _googleSignIn.initialize().catchError((
      Object error,
    ) {
      _googleInitialization = null;
      throw error;
    });
  }

  Future<void> _createProfileIfMissing(
    User user, {
    required String? fallbackName,
  }) async {
    final document = _users.doc(user.uid);
    final snapshot = await document.get();
    if (snapshot.exists) {
      return;
    }

    await document.set(
      UserModel(
        uid: user.uid,
        name: user.displayName ?? fallbackName ?? "",
        email: user.email ?? "",
        phone: user.phoneNumber,
        photoUrl: user.photoURL,
      ).toNewUserMap(),
    );
  }

  /// Never Leaves An Account Without A Profile: Deletes It, Or At Least
  /// Signs It Out If Deleting Fails.
  Future<void> _discardHalfRegisteredUser(User user) async {
    try {
      await user.delete();
    } on Object {
      await _auth.signOut();
    }
  }

  AuthUser _toAuthUser(User user) {
    return AuthUser(
      uid: user.uid,
      email: user.email ?? "",
      isEmailVerified: user.emailVerified,
    );
  }
}
