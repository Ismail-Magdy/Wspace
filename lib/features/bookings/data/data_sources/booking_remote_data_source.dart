import "dart:math";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/firebase/firebase_constants.dart";
import "package:wspace/core/firebase/firestore_parsing.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/constants/profile_requirements.dart";
import "package:wspace/core/helpers/extensions/date_time_extension.dart";
import "package:wspace/features/bookings/data/models/booking_model.dart";
import "package:wspace/features/bookings/data/models/booking_target_model.dart";
import "package:wspace/features/bookings/data/models/promo_code_model.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_draft.dart";
import "package:wspace/features/bookings/domain/entities/booking_schedule.dart";
import "package:wspace/features/bookings/domain/entities/booking_status.dart";
import "package:wspace/features/bookings/domain/entities/booking_target.dart";
import "package:wspace/features/bookings/domain/entities/promo_code.dart";
import "package:wspace/features/bookings/domain/use_cases/check_booking_profile_use_case.dart";

abstract class BookingRemoteDataSource {
  Future<BookingTarget> fetchTarget(String workspaceId, String roomId);

  Stream<Map<int, List<String>>> watchOccupancy(
    String workspaceId,
    String roomId,
    DateTime date,
  );

  Future<bool> isProfileComplete();

  Future<PromoCode?> findPromoCode(String normalizedCode);

  Future<Booking> createBooking(BookingDraft draft);

  Future<Booking> fetchBooking(String code);

  Future<void> rescheduleBooking(Booking booking, BookingSchedule schedule);

  Future<void> cancelBooking(Booking booking);

  Stream<List<Booking>> watchMyBookings();

  Stream<Booking> watchBooking(String code);
}

/// Every Booked Room Hour Has A Slot Document Holding The Codes Of The
/// Bookings That Use It. Bookings And Their Slots Change Together In One
/// Transaction, And The Security Rules Cap Each Slot At The Room's Seats, So
/// Two Users Can Never Take The Same Hour Even If They Tap At Once.
class BookingRemoteDataSourceImpl implements BookingRemoteDataSource {
  BookingRemoteDataSourceImpl(
    this._firestore,
    this._auth, {
    Random? random,
    DateTime Function()? clock,
  }) : _random = random ?? Random.secure(),
       _clock = clock ?? DateTime.now;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final Random _random;
  final DateTime Function() _clock;

  static const ValidationFailure _promoInvalid = ValidationFailure(
    "كود الخصم مبقاش صالح، شيله وكمّل الحجز",
    code: "promo-invalid",
  );

  static const ConflictFailure _slotTaken = ConflictFailure(
    "الميعاد ده لسه متحجز، اختار ميعاد تاني",
    code: "slot-taken",
  );

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection(FirebaseConstants.bookingsCollection);

  DocumentReference<Map<String, dynamic>> _workspace(String id) =>
      _firestore.collection(FirebaseConstants.workspacesCollection).doc(id);

  DocumentReference<Map<String, dynamic>> _room(
    String workspaceId,
    String id,
  ) =>
      _workspace(workspaceId)
          .collection(FirebaseConstants.roomsCollection)
          .doc(id);

  CollectionReference<Map<String, dynamic>> _slots(
    String workspaceId,
    String roomId,
  ) => _room(workspaceId, roomId).collection(FirebaseConstants.slotsCollection);

