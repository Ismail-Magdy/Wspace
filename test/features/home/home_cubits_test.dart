import "dart:async";

import "package:bloc_test/bloc_test.dart";
import "package:flutter_test/flutter_test.dart";
import "package:internet_connection_checker_plus/internet_connection_checker_plus.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/home/domain/entities/home_profile.dart";
import "package:wspace/features/home/domain/entities/workspace_category.dart";
import "package:wspace/features/home/domain/use_cases/get_active_banners_use_case.dart";
import "package:wspace/features/home/domain/use_cases/get_workspaces_use_case.dart";
import "package:wspace/features/home/presentation/cubit/home_cubit.dart";
import "package:wspace/features/home/presentation/cubit/home_state.dart";
import "package:wspace/features/home/presentation/cubit/search_cubit.dart";
import "package:wspace/features/home/presentation/cubit/search_state.dart";

import "home_mocks.dart";
import "home_test_data.dart";

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GetWorkspacesParams(governorate: ""));
    registerFallbackValue(const GetActiveBannersParams());
  });

  late MockGetWorkspaces getWorkspaces;
  late MockGetGovernorate getGovernorate;

  setUp(() {
    getWorkspaces = MockGetWorkspaces();
    getGovernorate = MockGetGovernorate();
    when(() => getGovernorate(any()))
        .thenAnswer((_) async => const AppSuccess("القليوبية"));
    when(() => getWorkspaces(any()))
        .thenAnswer((_) async => AppSuccess(sampleWorkspaces));
  });

  group("HomeCubit", () {
    late MockGetBanners getBanners;
    late MockGetProfile getProfile;
    late MockSaveGovernorate saveGovernorate;
    late MockNetworkInfo networkInfo;
    late StreamController<InternetStatus> connection;

    setUp(() {
      getBanners = MockGetBanners();
      getProfile = MockGetProfile();
      saveGovernorate = MockSaveGovernorate();
      networkInfo = MockNetworkInfo();
      connection = StreamController<InternetStatus>.broadcast();
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => networkInfo.onStatusChange)
          .thenAnswer((_) => connection.stream);
      when(() => getBanners(any()))
          .thenAnswer((_) async => const AppSuccess([]));
      when(() => getProfile(any())).thenAnswer(
        (_) async => const AppSuccess(HomeProfile(name: "منى", points: 40)),
      );
      when(() => saveGovernorate(any()))
          .thenAnswer((_) async => const AppSuccess(null));
    });

    tearDown(() => connection.close());

    HomeCubit build() => HomeCubit(
      getWorkspaces,
      getBanners,
      getProfile,
      getGovernorate,
      saveGovernorate,
      networkInfo,
    );

    blocTest<HomeCubit, HomeState>(
      "loads the saved governorate's workspaces, banners, and profile",
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<HomeLoading>(),
        isA<HomeLoaded>()
            .having((s) => s.governorate, "governorate", "القليوبية")
            .having((s) => s.profile?.points, "points", 40)
            .having((s) => s.visibleWorkspaces, "list", hasLength(3)),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      "shows offline without reading Firestore when there is no internet",
      build: () {
        when(() => networkInfo.isConnected).thenAnswer((_) async => false);
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [isA<HomeLoading>(), isA<HomeOffline>()],
      verify: (_) => verifyNever(() => getWorkspaces(any())),
    );

    blocTest<HomeCubit, HomeState>(
      "a network failure shows offline and other failures show the error",
      build: () {
        when(
          () => getWorkspaces(any()),
        ).thenAnswer((_) async => const AppFailure(NetworkFailure("offline")));
        return build();
      },
      act: (cubit) async {
        await cubit.load();
        when(() => getWorkspaces(any())).thenAnswer(
          (_) async => const AppFailure(PermissionFailure("denied")),
        );
        await cubit.retry();
      },
      expect: () => [
        isA<HomeLoading>(),
        isA<HomeOffline>(),
        isA<HomeLoading>(),
        isA<HomeError>().having((s) => s.message, "message", "denied"),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      "filters by category without another read",
      build: build,
      act: (cubit) async {
        await cubit.load();
        cubit.selectCategory(WorkspaceCategory.meetingRooms);
      },
      skip: 2,
      expect: () => [
        isA<HomeLoaded>().having(
          (s) => s.visibleWorkspaces.map((w) => w.id),
          "ids",
          ["b"],
        ),
      ],
      verify: (_) => verify(() => getWorkspaces(any())).called(1),
    );

    blocTest<HomeCubit, HomeState>(
      "goes offline when the connection drops and reloads when it returns",
      build: build,
      act: (cubit) async {
        await cubit.load();
        connection.add(InternetStatus.disconnected);
        await Future<void>.delayed(Duration.zero);
        connection.add(InternetStatus.connected);
        await Future<void>.delayed(Duration.zero);
      },
      wait: const Duration(milliseconds: 50),
      skip: 2,
      expect: () => [isA<HomeOffline>(), isA<HomeLoading>(), isA<HomeLoaded>()],
      verify: (_) => verify(() => getProfile(any())).called(1),
    );

    blocTest<HomeCubit, HomeState>(
      "saves a new governorate and refresh forces a new read",
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.changeGovernorate("الجيزة");
        await cubit.refresh();
      },
      verify: (_) {
        verify(() => saveGovernorate("الجيزة")).called(1);
        verify(
          () => getWorkspaces(
            const GetWorkspacesParams(
              governorate: "الجيزة",
              forceRefresh: true,
            ),
          ),
        ).called(1);
        verify(() => getProfile(any())).called(2);
      },
    );
  });

  group("SearchCubit", () {
    late MockGetRecent getRecent;
    late MockAddRecent addRecent;
    late MockClearRecent clearRecent;

    setUp(() {
      getRecent = MockGetRecent();
      addRecent = MockAddRecent();
      clearRecent = MockClearRecent();
      when(() => getRecent(any()))
          .thenAnswer((_) async => const AppSuccess(["قديم"]));
      when(() => addRecent(any()))
          .thenAnswer((_) async => const AppSuccess(["طوخ", "قديم"]));
      when(() => clearRecent(any()))
          .thenAnswer((_) async => const AppSuccess(null));
    });

    SearchCubit build() => SearchCubit(
      getWorkspaces,
      getGovernorate,
      getRecent,
      addRecent,
      clearRecent,
    );

    blocTest<SearchCubit, SearchState>(
      "loads recent searches and suggested cities from the cache",
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<SearchLoading>(),
        isA<SearchReady>()
            .having((s) => s.isBrowsing, "browsing", true)
            .having((s) => s.recentSearches, "recent", ["قديم"])
            .having((s) => s.suggestedCities.length, "cities", 2),
      ],
    );

    blocTest<SearchCubit, SearchState>(
      "debounces typing into one search",
      build: build,
      act: (cubit) async {
        await cubit.load();
        cubit
          ..onQueryChanged("ط")
          ..onQueryChanged("طو")
          ..onQueryChanged("طوخ");
        await Future<void>.delayed(const Duration(milliseconds: 350));
      },
      skip: 2,
      expect: () => [
        isA<SearchReady>().having((s) => s.query, "query", "طوخ").having(
          (s) => s.results.map((w) => w.id),
          "ids",
          ["c"],
        ),
      ],
      verify: (_) => verifyNever(() => addRecent(any())),
    );

    blocTest<SearchCubit, SearchState>(
      "submitting saves the term and a city tap filters by city",
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.submitQuery(" طوخ ");
        cubit.selectCity("بنها");
        cubit.clearFilter();
      },
      skip: 2,
      expect: () => [
        isA<SearchReady>().having((s) => s.query, "query", "طوخ"),
        isA<SearchReady>().having(
          (s) => s.recentSearches.first,
          "first",
          "طوخ",
        ),
        isA<SearchReady>()
            .having((s) => s.city, "city", "بنها")
            .having((s) => s.results, "results", hasLength(2)),
        isA<SearchReady>().having((s) => s.isBrowsing, "browsing", true),
      ],
      verify: (_) => verify(() => addRecent("طوخ")).called(1),
    );

    blocTest<SearchCubit, SearchState>(
      "shows offline when nothing is cached and the read fails",
      build: () {
        when(
          () => getWorkspaces(any()),
        ).thenAnswer((_) async => const AppFailure(NetworkFailure("offline")));
        return build();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<SearchLoading>(),
        isA<SearchFailure>().having((s) => s.isOffline, "offline", true),
      ],
    );
  });
}
