import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/profile/domain/entities/voucher.dart";
import "package:wspace/features/profile/domain/repositories/profile_repository.dart";

class WatchVouchersUseCase implements StreamUseCase<List<Voucher>, NoParams> {
  WatchVouchersUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Stream<AppResult<List<Voucher>>> call(NoParams params) =>
      _repository.watchVouchers();
}
