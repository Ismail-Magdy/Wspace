import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/profile/domain/entities/profile_update.dart";
import "package:wspace/features/profile/domain/use_cases/update_profile_use_case.dart";
import "package:wspace/features/profile/domain/use_cases/watch_profile_use_case.dart";
import "package:wspace/features/profile/presentation/cubit/edit_profile_state.dart";

/// تعديل البيانات الأساسية. Also Opened From A Booking When Required Data
/// Is Missing; Saving Lets That Booking Continue.
class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit(this._watchProfile, this._updateProfile)
    : super(const EditProfileLoading());

  final WatchProfileUseCase _watchProfile;
  final UpdateProfileUseCase _updateProfile;

  /// Reads The Profile Once, So Typing Is Never Overwritten By An Update.
  Future<void> load() async {
    emit(const EditProfileLoading());
    final result = await _watchProfile(const NoParams()).first;
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      AppSuccess(:final data) => EditProfileReady(data),
      AppFailure(:final failure) => EditProfileFailure(
        failure.message,
        isOffline: failure is NetworkFailure,
      ),
    });
  }

  Future<void> save(ProfileUpdate update) async {
    final current = state;
    if (current is! EditProfileReady || current.isSaving) {
      return;
    }
    emit(
      EditProfileReady(
        current.profile,
        isSaving: true,
        errorId: current.errorId,
      ),
    );
    final result = await _updateProfile(update);
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      AppSuccess() => const EditProfileSaved(),
      AppFailure(:final failure) => EditProfileReady(
        current.profile,
        error: failure.message,
        errorId: current.errorId + 1,
      ),
    });
  }
}
