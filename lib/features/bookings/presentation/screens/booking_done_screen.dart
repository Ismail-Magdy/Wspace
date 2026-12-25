import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/extensions/date_time_extension.dart";
import "package:wspace/core/helpers/extensions/double_extension.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/route_arguments.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_button.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/presentation/widgets/booking_code_card.dart";
import "package:wspace/features/bookings/presentation/widgets/booking_labels.dart";
import "package:wspace/features/bookings/presentation/widgets/policy_note.dart";
import "package:wspace/features/bookings/presentation/widgets/summary_card.dart";

class BookingDoneScreen extends StatelessWidget {
  const BookingDoneScreen({super.key, required this.booking});

  final Booking booking;

  void _openRoot(BuildContext context, RootTab tab) {
    context.pushNamedAndRemoveUntil(
      Routes.rootScreen,
      arguments: tab,
      predicate: (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Back Would Return To A Booking That Was Already Sent
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _openRoot(context, RootTab.home);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: ListView(
            padding: .fromLTRB(20.w, 24.h, 20.w, 24.h),
            children: [
              Image.asset(AppAssets.bookingSent, height: 170.h),
              verticalSpace(18),
              Text(
                "طلب الحجز اتبعت بنجاح",
                textAlign: .center,
                style: AppFonts.headlineMedium,
              ),
              verticalSpace(6),
              Text(
                "الحجز قيد المراجعة، وتقدر تتابع حالته من حجوزاتي",
                textAlign: .center,
                style: AppFonts.bodyMedium,
              ),
              verticalSpace(22),
              BookingCodeCard(code: booking.code),
              verticalSpace(16),
              SummaryCard(
                title: "ملخص الحجز",
                rows: [
                  SummaryRow(label: "المساحة", value: booking.workspaceName),
                  SummaryRow(label: "الغرفة", value: booking.roomName),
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
                  SummaryRow(
                    label: "الحالة",
                    value: BookingLabels.status(booking.status),
                    valueColor: AppColors.warningOrange,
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
              const PolicyNote(),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: .fromLTRB(20.w, 8.h, 20.w, 12.h),
          child: Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: "الرئيسية",
                  height: 48.h,
                  borderRadius: 12.r,
                  color: AppColors.white,
                  borderColor: AppColors.primaryColor,
                  textColor: AppColors.primaryColor,
                  onPressed: () => _openRoot(context, RootTab.home),
                ),
              ),
              horizontalSpace(12),
              Expanded(
                child: CustomButton(
                  text: "حجوزاتي",
                  height: 48.h,
                  borderRadius: 12.r,
                  gradient: AppColors.primaryGradient,
                  onPressed: () => _openRoot(context, RootTab.bookings),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
