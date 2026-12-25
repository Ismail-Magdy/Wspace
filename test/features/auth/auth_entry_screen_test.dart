import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/core/routing/app_router.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/features/auth/domain/use_cases/sign_in_with_email_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_in_with_google_use_case.dart";
import "package:wspace/features/auth/domain/use_cases/sign_up_with_email_use_case.dart";
import "package:wspace/features/auth/presentation/cubit/sign_in_cubit.dart";
import "package:wspace/features/auth/presentation/cubit/sign_up_cubit.dart";
import "package:wspace/features/auth/presentation/screens/login_screen.dart";
import "package:wspace/features/auth/presentation/screens/sign_up_screen.dart";
import "package:wspace/wspace_app.dart";

class MockSignInWithEmail extends Mock implements SignInWithEmailUseCase {}

class MockSignUpWithEmail extends Mock implements SignUpWithEmailUseCase {}

class MockSignInWithGoogle extends Mock implements SignInWithGoogleUseCase {}

void main() {
  setUp(() {
    getIt
      ..registerFactory<SignInCubit>(
        () => SignInCubit(MockSignInWithEmail(), MockSignInWithGoogle()),
      )
      ..registerFactory<SignUpCubit>(
        () => SignUpCubit(MockSignUpWithEmail(), MockSignInWithGoogle()),
      );
  });

  tearDown(getIt.reset);

  Future<void> pumpAuthEntry(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      WspaceApp(
        appRouter: AppRouter(),
        initialRoute: Routes.authEntryScreen,
        showConnectivityOverlay: false,
        trackFavorites: false,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets("create account opens sign up", (tester) async {
    await pumpAuthEntry(tester);

    await tester.tap(find.text("إنشاء حساب جديد"));
    await tester.pumpAndSettle();

    expect(find.byType(SignUpScreen), findsOneWidget);
  });

  testWidgets("sign in opens login", (tester) async {
    await pumpAuthEntry(tester);

    await tester.tap(find.text("تسجيل دخول"));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
