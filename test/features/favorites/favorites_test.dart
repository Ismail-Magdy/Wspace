import "dart:async";

import "package:fake_cloud_firestore/fake_cloud_firestore.dart";
import "package:firebase_auth_mocks/firebase_auth_mocks.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/firebase/workspace.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/helpers/shared_reference_helpers/shared_pref_helper.dart";
import "package:wspace/core/widgets/favorite_button_scope.dart";
import "package:wspace/features/favorites/data/data_sources/favorites_local_data_source.dart";
import "package:wspace/features/favorites/data/data_sources/favorites_remote_data_source.dart";
import "package:wspace/features/favorites/data/repositories/favorites_repository_impl.dart";
import "package:wspace/features/favorites/domain/use_cases/clear_saved_favorites_use_case.dart";
import "package:wspace/features/favorites/domain/use_cases/get_favorite_workspaces_use_case.dart";
import "package:wspace/features/favorites/domain/use_cases/set_favorite_use_case.dart";
import "package:wspace/features/favorites/domain/use_cases/watch_favorites_use_case.dart";
import "package:wspace/features/favorites/domain/use_cases/watch_signed_in_user_use_case.dart";
import "package:wspace/features/favorites/presentation/cubit/favorite_workspaces_cubit.dart";
import "package:wspace/features/favorites/presentation/cubit/favorite_workspaces_state.dart";
import "package:wspace/features/favorites/presentation/cubit/favorites_cubit.dart";
import "package:wspace/features/favorites/presentation/cubit/favorites_state.dart";
import "package:wspace/features/favorites/presentation/screens/favorites_screen.dart";
import "package:wspace/features/favorites/presentation/widgets/favorites_scope.dart";

class _MockWatchUser extends Mock implements WatchSignedInUserUseCase {}

class _MockWatchFavorites extends Mock implements WatchFavoritesUseCase {}

class _MockSetFavorite extends Mock implements SetFavoriteUseCase {}

class _MockClearSaved extends Mock implements ClearSavedFavoritesUseCase {}

class _MockGetWorkspaces extends Mock implements GetFavoriteWorkspacesUseCase {}

Workspace _workspace(String id) => Workspace(
  id: id,
  name: "مساحة $id",
  governorate: "القاهرة",
  city: "مدينة نصر",
  address: "شارع عباس",
  imageUrl: "",
  minHourlyPrice: 50,
  rating: 4.5,
  roomTypes: const [],
);

