import "package:flutter/cupertino.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_button.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_details_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_details_state.dart";

/// Confirm, Then Cancelling, Then Done, In One Dialog That Follows The
/// Details Cubit.
Future<void> showCancelBookingDialog(BuildContext context) async {
  final cubit = context.read<BookingDetailsCubit>();
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const _CancelBookingDialog()),
  );
  cubit.resetCancel();
}

class _CancelBookingDialog extends StatelessWidget {
  const _CancelBookingDialog();

  static const double _tintAlpha = 0.1;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingDetailsCubit, BookingDetailsState>(
      builder: (context, state) {
        if (state is! BookingDetailsLoaded) {
          return const SizedBox.shrink();
        }
        final phase = state.cancelPhase;
        final isDone = phase == CancelPhase.done;
        final color = isDone ? AppColors.successGreen : AppColors.errorRed;
        return PopScope(
          canPop: phase != CancelPhase.cancelling,
          child: Dialog(
            backgroundColor: AppColors.white,
            shape: RoundedRectangleBorder(borderRadius: .circular(24.r)),
            child: Padding(
              padding: .fromLTRB(22.w, 24.h, 22.w, 20.h),
              child: AnimatedSize(
                duration: AppConstants.animationDuration,
                child: Column(
                  mainAxisSize: .min,
                  children: [
                    Container(
                      padding: .all(16.r),
                      decoration: BoxDecoration(
                        shape: .circle,
                        color: color.withValues(alpha: _tintAlpha),
                      ),
                      child: Icon(
                        isDone ? Icons.check_rounded : Icons.event_busy_rounded,
                        color: color,
                        size: 40.sp,
                      ),
                    ),
                    verticalSpace(16),
                    Text(
                      isDone ? "تم إلغاء الحجز بنجاح" : "إلغاء الحجز",
                      textAlign: .center,
                      style: AppFonts.titleLarge,
                    ),
                    verticalSpace(8),
                    Text(
                      _message(state),
                      textAlign: .center,
                      style: AppFonts.bodyMedium.copyWith(height: 1.6),
                    ),
                    if (state.cancelError != null) ...[
                      verticalSpace(8),
                      Text(
                        state.cancelError!,
                        textAlign: .center,
                        style: AppFonts.bodySmall.copyWith(
                          color: AppColors.errorRed,
                        ),
                      ),
                    ],
                    verticalSpace(22),
                    ..._actions(context, phase),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _message(BookingDetailsLoaded state) {
    final isPaid = state.booking.isPaid;
    if (state.cancelPhase == CancelPhase.done) {
      return isPaid
          ? "المبلغ المدفوع هيترد بعد مراجعة الإدارة"
          : "الحجز اتنقل لحجوزاتك السابقة";
    }
    return isPaid
        ? "متأكد إنك عايز تلغي الحجز؟ الحجز ده مدفوع، والمبلغ هيترد بعد مراجعة الإدارة."
        : "متأكد إنك عايز تلغي الحجز؟ مش هتقدر ترجّعه تاني.";
  }

  List<Widget> _actions(BuildContext context, CancelPhase phase) {
    return switch (phase) {
      CancelPhase.cancelling => [
        SizedBox(
          height: 48.h,
          child: const Center(child: CupertinoActivityIndicator()),
        ),
      ],
      CancelPhase.done => [
        CustomButton(
          text: "تم",
          height: 48.h,
          borderRadius: 12.r,
          gradient: AppColors.primaryGradient,
          onPressed: () => context.pop(),
        ),
      ],
      CancelPhase.idle => [
        CustomButton(
          text: "إلغاء الحجز",
          height: 48.h,
          borderRadius: 12.r,
          color: AppColors.errorRed,
          onPressed: () => context.read<BookingDetailsCubit>().cancel(),
        ),
        verticalSpace(8),
        CustomButton(
          text: "رجوع",
          height: 48.h,
          borderRadius: 12.r,
          color: AppColors.white,
          textColor: AppColors.darkGrey,
          borderColor: AppColors.lightGrey,
          onPressed: () => context.pop(),
        ),
      ],
    };
  }
}
