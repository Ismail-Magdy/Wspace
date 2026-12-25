import "dart:async";

import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/routing/app_router.dart";
import "package:wspace/core/routing/route_arguments.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/features/bookings/domain/entities/booking_draft.dart";
import "package:wspace/features/bookings/domain/entities/promo_discount.dart";
import "package:wspace/features/bookings/domain/use_cases/apply_promo_code_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/get_booking_target_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/reschedule_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/watch_room_occupancy_use_case.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_review_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_schedule_cubit.dart";

import "booking_mocks.dart";
import "booking_test_data.dart";

typedef _Occupancy = AppResult<Map<int, List<String>>>;

void main() {
  late MockGetTarget getTarget;
  late MockGetBooking getBooking;
  late MockWatchOccupancy watchOccupancy;
  late MockReschedule reschedule;
  late MockApplyPromo applyPromo;
  late MockCreateBooking createBooking;
  late StreamController<_Occupancy> occupancy;

  setUpAll(() {
    registerFallbackValue(
      const GetBookingTargetParams(workspaceId: "", roomId: ""),
    );
    registerFallbackValue(
      WatchRoomOccupancyParams(workspaceId: "", roomId: "", date: testNow),
    );
    registerFallbackValue(
      RescheduleBookingParams(booking: booking(), schedule: schedule()),
    );
    registerFallbackValue(const ApplyPromoCodeParams(code: "", totalPrice: 0));
    registerFallbackValue(draft());
  });

  setUp(() {
    getTarget = MockGetTarget();
    getBooking = MockGetBooking();
    watchOccupancy = MockWatchOccupancy();
    reschedule = MockReschedule();
    applyPromo = MockApplyPromo();
    createBooking = MockCreateBooking();
    occupancy = StreamController<_Occupancy>.broadcast();
    when(() => getTarget(any())).thenAnswer((_) async => AppSuccess(target()));
    when(() => watchOccupancy(any())).thenAnswer((_) => occupancy.stream);

    getIt
      ..registerFactory<BookingScheduleCubit>(
        () => BookingScheduleCubit(
          getTarget,
          getBooking,
          watchOccupancy,
          reschedule,
          profileCheck(),
          clock: () => testNow,
        ),
      )
      ..registerFactoryParam<BookingReviewCubit, BookingDraft, void>(
        (draft, _) => BookingReviewCubit(
          applyPromo,
          createBooking,
          profileCheck(),
          draft,
        ),
      );
  });

  tearDown(() async {
    await getIt.reset();
    await occupancy.close();
  });

  Future<void> pumpRoute(
    WidgetTester tester,
    String route,
    Object arguments,
  ) async {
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
          // A Screen Underneath, So The Tested Screen Can Close
          onGenerateInitialRoutes: (_) => [
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text("قبل الحجز")),
            ),
            router.onGenerateRoute(
              RouteSettings(name: route, arguments: arguments),
            ),
          ],
          builder: (_, child) =>
              Directionality(textDirection: .rtl, child: child!),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> emitTaken(
    WidgetTester tester,
    Map<int, List<String>> hours,
  ) async {
    occupancy.add(AppSuccess(hours));
    await tester.pumpAndSettle();
  }

  testWidgets("books a free hour through review to the done screen", (
    tester,
  ) async {
    final created = booking(code: "WSP-48291", start: DateTime(2027, 1, 1, 11));
    when(() => applyPromo(any())).thenAnswer(
      (_) async => const AppSuccess(
        PromoDiscount(code: "SAVE10", isPercentage: true, value: 10),
      ),
    );
    when(() => createBooking(any()))
        .thenAnswer((_) async => AppSuccess(created));

    await pumpRoute(
      tester,
      Routes.bookingScheduleScreen,
      const BookingScheduleArgs(workspaceId: "w1", roomId: "r1"),
    );
    await emitTaken(tester, {
      10: ["WSP-1"],
    });

    expect(find.text("حجز جديد"), findsOneWidget);
    expect(find.text("مساحة بنها"), findsOneWidget);
    expect(find.text("اليوم"), findsOneWidget);
    expect(find.text("وقت الحضور"), findsOneWidget);

    // A Booked Hour Does Nothing When Tapped
    await tester.tap(find.text("10:00 ص"));
    await tester.pump();
    final continueButton = find.widgetWithText(MaterialButton, "متابعة");
    expect(tester.widget<MaterialButton>(continueButton).onPressed, isNull);

    await tester.tap(find.text("11:00 ص"));
    await tester.pump();
    expect(find.text("50 ج.م"), findsOneWidget, reason: "One Hour Total");
    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    expect(find.text("مراجعة الحجز"), findsOneWidget);
    expect(find.text("11:00 ص - 12:00 م"), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), "save10");
    await tester.tap(find.text("تطبيق"));
    await tester.pumpAndSettle();
    expect(find.textContaining("تم تطبيق SAVE10"), findsOneWidget);
    expect(find.text("45 ج.م"), findsOneWidget);

    await tester.tap(find.text("تأكيد الحجز"));
    await tester.pumpAndSettle();
    final sent =
        verify(() => createBooking(captureAny())).captured.single
            as BookingDraft;
    expect(sent.finalPrice, 45);
    expect(sent.schedule, schedule(startHour: 11, duration: 1));

    expect(find.text("طلب الحجز اتبعت بنجاح"), findsOneWidget);
    expect(find.text("WSP-48291"), findsOneWidget);

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == "Clipboard.setData") {
          copied = (call.arguments as Map)["text"] as String;
        }
        return null;
      },
    );
    await tester.tap(find.text("WSP-48291"));
    await tester.pump();
    expect(copied, "WSP-48291");
    expect(find.text("تم نسخ كود الحجز"), findsOneWidget);
  });

  testWidgets("a time taken meanwhile sends the user back to pick again", (
    tester,
  ) async {
    when(() => createBooking(any())).thenAnswer(
      (_) async => const AppFailure(
        ConflictFailure("الميعاد ده لسه متحجز، اختار ميعاد تاني"),
      ),
    );
    await pumpRoute(
      tester,
      Routes.bookingScheduleScreen,
      const BookingScheduleArgs(workspaceId: "w1", roomId: "r1"),
    );
    await emitTaken(tester, {});
    await tester.tap(find.text("9:00 ص"));
    await tester.pump();
    await tester.tap(find.text("متابعة"));
    await tester.pumpAndSettle();

    await tester.tap(find.text("تأكيد الحجز"));
    await tester.pumpAndSettle();
    expect(find.text("الميعاد مش متاح"), findsOneWidget);

    await tester.tap(find.text("اختار ميعاد تاني"));
    await tester.pumpAndSettle();
    expect(find.text("حجز جديد"), findsOneWidget);
  });

  testWidgets("offline loading shows the offline screen", (tester) async {
    when(() => getTarget(any()))
        .thenAnswer((_) async => const AppFailure(NetworkFailure("offline")));
    await pumpRoute(
      tester,
      Routes.bookingScheduleScreen,
      const BookingScheduleArgs(workspaceId: "w1", roomId: "r1"),
    );
    await tester.pump();
    expect(find.text("إنت أوفلاين دلوقتي !"), findsOneWidget);
  });

  testWidgets("reschedule confirms the new time and closes", (tester) async {
    when(() => getBooking(any()))
        .thenAnswer((_) async => AppSuccess(booking()));
    when(() => reschedule(any()))
        .thenAnswer((_) async => const AppSuccess(null));

    await pumpRoute(
      tester,
      Routes.bookingScheduleScreen,
      const BookingScheduleArgs(
        workspaceId: "w1",
        roomId: "r1",
        bookingId: "WSP-12345",
      ),
    );
    await emitTaken(tester, {
      10: ["WSP-12345"],
      11: ["WSP-12345"],
    });

    expect(find.text("تغيير الموعد"), findsOneWidget);
    await tester.tap(find.text("11:00 ص"));
    await tester.pump();
    await tester.tap(find.text("تأكيد الموعد الجديد"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text("تم تغيير الموعد"), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text("تغيير الموعد"), findsNothing);
    expect(find.text("قبل الحجز"), findsOneWidget);
  });
}
