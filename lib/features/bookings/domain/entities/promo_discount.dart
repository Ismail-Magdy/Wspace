import "package:equatable/equatable.dart";

class PromoDiscount extends Equatable {
  const PromoDiscount({
    required this.code,
    required this.isPercentage,
    required this.value,
    this.promoId = "",
  });

  final String code;

  /// The promo_codes Document, So The Booking Can Count A Use Of It.
  final String promoId;
  final bool isPercentage;
  final double value;

  static const double _percent = 100;

  /// Never More Than The Total.
  double amountFor(double total) {
    final raw = isPercentage ? total * value / _percent : value;
    return raw.clamp(0, total).toDouble();
  }

  @override
  List<Object?> get props => [code, isPercentage, value, promoId];
}
