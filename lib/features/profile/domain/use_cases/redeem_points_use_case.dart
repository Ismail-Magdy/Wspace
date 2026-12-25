import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/features/profile/domain/entities/redemption_tier.dart";
import "package:wspace/features/profile/domain/entities/voucher.dart";
import "package:wspace/features/profile/domain/repositories/profile_repository.dart";

class RedeemPointsParams {
  const RedeemPointsParams({required this.tier, required this.balance});

  final RedemptionTier tier;

  /// The Balance On Screen. The Transaction Checks The Stored One Again.
  final int balance;
}

class RedeemPointsUseCase implements UseCase<Voucher, RedeemPointsParams> {
  RedeemPointsUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<AppResult<Voucher>> call(RedeemPointsParams params) async {
    if (!RedemptionTier.all.contains(params.tier)) {
      return const AppFailure(ValidationFailure("اختار قيمة خصم متاحة"));
    }
    if (!params.tier.isAffordableWith(params.balance)) {
      return const AppFailure(
        ValidationFailure("رصيد نقاطك مش كفاية للخصم ده"),
      );
    }
    return _repository.redeemPoints(params.tier);
  }
}
