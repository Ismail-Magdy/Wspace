import "package:equatable/equatable.dart";
import "package:wspace/features/bookings/domain/entities/booking_schedule.dart";
import "package:wspace/features/bookings/domain/entities/booking_target.dart";
import "package:wspace/features/bookings/domain/entities/promo_discount.dart";

/// A Booking Before It Is Sent: What, When, And Its Price.
class BookingDraft extends Equatable {
  const BookingDraft({
    required this.target,
    required this.schedule,
    this.promo,
  });

  final BookingTarget target;
  final BookingSchedule schedule;
  final PromoDiscount? promo;

  double get totalPrice => target.hourlyPrice * schedule.durationHours;

  double get discountAmount => promo?.amountFor(totalPrice) ?? 0;

  double get finalPrice => totalPrice - discountAmount;

  BookingDraft withPromo(PromoDiscount? promo) =>
      BookingDraft(target: target, schedule: schedule, promo: promo);

  @override
  List<Object?> get props => [target, schedule, promo];
}
