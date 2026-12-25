import "package:fake_cloud_firestore/fake_cloud_firestore.dart";
import "package:firebase_auth_mocks/firebase_auth_mocks.dart";
import "package:flutter_test/flutter_test.dart";
import "package:google_sign_in/google_sign_in.dart";
import "package:wspace/core/firebase/google_sign_in_client.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/features/auth/data/data_sources/auth_remote_data_source.dart";
import "package:wspace/features/auth/domain/entities/sign_up_data.dart";

class MockGoogleSignIn extends Mock implements GoogleSignIn {}

class MockGoogleSignInAccount extends Mock implements GoogleSignInAccount {}

void main() {
  late FakeFirebaseFirestore firestore;
  late MockGoogleSignIn googleSignIn;
  late MockGoogleSignInAccount googleAccount;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    googleSignIn = MockGoogleSignIn();
    googleAccount = MockGoogleSignInAccount();
    when(() => googleSignIn.initialize()).thenAnswer((_) async {});
    when(() => googleSignIn.signOut()).thenAnswer((_) async {});
    when(() => googleSignIn.authenticate())
        .thenAnswer((_) async => googleAccount);
    when(() => googleAccount.displayName).thenReturn("Mona");
    when(() => googleAccount.authentication)
        .thenReturn(const GoogleSignInAuthentication(idToken: "id-token"));
  });

  AuthRemoteDataSourceImpl buildDataSource(MockFirebaseAuth auth) {
    return AuthRemoteDataSourceImpl(
      auth,
      firestore,
      GoogleSignInClient(googleSignIn),
    );
  }

  group("sign up", () {
    test(
      "creates the profile with zero points and keeps the user signed in",
      () async {
        final auth = MockFirebaseAuth(verifyEmailAutomatically: false);

        await buildDataSource(auth).signUpWithEmail(
          const SignUpData(
            name: "Ali",
            email: "ali@example.com",
            phone: "01012345678",
            password: "password123",
          ),
        );

        final uid = auth.currentUser!.uid;
        final profile = await firestore
            .collection(FirebaseConstants.usersCollection)
            .doc(uid)
            .get();
        expect(
          profile.data(),
          containsPair(FirebaseConstants.fieldName, "Ali"),
        );
        expect(
          profile.data(),
          containsPair(FirebaseConstants.fieldPhone, "01012345678"),
        );
        expect(profile.data(), containsPair(FirebaseConstants.fieldPoints, 0));
        expect(auth.currentUser!.displayName, "Ali");
      },
    );
  });

  group("sign in with email", () {
    test("reports an unverified email", () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(
          uid: "uid",
          email: "a@b.com",
          isEmailVerified: false,
        ),
      );

      final user = await buildDataSource(auth)
          .signInWithEmail(email: "a@b.com", password: "password");

      expect(user.isEmailVerified, isFalse);
    });
  });

  group("sign in with google", () {
    test("creates the profile on first sign in", () async {
      final auth = MockFirebaseAuth(
        mockUser: MockUser(
          uid: "google-uid",
          email: "mona@example.com",
          displayName: "Mona",
          photoURL: "https://example.com/photo.png",
        ),
      );

      await buildDataSource(auth).signInWithGoogle();

      final profile = await firestore
          .collection(FirebaseConstants.usersCollection)
          .doc("google-uid")
          .get();
      expect(profile.exists, isTrue);
      expect(profile.data(), containsPair(FirebaseConstants.fieldPoints, 0));
      expect(
        profile.data(),
        containsPair(
          FirebaseConstants.fieldPhotoUrl,
          "https://example.com/photo.png",
        ),
      );
    });

    test("keeps an existing profile untouched", () async {
      await firestore
          .collection(FirebaseConstants.usersCollection)
          .doc("google-uid")
          .set({FirebaseConstants.fieldPoints: 120});
      final auth = MockFirebaseAuth(
        mockUser: MockUser(uid: "google-uid", email: "mona@example.com"),
      );

      await buildDataSource(auth).signInWithGoogle();

      final profile = await firestore
          .collection(FirebaseConstants.usersCollection)
          .doc("google-uid")
          .get();
      expect(profile.data(), {FirebaseConstants.fieldPoints: 120});
    });

    test("throws AuthFailure when Google returns no id token", () async {
      when(() => googleAccount.authentication)
          .thenReturn(const GoogleSignInAuthentication(idToken: null));

      expect(
        buildDataSource(MockFirebaseAuth()).signInWithGoogle(),
        throwsA(isA<AuthFailure>()),
      );
    });

    test("initializes Google sign in only once", () async {
      final dataSource = buildDataSource(
        MockFirebaseAuth(
          mockUser: MockUser(uid: "uid", email: "a@b.com"),
        ),
      );

      await dataSource.signInWithGoogle();
      await dataSource.signInWithGoogle();

      verify(() => googleSignIn.initialize()).called(1);
    });
  });

  test("sign out clears the Firebase session", () async {
    final auth = MockFirebaseAuth(signedIn: true, mockUser: MockUser());

    await buildDataSource(auth).signOut();

    expect(auth.currentUser, isNull);
  });
}
