import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/empty_state_widget.dart";
import "package:wspace/core/widgets/error_screen.dart";
import "package:wspace/core/widgets/notification_bell_button.dart";
import "package:wspace/core/widgets/offline_mode_widget.dart";
import "package:wspace/features/bookings/domain/entities/booking.dart";
import "package:wspace/features/bookings/presentation/cubit/my_bookings_cubit.dart";
import "package:wspace/features/bookings/presentation/cubit/my_bookings_state.dart";
import "package:wspace/features/bookings/presentation/widgets/booking_card.dart";
import "package:wspace/features/bookings/presentation/widgets/booking_skeleton_data.dart";

/// The حجوزاتي Tab: Upcoming And Past Bookings In Two Tabs.
class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: .fromLTRB(20.w, 12.h, 20.w, 8.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text("حجوزاتي", style: AppFonts.headlineMedium),
                    ),
                    const NotificationBellButton(),
                  ],
                ),
              ),
              const _Tabs(),
              Expanded(
                child: BlocBuilder<MyBookingsCubit, MyBookingsState>(
                  builder: (context, state) {
                    void retry() => context.read<MyBookingsCubit>().start();
                    return switch (state) {
                      MyBookingsFailure(isOffline: true) => OfflineModeWidget(
                        onRetry: retry,
                      ),
                      MyBookingsFailure() => ErrorScreen(onRetry: retry),
                      MyBookingsLoading() => Skeletonizer(
                        child: _BookingList(
                          bookings: [
                            for (var i = 0; i < _skeletonCount; i++)
                              BookingSkeletonData.booking(i),
                          ],
                          now: _skeletonNow,
                          empty: const SizedBox.shrink(),
                        ),
                      ),
                      MyBookingsLoaded() => TabBarView(
                        children: [
                          _BookingList(
                            bookings: state.upcoming,
                            now: state.now,
                            empty: const EmptyStateWidget(
                              icon: Icons.event_available_rounded,
                              message: "مفيش حجوزات قادمة",
                              subtitle: "احجز مساحتك الجاية من الرئيسية",
                            ),
                          ),
                          _BookingList(
                            bookings: state.past,
                            now: state.now,
                            empty: const EmptyStateWidget(
                              icon: Icons.history_rounded,
                              message: "لسه مفيش حجوزات سابقة",
                            ),
                          ),
                        ],
                      ),
                    };
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const int _skeletonCount = 4;
  static final DateTime _skeletonNow = DateTime(2025);
}

class _Tabs extends StatelessWidget {
  const _Tabs();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: .symmetric(horizontal: 20.w),
      padding: .all(4.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .circular(14.r),
        border: .all(color: AppColors.lightGrey),
      ),
      child: TabBar(
        dividerHeight: 0,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: .circular(10.r),
        ),
        labelColor: AppColors.white,
        unselectedLabelColor: AppColors.grey,
        labelStyle: AppFonts.bodyLarge,
        unselectedLabelStyle: AppFonts.bodyLarge,
        tabs: const [
          Tab(text: "القادمة"),
          Tab(text: "السابقة"),
        ],
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({
    required this.bookings,
    required this.now,
    required this.empty,
  });

  final List<Booking> bookings;
  final DateTime now;
  final Widget empty;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(child: SingleChildScrollView(child: empty));
    }
    return ListView.separated(
      padding: .fromLTRB(
        20.w,
        16.h,
        20.w,
        AppConstants.floatingNavBarClearance.h,
      ),
      itemCount: bookings.length,
      separatorBuilder: (_, _) => verticalSpace(12),
      itemBuilder: (context, index) => BookingCard(
        booking: bookings[index],
        now: now,
        onTap: () => context.pushNamed(
          Routes.bookingDetailsScreen,
          arguments: bookings[index].code,
        ),
      ),
    );
  }
}
