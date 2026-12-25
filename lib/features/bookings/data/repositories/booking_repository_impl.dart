import "dart:async";

import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/firebase/firebase_error_handler.dart";
import "package:wspace/core/helpers/abstracts/network_info.dart";
import "package:wspace/features/bookings/data/data_sources/booking_remote_data_source.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_draft.dart";
import "package:wspace/features/bookings/domain/entities/booking_schedule.dart";
import "package:wspace/features/bookings/domain/entities/booking_target.dart";
import "package:wspace/features/bookings/domain/entities/promo_code.dart";
import "package:wspace/features/bookings/domain/repositories/booking_repository.dart";

class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl(this._remoteDataSource, this._networkInfo);

  final BookingRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  static const NetworkFailure _offline = NetworkFailure(
    "مفيش اتصال بالإنترنت، اتأكد من الشبكة وجرّب تاني",
    code: "offline",
  );

  @override
  Future<AppResult<BookingTarget>> getTarget({
    required String workspaceId,
    required String roomId,
  }) => _guard(() => _remoteDataSource.fetchTarget(workspaceId, roomId));

  @override
  Stream<AppResult<Map<int, List<String>>>> watchOccupancy({
    required String workspaceId,
    required String roomId,
    required DateTime date,
  }) => _wrap(_remoteDataSource.watchOccupancy(workspaceId, roomId, date));

  @override
  Future<AppResult<bool>> isProfileComplete() =>
      _guard(_remoteDataSource.isProfileComplete);

  @override
  Future<AppResult<PromoCode?>> findPromoCode(String code) =>
      _guard(() => _remoteDataSource.findPromoCode(code), needsNetwork: true);

  @override
  Future<AppResult<Booking>> createBooking(BookingDraft draft) =>
      _guard(() => _remoteDataSource.createBooking(draft), needsNetwork: true);

  @override
  Future<AppResult<Booking>> getBooking(String code) =>
      _guard(() => _remoteDataSource.fetchBooking(code));

  @override
  Future<AppResult<void>> rescheduleBooking({
    required Booking booking,
    required BookingSchedule schedule,
  }) => _guard(
    () => _remoteDataSource.rescheduleBooking(booking, schedule),
    needsNetwork: true,
  );

  @override
  Future<AppResult<void>> cancelBooking(Booking booking) => _guard(
    () => _remoteDataSource.cancelBooking(booking),
    needsNetwork: true,
  );

  @override
  Stream<AppResult<List<Booking>>> watchMyBookings() =>
      _wrap(_remoteDataSource.watchMyBookings());

  @override
  Stream<AppResult<Booking>> watchBooking(String code) =>
      _wrap(_remoteDataSource.watchBooking(code));

  /// Writes Run In Transactions, Which Need The Server, So They Fail Fast
  /// When Offline Instead Of Waiting.
  Future<AppResult<T>> _guard<T>(
    Future<T> Function() action, {
    bool needsNetwork = false,
  }) async {
    try {
      if (needsNetwork && !await _networkInfo.isConnected) {
        return const AppFailure(_offline);
      }
      return AppSuccess(await action());
    } on Object catch (error) {
      return AppFailure(FirebaseErrorHandler.handle(error));
    }
  }

  Stream<AppResult<T>> _wrap<T>(Stream<T> stream) => stream
      .map<AppResult<T>>(AppSuccess.new)
      .transform(
        StreamTransformer<AppResult<T>, AppResult<T>>.fromHandlers(
          handleError: (error, stackTrace, sink) =>
              sink.add(AppFailure(FirebaseErrorHandler.handle(error))),
        ),
      );
}
