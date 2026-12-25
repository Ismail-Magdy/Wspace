import "package:cloud_firestore/cloud_firestore.dart";
import "package:fake_cloud_firestore/fake_cloud_firestore.dart";
import "package:firebase_auth_mocks/firebase_auth_mocks.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/constants/storage_keys.dart";
import "package:wspace/core/helpers/shared_reference_helpers/shared_pref_helper.dart";
import "package:wspace/features/home/data/data_sources/home_remote_data_source.dart";
import "package:wspace/features/home/data/models/promo_banner_model.dart";
import "package:wspace/features/home/data/models/workspace_model.dart";
import "package:wspace/features/home/data/repositories/home_preferences_repository_impl.dart";
import "package:wspace/features/home/data/repositories/home_repository_impl.dart";

class MockRemote extends Mock implements HomeRemoteDataSource {}

void main() {
  group("HomeRemoteDataSource", () {
    late FakeFirebaseFirestore firestore;

    setUp(() async {
      firestore = FakeFirebaseFirestore();
      final workspaces = firestore.collection("workspaces");
      await workspaces.doc("w1").set({
        "name": "مكان بنها",
        "governorate": "القليوبية",
        "city": "بنها",
        "isActive": true,
        "rating": 4.2,
        "minHourlyPrice": 30,
        "galleryUrls": ["https://img/1.jpg"],
        "logoUrl": "https://img/logo.jpg",
        "roomTypes": ["shared", 7],
      });
      await workspaces.doc("w2").set({
        "name": "مكان أعلى تقييم",
        "governorate": "القليوبية",
        "isActive": true,
        "rating": "bad",
        "logoUrl": "https://img/logo2.jpg",
      });
      await workspaces.doc("inactive").set({
        "name": "مغلق",
        "governorate": "القليوبية",
        "isActive": false,
      });
      await workspaces.doc("cairo").set({
        "name": "القاهرة",
        "governorate": "القاهرة",
        "isActive": true,
      });

      final banners = firestore.collection("banners");
      await banners.doc("b1").set({
        "imageUrl": "https://img/b1.jpg",
        "linkedWorkspaceId": "w1",
        "linkedWorkspaceName": "مكان بنها",
        "isActive": true,
        "validUntil": Timestamp.fromDate(DateTime(2100)),
      });
      await banners.doc("no-image").set({
        "isActive": true,
        "validUntil": Timestamp.fromDate(DateTime(2100)),
      });
      await banners.doc("off").set({
        "imageUrl": "https://img/off.jpg",
        "isActive": false,
        "validUntil": Timestamp.fromDate(DateTime(2100)),
      });
    });

    test("reads active workspaces of one governorate, safely parsed", () async {
      final source = HomeRemoteDataSourceImpl(firestore, MockFirebaseAuth());

      final result = await source.fetchWorkspaces("القليوبية");

      expect(result.map((w) => w.id), ["w2", "w1"]);
      final first = result.last;
      expect(first.imageUrl, "https://img/1.jpg");
      expect(first.minHourlyPrice, 30);
      expect(first.roomTypes, ["shared"]);
      expect(result.first.rating, 5, reason: "wrong type falls back");
      expect(result.first.imageUrl, "https://img/logo2.jpg");
    });

    test("reads active banners that have an image", () async {
      final source = HomeRemoteDataSourceImpl(firestore, MockFirebaseAuth());

      final banners = await source.fetchActiveBanners();

      expect(banners.map((b) => b.id), ["b1"]);
      expect(banners.single.linkedWorkspaceName, "مكان بنها");
    });

    test("reads the profile and falls back to the auth name", () async {
      final user = MockUser(uid: "u1", displayName: "Google Name");
      final auth = MockFirebaseAuth(signedIn: true, mockUser: user);
      final source = HomeRemoteDataSourceImpl(firestore, auth);

      final fallback = await source.fetchProfile();
      expect(fallback.name, "Google Name");
      expect(fallback.points, 0);

      await firestore.collection("users").doc("u1").set({
        "name": "إسماعيل مجدي",
        "points": 320,
      });
      final stored = await source.fetchProfile();
      expect(stored.firstName, "إسماعيل");
      expect(stored.points, 320);
    });
  });

  group("HomeRepositoryImpl", () {
    late MockRemote remote;
    final now = DateTime(2026, 6, 1);

    setUp(() => remote = MockRemote());

    const model = WorkspaceModel(
      id: "w",
      name: "n",
      governorate: "g",
      city: "c",
      address: "a",
      imageUrl: "",
      minHourlyPrice: 1,
      rating: 5,
      roomTypes: [],
    );

    test("reads each governorate once until a forced refresh", () async {
      when(() => remote.fetchWorkspaces(any()))
          .thenAnswer((_) async => [model]);
      final repository = HomeRepositoryImpl(remote);

      await repository.getWorkspaces("g");
      await repository.getWorkspaces("g");
      verify(() => remote.fetchWorkspaces("g")).called(1);

      await repository.getWorkspaces("other");
      await repository.getWorkspaces("g", forceRefresh: true);
      verify(() => remote.fetchWorkspaces(any())).called(2);
    });

    test("hides cached banners once they expire", () async {
      var clock = now;
      when(remote.fetchActiveBanners).thenAnswer(
        (_) async => [
          PromoBannerModel(
            id: "b",
            imageUrl: "u",
            linkedWorkspaceId: "",
            linkedWorkspaceName: "",
            validUntil: now.add(const Duration(days: 1)),
          ),
        ],
      );
      final repository = HomeRepositoryImpl(remote, clock: () => clock);

      final fresh = await repository.getActiveBanners();
      expect((fresh as AppSuccess).data, hasLength(1));

      clock = now.add(const Duration(days: 2));
      final later = await repository.getActiveBanners();
      expect((later as AppSuccess).data, isEmpty);
      verify(remote.fetchActiveBanners).called(1);
    });

    test("maps errors to failures and keeps no cache", () async {
      when(
        () => remote.fetchWorkspaces(any()),
      ).thenThrow(FirebaseException(plugin: "firestore", code: "unavailable"));
      final repository = HomeRepositoryImpl(remote);

      final result = await repository.getWorkspaces("g");

      expect((result as AppFailure).failure, isA<Failure>());
      await repository.getWorkspaces("g");
      verify(() => remote.fetchWorkspaces("g")).called(2);
    });
  });

  group("HomePreferencesRepositoryImpl", () {
    Future<HomePreferencesRepositoryImpl> repository([
      Map<String, Object> values = const {},
    ]) async {
      SharedPreferences.setMockInitialValues(values);
      return HomePreferencesRepositoryImpl(
        SharedPrefHelper(await SharedPreferences.getInstance()),
      );
    }

    test("defaults the governorate and ignores unknown values", () async {
      final empty = await repository();
      expect(
        (await empty.getSelectedGovernorate() as AppSuccess).data,
        AppConstants.defaultGovernorate,
      );

      final unknown = await repository({StorageKeys.selectedGovernorate: "x"});
      expect(
        (await unknown.getSelectedGovernorate() as AppSuccess).data,
        AppConstants.defaultGovernorate,
      );

      await unknown.saveSelectedGovernorate("الجيزة");
      expect(
        (await unknown.getSelectedGovernorate() as AppSuccess).data,
        "الجيزة",
      );
    });

    test("keeps recent searches unique, newest first, and capped", () async {
      final prefs = await repository();
      for (var i = 0; i < AppConstants.maxRecentSearches + 2; i++) {
        await prefs.addRecentSearch("term $i");
      }
      final result = await prefs.addRecentSearch(" term 5 ");
      final recent = (result as AppSuccess<List<String>>).data;

      expect(recent.first, "term 5");
      expect(recent, hasLength(AppConstants.maxRecentSearches));
      expect(recent.where((t) => t == "term 5"), hasLength(1));

      await prefs.clearRecentSearches();
      expect((await prefs.getRecentSearches() as AppSuccess).data, isEmpty);
    });
  });
}
