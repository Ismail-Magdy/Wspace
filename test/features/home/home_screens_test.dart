import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/routing/app_router.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/features/home/domain/entities/home_profile.dart";
import "package:wspace/features/home/domain/entities/workspace_category.dart";
import "package:wspace/features/home/domain/use_cases/get_workspaces_use_case.dart";
import "package:wspace/features/home/presentation/cubit/home_cubit.dart";
import "package:wspace/features/home/presentation/cubit/home_state.dart";
import "package:wspace/features/home/presentation/cubit/search_cubit.dart";
import "package:wspace/wspace_app.dart";

import "../../helpers/home_cubit_stub.dart";
import "home_mocks.dart";
import "home_test_data.dart";

final _workspaces = [
  workspace(id: "a", name: "أكاديمية النور", roomTypes: ["shared"]),
  workspace(id: "c", name: "مساحة طوخ", city: "طوخ"),
];

HomeLoaded _loaded({List<dynamic>? workspaces}) => HomeLoaded(
  governorate: "القليوبية",
  profile: const HomeProfile(name: "منى أحمد", points: 120),
  banners: const [],
  workspaces: workspaces?.cast() ?? _workspaces,
  category: WorkspaceCategory.all,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GetWorkspacesParams(governorate: ""));
    registerFallbackValue(WorkspaceCategory.all);
  });

  void usePhoneView(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<MockHomeCubit> pumpHome(WidgetTester tester, HomeState state) async {
    usePhoneView(tester);
    final cubit = MockHomeCubit();
    when(() => cubit.state).thenReturn(state);
    when(cubit.load).thenAnswer((_) async {});
    when(cubit.retry).thenAnswer((_) async {});
    when(cubit.refresh).thenAnswer((_) async {});
    getIt.registerFactory<HomeCubit>(() => cubit);
    addTearDown(getIt.reset);

    await tester.pumpWidget(
      WspaceApp(
        appRouter: AppRouter(),
        initialRoute: Routes.rootScreen,
        showConnectivityOverlay: false,
        trackFavorites: false,
      ),
    );
    await tester.pump();
    return cubit;
  }

  testWidgets("home shows the header, points, and nearby workspaces", (
    tester,
  ) async {
    final cubit = await pumpHome(tester, _loaded());

    expect(find.textContaining("يا منى"), findsOneWidget);
    expect(find.text("القليوبية"), findsOneWidget);
    expect(find.text("120 / 1000 نقطة"), findsOneWidget);
    expect(find.text("أماكن قريبة منك"), findsOneWidget);
    expect(find.text("أكاديمية النور"), findsOneWidget);

    await tester.tap(find.text("مكاتب فردية"));
    verify(() => cubit.selectCategory(WorkspaceCategory.privateOffices))
        .called(1);
  });

  testWidgets("home shows a skeleton while loading", (tester) async {
    await pumpHome(tester, const HomeLoading("القليوبية"));

    final skeleton = find.byWidgetPredicate((widget) => widget is Skeletonizer);
    expect(tester.widget<Skeletonizer>(skeleton).enabled, isTrue);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets("home explains an empty governorate", (tester) async {
    await pumpHome(tester, _loaded(workspaces: const []));

    expect(
      find.text("لا توجد أماكن متاحة في القليوبية حالياً"),
      findsOneWidget,
    );
  });

  testWidgets("offline home retries", (tester) async {
    final cubit = await pumpHome(tester, const HomeOffline("القليوبية"));

    expect(find.text("إنت أوفلاين دلوقتي !"), findsOneWidget);
    await tester.tap(find.text("حاول تاني"));
    verify(cubit.retry).called(1);
  });

  testWidgets("the bell opens an empty notifications screen", (tester) async {
    await pumpHome(tester, _loaded());

    await tester.tap(find.bySemanticsLabel("الإشعارات"));
    await tester.pumpAndSettle();

    expect(find.text("لا توجد إشعارات حالياً"), findsOneWidget);
  });

  group("search", () {
    Future<void> pumpSearch(WidgetTester tester) async {
      usePhoneView(tester);
      final getWorkspaces = MockGetWorkspaces();
      final getGovernorate = MockGetGovernorate();
      final getRecent = MockGetRecent();
      final addRecent = MockAddRecent();
      when(() => getWorkspaces(any()))
          .thenAnswer((_) async => AppSuccess(_workspaces));
      when(() => getGovernorate(any()))
          .thenAnswer((_) async => const AppSuccess("القليوبية"));
      when(() => getRecent(any()))
          .thenAnswer((_) async => const AppSuccess(["بنها"]));
      when(() => addRecent(any()))
          .thenAnswer((_) async => const AppSuccess(["بنها"]));

      getIt.registerFactory<SearchCubit>(
        () => SearchCubit(
          getWorkspaces,
          getGovernorate,
          getRecent,
          addRecent,
          MockClearRecent(),
        ),
      );
      registerStubHomeCubit();
      addTearDown(getIt.reset);

      await tester.pumpWidget(
        WspaceApp(
          appRouter: AppRouter(),
          initialRoute: Routes.searchScreen,
          showConnectivityOverlay: false,
          trackFavorites: false,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets("shows recent searches and suggested cities", (tester) async {
      await pumpSearch(tester);

      expect(find.text("أماكن بحثت عنها"), findsOneWidget);
      expect(find.text("أماكن مقترحة"), findsOneWidget);
      expect(find.bySemanticsLabel("طوخ"), findsOneWidget);
    });

    testWidgets("typing filters on the device and the chip clears it", (
      tester,
    ) async {
      await pumpSearch(tester);

      await tester.enterText(find.byType(TextFormField), "النور");
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.text("أكاديمية النور"), findsOneWidget);
      expect(find.text("مساحة طوخ"), findsNothing);

      await tester.tap(find.byTooltip("مسح البحث"));
      await tester.pumpAndSettle();
      expect(find.text("أماكن مقترحة"), findsOneWidget);
    });

    testWidgets("a city card shows that city's workspaces", (tester) async {
      await pumpSearch(tester);

      await tester.tap(find.bySemanticsLabel("طوخ"));
      await tester.pumpAndSettle();

      expect(find.text("مساحة طوخ"), findsOneWidget);
      expect(find.text("أكاديمية النور"), findsNothing);
    });

    testWidgets("no matches shows the empty state", (tester) async {
      await pumpSearch(tester);

      await tester.enterText(find.byType(TextFormField), "غير موجود");
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.text("مفيش أماكن مطابقة لبحثك"), findsOneWidget);
    });
  });
}
