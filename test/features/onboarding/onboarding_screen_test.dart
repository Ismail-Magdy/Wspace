import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/routing/app_router.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/features/auth/presentation/screens/auth_entry_screen.dart";
import "package:wspace/features/onboarding/domain/use_cases/complete_onboarding_use_case.dart";
import "package:wspace/features/onboarding/presentation/cubit/onboarding_cubit.dart";
import "package:wspace/wspace_app.dart";

class MockCompleteOnboardingUseCase extends Mock
    implements CompleteOnboardingUseCase {}

void main() {
  late MockCompleteOnboardingUseCase useCase;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    useCase = MockCompleteOnboardingUseCase();
    when(() => useCase(any())).thenAnswer((_) async => const AppSuccess(null));
    getIt.registerFactory<OnboardingCubit>(() => OnboardingCubit(useCase));
  });

  tearDown(getIt.reset);

  Future<void> pumpOnboarding(WidgetTester tester) async {
    await tester.pumpWidget(
      WspaceApp(
        appRouter: AppRouter(),
        initialRoute: Routes.onBoardingScreen,
        showConnectivityOverlay: false,
        trackFavorites: false,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets("first page shows skip without back", (tester) async {
    await pumpOnboarding(tester);

    expect(find.text("اعمل في المكان المناسب لك"), findsOneWidget);
    expect(find.text("تخطي"), findsOneWidget);
    expect(find.text("السابق"), findsNothing);
  });

  testWidgets("next walks to the last page, which has no skip", (tester) async {
    await pumpOnboarding(tester);

    await tester.tap(find.text("التالي"));
    await tester.pumpAndSettle();
    expect(find.text("اكتشف أفضل الأماكن"), findsOneWidget);
    expect(find.text("السابق"), findsOneWidget);
    expect(find.text("تخطي"), findsOneWidget);

    await tester.tap(find.text("التالي"));
    await tester.pumpAndSettle();
    expect(find.text("اجمع النقاط"), findsOneWidget);
    expect(find.text("ابدأ الآن"), findsOneWidget);
    expect(find.text("تخطي"), findsNothing);
  });

  testWidgets("back returns to the previous page", (tester) async {
    await pumpOnboarding(tester);
    await tester.tap(find.text("التالي"));
    await tester.pumpAndSettle();

    await tester.tap(find.text("السابق"));
    await tester.pumpAndSettle();

    expect(find.text("اعمل في المكان المناسب لك"), findsOneWidget);
  });

  testWidgets("skip saves the flag and opens the auth entry", (tester) async {
    await pumpOnboarding(tester);

    await tester.tap(find.text("تخطي"));
    await tester.pumpAndSettle();

    verify(() => useCase(any())).called(1);
    expect(find.byType(AuthEntryScreen), findsOneWidget);
  });

  testWidgets("start now saves the flag and opens the auth entry", (
    tester,
  ) async {
    await pumpOnboarding(tester);
    await tester.tap(find.text("التالي"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("التالي"));
    await tester.pumpAndSettle();

    await tester.tap(find.text("ابدأ الآن"));
    await tester.pumpAndSettle();

    verify(() => useCase(any())).called(1);
    expect(find.byType(AuthEntryScreen), findsOneWidget);
  });
}
