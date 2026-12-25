import "dart:async";
import "dart:math";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:fake_cloud_firestore/fake_cloud_firestore.dart";
import "package:firebase_auth_mocks/firebase_auth_mocks.dart";
import "package:firebase_storage/firebase_storage.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_test/flutter_test.dart";
import "package:google_sign_in/google_sign_in.dart";
import "package:mocktail/mocktail.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/firebase/google_sign_in_client.dart";
import "package:wspace/core/helpers/abstracts/network_info.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/helpers/shared_reference_helpers/shared_pref_helper.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/features/profile/data/data_sources/profile_local_data_source.dart";
import "package:wspace/features/profile/data/data_sources/profile_remote_data_source.dart";
import "package:wspace/features/profile/data/repositories/profile_repository_impl.dart";
import "package:wspace/features/profile/domain/entities/profile_update.dart";
import "package:wspace/features/profile/domain/entities/redemption_tier.dart";
import "package:wspace/features/profile/domain/entities/user_profile.dart";
import "package:wspace/features/profile/domain/entities/voucher.dart";
import "package:wspace/features/profile/domain/repositories/profile_repository.dart";
import "package:wspace/features/profile/domain/use_cases/log_out_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/redeem_points_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/send_password_reset_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/set_notifications_enabled_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/update_profile_photo_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/update_profile_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/watch_profile_use_case.dart";
import "package:wspace/features/profile/presentation/cubit/logout_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/profile_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/profile_state.dart";
import "package:wspace/features/profile/presentation/cubit/redeem_points_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/redeem_points_state.dart";
import "package:wspace/features/profile/presentation/screens/logout_screen.dart";
import "package:wspace/features/profile/presentation/screens/redeem_points_screen.dart";
import "package:wspace/features/profile/presentation/widgets/profile_labels.dart";
import "package:wspace/features/profile/presentation/widgets/tier_tile.dart";

class _MockRepository extends Mock implements ProfileRepository {}

class _MockStorage extends Mock implements FirebaseStorage {}

class _MockGoogleSignIn extends Mock implements GoogleSignIn {}

class _MockNetwork extends Mock implements NetworkInfo {}

class _MockWatchProfile extends Mock implements WatchProfileUseCase {}

class _MockRedeem extends Mock implements RedeemPointsUseCase {}

class _MockPhoto extends Mock implements UpdateProfilePhotoUseCase {}

class _MockNotifications extends Mock
    implements SetNotificationsEnabledUseCase {}

class _MockReset extends Mock implements SendPasswordResetUseCase {}

class _MockLogOut extends Mock implements LogOutUseCase {}

final _now = DateTime(2027, 1, 1, 12);

UserProfile _profile({int points = 250, bool notifications = true}) =>
    UserProfile(
      uid: "u1",
      name: "أمل محمد",
      email: "amal@test.com",
      phone: "01012345678",
      governorate: "القاهرة",
      photoUrl: null,
      points: points,
      notificationsEnabled: notifications,
      canChangePassword: true,
    );

