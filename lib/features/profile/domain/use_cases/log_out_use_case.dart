import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/profile/domain/repositories/profile_repository.dart";

/// Signs Out Of Firebase And Google. Account Data Kept In Memory Or On The
/// Device Is Cleared By Whoever Owns It When The Session Ends.
class LogOutUseCase implements UseCase<void, NoParams> {
  LogOutUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<AppResult<void>> call(NoParams params) => _repository.signOut();
}
