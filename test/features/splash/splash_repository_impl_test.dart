import "package:firebase_auth/firebase_auth.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/shared_reference_helpers/session_helper.dart";
import "package:wspace/features/splash/data/repositories/splash_repository_impl.dart";
import "package:wspace/features/splash/domain/entities/session_status.dart";

class MockSessionHelper extends Mock implements SessionHelper {}

void main() {
  late MockSessionHelper sessionHelper;
  late SplashRepositoryImpl repository;

  setUp(() {
    sessionHelper = MockSessionHelper();
    repository = SplashRepositoryImpl(sessionHelper);
    when(() => sessionHelper.hasSeenOnboarding).thenReturn(true);
    when(() => sessionHelper.signOut()).thenAnswer((_) async {});
  });

  void stubUser({required bool isLoggedIn, required bool isEmailVerified}) {
    when(() => sessionHelper.isLoggedIn).thenReturn(isLoggedIn);
    when(() => sessionHelper.isEmailVerified).thenReturn(isEmailVerified);
  }

  test("does not refresh a verified user", () async {
    stubUser(isLoggedIn: true, isEmailVerified: true);

    final result = await repository.getSessionStatus();

    expect(result, isA<AppSuccess<SessionStatus>>());
    verifyNever(() => sessionHelper.reloadCurrentUser());
  });

  test("refreshes an unverified user to pick up a verified email", () async {
    var isEmailVerified = false;
    when(() => sessionHelper.isLoggedIn).thenReturn(true);
    when(() => sessionHelper.isEmailVerified)
        .thenAnswer((_) => isEmailVerified);
    when(() => sessionHelper.reloadCurrentUser()).thenAnswer((_) async {
      isEmailVerified = true;
    });

    final result = await repository.getSessionStatus();

    expect(
      (result as AppSuccess<SessionStatus>).data,
      const SessionStatus(
        hasSeenOnboarding: true,
        isLoggedIn: true,
        isEmailVerified: true,
      ),
    );
  });

  test("keeps the cached user when the refresh fails offline", () async {
    stubUser(isLoggedIn: true, isEmailVerified: false);
    when(() => sessionHelper.reloadCurrentUser())
        .thenThrow(FirebaseAuthException(code: "network-request-failed"));

    final result = await repository.getSessionStatus();

    expect(result, isA<AppSuccess<SessionStatus>>());
    verifyNever(() => sessionHelper.signOut());
  });

  test("signs out when the account was disabled", () async {
    stubUser(isLoggedIn: true, isEmailVerified: false);
    when(() => sessionHelper.reloadCurrentUser())
        .thenThrow(FirebaseAuthException(code: "user-disabled"));

    await repository.getSessionStatus();

    verify(() => sessionHelper.signOut()).called(1);
  });
}
