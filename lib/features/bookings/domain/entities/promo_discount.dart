import "package:equatable/equatable.dart";

class PromoDiscount extends Equatable {
  const PromoDiscount({
    required this.code,
    required this.isPercentage,
    required this.value,
  });

  final String code;
  final bool isPercentage;
  final double value;

  static const double _percent = 100;

  /// Never More Than The Total.
  double amountFor(double total) {
    final raw = isPercentage ? total * value / _percent : value;
    return raw.clamp(0, total).toDouble();
  }

  @override
  List<Object?> get props => [code, isPercentage, value];
}
