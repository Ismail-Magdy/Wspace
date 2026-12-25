import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/domain/entities/booking_status.dart";
import "package:wspace/features/bookings/presentation/widgets/booking_labels.dart";

/// A Small Tinted Pill With A Status Label.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.color});

  /// The Booking's Status, With Ended Active Bookings Shown As Ended.
  factory StatusBadge.forBooking(Booking booking, DateTime now) {
    final hasEnded = booking.status.isActive && !booking.endTime.isAfter(now);
    return StatusBadge(
      label: BookingLabels.displayStatus(booking, now),
      color: hasEnded ? AppColors.grey : colorOf(booking.status),
    );
  }

  factory StatusBadge.forPayment(PaymentStatus status) => StatusBadge(
    label: BookingLabels.payment(status),
    color: switch (status) {
      PaymentStatus.unpaid => AppColors.warningOrange,
      PaymentStatus.paid => AppColors.successGreen,
      PaymentStatus.refunded => AppColors.secondaryColor,
    },
  );

  final String label;
  final Color color;

  static const double _tintAlpha = 0.12;

  static Color colorOf(BookingStatus status) => switch (status) {
    BookingStatus.pending => AppColors.warningOrange,
    BookingStatus.confirmed => AppColors.successGreen,
    BookingStatus.completed => AppColors.secondaryColor,
    BookingStatus.cancelled => AppColors.errorRed,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .symmetric(horizontal: 10.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: _tintAlpha),
        borderRadius: .circular(20.r),
      ),
      child: Text(label, style: AppFonts.bodySmall.copyWith(color: color)),
    );
  }
}