Map<String, dynamic> _workspaceDoc(String name, {bool isActive = true}) => {
  "name": name,
  "governorate": "القاهرة",
  "city": "مدينة نصر",
  "address": "شارع عباس",
  "isActive": isActive,
  "minHourlyPrice": 40,
};

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const SetFavoriteParams(
        uid: "",
        workspaceId: "",
        isFavorite: false,
        favorites: [],
      ),
    );
  });

  group("Favorites data", () {
    late FakeFirebaseFirestore firestore;
    late FavoritesRemoteDataSourceImpl remote;
    late FavoritesLocalDataSourceImpl local;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      local = FavoritesLocalDataSourceImpl(
        SharedPrefHelper(await SharedPreferences.getInstance()),
      );
      firestore = FakeFirebaseFirestore();
      remote = FavoritesRemoteDataSourceImpl(
        firestore,
        MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: "u1")),
      );
    });

    test("the device copy is kept per account", () async {
      await local.write("u1", ["w1", "w2"]);
      await local.write("u2", ["w3"]);
      expect(local.read("u1"), ["w1", "w2"]);

      await local.clear("u1");
      expect(local.read("u1"), isEmpty);
      expect(local.read("u2"), ["w3"]);
    });

    test("adds and removes a favorite document", () async {
      final doc = firestore.doc("users/u1/favorites/w1");

      await remote.setFavorite("u1", "w1", true);
      expect((await doc.get()).data()?["workspaceId"], "w1");

      await remote.setFavorite("u1", "w1", false);
      expect((await doc.get()).exists, isFalse);
    });

    test("fetches active workspaces only, past one whereIn batch", () async {
      final ids = [for (var i = 0; i < 35; i++) "w$i"];
      for (final id in ids) {
        await firestore.doc("workspaces/$id").set(_workspaceDoc("مساحة $id"));
      }
      await firestore
          .doc("workspaces/hidden")
          .set(_workspaceDoc("مخفية", isActive: false));

      final found = await remote.fetchWorkspaces([...ids, "hidden", "gone"]);

      expect(found.keys, unorderedEquals(ids));
      expect(found["w34"]?.minHourlyPrice, 40);
    });

    test(
      "shows the saved favorites first, then saves server updates",
      () async {
        await local.write("u1", ["cached"]);
        await firestore.doc("users/u1/favorites/w9").set({
          "workspaceId": "w9",
          "createdAt": DateTime(2026),
        });
        final repository = FavoritesRepositoryImpl(remote, local);

        final results = await repository.watchFavorites("u1").take(2).toList();

        expect(
          [
            for (final result in results)
              (result as AppSuccess<List<String>>).data,
          ],
          [
            ["cached"],
            ["w9"],
          ],
        );
        expect(local.read("u1"), ["w9"]);
      },
    );
  });

  group("FavoritesCubit", () {
    late _MockWatchUser watchUser;
    late _MockWatchFavorites watchFavorites;
    late _MockSetFavorite setFavorite;
    late _MockClearSaved clearSaved;
    late StreamController<AppResult<String?>> users;
    late StreamController<AppResult<List<String>>> favorites;

    setUp(() {
      watchUser = _MockWatchUser();
      watchFavorites = _MockWatchFavorites();
      setFavorite = _MockSetFavorite();
      clearSaved = _MockClearSaved();
      users = StreamController();
      favorites = StreamController.broadcast();
      when(() => watchUser(any())).thenAnswer((_) => users.stream);
      when(() => watchFavorites(any())).thenAnswer((_) => favorites.stream);
      when(() => clearSaved(any()))
          .thenAnswer((_) async => const AppSuccess(null));
    });

    tearDown(() async {
      await users.close();
      await favorites.close();
    });

    Future<FavoritesCubit> signedIn(List<String> ids) async {
      final cubit = FavoritesCubit(
        watchUser,
        watchFavorites,
        setFavorite,
        clearSaved,
      )..start();
      addTearDown(cubit.close);
      users.add(const AppSuccess("u1"));
      await pumpEventQueue();
      favorites.add(AppSuccess(ids));
      await pumpEventQueue();
      return cubit;
    }

    test("a toggle shows at once and saves the whole list", () async {
      when(() => setFavorite(any()))
          .thenAnswer((_) async => const AppSuccess(null));
      final cubit = await signedIn(["w1"]);

      final toggle = cubit.toggle("w2");
      expect(cubit.state.ids, ["w2", "w1"]);
      await toggle;

      final params =
          verify(() => setFavorite(captureAny())).captured.single
              as SetFavoriteParams;
      expect(params.isFavorite, isTrue);
      expect(params.favorites, ["w2", "w1"]);

      await cubit.toggle("w1");
      expect(cubit.state.ids, ["w2"]);
    });

    test("a rejected toggle flips back and is reported", () async {
      when(
        () => setFavorite(any()),
      ).thenAnswer((_) async => const AppFailure(PermissionFailure("denied")));
      final cubit = await signedIn(["w1"]);

      await cubit.toggle("w1");

      final state = cubit.state as FavoritesReady;
      expect(state.ids, ["w1"]);
      expect(state.failedToggles, 1);
      expect(state.failureMessage, isNotNull);
    });

    test("signing out clears the hearts and the device copy", () async {
      final cubit = await signedIn(["w1"]);

      users.add(const AppSuccess(null));
      await pumpEventQueue();

      expect(cubit.state, const FavoritesSignedOut());
      verify(() => clearSaved("u1")).called(1);
    });
  });

  group("FavoriteWorkspacesCubit", () {
    late _MockGetWorkspaces getWorkspaces;

    setUp(() => getWorkspaces = _MockGetWorkspaces());

    test("fetches only new favorites and drops removed ones", () async {
      when(() => getWorkspaces(any())).thenAnswer((invocation) async {
        final ids = invocation.positionalArguments.first as List<String>;
        return AppSuccess({for (final id in ids) id: _workspace(id)});
      });
      final cubit = FavoriteWorkspacesCubit(getWorkspaces);
      addTearDown(cubit.close);

      await cubit.show(["w1", "w2"]);
      await cubit.show(["w3", "w1", "w2"]);
      await cubit.show(["w3", "w2"]);

      final loaded = cubit.state as FavoriteWorkspacesLoaded;
      expect(loaded.workspaces.map((w) => w.id), ["w3", "w2"]);
      verify(() => getWorkspaces(["w1", "w2"])).called(1);
      verify(() => getWorkspaces(["w3"])).called(1);
      verifyNoMoreInteractions(getWorkspaces);
    });

    test("an offline first load shows the offline state", () async {
      when(() => getWorkspaces(any()))
          .thenAnswer((_) async => const AppFailure(NetworkFailure("offline")));
      final cubit = FavoriteWorkspacesCubit(getWorkspaces);
      addTearDown(cubit.close);

      await cubit.show(["w1"]);

      expect(cubit.state, const FavoriteWorkspacesFailure(isOffline: true));
    });
  });

  group("FavoritesScreen", () {
    late _MockWatchUser watchUser;
    late _MockWatchFavorites watchFavorites;
    late _MockSetFavorite setFavorite;
    late _MockGetWorkspaces getWorkspaces;
    late StreamController<AppResult<List<String>>> favorites;

    setUp(() {
      watchUser = _MockWatchUser();
      watchFavorites = _MockWatchFavorites();
      setFavorite = _MockSetFavorite();
      getWorkspaces = _MockGetWorkspaces();
      favorites = StreamController.broadcast();
      when(() => watchUser(any()))
          .thenAnswer((_) => Stream.value(const AppSuccess("u1")));
      when(() => watchFavorites(any())).thenAnswer((_) => favorites.stream);
      when(() => setFavorite(any()))
          .thenAnswer((_) async => const AppSuccess(null));
      when(() => getWorkspaces(any())).thenAnswer((invocation) async {
        final ids = invocation.positionalArguments.first as List<String>;
        return AppSuccess({for (final id in ids) id: _workspace(id)});
      });
    });

    tearDown(() => favorites.close());

    Future<void> pump(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(1080, 2340)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => BlocProvider(
            create: (_) => FavoritesCubit(
              watchUser,
              watchFavorites,
              setFavorite,
              _MockClearSaved(),
            )..start(),
            child: MaterialApp(
              builder: (_, child) => Directionality(
                textDirection: .rtl,
                child: FavoritesScope(child: child!),
              ),
              home: BlocProvider(
                create: (_) => FavoriteWorkspacesCubit(getWorkspaces),
                child: const FavoritesScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets("shows the empty state without favorites", (tester) async {
      await pump(tester);
      favorites.add(const AppSuccess([]));
      await tester.pumpAndSettle();

      expect(find.text("لسه مفيش مساحات مفضلة"), findsOneWidget);
    });

    testWidgets("a heart tapped on a card removes it from the tab", (
      tester,
    ) async {
      await pump(tester);
      favorites.add(const AppSuccess(["w1", "w2"]));
      await tester.pumpAndSettle();

      expect(find.text("مساحة w1"), findsOneWidget);
      expect(find.text("مساحة w2"), findsOneWidget);

      await tester.tap(find.byType(FavoriteToggle).first);
      await tester.pumpAndSettle();

      expect(find.text("مساحة w1"), findsNothing);
      expect(find.text("مساحة w2"), findsOneWidget);
    });
  });
}
