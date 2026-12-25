import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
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
import "package:wspace/core/widgets/custom_feedback_dialog.dart";
import "package:wspace/core/widgets/error_screen.dart";
import "package:wspace/core/widgets/offline_mode_widget.dart";
import "package:wspace/core/widgets/section_heading.dart";
import "package:wspace/features/bookings/domain/entities/booking_status.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_schedule_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/booking_schedule_state.dart";
import "package:wspace/features/bookings/presentation/widgets/booking_labels.dart";
import "package:wspace/features/bookings/presentation/widgets/booking_skeleton_data.dart";
import "package:wspace/features/bookings/presentation/widgets/booking_workspace_card.dart";
import "package:wspace/features/bookings/presentation/widgets/complete_profile_dialog.dart";
import "package:wspace/features/bookings/presentation/widgets/selectable_tile.dart";

/// Picks The Day, Arrival Time, And Duration. With A Booking In The Args It
/// Moves That Booking Instead Of Creating One.
class BookingScheduleScreen extends StatelessWidget {
  const BookingScheduleScreen({super.key, required this.args});

  final BookingScheduleArgs args;

  Future<void> _onStateChange(
    BuildContext context,
    BookingScheduleState state,
  ) async {
    switch (state) {
      case BookingScheduleNeedsProfile():
        final cubit = context.read<BookingScheduleCubit>();
        final saved = await completeProfileForBooking(context);
        if (!context.mounted) {
          return;
        }
        if (saved) {
          await cubit.load(args);
        } else {
          context.pop();
        }
      case BookingScheduleLoaded(:final message?):
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      case BookingRescheduled(:final status):
        showFeedbackDialog(
          context,
          icon: Icons.event_available_rounded,
          color: AppColors.successGreen,
          title: "تم تغيير الموعد",
          message: status == BookingStatus.confirmed
              ? "الموعد الجديد اتأكد، مستنينك في المعاد"
              : "طلب الموعد الجديد اتبعت، وهيتأكد من الإدارة قريب",
          onFinish: () {
            if (context.mounted) {
              context.pop(true);
            }
          },
        );
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = args.isReschedule ? "تغيير الموعد" : "حجز جديد";
    return BlocConsumer<BookingScheduleCubit, BookingScheduleState>(
      listenWhen: (previous, current) =>
          current is BookingRescheduled ||
          current is BookingScheduleNeedsProfile ||
          (current is BookingScheduleLoaded && current.message != null),
      listener: _onStateChange,
      buildWhen: (_, current) => current is! BookingRescheduled,
      builder: (context, state) {
        void retry() => context.read<BookingScheduleCubit>().load(args);
        return switch (state) {
          BookingScheduleFailure(isOffline: true) => OfflineModeWidget(
            onRetry: retry,
          ),
          BookingScheduleFailure() => ErrorScreen(onRetry: retry),
          BookingScheduleLoaded() => _ScheduleContent(
            title: title,
            state: state,
          ),
          BookingScheduleLoading() ||
          BookingScheduleNeedsProfile() ||
          BookingRescheduled() => Skeletonizer(
            child: _ScheduleContent(title: title, state: _skeletonState),
          ),
        };
      },
    );
  }

  static final BookingScheduleLoaded _skeletonState = BookingScheduleLoaded(
    target: BookingSkeletonData.target,
    dates: [
      for (var i = 0; i < AppConstants.bookingWindowDays; i++)
        DateTime(2026, 1, 1 + i),
    ],
    selectedDate: DateTime(2026),
    now: DateTime(2025),
    durationHours: 1,
    occupancy: const {},
  );
}

class _ScheduleContent extends StatelessWidget {
  const _ScheduleContent({required this.title, required this.state});

  final String title;
  final BookingScheduleLoaded state;

  @override
  Widget build(BuildContext context) {
    final target = state.target;
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: CustomAppBar(text: title),
      body: ListView(
        padding: .fromLTRB(20.w, 16.h, 20.w, 24.h),
        children: [
          BookingWorkspaceCard(
            name: target.workspaceName,
            imageUrl: target.workspaceImageUrl,
            location: target.workspaceLocation,
            rating: target.workspaceRating,
            roomName:
                "${target.roomName} • ${RoomTypes.label(target.roomType)}",
          ),
          verticalSpace(22),
          const SectionHeading("اليوم"),
          _DayPicker(state: state),
          verticalSpace(22),
          const SectionHeading("وقت الحضور"),
          _TimeGrid(state: state),
          verticalSpace(22),
          const SectionHeading("مدة الحجز"),
          _DurationPicker(state: state),
        ],
      ),
      bottomNavigationBar: _ScheduleBottomBar(state: state),
    );
  }
}

class _DayPicker extends StatelessWidget {
  const _DayPicker({required this.state});