  User get _user {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure(
        "انتهت جلستك، يرجى تسجيل الدخول مرة أخرى",
        code: "no-current-user",
      );
    }
    return user;
  }

  @override
  Future<BookingTarget> fetchTarget(String workspaceId, String roomId) async {
    final (workspace, room) = await (
      _workspace(workspaceId).get(),
      _room(workspaceId, roomId).get(),
    ).wait;
    return BookingTargetModel.fromMaps(
      workspaceId: workspaceId,
      workspace: workspace.data(),
      roomId: roomId,
      room: room.data(),
      now: _clock(),
    );
  }

  @override
  Stream<Map<int, List<String>>> watchOccupancy(
    String workspaceId,
    String roomId,
    DateTime date,
  ) {
    return _slots(workspaceId, roomId)
        .where(FirebaseConstants.fieldDateKey, isEqualTo: date.dateKey)
        .limit(AppConstants.hoursPerDay)
        .snapshots()
        .map(
          (snapshot) => {
            for (final doc in snapshot.docs)
              FirestoreParsing.integer(doc.data()[FirebaseConstants.fieldHour]):
                  _holders(doc.data()),
          },
        );
  }

  @override
  Future<PromoCode?> findPromoCode(String normalizedCode) async {
    final snapshot = await _firestore
        .collection(FirebaseConstants.promoCodesCollection)
        .where(FirebaseConstants.fieldCode, isEqualTo: normalizedCode)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) {
      return null;
    }
    final doc = snapshot.docs.first;
    return PromoCodeModel.fromMap(
      doc.data(),
      id: doc.id,
      currentUid: _auth.currentUser?.uid,
    );
  }

  @override
  Future<bool> isProfileComplete() async =>
      _isComplete(await _contactOf(_user));

  static bool _isComplete(_Contact contact) => ProfileRequirements.isComplete(
    name: contact.name,
    phone: contact.phone,
    governorate: contact.governorate,
  );

  @override
  Future<Booking> createBooking(BookingDraft draft) async {
    final user = _user;
    final contact = await _contactOf(user);
    if (!_isComplete(contact)) {
      throw const ValidationFailure(
        "كمّل بياناتك الأساسية الأول عشان تقدر تحجز",
        code: CheckBookingProfileUseCase.incompleteProfileCode,
      );
    }

    // A Taken Code Belongs To Someone Else, So Reading It Is Denied
    for (var attempt = 1; ; attempt++) {
      final code = _newCode();
      try {
        await _firestore.runTransaction((transaction) async {
          await _writeNewBooking(transaction, code, draft, user.uid, contact);
        });
        return BookingModel.fromMap(
          code,
          BookingModel.toNewMap(
            code: code,
            draft: draft,
            userId: user.uid,
            userName: contact.name,
            userEmail: contact.email,
            userPhone: contact.phone,
          )..removeWhere((_, value) => value is FieldValue),
        );
      } on _CodeTaken {
        if (attempt >= AppConstants.bookingCodeAttempts) {
          rethrow;
        }
      } on FirebaseException catch (error) {
        if (error.code != "permission-denied" ||
            attempt >= AppConstants.bookingCodeAttempts) {
          rethrow;
        }
      }
    }
  }

  Future<void> _writeNewBooking(
    Transaction transaction,
    String code,
    BookingDraft draft,
    String userId,
    _Contact contact,
  ) async {
    final target = draft.target;
    final schedule = draft.schedule;
    final bookingRef = _bookings.doc(code);
    final roomRef = _room(target.workspaceId, target.roomId);
    final slotRefs = [
      for (final id in schedule.slotIds)
        _slots(target.workspaceId, target.roomId).doc(id),
    ];

    final existing = await transaction.get(bookingRef);
    if (existing.exists) {
      throw const _CodeTaken();
    }
    final room = await transaction.get(roomRef);
    final roomData = room.data();
    if (roomData == null ||
        !FirestoreParsing.boolean(roomData[FirebaseConstants.fieldIsActive]) ||
        BookingTargetModel.currentHourlyPrice(roomData, _clock()) !=
            target.hourlyPrice) {
      throw const ConflictFailure(
        "بيانات الغرفة أو سعرها اتغيرت، ارجع وابدأ الحجز من جديد",
        code: "room-changed",
      );
    }
    final slots = [for (final ref in slotRefs) await transaction.get(ref)];
    if (slots.any((slot) => _holders(slot.data()).length >= target.seatLimit)) {
      throw _slotTaken;
    }
    final promoId = draft.promo?.promoId ?? "";
    final promoRef = promoId.isEmpty
        ? null
        : _firestore
              .collection(FirebaseConstants.promoCodesCollection)
              .doc(promoId);
    final promo = promoRef == null ? null : await transaction.get(promoRef);
    final promoUpdate = promo == null ? null : _promoUse(promo, userId, code);

    transaction.set(
      bookingRef,
      BookingModel.toNewMap(
        code: code,
        draft: draft,
        userId: userId,
        userName: contact.name,
        userEmail: contact.email,
        userPhone: contact.phone,
      ),
    );
    for (var i = 0; i < slots.length; i++) {
      _joinSlot(transaction, slots[i], code, schedule, schedule.hours[i]);
    }
    if (promoRef != null && promoUpdate != null) {
      transaction.update(promoRef, promoUpdate);
    }
  }

  /// Checks The Promo Code Again Inside The Transaction And Counts This
  /// Use, Turning A Code Off Once Its Uses Run Out.
  Map<String, dynamic> _promoUse(
    DocumentSnapshot<Map<String, dynamic>> promo,
    String userId,
    String bookingCode,
  ) {
    final data = promo.data();
    if (data == null) {
      throw _promoInvalid;
    }
    final model = PromoCodeModel.fromMap(
      data,
      id: promo.id,
      currentUid: userId,
    );
    final until = model.validUntil;
    final used = model.usedCount + 1;
    final hasLimit = model.maxUses > 0;
    if (!model.isActive ||
        model.isForAnotherUser ||
        (until != null && !until.isAfter(_clock())) ||
        (hasLimit && used > model.maxUses)) {
      throw _promoInvalid;
    }
    return {
      FirebaseConstants.fieldUsedCount: used,
      FirebaseConstants.fieldIsActive: !hasLimit || used < model.maxUses,
      FirebaseConstants.fieldLastUsedBookingId: bookingCode,
    };
  }

  @override
  Future<Booking> fetchBooking(String code) async {
    final doc = await _bookings.doc(code).get();
    final data = doc.data();
    if (data == null) {
      throw const NotFoundFailure("الحجز ده مش موجود", code: "booking-missing");
    }
    return BookingModel.fromMap(doc.id, data);
  }

  @override
  Future<void> rescheduleBooking(Booking booking, BookingSchedule schedule) {
    final code = booking.code;
    final slots = _slots(booking.workspaceId, booking.roomId);

    return _firestore.runTransaction((transaction) async {
      final current = await _activeBooking(transaction, code);
      final oldIds = current.slotIds.toSet();
      final newIds = schedule.slotIds;
      final leaving = [
        for (final id in oldIds.difference(newIds.toSet()))
          await transaction.get(slots.doc(id)),
      ];
      final joining = <int, DocumentSnapshot<Map<String, dynamic>>>{};
      for (var i = 0; i < newIds.length; i++) {
        if (!oldIds.contains(newIds[i])) {
          joining[schedule.hours[i]] = await transaction.get(
            slots.doc(newIds[i]),
          );
        }
      }
      if (joining.values.any(
        (slot) => _holders(slot.data()).length >= current.seatLimit,
      )) {
        throw _slotTaken;
      }

      // Same Hourly Price; A Shorter Booking Keeps A Proportional Discount
      final total = current.hourlyPrice * schedule.durationHours;
      final discount = current.totalPrice <= 0
          ? 0.0
          : [
              current.discountAmount,
              current.discountAmount * total / current.totalPrice,
              total,
            ].reduce(min);
      transaction.update(_bookings.doc(code), {
        ...BookingModel.scheduleFields(schedule),
        FirebaseConstants.fieldTotalPrice: total,
        FirebaseConstants.fieldDiscountAmount: discount,
        FirebaseConstants.fieldFinalPrice: total - discount,
        FirebaseConstants.fieldStatus: BookingModel.statusValue(
          current.statusAfterReschedule,
        ),
        FirebaseConstants.fieldUpdatedAt: FieldValue.serverTimestamp(),
        FirebaseConstants.fieldRescheduledAt: FieldValue.serverTimestamp(),
      });
      for (final slot in leaving) {
        _leaveSlot(transaction, slot, code);
      }
      joining.forEach(
        (hour, slot) => _joinSlot(transaction, slot, code, schedule, hour),
      );
    });
  }

  @override
  Future<void> cancelBooking(Booking booking) {
    final code = booking.code;
    final slots = _slots(booking.workspaceId, booking.roomId);

    return _firestore.runTransaction((transaction) async {
      final current = await _activeBooking(transaction, code);
      final held = [
        for (final id in current.slotIds) await transaction.get(slots.doc(id)),
      ];
      transaction.update(_bookings.doc(code), {
        FirebaseConstants.fieldStatus: FirebaseConstants.statusCancelled,
        FirebaseConstants.fieldCancelledAt: FieldValue.serverTimestamp(),
        FirebaseConstants.fieldCancelledBy: FirebaseConstants.cancelledByUser,
        FirebaseConstants.fieldUpdatedAt: FieldValue.serverTimestamp(),
      });
      for (final slot in held) {
        if (_holders(slot.data()).contains(code)) {
          _leaveSlot(transaction, slot, code);
        }
      }
    });
  }

  @override
  Stream<List<Booking>> watchMyBookings() {
    return _bookings
        .where(FirebaseConstants.fieldUserId, isEqualTo: _user.uid)
        .orderBy(FirebaseConstants.fieldStartTime, descending: true)
        .limit(AppConstants.myBookingsLimit)
        .snapshots()
        .map(
          (snapshot) => [
            for (final doc in snapshot.docs)
              BookingModel.fromMap(doc.id, doc.data()),
          ],
        );
  }

  @override
  Stream<Booking> watchBooking(String code) {
    return _bookings.doc(code).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) {
        throw const NotFoundFailure(
          "الحجز ده مش موجود",
          code: "booking-missing",
        );
      }
      return BookingModel.fromMap(doc.id, data);
    });
  }

  /// Reads The Booking Inside The Transaction And Checks It Can Still Change.
  Future<Booking> _activeBooking(Transaction transaction, String code) async {
    final doc = await transaction.get(_bookings.doc(code));
    final data = doc.data();
    if (data == null) {
      throw const NotFoundFailure("الحجز ده مش موجود", code: "booking-missing");
    }
    final booking = BookingModel.fromMap(doc.id, data);
    if (!booking.canChangeAt(_clock())) {
      throw ConflictFailure(
        booking.status == BookingStatus.cancelled
            ? "الحجز ده اتلغى بالفعل"
            : "مينفعش تعدّل الحجز بعد ما يبدأ",
        code: "booking-locked",
      );
    }
    return booking;
  }

  void _joinSlot(
    Transaction transaction,
    DocumentSnapshot<Map<String, dynamic>> slot,
    String code,
    BookingSchedule schedule,
    int hour,
  ) {
    final holders = [..._holders(slot.data()), code];
    if (slot.exists) {
      transaction.update(slot.reference, {
        FirebaseConstants.fieldBookingIds: holders,
        FirebaseConstants.fieldLastBookingId: code,
      });
    } else {
      transaction.set(slot.reference, {
        FirebaseConstants.fieldDateKey: schedule.dateKey,
        FirebaseConstants.fieldHour: hour,
        FirebaseConstants.fieldEpochHour: int.parse(slot.id),
        FirebaseConstants.fieldBookingIds: holders,
        FirebaseConstants.fieldLastBookingId: code,
      });
    }
  }

  void _leaveSlot(
    Transaction transaction,
    DocumentSnapshot<Map<String, dynamic>> slot,
    String code,
  ) {
    if (!slot.exists) {
      return;
    }
    transaction.update(slot.reference, {
      FirebaseConstants.fieldBookingIds: _holders(slot.data())
          .where((holder) => holder != code)
          .toList(),
      FirebaseConstants.fieldLastBookingId: code,
    });
  }

  static List<String> _holders(Map<String, dynamic>? slot) =>
      FirestoreParsing.stringList(slot?[FirebaseConstants.fieldBookingIds]);

  String _newCode() {
    const digits = AppConstants.bookingCodeDigits;
    final lowest = pow(10, digits - 1).toInt();
    final number = lowest + _random.nextInt(lowest * 9);
    return "${AppConstants.bookingCodePrefix}$number";
  }

  Future<_Contact> _contactOf(User user) async {
    final doc = await _firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(user.uid)
        .get();
    final data = doc.data() ?? const <String, dynamic>{};
    final name = FirestoreParsing.string(data[FirebaseConstants.fieldName]);
    return (
      name: name.isNotEmpty ? name : (user.displayName ?? ""),
      email: user.email ?? "",
      phone: FirestoreParsing.string(data[FirebaseConstants.fieldPhone]),
      governorate: FirestoreParsing.string(
        data[FirebaseConstants.fieldGovernorate],
      ),
    );
  }
}

typedef _Contact = ({
  String name,
  String email,
  String phone,
  String governorate,
});

class _CodeTaken implements Exception {
  const _CodeTaken();
}
