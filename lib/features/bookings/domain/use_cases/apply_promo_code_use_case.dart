import "package:equatable/equatable.dart";
import "package:wspace/core/firebase/app_result.dart";
import "package:wspace/core/firebase/failure.dart";
import "package:wspace/core/helpers/abstracts/use_case.dart";
import "package:wspace/core/helpers/extensions/double_extension.dart";
import "package:wspace/features/bookings/domain/entities/promo_code.dart";
import "package:wspace/features/bookings/domain/entities/promo_discount.dart";
import "package:wspace/features/bookings/domain/repositories/booking_repository.dart";

class ApplyPromoCodeParams extends Equatable {
  const ApplyPromoCodeParams({required this.code, required this.totalPrice});

  final String code;
  final double totalPrice;

  @override
  List<Object?> get props => [code, totalPrice];
}

/// Checks A Promo Code Before It Is Shown As Applied. The Admin Confirms
/// The Discount With The Booking, Since The Client Cannot Be Trusted With It.
class ApplyPromoCodeUseCase
    implements UseCase<PromoDiscount, ApplyPromoCodeParams> {
  ApplyPromoCodeUseCase(this._repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final BookingRepository _repository;
  final DateTime Function() _clock;

  /// Codes Are Stored Upper-Case Without Spaces.
  static String normalize(String code) =>
      code.trim().toUpperCase().replaceAll(RegExp(r"\s+"), "");

  @override
  Future<AppResult<PromoDiscount>> call(ApplyPromoCodeParams params) async {
    final code = normalize(params.code);
    if (code.isEmpty) {
      return const AppFailure(ValidationFailure("اكتب كود الخصم الأول"));
    }

    final result = await _repository.findPromoCode(code);
    return switch (result) {
      AppFailure(:final failure) => AppFailure(failure),
      AppSuccess(:final data) => _check(data, params.totalPrice),
    };
  }

  AppResult<PromoDiscount> _check(PromoCode? promo, double totalPrice) {
    final until = promo?.validUntil;
    final minOrder = promo?.minOrderAmount;
    final message = switch (promo) {
      null => "كود الخصم غير صحيح",
      PromoCode(isForAnotherUser: true) => "الكود ده خاص بحساب تاني",
      PromoCode(isActive: false) => "كود الخصم ده متوقف حالياً",
      _ when until != null && !until.isAfter(_clock()) =>
        "كود الخصم ده انتهت صلاحيته",
      PromoCode(:final maxUses, :final usedCount)
          when maxUses > 0 && usedCount >= maxUses =>
        "كود الخصم ده وصل للحد الأقصى من الاستخدام",
      _ when minOrder != null && totalPrice < minOrder =>
        "الكود ده بيتطبق على الحجوزات من ${minOrder.toPriceText} أو أكتر",
      _ => null,
    };
    return message == null
        ? AppSuccess(promo!.discount)
        : AppFailure(ValidationFailure(message));
  }
}