  final BookingScheduleLoaded state;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76.h,
      child: ListView.separated(
        scrollDirection: .horizontal,
        itemCount: state.dates.length,
        separatorBuilder: (_, _) => horizontalSpace(8),
        itemBuilder: (context, index) {
          final date = state.dates[index];
          final isOpen = state.target.isOpenOn(date);
          return SelectableTile(
            width: 64.w,
            caption: date.arabicWeekdayName,
            label: "${date.day}",
            semanticsHint: isOpen ? date.toArabicDate : "المكان مقفول اليوم ده",
            isSelected: date.isSameDay(state.selectedDate),
            isEnabled: isOpen,
            onTap: () => context.read<BookingScheduleCubit>().selectDate(date),
          );
        },
      ),
    );
  }
}

class _TimeGrid extends StatelessWidget {
  const _TimeGrid({required this.state});

  final BookingScheduleLoaded state;

  static const int _columns = 3;
  static const double _tileAspectRatio = 2.4;

  @override
  Widget build(BuildContext context) {
    final availability = state.availability;
    if (availability == null) {
      return const Skeletonizer(child: _TimeGridBones());
    }
    if (!state.target.isOpenOn(state.selectedDate)) {
      return const _GridNote("المكان مقفول اليوم ده، اختار يوم تاني");
    }
    final hours = availability.startHours;
    if (!hours.any(availability.canStartAt)) {
      return const _GridNote("مفيش مواعيد متاحة اليوم ده، جرّب يوم تاني");
    }
    return GridView.count(
      crossAxisCount: _columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8.h,
      crossAxisSpacing: 8.w,
      childAspectRatio: _tileAspectRatio,
      children: [
        for (final hour in hours)
          SelectableTile(
            label: BookingLabels.hour(hour),
            isSelected: hour == state.startHour,
            isEnabled: availability.canStartAt(hour),
            semanticsHint: availability.canStartAt(hour) ? null : "محجوز",
            onTap: () =>
                context.read<BookingScheduleCubit>().selectStartHour(hour),
          ),
      ],
    );
  }
}

class _TimeGridBones extends StatelessWidget {
  const _TimeGridBones();

  static const int _boneCount = 6;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        for (var i = 0; i < _boneCount; i++)
          SelectableTile(
            width: 100.w,
            label: BookingLabels.hour(i),
            isSelected: false,
            isEnabled: true,
            onTap: () {},
          ),
      ],
    );
  }
}

class _GridNote extends StatelessWidget {
  const _GridNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: .all(16.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .circular(12.r),
        border: .all(color: AppColors.lightGrey),
      ),
      child: Text(text, textAlign: .center, style: AppFonts.bodyMedium),
    );
  }
}

class _DurationPicker extends StatelessWidget {
  const _DurationPicker({required this.state});

  final BookingScheduleLoaded state;

  @override
  Widget build(BuildContext context) {
    if (state.isDurationLocked) {
      return _GridNote(
        "${BookingLabels.duration(state.durationHours)} • مدة الحجز المدفوع ثابتة",
      );
    }
    final hasStart = state.startHour != null;
    return SizedBox(
      height: 46.h,
      child: ListView.separated(
        scrollDirection: .horizontal,
        itemCount: AppConstants.maxBookingHours,
        separatorBuilder: (_, _) => horizontalSpace(8),
        itemBuilder: (context, index) {
          final hours = index + 1;
          return SelectableTile(
            label: BookingLabels.duration(hours),
            isSelected: hours == state.durationHours,
            isEnabled: !hasStart || hours <= state.maxDuration,
            onTap: () =>
                context.read<BookingScheduleCubit>().selectDuration(hours),
          );
        },
      ),
    );
  }
}

class _ScheduleBottomBar extends StatelessWidget {
  const _ScheduleBottomBar({required this.state});

  final BookingScheduleLoaded state;

  void _continue(BuildContext context) {
    if (state.isReschedule) {
      context.read<BookingScheduleCubit>().submitReschedule();
      return;
    }
    final draft = state.draft;
    if (draft != null) {
      context.pushNamed(Routes.bookingReviewScreen, arguments: draft);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.lightGrey)),
      ),
      child: SafeArea(
        minimum: .fromLTRB(20.w, 12.h, 20.w, 12.h),
        child: Row(
          children: [
            Column(
              mainAxisSize: .min,
              crossAxisAlignment: .start,
              children: [
                Text("الإجمالي", style: AppFonts.bodySmall),
                Text(
                  state.totalPrice.toPriceText,
                  style: AppFonts.titleLarge.copyWith(
                    color: AppColors.primaryColor,
                  ),
                ),
              ],
            ),
            horizontalSpace(16),
            Expanded(
              child: CustomButton(
                text: state.isReschedule ? "تأكيد الموعد الجديد" : "متابعة",
                gradient: AppColors.primaryGradient,
                height: 48.h,
                borderRadius: 12.r,
                isLoading: state.isSubmitting,
                onPressed: state.canContinue ? () => _continue(context) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
