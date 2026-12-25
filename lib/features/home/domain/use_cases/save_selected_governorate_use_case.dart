import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/home/domain/repositories/home_preferences_repository.dart";

class SaveSelectedGovernorateUseCase implements UseCase<void, String> {
  SaveSelectedGovernorateUseCase(this._repository);

  final HomePreferencesRepository _repository;

  @override
  Future<AppResult<void>> call(String params) {
    return _repository.saveSelectedGovernorate(params);
  }
}
