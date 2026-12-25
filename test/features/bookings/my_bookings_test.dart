import "dart:async";

import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/di/dependency_injection.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/routing/app_router.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_status.dart";
import "package:wspace/features/bookings/domain/use_cases/cancel_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/get_booking_target_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/watch_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/watch_my_bookings_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/watch_room_occupancy_use_case.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_details_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_details_state.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_schedule_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/my_bookings_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/my_bookings_state.dart";
import "package:wspace/features/bookings/presentation/screens/booking_details_screen.dart";
import "package:wspace/features/bookings/presentation/screens/my_bookings_screen.dart";

import "booking_mocks.dart";
import "booking_test_data.dart";

class _MockWatchMine extends Mock implements WatchMyBookingsUseCase {}

class _MockWatchOne extends Mock implements WatchBookingUseCase {}

class _MockCancel extends Mock implements CancelBookingUseCase {}

final _upcoming = booking(code: "WSP-10001", start: DateTime(2027, 1, 3, 10));
final _soonest = booking(
  code: "WSP-10002",
  status: BookingStatus.confirmed,
  start: DateTime(2027, 1, 2, 9),
);
final _cancelled = booking(
  code: "WSP-10003",
  status: BookingStatus.cancelled,
  start: DateTime(2027, 1, 5, 10),
);
final _ended = booking(code: "WSP-10004", start: DateTime(2026, 12, 20, 10));

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(booking());
    registerFallbackValue(
      const GetBookingTargetParams(workspaceId: "", roomId: ""),
    );
    registerFallbackValue(
      WatchRoomOccupancyParams(workspaceId: "", roomId: "", date: testNow),
    );
  });

  Future<void> scrollTo(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );

  group("MyBookingsCubit", () {
    test("splits live bookings into upcoming and past", () async {
      final watch = _MockWatchMine();
      final stream = StreamController<AppResult<List<Booking>>>();
      when(() => watch(any())).thenAnswer((_) => stream.stream);
      final cubit = MyBookingsCubit(watch, clock: () => testNow)..start();
      addTearDown(cubit.close);

      stream.add(AppSuccess([_cancelled, _upcoming, _soonest, _ended]));
      await pumpEventQueue();
      final loaded = cubit.state as MyBookingsLoaded;
      expect(loaded.upcoming.map((b) => b.code), ["WSP-10002", "WSP-10001"]);
      expect(loaded.past.map((b) => b.code), ["WSP-10003", "WSP-10004"]);

      stream.add(const AppFailure(NetworkFailure("offline")));
      await pumpEventQueue();
      expect(cubit.state, const MyBookingsFailure("offline", isOffline: true));
      await stream.close();
    });
  });

  group("BookingDetailsCubit", () {
    late _MockWatchOne watch;
    late _MockCancel cancel;
    late StreamController<AppResult<Booking>> stream;

    setUp(() {
      watch = _MockWatchOne();
      cancel = _MockCancel();
      stream = StreamController<AppResult<Booking>>.broadcast();
      when(() => watch(any())).thenAnswer((_) => stream.stream);
    });

    tearDown(() => stream.close());

    test("cancels an upcoming booking and follows its update", () async {
      when(() => cancel(any())).thenAnswer((_) async => const AppSuccess(null));
      final cubit = BookingDetailsCubit(watch, cancel, clock: () => testNow)
        ..watch("WSP-10001");
      addTearDown(cubit.close);

      stream.add(AppSuccess(_upcoming));
      await pumpEventQueue();
      expect((cubit.state as BookingDetailsLoaded).canChange, isTrue);

      await cubit.cancel();
      expect(
        (cubit.state as BookingDetailsLoaded).cancelPhase,
        CancelPhase.done,
      );

      stream.add(AppSuccess(booking(status: BookingStatus.cancelled)));
      await pumpEventQueue();
      final latest = cubit.state as BookingDetailsLoaded;
      expect(latest.canChange, isFalse);
      expect(latest.cancelPhase, CancelPhase.done);
    });

    test("a failed cancel explains why and allows retrying", () async {
      when(() => cancel(any())).thenAnswer(
        (_) async => const AppFailure(NetworkFailure("مفيش إنترنت")),
      );
      final cubit = BookingDetailsCubit(watch, cancel, clock: () => testNow)
        ..watch("WSP-10001");
      addTearDown(cubit.close);
      stream.add(AppSuccess(_upcoming));
      await pumpEventQueue();

      await cubit.cancel();
      final state = cubit.state as BookingDetailsLoaded;
      expect(state.cancelPhase, CancelPhase.idle);
      expect(state.cancelError, "مفيش إنترنت");
    });

    test("a cancelled booking cannot be cancelled again", () async {
      final cubit = BookingDetailsCubit(watch, cancel, clock: () => testNow)
        ..watch("WSP-10003");
      addTearDown(cubit.close);
      stream.add(AppSuccess(_cancelled));
      await pumpEventQueue();
      await cubit.cancel();
      verifyNever(() => cancel(any()));
    });
  });

  group("screens", () {
    late _MockWatchMine watchMine;
    late _MockWatchOne watchOne;
    late _MockCancel cancel;
    late StreamController<AppResult<List<Booking>>> mine;
    late StreamController<AppResult<Booking>> one;

    setUp(() {
      watchMine = _MockWatchMine();
      watchOne = _MockWatchOne();
      cancel = _MockCancel();
      mine = StreamController<AppResult<List<Booking>>>.broadcast();
      one = StreamController<AppResult<Booking>>.broadcast();
      when(() => watchMine(any())).thenAnswer((_) => mine.stream);
      when(() => watchOne(any())).thenAnswer((_) => one.stream);
      getIt
        ..registerFactory<MyBookingsCubit>(
          () => MyBookingsCubit(watchMine, clock: () => testNow),
        )
        ..registerFactory<BookingDetailsCubit>(
          () => BookingDetailsCubit(watchOne, cancel, clock: () => testNow),
        );
    });

    tearDown(() async {
      await getIt.reset();
      await mine.close();
      await one.close();
    });

    Future<void> pump(WidgetTester tester, Widget home) async {
      tester.view
        ..physicalSize = const Size(1080, 2340)
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, _) => MaterialApp(
            onGenerateRoute: AppRouter().onGenerateRoute,
            home: home,
            builder: (_, child) =>
                Directionality(textDirection: .rtl, child: child!),
          ),
        ),
      );
      await tester.pump();
    }

    Widget myBookings() => BlocProvider<MyBookingsCubit>(
      create: (_) => getIt<MyBookingsCubit>()..start(),
      child: const MyBookingsScreen(),
    );

    testWidgets("lists upcoming bookings and moves past ones to the tab", (
      tester,
    ) async {
      await pump(tester, myBookings());
      mine.add(AppSuccess([_cancelled, _upcoming]));
      await tester.pumpAndSettle();

      expect(find.text("حجوزاتي"), findsOneWidget);
      expect(find.text("القادمة"), findsOneWidget);
      expect(find.text("قيد الانتظار"), findsOneWidget);
      expect(find.text("ملغي"), findsNothing);

      await tester.tap(find.text("السابقة"));
      await tester.pumpAndSettle();
      expect(find.text("ملغي"), findsOneWidget);
    });

    testWidgets("empty tabs explain themselves", (tester) async {
      await pump(tester, myBookings());
      mine.add(const AppSuccess([]));
      await tester.pumpAndSettle();
      expect(find.text("مفيش حجوزات قادمة"), findsOneWidget);

      await tester.tap(find.text("السابقة"));
      await tester.pumpAndSettle();
      expect(find.text("لسه مفيش حجوزات سابقة"), findsOneWidget);
    });

    testWidgets("details cancel goes confirm, loading, then success", (
      tester,
    ) async {
      final done = Completer<AppResult<void>>();
      when(() => cancel(any())).thenAnswer((_) => done.future);

      await pump(tester, myBookings());
      mine.add(AppSuccess([_upcoming]));
      await tester.pumpAndSettle();
      await tester.tap(find.text("مساحة بنها"));
      await tester.pump();
      one.add(AppSuccess(_upcoming));
      await tester.pumpAndSettle();

      expect(find.text("تفاصيل الحجز"), findsWidgets);
      expect(find.text("WSP-10001"), findsOneWidget);
      await scrollTo(tester, find.text("سياسة الإلغاء"));
      expect(find.text("لم يتم الدفع"), findsOneWidget);
      expect(find.text("تغيير الموعد"), findsOneWidget);

      await tester.tap(find.widgetWithText(MaterialButton, "إلغاء الحجز"));
      await tester.pumpAndSettle();
      expect(find.text("إلغاء الحجز"), findsNWidgets(3));

      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.widgetWithText(MaterialButton, "إلغاء الحجز"),
        ),
      );
      await tester.pump();
      expect(find.text("رجوع"), findsNothing, reason: "Loading Phase");

      done.complete(const AppSuccess(null));
      await tester.pumpAndSettle();
      expect(find.text("تم إلغاء الحجز بنجاح"), findsOneWidget);

      one.add(
        AppSuccess(booking(code: "WSP-10001", status: BookingStatus.cancelled)),
      );
      await tester.tap(find.text("تم"));
      await tester.pumpAndSettle();
      expect(find.text("تغيير الموعد"), findsNothing);
      expect(find.text("ملغي"), findsOneWidget);
      expect(find.text("سياسة الإلغاء"), findsNothing);
    });

    testWidgets("a paid booking warns about the refund", (tester) async {
      final paid = booking(
        code: "WSP-10005",
        status: BookingStatus.confirmed,
        payment: PaymentStatus.paid,
      );
      await pump(
        tester,
        BlocProvider<BookingDetailsCubit>(
          create: (_) => getIt<BookingDetailsCubit>()..watch(paid.code),
          child: BookingDetailsScreen(code: paid.code),
        ),
      );
      one.add(AppSuccess(paid));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.textContaining("المبلغ هيترد"));
      expect(find.text("مدفوع"), findsOneWidget);
    });

    testWidgets("change time opens the booking screen in reschedule mode", (
      tester,
    ) async {
      final getTarget = MockGetTarget();
      final getBooking = MockGetBooking();
      when(() => getTarget(any()))
          .thenAnswer((_) async => AppSuccess(target()));
      when(() => getBooking(any()))
          .thenAnswer((_) async => AppSuccess(_upcoming));
      final watchOccupancy = MockWatchOccupancy();
      when(() => watchOccupancy(any())).thenAnswer((_) => const Stream.empty());
      getIt.registerFactory<BookingScheduleCubit>(
        () => BookingScheduleCubit(
          getTarget,
          getBooking,
          watchOccupancy,
          MockReschedule(),
          profileCheck(),
          clock: () => testNow,
        ),
      );

      await pump(
        tester,
        BlocProvider<BookingDetailsCubit>(
          create: (_) => getIt<BookingDetailsCubit>()..watch(_upcoming.code),
          child: BookingDetailsScreen(code: _upcoming.code),
        ),
      );
      one.add(AppSuccess(_upcoming));
      await tester.pumpAndSettle();
      await tester.tap(find.text("تغيير الموعد"));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text("تغيير الموعد"), findsWidgets);
      expect(find.text("تأكيد الموعد الجديد"), findsOneWidget);
      verify(() => getBooking(_upcoming.code)).called(1);
    });
  });
}
