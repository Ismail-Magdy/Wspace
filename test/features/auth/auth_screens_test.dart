import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/routing/app_router.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/features/auth/domain/entities/auth_user.dart";
import "package:wspace/features/auth/domain/entities/sign_up_data.dart";
import "package:wspace/features/auth/domain/use_cases/send_email_verification_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_in_with_email_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_in_with_google_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_out_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_up_with_email_use_case.dart";
import "package:wspace/features/auth/presentation/cubit/email_verification_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/sign_in_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/sign_up_cubit.dart";
import "package:wspace/features/auth/presentation/screens/login_screen.dart";
import "package:wspace/features/root/presentation/screens/root_screen.dart";
import "package:wspace/wspace_app.dart";

import "../../helpers/home_cubit_stub.dart";

class MockSignInWithEmail extends Mock implements SignInWithEmailUseCase {}

class MockSignUpWithEmail extends Mock implements SignUpWithEmailUseCase {}

class MockSignInWithGoogle extends Mock implements SignInWithGoogleUseCase {}

class MockSendEmailVerification extends Mock
    implements SendEmailVerificationUseCase {}

class MockSignOut extends Mock implements SignOutUseCase {}

void main() {
  late MockSignInWithEmail signInWithEmail;
  late MockSignUpWithEmail signUpWithEmail;
  late MockSignOut signOut;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const SignInWithEmailParams(email: "", password: ""));
    registerFallbackValue(
      const SignUpData(name: "", email: "", phone: "", password: ""),
    );
  });

  setUp(() {
    signInWithEmail = MockSignInWithEmail();
    signUpWithEmail = MockSignUpWithEmail();
    signOut = MockSignOut();
    final signInWithGoogle = MockSignInWithGoogle();
    when(() => signOut(any())).thenAnswer((_) async => const AppSuccess(null));

    registerStubHomeCubit();
    getIt
      ..registerFactory<SignInCubit>(
        () => SignInCubit(signInWithEmail, signInWithGoogle),
      )
      ..registerFactory<SignUpCubit>(
        () => SignUpCubit(signUpWithEmail, signInWithGoogle),
      )
      ..registerFactory<EmailVerificationCubit>(
        () => EmailVerificationCubit(MockSendEmailVerification(), signOut),
      );
  });

  tearDown(getIt.reset);

  Future<void> pumpRoute(WidgetTester tester, String route) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      WspaceApp(
        appRouter: AppRouter(),
        initialRoute: route,
        showConnectivityOverlay: false,
        trackFavorites: false,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> enterLogin(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).at(0), "a@b.com");
    await tester.enterText(find.byType(TextFormField).at(1), "password");
    await tester.tap(find.text("تسجيل دخول"));
    await tester.pumpAndSettle();
  }

  testWidgets("a verified user lands on home", (tester) async {
    when(() => signInWithEmail(any())).thenAnswer(
      (_) async => const AppSuccess(
        AuthUser(uid: "uid", email: "a@b.com", isEmailVerified: true),
      ),
    );
    await pumpRoute(tester, Routes.loginScreen);

    await enterLogin(tester);

    expect(find.byType(RootScreen), findsOneWidget);
  });

  testWidgets("an unverified user sees the notice and is signed out on OK", (
    tester,
  ) async {
    when(() => signInWithEmail(any())).thenAnswer(
      (_) async => const AppSuccess(
        AuthUser(uid: "uid", email: "a@b.com", isEmailVerified: false),
      ),
    );
    await pumpRoute(tester, Routes.loginScreen);

    await enterLogin(tester);
    expect(find.text("حسابك لسه مش مفعّل"), findsOneWidget);
    expect(find.text("إعادة إرسال الرابط"), findsOneWidget);

    await tester.tap(find.text("موافق"));
    await tester.pumpAndSettle();

    verify(() => signOut(any())).called(1);
    expect(find.text("حسابك لسه مش مفعّل"), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets("login does not call Firebase with an empty form", (
    tester,
  ) async {
    await pumpRoute(tester, Routes.loginScreen);

    await tester.tap(find.text("تسجيل دخول"));
    await tester.pumpAndSettle();

    verifyNever(() => signInWithEmail(any()));
  });

  testWidgets("sign up requires accepting the terms", (tester) async {
    await pumpRoute(tester, Routes.signUpScreen);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), "Ali");
    await tester.enterText(fields.at(1), "ali@example.com");
    await tester.enterText(fields.at(2), "01012345678");
    await tester.enterText(fields.at(3), "password123");
    await tester.enterText(fields.at(4), "password123");

    await tester.ensureVisible(find.text("إنشاء حساب"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("إنشاء حساب"));
    await tester.pumpAndSettle();

    expect(
      find.text("برجاء الموافقة على الشروط والأحكام للمتابعة"),
      findsOneWidget,
    );
    verifyNever(() => signUpWithEmail(any()));
  });

  testWidgets("after sign up the notice leads to a prefilled login", (
    tester,
  ) async {
    when(() => signUpWithEmail(any()))
        .thenAnswer((_) async => const AppSuccess(null));
    await pumpRoute(tester, Routes.signUpScreen);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), "Ali");
    await tester.enterText(fields.at(1), "ali@example.com");
    await tester.enterText(fields.at(2), "01012345678");
    await tester.enterText(fields.at(3), "password123");
    await tester.enterText(fields.at(4), "password123");
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.ensureVisible(find.text("إنشاء حساب"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("إنشاء حساب"));
    await tester.pumpAndSettle();

    expect(find.text("تم إرسال رابط التفعيل"), findsOneWidget);

    await tester.tap(find.text("موافق"));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text("ali@example.com"), findsOneWidget);
  });
}
