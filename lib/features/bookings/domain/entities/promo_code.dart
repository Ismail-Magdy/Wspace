import "package:equatable/equatable.dart";
import "package:wspace/features/bookings/domain/entities/promo_discount.dart";

/// A Promo Code As The Admin App Stores It.
class PromoCode extends Equatable {
  const PromoCode({
    required this.code,
    required this.isPercentage,
    required this.value,
    required this.isActive,
    required this.validUntil,
    required this.maxUses,
    required this.usedCount,
    this.minOrderAmount,
  });

  final String code;
  final bool isPercentage;
  final double value;
  final bool isActive;
  final DateTime? validUntil;

  /// Zero Means No Limit.
  final int maxUses;
  final int usedCount;
  final double? minOrderAmount;

  PromoDiscount get discount =>
      PromoDiscount(code: code, isPercentage: isPercentage, value: value);

  @override
  List<Object?> get props => [
    code,
    isPercentage,
    value,
    isActive,
    validUntil,
    maxUses,
    usedCount,
    minOrderAmount,
  ];
}
