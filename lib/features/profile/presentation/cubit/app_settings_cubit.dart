import "package:flutter_bloc/flutter_bloc.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/profile/domain/use_cases/get_app_settings_use_case.dart";
import "package:wspace/features/profile/presentation/cubit/app_settings_state.dart";

/// Support Contacts And Points Values Set In The Admin App.
class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit(this._getAppSettings) : super(const AppSettingsLoading());

  final GetAppSettingsUseCase _getAppSettings;

  Future<void> load() async {
    if (state is! AppSettingsLoaded) {
      emit(const AppSettingsLoading());
    }
    final result = await _getAppSettings(const NoParams());
    if (isClosed) {
      return;
    }
    emit(switch (result) {
      AppSuccess(:final data) => AppSettingsLoaded(data),
      AppFailure(:final failure) => AppSettingsFailure(failure.message),
    });
  }
}
