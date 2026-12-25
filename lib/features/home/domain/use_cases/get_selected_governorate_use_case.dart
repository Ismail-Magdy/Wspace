import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/home/domain/repositories/home_preferences_repository.dart";

class GetSelectedGovernorateUseCase implements UseCase<String, NoParams> {
  GetSelectedGovernorateUseCase(this._repository);

  final HomePreferencesRepository _repository;

  @override
  Future<AppResult<String>> call(NoParams params) {
    return _repository.getSelectedGovernorate();
  }
}
