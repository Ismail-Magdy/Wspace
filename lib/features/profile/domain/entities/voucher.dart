import "package:equatable/equatable.dart";

/// A Discount Code The User Bought With Points.
class Voucher extends Equatable {
  const Voucher({
    required this.code,
    required this.discountPercent,
    required this.validUntil,
    required this.isActive,
    required this.usedCount,
    required this.maxUses,
  });

  final String code;
  final int discountPercent;
  final DateTime? validUntil;
  final bool isActive;
  final int usedCount;

  /// Zero Means No Limit.
  final int maxUses;

  bool isUsableAt(DateTime now) {
    final until = validUntil;
    return isActive &&
        (maxUses == 0 || usedCount < maxUses) &&
        (until == null || until.isAfter(now));
  }

  @override
  List<Object?> get props => [
    code,
    discountPercent,
    validUntil,
    isActive,
    usedCount,
    maxUses,
  ];
}
