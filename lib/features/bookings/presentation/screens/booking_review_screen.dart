import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/room_types.dart";
import "package:wspace/core/helpers/extensions/date_time_extension.dart";
import "package:wspace/core/helpers/extensions/double_extension.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_app_bar.dart";
import "package:wspace/core/widgets/custom_button.dart";
import "package:wspace/core/widgets/custom_text_field.dart";
import "package:wspace/core/widgets/section_heading.dart";
import "package:wspace/features/bookings/domain/entities/booking_draft.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_review_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_review_state.dart";
import "package:wspace/features/bookings/presentation/widgets/booking_labels.dart";
import "package:wspace/features/bookings/presentation/widgets/booking_workspace_card.dart";
import "package:wspace/features/bookings/presentation/widgets/complete_profile_dialog.dart";
import "package:wspace/features/bookings/presentation/widgets/summary_card.dart";

class BookingReviewScreen extends StatelessWidget {
  const BookingReviewScreen({super.key});

  Future<void> _onStateChange(
    BuildContext context,
    BookingReviewState state,
  ) async {
    switch (state) {
      case BookingReviewEditing(needsProfile: true):
        final cubit = context.read<BookingReviewCubit>();
        // Saved Data Lets The Same Booking Go Ahead Right Away
        if (await completeProfileForBooking(context)) {
          await cubit.confirm();
        }
      case BookingReviewConfirmed(:final booking):
        // The Done Screen Replaces The Whole Booking Flow
        await context.pushNamedAndRemoveUntil(
          Routes.bookingDoneScreen,
          arguments: booking,
          predicate: (route) => route.settings.name == Routes.rootScreen,
        );
      case BookingReviewEditing(:final submitError?, :final mustChooseAgain):
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            icon: const Icon(
              Icons.event_busy_rounded,
              color: AppColors.errorRed,
            ),
            title: Text(
              mustChooseAgain ? "الميعاد مش متاح" : "تعذر تأكيد الحجز",
              textAlign: .center,
            ),
            content: Text(submitError, textAlign: .center),
            actions: [
              TextButton(
                onPressed: () => dialogContext.pop(),
                child: Text(mustChooseAgain ? "اختار ميعاد تاني" : "حسناً"),
              ),
            ],
          ),
        );
        if (mustChooseAgain && context.mounted) {
          context.pop();
        }
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BookingReviewCubit, BookingReviewState>(
      listenWhen: (_, current) =>
          current is BookingReviewConfirmed ||
          (current is BookingReviewEditing &&
              (current.submitError != null || current.needsProfile)),
      listener: _onStateChange,
      builder: (context, state) {
        final draft = state.draft;
        final editing = state is BookingReviewEditing ? state : null;
        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          appBar: const CustomAppBar(text: "مراجعة الحجز"),
          body: ListView(
            padding: .fromLTRB(20.w, 16.h, 20.w, 24.h),
            children: [
              BookingWorkspaceCard(
                name: draft.target.workspaceName,
                imageUrl: draft.target.workspaceImageUrl,
                location: draft.target.workspaceLocation,
                rating: draft.target.workspaceRating,
              ),
              verticalSpace(16),
              _DetailsCard(draft: draft),
              verticalSpace(22),
              const SectionHeading("كود خصم"),
              _PromoField(
                draft: draft,
                isChecking: editing?.isCheckingPromo ?? false,
                error: editing?.promoError,
                isLocked: editing == null || editing.isSubmitting,
              ),
              verticalSpace(22),
              _PriceCard(draft: draft),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: .fromLTRB(20.w, 8.h, 20.w, 12.h),
            child: CustomButton(
              text: "تأكيد الحجز",
              gradient: AppColors.primaryGradient,
              height: 48.h,
              borderRadius: 12.r,
              isLoading: editing?.isSubmitting ?? true,
              onPressed: editing == null || editing.isBusy
                  ? null
                  : () => context.read<BookingReviewCubit>().confirm(),
            ),
          ),
        );
      },
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.draft});

  final BookingDraft draft;

  @override
  Widget build(BuildContext context) {
    final target = draft.target;
    final schedule = draft.schedule;
    return SummaryCard(
      title: "تفاصيل الحجز",
      rows: [
        SummaryRow(label: "المساحة", value: target.workspaceName),
        SummaryRow(
          label: "الغرفة",
          value: "${target.roomName} • ${RoomTypes.label(target.roomType)}",
        ),
        SummaryRow(label: "التاريخ", value: schedule.date.toArabicDayAndDate),
        SummaryRow(label: "الوقت", value: BookingLabels.scheduleTime(schedule)),
        SummaryRow(
          label: "المدة",
          value: BookingLabels.duration(schedule.durationHours),
        ),
        SummaryRow(
          label: "السعر",
          value: "${target.hourlyPrice.toPriceText} / الساعة",
        ),
      ],
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({required this.draft});

  final BookingDraft draft;

  @override
  Widget build(BuildContext context) {
    final hasDiscount = draft.discountAmount > 0;
    return SummaryCard(
      rows: [
        SummaryRow(label: "السعر", value: draft.totalPrice.toPriceText),
        if (hasDiscount)
          SummaryRow(
            label: "الخصم (${draft.promo!.code})",
            value: "- ${draft.discountAmount.toPriceText}",
            valueColor: AppColors.successGreen,
          ),
        const SummaryDivider(),
        SummaryRow(
          label: "الإجمالي",
          value: draft.finalPrice.toPriceText,
          isEmphasized: true,
        ),
      ],
    );
  }
}

class _PromoField extends StatefulWidget {
  const _PromoField({
    required this.draft,
    required this.isChecking,
    required this.error,
    required this.isLocked,
  });

  final BookingDraft draft;
  final bool isChecking;
  final String? error;
  final bool isLocked;

  @override
  State<_PromoField> createState() => _PromoFieldState();
}

class _PromoFieldState extends State<_PromoField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    FocusScope.of(context).unfocus();
    context.read<BookingReviewCubit>().applyPromo(_controller.text);
  }

  void _remove() {
    _controller.clear();
    context.read<BookingReviewCubit>().removePromo();
  }

  @override
  Widget build(BuildContext context) {
    final promo = widget.draft.promo;
    if (promo != null) {
      return _AppliedPromo(
        code: promo.code,
        saving: widget.draft.discountAmount,
        onRemove: widget.isLocked ? null : _remove,
      );
    }
    return Column(
      crossAxisAlignment: .start,
      children: [
        Row(
          crossAxisAlignment: .start,
          children: [
            Expanded(
              child: CustomTextFormField(
                controller: _controller,
                hintText: "اكتب كود الخصم",
                prefixIcon: Icons.local_offer_outlined,
                textInputAction: .done,
                onFieldSubmitted: (_) => _apply(),
                autovalidateMode: .disabled,
              ),
            ),
            horizontalSpace(10),
            CustomButton(
              text: "تطبيق",
              width: 88.w,
              height: 52.h,
              borderRadius: 12.r,
              color: AppColors.secondaryColor,
              isLoading: widget.isChecking,
              onPressed: widget.isLocked ? null : _apply,
            ),
          ],
        ),
        if (widget.error != null) ...[
          verticalSpace(6),
          Text(
            widget.error!,
            style: AppFonts.bodySmall.copyWith(color: AppColors.errorRed),
          ),
        ],
      ],
    );
  }
}

class _AppliedPromo extends StatelessWidget {
  const _AppliedPromo({
    required this.code,
    required this.saving,
    required this.onRemove,
  });

  final String code;
  final double saving;
  final VoidCallback? onRemove;

  static const double _tintAlpha = 0.08;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.successGreen.withValues(alpha: _tintAlpha),
        borderRadius: .circular(12.r),
        border: .all(color: AppColors.successGreen),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_rounded,
            color: AppColors.successGreen,
            size: 20.sp,
          ),
          horizontalSpace(8),
          Expanded(
            child: Text(
              "تم تطبيق $code • وفّرت ${saving.toPriceText}",
              style: AppFonts.bodyMedium.copyWith(
                color: AppColors.successGreen,
              ),
            ),
          ),
          IconButton(
            tooltip: "إزالة الكود",
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, color: AppColors.grey),
          ),
        ],
      ),
    );
  }
}
