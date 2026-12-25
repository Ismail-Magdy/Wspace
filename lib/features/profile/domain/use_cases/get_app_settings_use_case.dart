import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/profile/domain/entities/app_settings.dart";
import "package:wspace/features/profile/domain/repositories/profile_repository.dart";

class GetAppSettingsUseCase implements UseCase<AppSettings, NoParams> {
  GetAppSettingsUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<AppResult<AppSettings>> call(NoParams params) =>
      _repository.getAppSettings();
}
