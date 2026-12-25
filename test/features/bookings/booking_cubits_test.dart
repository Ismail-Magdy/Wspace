import "dart:async";

import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/routing/route_arguments.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_status.dart";
import "package:wspace/features/bookings/domain/entities/promo_discount.dart";
import "package:wspace/features/bookings/domain/use_cases/apply_promo_code_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/get_booking_target_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/reschedule_booking_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/watch_room_occupancy_use_case.dart";
import "package:wspace/features/bookings/domain/use_cases/check_booking_profile_use_case.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_review_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_review_state.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_schedule_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_schedule_state.dart";

import "booking_mocks.dart";
import "booking_test_data.dart";

typedef _Occupancy = AppResult<Map<int, List<String>>>;

void main() {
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

  group("BookingScheduleCubit", () {
    late MockGetTarget getTarget;
    late MockGetBooking getBooking;
    late MockWatchOccupancy watchOccupancy;
    late MockReschedule reschedule;
    late StreamController<_Occupancy> occupancy;
    late BookingScheduleCubit cubit;

    setUp(() {
      getTarget = MockGetTarget();
      getBooking = MockGetBooking();
      watchOccupancy = MockWatchOccupancy();
      reschedule = MockReschedule();
      occupancy = StreamController<_Occupancy>.broadcast();
      when(() => getTarget(any()))
          .thenAnswer((_) async => AppSuccess(target()));
      when(() => watchOccupancy(any())).thenAnswer((_) => occupancy.stream);
      cubit = BookingScheduleCubit(
        getTarget,
        getBooking,
        watchOccupancy,
        reschedule,
        profileCheck(),
        clock: () => testNow,
      );
    });

    tearDown(() async {
      await cubit.close();
      await occupancy.close();
    });

    BookingScheduleLoaded loaded() => cubit.state as BookingScheduleLoaded;

    Future<void> emitTaken(Map<int, List<String>> hours) async {
      occupancy.add(AppSuccess(hours));
      await pumpEventQueue();
    }

    const createArgs = BookingScheduleArgs(workspaceId: "w1", roomId: "r1");

    test("a profile missing required data asks to complete it", () async {
      final blocked = BookingScheduleCubit(
        getTarget,
        getBooking,
        watchOccupancy,
        reschedule,
        profileCheck(isComplete: false),
        clock: () => testNow,
      );
      addTearDown(blocked.close);

      await blocked.load(createArgs);

      expect(blocked.state, const BookingScheduleNeedsProfile());
      verifyNever(() => getTarget(any()));
    });

    test("opens on the first open day and waits for its hours", () async {
      await cubit.load(createArgs);
      expect(loaded().selectedDate, DateTime(2027, 1, 1));
      expect(loaded().dates, hasLength(30));
      expect(loaded().availability, isNull);

      await emitTaken({
        10: ["WSP-1"],
      });
      expect(loaded().availability!.canStartAt(10), isFalse);
      expect(loaded().canContinue, isFalse);
    });

    test("picks a free start and a duration that fits", () async {
      await cubit.load(createArgs);
      await emitTaken({
        10: ["WSP-1"],
      });

      cubit.selectStartHour(10);
      expect(loaded().startHour, isNull, reason: "Taken Hours Are Ignored");

      cubit
        ..selectStartHour(11)
        ..selectDuration(3);
      expect(loaded().durationHours, 1, reason: "Only Two Hours Before Close");

      cubit.selectDuration(2);
      expect(loaded().durationHours, 2);
      expect(loaded().totalPrice, 100);
      expect(loaded().draft!.schedule, schedule(startHour: 11));
    });

    test("an hour booked by someone else updates the choice live", () async {
      await cubit.load(createArgs);
      await emitTaken({});
      cubit
        ..selectStartHour(11)
        ..selectDuration(2);

      await emitTaken({
        12: ["WSP-9"],
      });
      expect(loaded().durationHours, 1);
      expect(loaded().message, contains("قللناها"));

      await emitTaken({
        11: ["WSP-8"],
        12: ["WSP-9"],
      });
      expect(loaded().startHour, isNull);
      expect(loaded().message, contains("اتحجز دلوقتي"));
    });

    test("changing the day watches that day's hours", () async {
      await cubit.load(createArgs);
      cubit.selectDate(DateTime(2027, 1, 3));
      expect(loaded().selectedDate, DateTime(2027, 1, 3));
      final watched = verify(() => watchOccupancy(captureAny())).captured;
      expect(
        (watched.last as WatchRoomOccupancyParams).date,
        DateTime(2027, 1, 3),
      );
    });

    test("offline loading shows the offline state", () async {
      when(() => getTarget(any()))
          .thenAnswer((_) async => const AppFailure(NetworkFailure("offline")));
      await cubit.load(createArgs);
      expect(
        cubit.state,
        const BookingScheduleFailure("offline", isOffline: true),
      );
    });

    group("reschedule", () {
      const args = BookingScheduleArgs(
        workspaceId: "w1",
        roomId: "r1",
        bookingId: "WSP-12345",
      );

      void givenBooking(Booking existing) {
        when(() => getBooking(any()))
            .thenAnswer((_) async => AppSuccess(existing));
      }

      test("starts from the old time and sends the new one", () async {
        givenBooking(booking(status: BookingStatus.confirmed));
        when(() => reschedule(any()))
            .thenAnswer((_) async => const AppSuccess(null));
        await cubit.load(args);
        await emitTaken({
          10: ["WSP-12345"],
          11: ["WSP-12345"],
        });

        expect(loaded().startHour, 10);
        expect(loaded().durationHours, 2);
        expect(loaded().canContinue, isFalse, reason: "Nothing Changed Yet");

        cubit.selectStartHour(9);
        expect(loaded().canContinue, isTrue);
        await cubit.submitReschedule();

        final sent =
            verify(() => reschedule(captureAny())).captured.single
                as RescheduleBookingParams;
        expect(sent.schedule, schedule(startHour: 9));
        expect(
          cubit.state,
          BookingRescheduled(
            schedule: schedule(startHour: 9),
            status: BookingStatus.pending,
          ),
        );
      });

      test("a paid booking keeps its duration", () async {
        givenBooking(
          booking(status: BookingStatus.confirmed, payment: PaymentStatus.paid),
        );
        await cubit.load(args);
        await emitTaken({});
        cubit.selectDuration(1);
        expect(loaded().isDurationLocked, isTrue);
        expect(loaded().durationHours, 2);
      });

      test("a conflict keeps the screen and explains it", () async {
        givenBooking(booking());
        when(() => reschedule(any())).thenAnswer(
          (_) async => const AppFailure(ConflictFailure("الميعاد اتحجز")),
        );
        await cubit.load(args);
        await emitTaken({});
        cubit.selectStartHour(9);
        await cubit.submitReschedule();
        expect(loaded().isSubmitting, isFalse);
        expect(loaded().message, "الميعاد اتحجز");
      });

      test("a booking that already started cannot be moved", () async {
        givenBooking(booking(start: DateTime(2027, 1, 1, 7)));
        await cubit.load(args);
        expect(cubit.state, isA<BookingScheduleFailure>());
        verifyNever(() => getTarget(any()));
      });
    });
  });

  group("BookingReviewCubit", () {
    late MockApplyPromo applyPromo;
    late MockCreateBooking createBooking;
    late BookingReviewCubit cubit;

    setUp(() {
      applyPromo = MockApplyPromo();
      createBooking = MockCreateBooking();
      cubit = BookingReviewCubit(
        applyPromo,
        createBooking,
        profileCheck(),
        draft(),
      );
    });

    tearDown(() => cubit.close());

    test("an accepted code lowers the total", () async {
      when(() => applyPromo(any())).thenAnswer(
        (_) async => const AppSuccess(
          PromoDiscount(code: "SAVE10", isPercentage: true, value: 10),
        ),
      );
      await cubit.applyPromo("save10");
      expect(cubit.state.draft.finalPrice, 90);
      expect((cubit.state as BookingReviewEditing).promoError, isNull);

      cubit.removePromo();
      expect(cubit.state.draft.finalPrice, 100);
    });

    test("a refused code shows why", () async {
      when(() => applyPromo(any())).thenAnswer(
        (_) async => const AppFailure(ValidationFailure("كود الخصم غير صحيح")),
      );
      await cubit.applyPromo("x");
      expect(
        (cubit.state as BookingReviewEditing).promoError,
        "كود الخصم غير صحيح",
      );
      expect(cubit.state.draft.promo, isNull);
    });

    test("confirming creates the booking", () async {
      final created = booking();
      when(() => createBooking(any()))
          .thenAnswer((_) async => AppSuccess(created));
      await cubit.confirm();
      expect(cubit.state, BookingReviewConfirmed(draft(), created));
    });

    test("a taken time sends the user back to choose again", () async {
      when(() => createBooking(any()))
          .thenAnswer((_) async => const AppFailure(ConflictFailure("اتحجز")));
      await cubit.confirm();
      final state = cubit.state as BookingReviewEditing;
      expect(state.submitError, "اتحجز");
      expect(state.mustChooseAgain, isTrue);
    });

    test("an incomplete profile is asked for before booking", () async {
      final blocked = BookingReviewCubit(
        applyPromo,
        createBooking,
        profileCheck(isComplete: false),
        draft(),
      );
      addTearDown(blocked.close);

      await blocked.confirm();

      expect((blocked.state as BookingReviewEditing).needsProfile, isTrue);
      verifyNever(() => createBooking(any()));
    });

    test("a booking refused for missing data asks for it too", () async {
      when(() => createBooking(any())).thenAnswer(
        (_) async => const AppFailure(
          ValidationFailure(
            "كمّل بياناتك",
            code: CheckBookingProfileUseCase.incompleteProfileCode,
          ),
        ),
      );
      await cubit.confirm();
      final state = cubit.state as BookingReviewEditing;
      expect(state.needsProfile, isTrue);
      expect(state.submitError, isNull);
    });

    test("other failures stay on the review", () async {
      when(() => createBooking(any()))
          .thenAnswer((_) async => const AppFailure(NetworkFailure("offline")));
      await cubit.confirm();
      expect((cubit.state as BookingReviewEditing).mustChooseAgain, isFalse);
    });
  });
}
