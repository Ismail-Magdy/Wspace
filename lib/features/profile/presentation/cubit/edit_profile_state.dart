import "package:equatable/equatable.dart";
import "package:wspace/features/profile/domain/entities/user_profile.dart";

sealed class EditProfileState extends Equatable {
  const EditProfileState();
}

final class EditProfileLoading extends EditProfileState {
  const EditProfileLoading();

  @override
  List<Object?> get props => [];
}

final class EditProfileFailure extends EditProfileState {
  const EditProfileFailure(this.message, {this.isOffline = false});

  final String message;
  final bool isOffline;

  @override
  List<Object?> get props => [message, isOffline];
}

final class EditProfileReady extends EditProfileState {
  const EditProfileReady(
    this.profile, {
    this.isSaving = false,
    this.error,
    this.errorId = 0,
  });

  /// The Values The Form Starts With.
  final UserProfile profile;
  final bool isSaving;

  /// Shown Once In A Snack Bar.
  final String? error;
  final int errorId;

  @override
  List<Object?> get props => [profile, isSaving, error, errorId];
}

final class EditProfileSaved extends EditProfileState {
  const EditProfileSaved();

  @override
  List<Object?> get props => [];
}
