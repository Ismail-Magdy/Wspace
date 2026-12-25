import "package:google_sign_in/google_sign_in.dart";

/// Google Sign In Must Be Initialized Exactly Once, But Signing In (Auth)
/// And Signing Out (Profile) Live In Different Features. Both Use This One
/// Instance, Which Initializes On First Use And Retries After A Failure.
class GoogleSignInClient {
  GoogleSignInClient(this._googleSignIn);

  final GoogleSignIn _googleSignIn;
  Future<void>? _initialization;

  Future<void> _ensureInitialized() {
    return _initialization ??= _googleSignIn.initialize().catchError((
      Object error,
    ) {
      _initialization = null;
      throw error;
    });
  }

  /// Opens The Native Account Picker.
  Future<GoogleSignInAccount> authenticate() async {
    await _ensureInitialized();
    return _googleSignIn.authenticate();
  }

  /// Clears The Google Session So The Picker Shows Again Next Time. Does
  /// Nothing When The User Did Not Sign In With Google.
  Future<void> signOut() async {
    try {
      await _ensureInitialized();
      await _googleSignIn.signOut();
    } on Object {
      // Nothing To Clear
    }
  }
}