final _voucher = Voucher(
  code: "WSP-ABCDE",
  discountPercent: 20,
  validUntil: _now.add(const Duration(days: 30)),
  isActive: true,
  usedCount: 0,
  maxUses: 1,
);

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const RedemptionTier(100));
    registerFallbackValue(
      const RedeemPointsParams(tier: RedemptionTier(100), balance: 0),
    );
    registerFallbackValue(
      const ProfileUpdate(name: "", phone: "", governorate: ""),
    );
  });

  group("domain", () {
    test("tiers cost 10 points per percent and point to the next one", () {
      expect(RedemptionTier.all.map((tier) => tier.discountPercent), [
        10,
        20,
        30,
        40,
      ]);
      expect(RedemptionTier.nextFor(50).points, 100);
      expect(RedemptionTier.nextFor(250).points, 300);
      expect(RedemptionTier.nextFor(900).points, 400);
      expect(RedemptionTier.lowest.isAffordableWith(99), isFalse);
    });

    test("a booking needs a name, an Egyptian phone, and a governorate", () {
      expect(_profile().isCompleteForBooking, isTrue);
      final noPhone = UserProfile(
        uid: "u1",
        name: "أمل",
        email: "a@b.com",
        phone: "",
        governorate: "القاهرة",
        photoUrl: null,
        points: 0,
        notificationsEnabled: true,
        canChangePassword: false,
      );
      expect(noPhone.isCompleteForBooking, isFalse);
    });

    test("profile edits are checked before saving", () async {
      final repository = _MockRepository();
      when(() => repository.updateProfile(any()))
          .thenAnswer((_) async => const AppSuccess(null));
      final useCase = UpdateProfileUseCase(repository);

      Future<String?> errorFor(ProfileUpdate update) async =>
          switch (await useCase(update)) {
            AppSuccess() => null,
            AppFailure(:final failure) => failure.message,
          };

      expect(
        await errorFor(
          const ProfileUpdate(
            name: " ",
            phone: "01012345678",
            governorate: "القاهرة",
          ),
        ),
        "اكتب اسمك",
      );
      expect(
        await errorFor(
          const ProfileUpdate(
            name: "أمل",
            phone: "0123",
            governorate: "القاهرة",
          ),
        ),
        contains("01xxxxxxxxx"),
      );
      expect(
        await errorFor(
          const ProfileUpdate(
            name: "أمل",
            phone: "01012345678",
            governorate: "",
          ),
        ),
        "اختار محافظتك",
      );
      expect(
        await errorFor(
          const ProfileUpdate(
            name: "  أمل  ",
            phone: " 01012345678 ",
            governorate: "القاهرة",
          ),
        ),
        isNull,
      );
      verify(
        () => repository.updateProfile(
          const ProfileUpdate(
            name: "أمل",
            phone: "01012345678",
            governorate: "القاهرة",
          ),
        ),
      ).called(1);
    });

    test("redeeming more than the balance is refused early", () async {
      final repository = _MockRepository();
      final result = await RedeemPointsUseCase(repository)(
        const RedeemPointsParams(tier: RedemptionTier(300), balance: 250),
      );
      expect((result as AppFailure).failure, isA<ValidationFailure>());
      verifyNever(() => repository.redeemPoints(any()));
    });

    test("emails and phones are mostly hidden", () {
      expect(
        ProfileLabels.maskEmail("amal123@gmail.com"),
        "ama*****@gmail.com",
      );
      expect(ProfileLabels.maskPhone("01012345678"), "010*****78");
    });
  });

  group("ProfileRemoteDataSource", () {
    late FakeFirebaseFirestore firestore;
    late ProfileRemoteDataSourceImpl source;

    setUp(() async {
      firestore = FakeFirebaseFirestore();
      source = ProfileRemoteDataSourceImpl(
        firestore,
        MockFirebaseAuth(
          signedIn: true,
          mockUser: MockUser(
            uid: "u1",
            email: "amal@test.com",
            displayName: "Google Name",
          ),
        ),
        _MockStorage(),
        GoogleSignInClient(_MockGoogleSignIn()),
        random: Random(3),
        clock: () => _now,
      );
      await firestore.doc("users/u1").set({
        "uid": "u1",
        "name": "أمل محمد",
        "email": "amal@test.com",
        "phone": null,
        "points": 250,
      });
    });

    test("reads the profile, falling back for missing fields", () async {
      final profile = await source
          .watchProfile(defaultNotifications: false)
          .first;
      expect(profile.name, "أمل محمد");
      expect(profile.phone, isEmpty);
      expect(profile.points, 250);
      expect(profile.notificationsEnabled, isFalse);
      expect(profile.isCompleteForBooking, isFalse);
    });

    test("saves the edited fields", () async {
      await source.updateProfile(
        const ProfileUpdate(
          name: "أمل",
          phone: "01012345678",
          governorate: "الجيزة",
        ),
      );
      final saved = (await firestore.doc("users/u1").get()).data()!;
      expect(saved["phone"], "01012345678");
      expect(saved["governorate"], "الجيزة");
      expect(saved["points"], 250);
    });

    test(
      "redeeming takes the points and creates an admin-style code",
      () async {
        final voucher = await source.redeemPoints(const RedemptionTier(200));

        expect(voucher.code, matches(RegExp(r"^WSP-[A-Z2-9]{5}$")));
        expect(voucher.discountPercent, 20);

        final user = (await firestore.doc("users/u1").get()).data()!;
        expect(user["points"], 50);
        expect(user["lastRedeemedCode"], voucher.code);

        final promo = (await firestore.doc("promo_codes/${voucher.code}").get())
            .data()!;
        expect(promo["id"], voucher.code);
        expect(promo["code"], voucher.code);
        expect(promo["discountType"], "percentage");
        expect(promo["discountValue"], 20);
        expect(promo["maxUses"], 1);
        expect(promo["usedCount"], 0);
        expect(promo["isActive"], isTrue);
        expect(promo["source"], "points_redemption");
        expect(promo["ownerUserId"], "u1");
        expect(promo["ownerUserName"], "أمل محمد");
        expect(promo["pointsSpent"], 200);
        expect(
          (promo["validUntil"] as Timestamp).toDate(),
          _now.add(const Duration(days: 30)),
        );

        final entry =
            (await firestore
                    .doc("users/u1/points_transactions/${voucher.code}")
                    .get())
                .data()!;
        expect(entry["type"], "redeem");
        expect(entry["amount"], -200);
        expect(entry["code"], voucher.code);
      },
    );

    test("redeeming more than the stored balance is refused", () async {
      await expectLater(
        source.redeemPoints(const RedemptionTier(300)),
        throwsA(isA<ValidationFailure>()),
      );
      final user = (await firestore.doc("users/u1").get()).data()!;
      expect(user["points"], 250);
    });

    test("lists only the user's codes that still work", () async {
      final codes = firestore.collection("promo_codes");
      Map<String, dynamic> code(String text, {Map<String, dynamic>? extra}) => {
        "code": text,
        "discountValue": 10,
        "maxUses": 1,
        "usedCount": 0,
        "isActive": true,
        "ownerUserId": "u1",
        "validUntil": Timestamp.fromDate(_now.add(const Duration(days: 5))),
        ...?extra,
      };
      await codes.doc("WSP-GOOD1").set(code("WSP-GOOD1"));
      await codes
          .doc("WSP-USED1")
          .set(code("WSP-USED1", extra: {"usedCount": 1}));
      await codes
          .doc("WSP-OLD11")
          .set(
            code(
              "WSP-OLD11",
              extra: {
                "validUntil": Timestamp.fromDate(
                  _now.subtract(const Duration(days: 1)),
                ),
              },
            ),
          );
      await codes
          .doc("WSP-OTHER")
          .set(code("WSP-OTHER", extra: {"ownerUserId": "u2"}));

      final vouchers = await source.watchVouchers().first;

      expect(vouchers.map((voucher) => voucher.code), ["WSP-GOOD1"]);
    });

    test("app settings fall back to defaults", () async {
      final empty = await source.fetchAppSettings();
      expect(empty.hasSupportContact, isFalse);
      expect(empty.pointsPerCompletedBooking, 50);

      await firestore.doc("app_settings/global").set({
        "supportWhatsApp": "01000000000",
        "pointsPerCompletedBooking": 30,
      });
      final settings = await source.fetchAppSettings();
      expect(settings.hasSupportContact, isTrue);
      expect(settings.pointsPerCompletedBooking, 30);
    });
  });

  group("ProfileRepositoryImpl", () {
    late _MockNetwork network;
    late ProfileLocalDataSourceImpl local;
    late ProfileRepositoryImpl repository;
    late FakeFirebaseFirestore firestore;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      local = ProfileLocalDataSourceImpl(
        SharedPrefHelper(await SharedPreferences.getInstance()),
      );
      network = _MockNetwork();
      firestore = FakeFirebaseFirestore();
      await firestore.doc("users/u1").set({"name": "أمل", "points": 100});
      repository = ProfileRepositoryImpl(
        ProfileRemoteDataSourceImpl(
          firestore,
          MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: "u1")),
          _MockStorage(),
          GoogleSignInClient(_MockGoogleSignIn()),
        ),
        local,
        network,
      );
    });

    test("the notifications switch is kept on the device too", () async {
      expect(local.notificationsEnabled("u1"), isTrue);
      final result = await repository.setNotificationsEnabled(false);
      expect(result, isA<AppSuccess<void>>());
      expect(local.notificationsEnabled("u1"), isFalse);
      final saved = (await firestore.doc("users/u1").get()).data()!;
      expect(saved["notificationsEnabled"], isFalse);
    });

    test("redeeming is refused offline", () async {
      when(() => network.isConnected).thenAnswer((_) async => false);
      final result = await repository.redeemPoints(const RedemptionTier(100));
      expect((result as AppFailure).failure, isA<NetworkFailure>());
      final saved = (await firestore.doc("users/u1").get()).data()!;
      expect(saved["points"], 100);
    });
  });

  group("cubits", () {
    test("the notifications switch moves back when saving fails", () async {
      final watch = _MockWatchProfile();
      final notifications = _MockNotifications();
      when(() => watch(any()))
          .thenAnswer((_) => Stream.value(AppSuccess(_profile())));
      when(
        () => notifications(any()),
      ).thenAnswer((_) async => const AppFailure(PermissionFailure("مرفوض")));
      final cubit = ProfileCubit(
        watch,
        _MockPhoto(),
        notifications,
        _MockReset(),
      )..start();
      addTearDown(cubit.close);
      await pumpEventQueue();

      await cubit.setNotificationsEnabled(false);

      final state = cubit.state as ProfileLoaded;
      expect(state.profile.notificationsEnabled, isTrue);
      expect(state.notice?.isError, isTrue);
    });

    test("only affordable tiers can be picked and redeemed", () async {
      final watch = _MockWatchProfile();
      final redeem = _MockRedeem();
      when(() => watch(any()))
          .thenAnswer((_) => Stream.value(AppSuccess(_profile(points: 250))));
      when(() => redeem(any())).thenAnswer((_) async => AppSuccess(_voucher));
      final cubit = RedeemPointsCubit(watch, redeem)..start();
      addTearDown(cubit.close);
      await pumpEventQueue();

      cubit.select(const RedemptionTier(300));
      expect((cubit.state as RedeemPointsReady).selected, isNull);

      cubit.select(const RedemptionTier(200));
      expect((cubit.state as RedeemPointsReady).canConfirm, isTrue);

      await cubit.confirm();
      expect(cubit.state, RedeemPointsDone(_voucher));
    });

    test("a failed redemption explains why and keeps the screen", () async {
      final watch = _MockWatchProfile();
      final redeem = _MockRedeem();
      when(() => watch(any()))
          .thenAnswer((_) => Stream.value(AppSuccess(_profile())));
      when(() => redeem(any())).thenAnswer(
        (_) async => const AppFailure(NetworkFailure("مفيش إنترنت")),
      );
      final cubit = RedeemPointsCubit(watch, redeem)..start();
      addTearDown(cubit.close);
      await pumpEventQueue();

      cubit.select(const RedemptionTier(100));
      await cubit.confirm();

      final state = cubit.state as RedeemPointsReady;
      expect(state.error, "مفيش إنترنت");
      expect(state.errorId, 1);
      expect(state.selected, const RedemptionTier(100));
    });
  });

  group("screens", () {
    Future<void> pump(
      WidgetTester tester,
      Widget home, {
      Map<String, WidgetBuilder> routes = const {},
    }) async {
      tester.view
        ..physicalSize = const Size(1080, 2340)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp(
            home: home,
            routes: routes,
            builder: (_, child) =>
                Directionality(textDirection: .rtl, child: child!),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets("tiers above the balance are disabled", (tester) async {
      final watch = _MockWatchProfile();
      final redeem = _MockRedeem();
      when(() => watch(any()))
          .thenAnswer((_) => Stream.value(AppSuccess(_profile(points: 150))));
      await pump(
        tester,
        BlocProvider(
          create: (_) => RedeemPointsCubit(watch, redeem)..start(),
          child: const RedeemPointsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final tiles = tester.widgetList<TierTile>(find.byType(TierTile)).toList();
      expect(tiles.map((tile) => tile.isAffordable), [
        true,
        false,
        false,
        false,
      ]);

      await tester.tap(find.text("10% خصم"));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TierTile>(find.byType(TierTile).first).isSelected,
        isTrue,
      );
    });

    testWidgets("logging out returns to the sign in entry", (tester) async {
      final logOut = _MockLogOut();
      when(() => logOut(any())).thenAnswer((_) async => const AppSuccess(null));
      await pump(
        tester,
        BlocProvider(
          create: (_) => LogoutCubit(logOut),
          child: const LogoutScreen(),
        ),
        routes: {
          Routes.authEntryScreen: (_) =>
              const Scaffold(body: Text("auth entry")),
        },
      );

      await tester.tap(find.text("تأكيد تسجيل الخروج"));
      await tester.pumpAndSettle();

      expect(find.text("auth entry"), findsOneWidget);
      verify(() => logOut(const NoParams())).called(1);
    });
  });
}
