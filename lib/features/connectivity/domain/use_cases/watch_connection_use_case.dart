import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/connectivity/domain/repositories/connectivity_repository.dart";

class WatchConnectionUseCase implements StreamUseCase<bool, NoParams> {
  WatchConnectionUseCase(this._repository);

  final ConnectivityRepository _repository;

  @override
  Stream<AppResult<bool>> call(NoParams params) {
    return _repository.watchConnection();
  }
}
