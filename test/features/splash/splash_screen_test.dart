import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/routing/app_router.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/features/auth/presentation/screens/auth_entry_screen.dart";
import "package:wspace/features/onboarding/domain/use_cases/complete_onboarding_use_case.dart";
import "package:wspace/features/onboarding/presentation/cubit/onboarding_cubit.dart";
import "package:wspace/features/onboarding/presentation/screens/onboarding_screen.dart";
import "package:wspace/features/splash/domain/entities/startup_destination.dart";
import "package:wspace/features/splash/domain/use_cases/get_startup_destination_use_case.dart";
import "package:wspace/features/splash/presentation/cubit/splash_cubit.dart";
import "package:wspace/features/splash/presentation/screens/splash_screen.dart";
import "package:wspace/features/root/presentation/screens/root_screen.dart";
import "package:wspace/wspace_app.dart";

import "../../helpers/home_cubit_stub.dart";

class MockGetStartupDestinationUseCase extends Mock
    implements GetStartupDestinationUseCase {}

class MockCompleteOnboardingUseCase extends Mock
    implements CompleteOnboardingUseCase {}

void main() {
  late MockGetStartupDestinationUseCase useCase;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    useCase = MockGetStartupDestinationUseCase();
    registerStubHomeCubit();
    getIt.registerFactory<SplashCubit>(() => SplashCubit(useCase));
    getIt.registerFactory<OnboardingCubit>(
      () => OnboardingCubit(MockCompleteOnboardingUseCase()),
    );
  });

  tearDown(getIt.reset);

  Future<void> pumpSplash(
    WidgetTester tester,
    StartupDestination destination,
  ) async {
    when(() => useCase(any())).thenAnswer((_) async => AppSuccess(destination));
    await tester.pumpWidget(
      WspaceApp(
        appRouter: AppRouter(),
        initialRoute: Routes.splashScreen,
        showConnectivityOverlay: false,
        trackFavorites: false,
      ),
    );
  }

  testWidgets("stays on splash until the animation finishes", (tester) async {
    await pumpSplash(tester, StartupDestination.home);
    await tester.pump(AppConstants.splashAnimationDuration ~/ 2);

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(SplashScreen))),
      TextDirection.rtl,
    );
  });

  testWidgets("opens onboarding on first launch", (tester) async {
    await pumpSplash(tester, StartupDestination.onboarding);
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets("opens the auth entry for a logged out user", (tester) async {
    await pumpSplash(tester, StartupDestination.auth);
    await tester.pumpAndSettle();

    expect(find.byType(AuthEntryScreen), findsOneWidget);
  });

  testWidgets("opens home for a verified user", (tester) async {
    await pumpSplash(tester, StartupDestination.home);
    await tester.pumpAndSettle();

    expect(find.byType(RootScreen), findsOneWidget);
  });
}
