import "package:fake_cloud_firestore/fake_cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/constants/room_types.dart";
import "package:wspace/core/routing/app_router.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/features/workspace_details/data/data_sources/workspace_details_remote_data_source.dart";
import "package:wspace/features/workspace_details/data/repositories/workspace_details_repository_impl.dart";
import "package:wspace/features/workspace_details/domain/entities/room.dart";
import "package:wspace/features/workspace_details/domain/entities/room_filter.dart";
import "package:wspace/features/workspace_details/domain/entities/workspace_details.dart";
import "package:wspace/features/workspace_details/domain/use_cases/get_workspace_details_use_case.dart";
import "package:wspace/features/workspace_details/domain/use_cases/get_workspace_rooms_use_case.dart";
import "package:wspace/features/workspace_details/presentation/cubit/workspace_details_cubit.dart";
import "package:wspace/features/workspace_details/presentation/cubit/workspace_details_state.dart";

class _MockGetWorkspace extends Mock implements GetWorkspaceDetailsUseCase {}

class _MockGetRooms extends Mock implements GetWorkspaceRoomsUseCase {}

const _workspace = WorkspaceDetails(
  id: "w1",
  name: "مساحة بنها",
  description: "مكان هادي للمذاكرة والشغل",
  governorate: "القليوبية",
  city: "بنها",
  address: "شارع فريد ندا",
  googleMapsUrl: "",
  openTime: "09:00 AM",
  closeTime: "11:00 PM",
  offDays: ["الجمعة"],
  amenities: ["wifi", "ac"],
  galleryUrls: [],
  logoUrl: "",
  rating: 4.5,
);

Room _room(String id, String name, String type, double price) => Room(
  id: id,
  name: name,
  type: type,
  capacity: 4,
  hourlyPrice: price,
  features: const ["projector"],
  imageUrls: const [],
);

final _rooms = [
  _room("a", "المساحة المشتركة", RoomTypes.shared, 30),
  _room("b", "مكتب فردي", RoomTypes.private, 50),
  _room("c", "قاعة الاجتماعات", RoomTypes.meeting, 120),
];

