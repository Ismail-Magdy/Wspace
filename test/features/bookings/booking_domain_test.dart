import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/features/bookings/domain/entities/booking_status.dart";
import "package:wspace/features/bookings/domain/entities/promo_code.dart";
import "package:wspace/features/bookings/domain/entities/promo_discount.dart";
import "package:wspace/features/bookings/domain/repositories/booking_repository.dart";
import "package:wspace/features/bookings/domain/slot_availability.dart";
import "package:wspace/features/bookings/domain/use_cases/apply_promo_code_use_case.dart";

import "booking_test_data.dart";

class _MockRepository extends Mock implements BookingRepository {}

PromoCode _promo({
  bool isActive = true,
  DateTime? validUntil,
  int maxUses = 0,
  int usedCount = 0,
  double? minOrder,
  bool isPercentage = true,
  double value = 10,
  bool isForAnotherUser = false,
}) => PromoCode(
  code: "SAVE10",
  isForAnotherUser: isForAnotherUser,
  isPercentage: isPercentage,
  value: value,
  isActive: isActive,
  validUntil: validUntil,
  maxUses: maxUses,
  usedCount: usedCount,
  minOrderAmount: minOrder,
);

void main() {
  group("SlotAvailability", () {
    SlotAvailability availability({
      Map<int, List<String>> occupancy = const {},
      int seatLimit = 1,
      DateTime? now,
      String? ignored,
      Set<int> offWeekdays = const {},
    }) => SlotAvailability(
      target: target(seatLimit: seatLimit, offWeekdays: offWeekdays),
      date: DateTime(2027, 1, 1),
      occupancy: occupancy,
      now: now ?? testNow,
      ignoredBookingCode: ignored,
    );

    test("lists every opening hour as a start time", () {
      expect(availability().startHours, [9, 10, 11, 12]);
    });

    test("a booked hour cannot start a booking and caps durations", () {
      final slots = availability(
        occupancy: {
          10: ["WSP-1"],
        },
      );
      expect(slots.canStartAt(10), isFalse);
      expect(slots.maxDurationFrom(9), 1);
      expect(slots.maxDurationFrom(11), 2);
      expect(slots.fits(9, 2), isFalse);
      expect(slots.fits(11, 2), isTrue);
    });

    test("durations stop at closing time", () {
      expect(availability().maxDurationFrom(12), 1);
      expect(availability().fits(12, 2), isFalse);
    });

    test("shared rooms stay open until every seat is taken", () {
      final half = availability(
        seatLimit: 2,
        occupancy: {
          10: ["WSP-1"],
        },
      );
      expect(half.canStartAt(10), isTrue);
      final full = availability(
        seatLimit: 2,
        occupancy: {
          10: ["WSP-1", "WSP-2"],
        },
      );
      expect(full.canStartAt(10), isFalse);
    });

    test("a rescheduled booking does not block its own hours", () {
      final slots = availability(
        occupancy: {
          10: ["WSP-1"],
        },
        ignored: "WSP-1",
      );
      expect(slots.canStartAt(10), isTrue);
    });

    test("past hours and closed days cannot be booked", () {
      expect(
        availability(now: DateTime(2027, 1, 1, 10, 30)).canStartAt(10),
        isFalse,
      );
      expect(
        availability(offWeekdays: {DateTime.friday}).canStartAt(10),
        isFalse,
      );
    });
  });

  group("BookingSchedule", () {
    test("slot ids are consecutive epoch hours", () {
      final when = schedule(startHour: 10, duration: 3);
      final first =
          DateTime(2027, 1, 1, 10).millisecondsSinceEpoch ~/
          Duration.millisecondsPerHour;
      expect(when.slotIds, ["$first", "${first + 1}", "${first + 2}"]);
      expect(when.hours, [10, 11, 12]);
      expect(when.endTime, DateTime(2027, 1, 1, 13));
      expect(when.dateKey, "2027-01-01");
    });
  });

  group("BookingDraft", () {
    test("prices the hours and applies a promo", () {
      final plain = draft(at: schedule(duration: 3));
      expect(plain.totalPrice, 150);
      expect(plain.finalPrice, 150);

      final percent = plain.withPromo(
        const PromoDiscount(code: "A", isPercentage: true, value: 10),
      );
      expect(percent.discountAmount, 15);
      expect(percent.finalPrice, 135);

      final fixed = plain.withPromo(
        const PromoDiscount(code: "B", isPercentage: false, value: 500),
      );
      expect(fixed.discountAmount, 150, reason: "Never More Than The Total");
      expect(fixed.finalPrice, 0);
    });
  });

  group("Booking", () {
    test("only a confirmed paid booking stays confirmed when moved", () {
      expect(
        booking(
          status: BookingStatus.confirmed,
          payment: PaymentStatus.paid,
        ).statusAfterReschedule,
        BookingStatus.confirmed,
      );
      expect(
        booking(status: BookingStatus.confirmed).statusAfterReschedule,
        BookingStatus.pending,
      );
      expect(booking().statusAfterReschedule, BookingStatus.pending);
    });

    test("can change only while active and before it starts", () {
      final upcoming = booking(start: DateTime(2027, 1, 1, 10));
      expect(upcoming.canChangeAt(testNow), isTrue);
      expect(upcoming.canChangeAt(DateTime(2027, 1, 1, 10, 30)), isFalse);
      expect(upcoming.isUpcomingAt(DateTime(2027, 1, 1, 10, 30)), isTrue);
      expect(
        booking(status: BookingStatus.cancelled).canChangeAt(testNow),
        isFalse,
      );
    });

    test("its schedule matches its start and duration", () {
      expect(booking(duration: 3).schedule, schedule(duration: 3));
    });
  });

  group("ApplyPromoCodeUseCase", () {
    late _MockRepository repository;
    late ApplyPromoCodeUseCase useCase;

    setUp(() {
      repository = _MockRepository();
      useCase = ApplyPromoCodeUseCase(repository, clock: () => testNow);
    });

    Future<String?> errorFor(PromoCode? promo, {double total = 100}) async {
      when(() => repository.findPromoCode(any()))
          .thenAnswer((_) async => AppSuccess(promo));
      final result = await useCase(
        ApplyPromoCodeParams(code: "save10", totalPrice: total),
      );
      return switch (result) {
        AppSuccess() => null,
        AppFailure(:final failure) => failure.message,
      };
    }

    test("normalizes the code before looking it up", () async {
      when(() => repository.findPromoCode(any()))
          .thenAnswer((_) async => AppSuccess(_promo()));
      final result = await useCase(
        const ApplyPromoCodeParams(code: " save 10 ", totalPrice: 100),
      );
      verify(() => repository.findPromoCode("SAVE10")).called(1);
      expect(result, isA<AppSuccess<PromoDiscount>>());
    });

    test("a code bought by another user is refused", () async {
      expect(
        await errorFor(_promo(isForAnotherUser: true)),
        "الكود ده خاص بحساب تاني",
      );
    });

    test("an empty code is rejected without a lookup", () async {
      final result = await useCase(
        const ApplyPromoCodeParams(code: "  ", totalPrice: 100),
      );
      expect((result as AppFailure).failure, isA<ValidationFailure>());
      verifyNever(() => repository.findPromoCode(any()));
    });

    test("explains each reason a code is refused", () async {
      expect(await errorFor(null), "كود الخصم غير صحيح");
      expect(
        await errorFor(_promo(isActive: false)),
        "كود الخصم ده متوقف حالياً",
      );
      expect(
        await errorFor(_promo(validUntil: DateTime(2026, 12, 31))),
        "كود الخصم ده انتهت صلاحيته",
      );
      expect(
        await errorFor(_promo(maxUses: 5, usedCount: 5)),
        "كود الخصم ده وصل للحد الأقصى من الاستخدام",
      );
      expect(
        await errorFor(_promo(minOrder: 200)),
        "الكود ده بيتطبق على الحجوزات من 200 ج.م أو أكتر",
      );
      expect(await errorFor(_promo(maxUses: 5, usedCount: 4)), isNull);
      expect(await errorFor(_promo(validUntil: DateTime(2027, 2))), isNull);
    });
  });
}
