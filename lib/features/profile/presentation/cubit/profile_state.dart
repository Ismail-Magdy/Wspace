import "package:equatable/equatable.dart";
import "package:wspace/features/profile/domain/entities/user_profile.dart";

sealed class ProfileState extends Equatable {
  const ProfileState();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();

  @override
  List<Object?> get props => [];
}

final class ProfileFailure extends ProfileState {
  const ProfileFailure(this.message, {this.isOffline = false});

  final String message;
  final bool isOffline;

  @override
  List<Object?> get props => [message, isOffline];
}

/// A Short Message Shown Once, Such As "Photo Updated".
class ProfileNotice extends Equatable {
  const ProfileNotice(this.id, this.message, {this.isError = false});

  /// Grows With Every Notice, So The Same Text Twice Is Still Shown Twice.
  final int id;
  final String message;
  final bool isError;

  @override
  List<Object?> get props => [id, message, isError];
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded(
    this.profile, {
    this.isUploadingPhoto = false,
    this.isSendingReset = false,
    this.notice,
    this.resetSentTo,
  });

  final UserProfile profile;
  final bool isUploadingPhoto;
  final bool isSendingReset;
  final ProfileNotice? notice;

  /// Set Once A Reset Link Is Sent, To Confirm Where It Went.
  final String? resetSentTo;

  ProfileLoaded copyWith({
    UserProfile? profile,
    bool? isUploadingPhoto,
    bool? isSendingReset,
    ProfileNotice? notice,
  }) {
    return ProfileLoaded(
      profile ?? this.profile,
      isUploadingPhoto: isUploadingPhoto ?? this.isUploadingPhoto,
      isSendingReset: isSendingReset ?? this.isSendingReset,
      notice: notice ?? this.notice,
    );
  }

  @override
  List<Object?> get props => [
    profile,
    isUploadingPhoto,
    isSendingReset,
    notice,
    resetSentTo,
  ];
}
