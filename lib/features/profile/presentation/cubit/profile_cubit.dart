import "dart:async";
import "dart:typed_data";

import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/profile/domain/entities/user_profile.dart";
import "package:wspace/features/profile/domain/use_cases/send_password_reset_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/set_notifications_enabled_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/update_profile_photo_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/watch_profile_use_case.dart";
import "package:wspace/features/profile/presentation/cubit/profile_state.dart";

/// The Live Profile Behind The حسابي Tab And Its Personal Info Screen.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(
    this._watchProfile,
    this._updatePhoto,
    this._setNotifications,
    this._sendPasswordReset,
  ) : super(const ProfileLoading());

  final WatchProfileUseCase _watchProfile;
  final UpdateProfilePhotoUseCase _updatePhoto;
  final SetNotificationsEnabledUseCase _setNotifications;
  final SendPasswordResetUseCase _sendPasswordReset;

  StreamSubscription<AppResult<UserProfile>>? _subscription;
  int _noticeId = 0;

  void start() {
    unawaited(_subscription?.cancel());
    if (state is! ProfileLoaded) {
      emit(const ProfileLoading());
    }
    _subscription = _watchProfile(const NoParams()).listen((result) {
      final current = state;
      switch (result) {
        case AppSuccess(:final data):
          emit(
            current is ProfileLoaded
                ? current.copyWith(profile: data)
                : ProfileLoaded(data),
          );
        // A Failed Update Keeps The Profile Already Shown
        case AppFailure(:final failure) when current is! ProfileLoaded:
          emit(
            ProfileFailure(
              failure.message,
              isOffline: failure is NetworkFailure,
            ),
          );
        case AppFailure():
          break;
      }
    });
  }

  Future<void> updatePhoto(Uint8List bytes) async {
    final current = state;
    if (current is! ProfileLoaded || current.isUploadingPhoto) {
      return;
    }
    emit(current.copyWith(isUploadingPhoto: true));
    final result = await _updatePhoto(bytes);
    if (isClosed) {
      return;
    }
    final latest = state as ProfileLoaded;
    emit(
      latest.copyWith(
        isUploadingPhoto: false,
        notice: switch (result) {
          AppSuccess() => _notice("تم تحديث صورتك"),
          AppFailure(:final failure) => _notice(failure.message, isError: true),
        },
      ),
    );
  }

  /// The Switch Moves At Once; It Moves Back If Saving Fails.
  Future<void> setNotificationsEnabled(bool isEnabled) async {
    final current = state;
    if (current is! ProfileLoaded) {
      return;
    }
    final previous = current.profile.notificationsEnabled;
    emit(
      current.copyWith(
        profile: current.profile.copyWith(notificationsEnabled: isEnabled),
      ),
    );
    final result = await _setNotifications(isEnabled);
    if (isClosed || result is! AppFailure) {
      return;
    }
    final latest = state as ProfileLoaded;
    emit(
      latest.copyWith(
        profile: latest.profile.copyWith(notificationsEnabled: previous),
        notice: _notice(result.failure.message, isError: true),
      ),
    );
  }

  Future<void> sendPasswordReset() async {
    final current = state;
    if (current is! ProfileLoaded || current.isSendingReset) {
      return;
    }
    emit(current.copyWith(isSendingReset: true));
    final result = await _sendPasswordReset(const NoParams());
    if (isClosed) {
      return;
    }
    final latest = state as ProfileLoaded;
    emit(switch (result) {
      AppSuccess(:final data) => ProfileLoaded(
        latest.profile,
        isUploadingPhoto: latest.isUploadingPhoto,
        notice: latest.notice,
        resetSentTo: data,
      ),
      AppFailure(:final failure) => latest.copyWith(
        isSendingReset: false,
        notice: _notice(failure.message, isError: true),
      ),
    });
  }

  ProfileNotice _notice(String message, {bool isError = false}) =>
      ProfileNotice(++_noticeId, message, isError: isError);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
