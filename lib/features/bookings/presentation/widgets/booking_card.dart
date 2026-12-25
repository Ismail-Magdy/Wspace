import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/extensions/date_time_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/network_photo.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/presentation/widgets/booking_labels.dart";
import "package:wspace/features/bookings/presentation/widgets/status_badge.dart";

class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.booking,
    required this.now,
    required this.onTap,
  });

  final Booking booking;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: .circular(16.r),
        side: const BorderSide(color: AppColors.lightGrey),
      ),
      child: InkWell(
        borderRadius: .circular(16.r),
        onTap: onTap,
        child: Padding(
          padding: .all(12.r),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: .circular(12.r),
                child: SizedBox.square(
                  dimension: 76.r,
                  child: NetworkPhoto(url: booking.workspaceImageUrl),
                ),
              ),
              horizontalSpace(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            booking.workspaceName,
                            maxLines: 1,
                            overflow: .ellipsis,
                            style: AppFonts.titleMedium,
                          ),
                        ),
                        horizontalSpace(8),
                        StatusBadge.forBooking(booking, now),
                      ],
                    ),
                    verticalSpace(2),
                    Text(
                      booking.roomName,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: AppFonts.bodyMedium.copyWith(
                        color: AppColors.primaryColor,
                      ),
                    ),
                    verticalSpace(6),
                    _InfoLine(
                      icon: Icons.calendar_today_outlined,
                      text: booking.startTime.toArabicDayAndDate,
                    ),
                    verticalSpace(2),
                    _InfoLine(
                      icon: Icons.schedule_rounded,
                      text: BookingLabels.timeRange(
                        booking.startTime,
                        booking.endTime,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14.sp, color: AppColors.grey),
        horizontalSpace(4),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: .ellipsis,
            style: AppFonts.bodySmall,
          ),
        ),
      ],
    );
  }
}
