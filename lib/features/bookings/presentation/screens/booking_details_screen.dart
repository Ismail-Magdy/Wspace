import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/helpers/constants/room_types.dart";
import "package:wspace/core/helpers/extensions/date_time_extension.dart";
import "package:wspace/core/helpers/extensions/double_extension.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/route_arguments.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_app_bar.dart";
import "package:wspace/core/widgets/custom_button.dart";
import "package:wspace/core/widgets/error_screen.dart";
import "package:wspace/core/widgets/network_photo.dart";
import "package:wspace/core/widgets/offline_mode_widget.dart";
import "package:wspace/core/widgets/rating_badge.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_details_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_details_state.dart";
import "package:wspace/features/bookings/presentation/widgets/booking_code_card.dart";
import "package:wspace/features/bookings/presentation/widgets/booking_labels.dart";
import "package:wspace/features/bookings/presentation/widgets/booking_skeleton_data.dart";
import "package:wspace/features/bookings/presentation/widgets/cancel_booking_dialog.dart";
import "package:wspace/features/bookings/presentation/widgets/policy_note.dart";
import "package:wspace/features/bookings/presentation/widgets/status_badge.dart";
import "package:wspace/features/bookings/presentation/widgets/summary_card.dart";

class BookingDetailsScreen extends StatelessWidget {
  const BookingDetailsScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingDetailsCubit, BookingDetailsState>(
      buildWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType ||
          (previous is BookingDetailsLoaded &&
              current is BookingDetailsLoaded &&
              previous.booking != current.booking),
      builder: (context, state) {
        void retry() => context.read<BookingDetailsCubit>().watch(code);
        return switch (state) {
          BookingDetailsFailure(isOffline: true) => OfflineModeWidget(
            onRetry: retry,
          ),
          BookingDetailsFailure() => ErrorScreen(onRetry: retry),
          BookingDetailsLoading() => Skeletonizer(
            child: _DetailsContent(
              booking: BookingSkeletonData.booking(0),
              now: _skeletonNow,
              canChange: false,
            ),
          ),
          BookingDetailsLoaded() => _DetailsContent(
            booking: state.booking,
            now: state.now,
            canChange: state.canChange,
          ),
        };
      },
    );
  }

  static final DateTime _skeletonNow = DateTime(2025);
}

class _DetailsContent extends StatelessWidget {
  const _DetailsContent({
    required this.booking,
    required this.now,
    required this.canChange,
  });

  final Booking booking;
  final DateTime now;
  final bool canChange;

  @override
  Widget build(BuildContext context) {
    final hasDiscount = booking.discountAmount > 0;
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: const CustomAppBar(text: "تفاصيل الحجز"),
      body: ListView(
        padding: .fromLTRB(20.w, 16.h, 20.w, 24.h),
        children: [
          _BannerCard(booking: booking),
          verticalSpace(16),
          BookingCodeCard(code: booking.code),
          verticalSpace(16),
          SummaryCard(
            title: "تفاصيل الحجز",
            rows: [
              SummaryRow(
                label: "الغرفة",
                value:
                    "${booking.roomName} • ${RoomTypes.label(booking.roomType)}",
              ),
              SummaryRow(
                label: "التاريخ",
                value: booking.startTime.toArabicDayAndDate,
              ),
              SummaryRow(
                label: "الوقت",
                value: BookingLabels.timeRange(
                  booking.startTime,
                  booking.endTime,
                ),
              ),
              SummaryRow(
                label: "المدة",
                value: BookingLabels.duration(booking.durationHours),
              ),
              SummaryRow(label: "السعر", value: booking.totalPrice.toPriceText),
              if (hasDiscount)
                SummaryRow(
                  label: booking.promoCode.isEmpty
                      ? "الخصم"
                      : "الخصم (${booking.promoCode})",
                  value: "- ${booking.discountAmount.toPriceText}",
                  valueColor: AppColors.successGreen,
                ),
              const SummaryDivider(),
              SummaryRow(
                label: "الإجمالي",
                value: booking.finalPrice.toPriceText,
                isEmphasized: true,
              ),
            ],
          ),
          verticalSpace(16),
          SummaryCard(
            rows: [
              _StatusRow(
                label: "حالة الحجز",
                badge: StatusBadge.forBooking(booking, now),
              ),
              _StatusRow(
                label: "حالة الدفع",
                badge: StatusBadge.forPayment(booking.paymentStatus),
              ),
            ],
          ),
          if (booking.status.isActive) ...[
            verticalSpace(16),
            PolicyNote(
              extra: booking.isPaid
                  ? "الحجز ده مدفوع، ولو اتلغى المبلغ هيترد بعد مراجعة الإدارة."
                  : null,
            ),
          ],
        ],
      ),
      bottomNavigationBar: canChange ? _ChangeActions(booking: booking) : null,
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: .antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .circular(16.r),
        border: .all(color: AppColors.lightGrey),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          SizedBox(
            height: 130.h,
            width: double.infinity,
            child: NetworkPhoto(url: booking.workspaceImageUrl),
          ),
          Padding(
            padding: .all(14.r),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        booking.workspaceName,
                        style: AppFonts.titleMedium,
                      ),
                    ),
                    RatingBadge(rating: booking.workspaceRating),
                  ],
                ),
                if (booking.workspaceLocation.isNotEmpty) ...[
                  verticalSpace(4),
                  Text(booking.workspaceLocation, style: AppFonts.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.label, required this.badge});

  final String label;
  final Widget badge;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppFonts.bodyMedium)),
        badge,
      ],
    );
  }
}

class _ChangeActions extends StatelessWidget {
  const _ChangeActions({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: .fromLTRB(20.w, 8.h, 20.w, 12.h),
      child: Row(
        children: [
          Expanded(
            child: CustomButton(
              text: "تغيير الموعد",
              height: 48.h,
              borderRadius: 12.r,
              color: AppColors.white,
              textColor: AppColors.secondaryColor,
              borderColor: AppColors.secondaryColor,
              onPressed: () => context.pushNamed(
                Routes.bookingScheduleScreen,
                arguments: BookingScheduleArgs(
                  workspaceId: booking.workspaceId,
                  roomId: booking.roomId,
                  bookingId: booking.code,
                ),
              ),
            ),
          ),
          horizontalSpace(12),
          Expanded(
            child: CustomButton(
              text: "إلغاء الحجز",
              height: 48.h,
              borderRadius: 12.r,
              color: AppColors.white,
              textColor: AppColors.errorRed,
              borderColor: AppColors.errorRed,
              onPressed: () => showCancelBookingDialog(context),
            ),
          ),
        ],
      ),
    );
  }
}
