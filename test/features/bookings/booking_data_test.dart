import "dart:math";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:fake_cloud_firestore/fake_cloud_firestore.dart";
import "package:firebase_auth_mocks/firebase_auth_mocks.dart";
import "package:flutter_test/flutter_test.dart";
import "package:mocktail/mocktail.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/network_info.dart";
import "package:wspace/core/helpers/constants/room_types.dart";
import "package:wspace/features/bookings/data/data_sources/booking_remote_data_source.dart";
import "package:wspace/features/bookings/domain/use_cases/check_booking_profile_use_case.dart";
import "package:wspace/features/bookings/data/models/booking_model.dart";
import "package:wspace/features/bookings/data/models/promo_code_model.dart";
import "package:wspace/features/bookings/data/repositories/booking_repository_impl.dart";
import "package:wspace/features/bookings/domain/entities/booking_status.dart";

import "booking_test_data.dart";

class _MockNetworkInfo extends Mock implements NetworkInfo {}

class _MockDataSource extends Mock implements BookingRemoteDataSource {}

void main() {
  late FakeFirebaseFirestore firestore;
  late MockFirebaseAuth auth;
  late BookingRemoteDataSourceImpl source;

  DocumentReference<Map<String, dynamic>> room(String id) =>
      firestore.doc("workspaces/w1/rooms/$id");

  Future<Map<String, dynamic>?> slot(String roomId, String id) async =>
      (await room(roomId).collection("slots").doc(id).get()).data();

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: "u1", email: "u1@test.com", displayName: "Auth"),
    );
    source = BookingRemoteDataSourceImpl(
      firestore,
      auth,
      random: Random(7),
      clock: () => testNow,
    );
    await firestore.doc("users/u1").set({
      "name": "منى",
      "phone": "01012345678",
      "governorate": "القليوبية",
    });
    await firestore.doc("workspaces/w1").set({
      "name": "مساحة بنها",
      "governorate": "القليوبية",
      "city": "بنها",
      "address": "شارع فريد ندا",
      "openTime": "09:00 AM",
      "closeTime": "11:00 PM",
      "offDays": ["الجمعة"],
      "galleryUrls": ["https://img/cover.jpg"],
      "rating": 4.5,
      "isActive": true,
    });
    await room("r1").set({
      "name": "غرفة 1",
      "roomType": RoomTypes.private,
      "capacity": 4,
      "hourlyPrice": 60,
      "discountedHourlyPrice": 50,
      "discountValidUntil": Timestamp.fromDate(DateTime(2027, 2)),
      "isActive": true,
    });
    await room("shared").set({
      "name": "المساحة المشتركة",
      "roomType": RoomTypes.shared,
      "capacity": 2,
      "hourlyPrice": 50,
      "isActive": true,
    });
  });

  group("fetchTarget", () {
    test("reads hours, closed days, location, and the live price", () async {
      final found = await source.fetchTarget("w1", "r1");
      expect(found.openHour, 9);
      expect(found.closeHour, 23);
      expect(found.offWeekdays, {DateTime.friday});
      expect(found.workspaceLocation, "القليوبية، بنها، شارع فريد ندا");
      expect(found.workspaceImageUrl, "https://img/cover.jpg");
      expect(found.hourlyPrice, 50, reason: "The Room Discount Is Active");
      expect(found.seatLimit, 1, reason: "Private Rooms Are Booked Whole");
    });

    test("shared rooms are booked by the seat", () async {
      final found = await source.fetchTarget("w1", "shared");
      expect(found.seatLimit, 2);
    });

    test("an inactive room cannot be booked", () async {
      await room("r1").update({"isActive": false});
      expect(
        () => source.fetchTarget("w1", "r1"),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });

  group("createBooking", () {
    Future<String> createAt(int startHour, {String roomId = "r1"}) async {
      final forTarget = await source.fetchTarget("w1", roomId);
      final created = await source.createBooking(
        draft(
          forTarget: forTarget,
          at: schedule(startHour: startHour),
        ),
      );
      return created.code;
    }

    test("writes the booking and holds each of its hours", () async {
      final code = await createAt(10);
      expect(code, matches(RegExp(r"^WSP-\d{5}$")));

      final saved = (await firestore.doc("bookings/$code").get()).data()!;
      expect(saved["userId"], "u1");
      expect(saved["userName"], "منى");
      expect(saved["userEmail"], "u1@test.com");
      expect(saved["status"], "pending");
      expect(saved["paymentStatus"], "unpaid");
      expect(saved["hourlyPrice"], 50);
      expect(saved["totalPrice"], 100);
      expect(saved["finalPrice"], 100);
      expect(saved["seatLimit"], 1);
      expect(saved["durationHours"], 2);

      final ids = schedule(startHour: 10).slotIds;
      expect(saved["slotIds"], ids);
      final first = await slot("r1", ids.first);
      expect(first!["bookingIds"], [code]);
      expect(first["hour"], 10);
      expect(first["dateKey"], "2027-01-01");
      expect(first["epochHour"], int.parse(ids.first));
    });

    test("an hour already taken fails with a conflict", () async {
      await createAt(10);
      expect(() => createAt(11), throwsA(isA<ConflictFailure>()));
    });

    test("a shared room takes bookings until its seats run out", () async {
      final first = await createAt(10, roomId: "shared");
      final second = await createAt(10, roomId: "shared");
      final held = await slot("shared", schedule(startHour: 10).slotIds.first);
      expect(held!["bookingIds"], [first, second]);
      expect(
        () => createAt(10, roomId: "shared"),
        throwsA(isA<ConflictFailure>()),
      );
    });

    test("a profile missing its phone or governorate cannot book", () async {
      await firestore.doc("users/u1").set({"name": "منى"});
      expect(await source.isProfileComplete(), isFalse);
      await expectLater(
        createAt(10),
        throwsA(
          isA<ValidationFailure>().having(
            (failure) => failure.code,
            "code",
            CheckBookingProfileUseCase.incompleteProfileCode,
          ),
        ),
      );
    });

    test("a promo code counts its use and turns off when used up", () async {
      final promo = await firestore.collection("promo_codes").add({
        "code": "ONCE",
        "discountType": "percentage",
        "discountValue": 10,
        "maxUses": 1,
        "usedCount": 0,
        "isActive": true,
      });
      final found = await source.findPromoCode("ONCE");
      final forTarget = await source.fetchTarget("w1", "r1");

      final created = await source.createBooking(
        draft(forTarget: forTarget).withPromo(found!.discount),
      );

      final saved = (await promo.get()).data()!;
      expect(saved["usedCount"], 1);
      expect(saved["isActive"], isFalse);
      expect(saved["lastUsedBookingId"], created.code);
      await expectLater(
        source.createBooking(
          draft(
            forTarget: forTarget,
            at: schedule(startHour: 14),
          ).withPromo(found.discount),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test("a price change since the screen loaded is refused", () async {
      final forTarget = await source.fetchTarget("w1", "r1");
      await room("r1").update({"discountedHourlyPrice": 40});
      expect(
        () => source.createBooking(draft(forTarget: forTarget)),
        throwsA(isA<ConflictFailure>()),
      );
    });
  });

  group("changing a booking", () {
    Future<String> book(int startHour) async {
      final forTarget = await source.fetchTarget("w1", "r1");
      final created = await source.createBooking(
        draft(
          forTarget: forTarget,
          at: schedule(startHour: startHour),
        ),
      );
      return created.code;
    }

    test("cancel marks it cancelled and frees its hours", () async {
      final code = await book(10);
      await source.cancelBooking(await source.fetchBooking(code));

      final saved = (await firestore.doc("bookings/$code").get()).data()!;
      expect(saved["status"], "cancelled");
      expect(saved["cancelledBy"], "user");
      expect(saved["cancelledAt"], isNotNull);
      for (final id in schedule(startHour: 10).slotIds) {
        expect((await slot("r1", id))!["bookingIds"], isEmpty);
      }
      expect(
        () async => source.cancelBooking(await source.fetchBooking(code)),
        throwsA(isA<ConflictFailure>()),
      );
    });

    test("reschedule moves its hours and keeps the hourly price", () async {
      final code = await book(10);
      final moved = schedule(startHour: 11, duration: 3);
      await source.rescheduleBooking(await source.fetchBooking(code), moved);

      final saved = (await firestore.doc("bookings/$code").get()).data()!;
      expect(saved["slotIds"], moved.slotIds);
      expect(saved["totalPrice"], 150);
      expect(saved["status"], "pending");
      expect(saved["rescheduledAt"], isNotNull);

      final freed = schedule(startHour: 10).slotIds.first;
      expect((await slot("r1", freed))!["bookingIds"], isEmpty);
      final kept = moved.slotIds.first;
      expect((await slot("r1", kept))!["bookingIds"], [code]);
      expect((await slot("r1", moved.slotIds.last))!["bookingIds"], [code]);
    });

    test("reschedule onto someone else's hour conflicts", () async {
      final mine = await book(9);
      await book(11);
      expect(
        () async => source.rescheduleBooking(
          await source.fetchBooking(mine),
          schedule(startHour: 10, duration: 2),
        ),
        throwsA(isA<ConflictFailure>()),
      );
    });
  });

  test("occupancy maps each hour of the day to its holders", () async {
    final forTarget = await source.fetchTarget("w1", "r1");
    final created = await source.createBooking(draft(forTarget: forTarget));
    final occupancy = await source
        .watchOccupancy("w1", "r1", DateTime(2027, 1, 1))
        .first;
    expect(occupancy, {
      10: [created.code],
      11: [created.code],
    });
  });

  test("promo codes are found by their exact code", () async {
    await firestore.collection("promo_codes").add({
      "code": "SAVE10",
      "discountType": "fixed",
      "discountValue": 15,
      "maxUses": 0,
      "usedCount": 0,
    });
    final promo = await source.findPromoCode("SAVE10");
    expect(promo!.isPercentage, isFalse);
    expect(promo.value, 15);
    expect(promo.isActive, isTrue);
    expect(await source.findPromoCode("NOPE"), isNull);
  });

  test("a code bought by another user is marked as theirs", () async {
    await firestore.collection("promo_codes").doc("WSP-ABCDE").set({
      "code": "WSP-ABCDE",
      "discountValue": 10,
      "ownerUserId": "someone-else",
    });
    final promo = await source.findPromoCode("WSP-ABCDE");
    expect(promo!.isForAnotherUser, isTrue);
    expect(promo.discount.promoId, "WSP-ABCDE");
  });

  group("BookingModel", () {
    test("reads older status names the admin app may hold", () {
      expect(BookingModel.parseStatus("waiting"), BookingStatus.pending);
      expect(BookingModel.parseStatus("declined"), BookingStatus.cancelled);
      expect(BookingModel.parseStatus("canceled"), BookingStatus.cancelled);
      expect(BookingModel.parseStatus("completed"), BookingStatus.completed);
      expect(BookingModel.parsePayment("paid"), PaymentStatus.paid);
      expect(BookingModel.parsePayment(""), PaymentStatus.unpaid);
    });

    test("fills missing prices and durations safely", () {
      final parsed = BookingModel.fromMap("WSP-11111", {
        "startTime": Timestamp.fromDate(DateTime(2027, 1, 1, 10)),
        "endTime": Timestamp.fromDate(DateTime(2027, 1, 1, 13)),
        "finalPrice": 90,
      });
      expect(parsed.code, "WSP-11111");
      expect(parsed.durationHours, 3);
      expect(parsed.totalPrice, 90);
      expect(parsed.roomType, RoomTypes.shared);
      expect(parsed.seatLimit, 1);
    });

    test("promo type defaults to a percentage", () {
      final promo = PromoCodeModel.fromMap({"code": "X", "discountValue": 5});
      expect(promo.isPercentage, isTrue);
    });
  });

  group("BookingRepositoryImpl", () {
    late _MockNetworkInfo network;
    late _MockDataSource dataSource;
    late BookingRepositoryImpl repository;

    setUp(() {
      network = _MockNetworkInfo();
      dataSource = _MockDataSource();
      repository = BookingRepositoryImpl(dataSource, network);
      registerFallbackValue(draft());
    });

    test("writes are refused offline without touching Firestore", () async {
      when(() => network.isConnected).thenAnswer((_) async => false);
      final result = await repository.createBooking(draft());
      expect((result as AppFailure).failure, isA<NetworkFailure>());
      verifyNever(() => dataSource.createBooking(any()));
    });

    test("failures become Arabic results", () async {
      when(() => network.isConnected).thenAnswer((_) async => true);
      when(() => dataSource.createBooking(any()))
          .thenThrow(FirebaseException(plugin: "x", code: "permission-denied"));
      final result = await repository.createBooking(draft());
      expect((result as AppFailure).failure, isA<PermissionFailure>());
    });
  });
}
