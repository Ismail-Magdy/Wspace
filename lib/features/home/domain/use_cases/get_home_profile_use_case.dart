import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/home/domain/entities/home_profile.dart";
import "package:wspace/features/home/domain/repositories/home_repository.dart";

class GetHomeProfileUseCase implements UseCase<HomeProfile, NoParams> {
  GetHomeProfileUseCase(this._repository);

  final HomeRepository _repository;

  @override
  Future<AppResult<HomeProfile>> call(NoParams params) {
    return _repository.getProfile();
  }
}
