import "package:equatable/equatable.dart";

class Room extends Equatable {
  const Room({
    required this.id,
    required this.name,
    required this.type,
    required this.capacity,
    required this.hourlyPrice,
    required this.features,
    required this.imageUrls,
    this.discountedHourlyPrice,
    this.discountValidUntil,
    this.dailyPrice,
    this.weeklyPrice,
    this.monthlyPrice,
  });

  final String id;
  final String name;

  /// "shared", "private" Or "meeting".
  final String type;
  final int capacity;
  final double hourlyPrice;
  final double? discountedHourlyPrice;

  /// Null Means The Discount Has No End Date.
  final DateTime? discountValidUntil;
  final double? dailyPrice;
  final double? weeklyPrice;
  final double? monthlyPrice;

  /// Feature Keys, Like "projector".
  final List<String> features;
  final List<String> imageUrls;

  bool hasActiveDiscountAt(DateTime now) {
    final discounted = discountedHourlyPrice;
    final until = discountValidUntil;
    return discounted != null &&
        discounted > 0 &&
        discounted < hourlyPrice &&
        (until == null || until.isAfter(now));
  }

  double hourlyPriceAt(DateTime now) =>
      hasActiveDiscountAt(now) ? discountedHourlyPrice! : hourlyPrice;

  String get coverImageUrl => imageUrls.isNotEmpty ? imageUrls.first : "";

  @override
  List<Object?> get props => [
    id,
    name,
    type,
    capacity,
    hourlyPrice,
    discountedHourlyPrice,
    discountValidUntil,
    dailyPrice,
    weeklyPrice,
    monthlyPrice,
    features,
    imageUrls,
  ];
}