void main() {
  group("data", () {
    late FakeFirebaseFirestore firestore;
    late WorkspaceDetailsRepositoryImpl repository;

    setUp(() async {
      firestore = FakeFirebaseFirestore();
      repository = WorkspaceDetailsRepositoryImpl(
        WorkspaceDetailsRemoteDataSourceImpl(firestore),
      );
      await firestore.doc("workspaces/w1").set({
        "name": "مساحة بنها",
        "amenities": ["wifi"],
        "isActive": true,
      });
      final rooms = firestore.collection("workspaces/w1/rooms");
      await rooms.doc("pricey").set({
        "name": "قاعة",
        "roomType": "meeting",
        "hourlyPrice": 120,
        "isActive": true,
      });
      await rooms.doc("cheap").set({
        "name": "مشترك",
        "hourlyPrice": 30,
        "isActive": true,
      });
      await rooms.doc("hidden").set({
        "name": "مقفول",
        "hourlyPrice": 10,
        "isActive": false,
      });
      await rooms.doc("nameless").set({"hourlyPrice": 5, "isActive": true});
    });

    test("loads an active workspace", () async {
      final result = await repository.getWorkspace("w1");
      final workspace = (result as AppSuccess<WorkspaceDetails>).data;
      expect(workspace.name, "مساحة بنها");
      expect(workspace.amenities, ["wifi"]);
    });

    test("a hidden workspace is reported as not found", () async {
      await firestore.doc("workspaces/w1").update({"isActive": false});
      final result = await repository.getWorkspace("w1");
      expect((result as AppFailure).failure, isA<NotFoundFailure>());
    });

    test("lists active named rooms, cheapest first", () async {
      final result = await repository.getRooms("w1");
      final rooms = (result as AppSuccess<List<Room>>).data;
      expect(rooms.map((room) => room.id), ["cheap", "pricey"]);
      expect(rooms.first.type, RoomTypes.shared);
    });
  });

  test("room filters match their room types", () {
    expect(RoomFilter.all.matches(RoomTypes.meeting), isTrue);
    expect(RoomFilter.privateOffices.matches(RoomTypes.private), isTrue);
    expect(RoomFilter.privateOffices.matches(RoomTypes.shared), isFalse);
    expect(RoomFilter.meetingRooms.matches(RoomTypes.meeting), isTrue);
    expect(RoomFilter.sharedSpaces.matches(RoomTypes.shared), isTrue);
  });

  group("cubit", () {
    late _MockGetWorkspace getWorkspace;
    late _MockGetRooms getRooms;

    setUp(() {
      getWorkspace = _MockGetWorkspace();
      getRooms = _MockGetRooms();
    });

    test("loads the workspace and its rooms, then filters", () async {
      when(() => getWorkspace(any()))
          .thenAnswer((_) async => const AppSuccess(_workspace));
      when(() => getRooms(any())).thenAnswer((_) async => AppSuccess(_rooms));
      final cubit = WorkspaceDetailsCubit(getWorkspace, getRooms);
      addTearDown(cubit.close);

      await cubit.load("w1");
      final loaded = cubit.state as WorkspaceDetailsLoaded;
      expect(loaded.visibleRooms, hasLength(3));

      cubit.selectFilter(RoomFilter.meetingRooms);
      expect(
        (cubit.state as WorkspaceDetailsLoaded).visibleRooms.single.id,
        "c",
      );
    });

    test("a failed load reports whether it was offline", () async {
      when(() => getWorkspace(any()))
          .thenAnswer((_) async => const AppFailure(NetworkFailure("offline")));
      when(() => getRooms(any())).thenAnswer((_) async => AppSuccess(_rooms));
      final cubit = WorkspaceDetailsCubit(getWorkspace, getRooms);
      addTearDown(cubit.close);

      await cubit.load("w1");
      final state = cubit.state as WorkspaceDetailsFailure;
      expect(state.isOffline, isTrue);
      expect(state.message, "offline");
    });
  });

  group("screens", () {
    late _MockGetWorkspace getWorkspace;
    late _MockGetRooms getRooms;

    setUp(() {
      getWorkspace = _MockGetWorkspace();
      getRooms = _MockGetRooms();
      when(() => getWorkspace(any()))
          .thenAnswer((_) async => const AppSuccess(_workspace));
      when(() => getRooms(any())).thenAnswer((_) async => AppSuccess(_rooms));
      getIt.registerFactory<WorkspaceDetailsCubit>(
        () => WorkspaceDetailsCubit(getWorkspace, getRooms),
      );
    });

    tearDown(getIt.reset);

    Future<void> pumpDetails(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(1080, 2340)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final router = AppRouter();
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp(
            onGenerateRoute: router.onGenerateRoute,
            onGenerateInitialRoutes: (_) => [
              router.onGenerateRoute(
                const RouteSettings(
                  name: Routes.workspaceDetailsScreen,
                  arguments: "w1",
                ),
              ),
            ],
            builder: (_, child) =>
                Directionality(textDirection: .rtl, child: child!),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets("shows the workspace, amenities, and its rooms", (
      tester,
    ) async {
      await pumpDetails(tester);
      verify(() => getWorkspace("w1")).called(1);

      expect(find.text("مساحة بنها"), findsWidgets);
      expect(find.text("عن المكان"), findsOneWidget);
      expect(find.text("واي فاي"), findsOneWidget);
      expect(find.text("مغلق يوم الجمعة"), findsOneWidget);

      await tester.scrollUntilVisible(find.text("مكتب فردي"), 300);
      expect(find.text("مساحات العمل داخل مساحة بنها"), findsOneWidget);
      expect(find.text("المساحة المشتركة"), findsOneWidget);
    });

    testWidgets("a room opens its details with the booking button", (
      tester,
    ) async {
      await pumpDetails(tester);
      await tester.scrollUntilVisible(find.text("مكتب فردي"), 300);
      await tester.tap(find.text("مكتب فردي"));
      await tester.pumpAndSettle();

      expect(find.text("احجز الآن"), findsOneWidget);
      expect(find.text("شاشة عرض"), findsOneWidget);
    });

    testWidgets("a missing workspace id opens the unknown route", (
      tester,
    ) async {
      final route = AppRouter().onGenerateRoute(
        const RouteSettings(name: Routes.workspaceDetailsScreen),
      );
      expect(route.settings.name, Routes.workspaceDetailsScreen);
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) =>
              MaterialApp(onGenerateInitialRoutes: (_) => [route]),
        ),
      );
      await tester.pumpAndSettle();
      verifyNever(() => getWorkspace(any()));
    });
  });
}
