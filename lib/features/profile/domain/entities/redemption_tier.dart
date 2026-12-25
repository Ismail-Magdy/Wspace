import "package:equatable/equatable.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";

/// A Discount The User Can Buy With Points, Such As 10% For 100 Points.
class RedemptionTier extends Equatable {
  const RedemptionTier(this.points);

  final int points;

  int get discountPercent => points ~/ AppConstants.pointsPerDiscountPercent;

  bool isAffordableWith(int balance) => balance >= points;

  static List<RedemptionTier> get all => [
    for (final points in AppConstants.redemptionTiers) RedemptionTier(points),
  ];

  /// The Cheapest Tier, Which Decides Whether Redeeming Is Possible At All.
  static RedemptionTier get lowest => all.first;

  /// The Next Tier Above [balance], Or The Top One Once All Are Reached.
  static RedemptionTier nextFor(int balance) =>
      all.firstWhere((tier) => tier.points > balance, orElse: () => all.last);

  @override
  List<Object?> get props => [points];
}
