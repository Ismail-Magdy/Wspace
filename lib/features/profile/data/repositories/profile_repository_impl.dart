import "dart:async";
import "dart:typed_data";

import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/firebase/firebase_error_handler.dart";
import "package:wspace/core/helpers/abstracts/network_info.dart";
import "package:wspace/features/profile/data/data_sources/profile_local_data_source.dart";
import "package:wspace/features/profile/data/data_sources/profile_remote_data_source.dart";
import "package:wspace/features/profile/domain/entities/app_settings.dart";
import "package:wspace/features/profile/domain/entities/profile_update.dart";
import "package:wspace/features/profile/domain/entities/redemption_tier.dart";
import "package:wspace/features/profile/domain/entities/user_profile.dart";
import "package:wspace/features/profile/domain/entities/voucher.dart";
import "package:wspace/features/profile/domain/repositories/profile_repository.dart";

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._networkInfo,
  );

  final ProfileRemoteDataSource _remoteDataSource;
  final ProfileLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  static const NetworkFailure _offline = NetworkFailure(
    "مفيش اتصال بالإنترنت، اتأكد من الشبكة وجرّب تاني",
    code: "offline",
  );

  @override
  Stream<AppResult<UserProfile>> watchProfile() {
    try {
      final uid = _remoteDataSource.currentUid;
      return _wrap(
        _remoteDataSource.watchProfile(
          defaultNotifications: _localDataSource.notificationsEnabled(uid),
        ),
      );
    } on Object catch (error) {
      return Stream.value(AppFailure(FirebaseErrorHandler.handle(error)));
    }
  }

  @override
  Future<AppResult<void>> updateProfile(ProfileUpdate update) =>
      _guard(() => _remoteDataSource.updateProfile(update), needsNetwork: true);

  @override
  Future<AppResult<String>> updatePhoto(Uint8List bytes) =>
      _guard(() => _remoteDataSource.uploadPhoto(bytes), needsNetwork: true);

  /// Offline, Firestore Queues The Change And The Switch Keeps Its New
  /// Position From The Device Copy.
  @override
  Future<AppResult<void>> setNotificationsEnabled(bool isEnabled) =>
      _guard(() async {
        await _localDataSource.saveNotificationsEnabled(
          _remoteDataSource.currentUid,
          isEnabled,
        );
        await _remoteDataSource.setNotificationsEnabled(isEnabled);
      });

  @override
  Future<AppResult<String>> sendPasswordReset() =>
      _guard(_remoteDataSource.sendPasswordReset, needsNetwork: true);

  @override
  Future<AppResult<AppSettings>> getAppSettings() =>
      _guard(_remoteDataSource.fetchAppSettings);

  @override
  Stream<AppResult<List<Voucher>>> watchVouchers() {
    try {
      return _wrap(_remoteDataSource.watchVouchers());
    } on Object catch (error) {
      return Stream.value(AppFailure(FirebaseErrorHandler.handle(error)));
    }
  }

  @override
  Future<AppResult<Voucher>> redeemPoints(RedemptionTier tier) =>
      _guard(() => _remoteDataSource.redeemPoints(tier), needsNetwork: true);

  @override
  Future<AppResult<void>> signOut() => _guard(_remoteDataSource.signOut);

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
