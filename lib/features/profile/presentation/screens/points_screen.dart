import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_button.dart";
import "package:wspace/core/widgets/error_screen.dart";
import "package:wspace/core/widgets/offline_mode_widget.dart";
import "package:wspace/core/widgets/section_heading.dart";
import "package:wspace/features/profile/domain/entities/redemption_tier.dart";
import "package:wspace/features/profile/domain/entities/voucher.dart";
import "package:wspace/features/profile/presentation/cubit/app_settings_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/app_settings_state.dart";
import "package:wspace/features/profile/presentation/cubit/points_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/points_state.dart";
import "package:wspace/features/profile/presentation/widgets/earn_points_tile.dart";
import "package:wspace/features/profile/presentation/widgets/points_balance_card.dart";
import "package:wspace/features/profile/presentation/widgets/profile_section_card.dart";
import "package:wspace/features/profile/presentation/widgets/profile_top_bar.dart";
import "package:wspace/features/profile/presentation/widgets/voucher_card.dart";

/// نشاطك: The Balance, The User's Discount Codes, And How To Earn Points.
class PointsScreen extends StatelessWidget {
  const PointsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Column(
        children: [
          const ProfileTopBar(
            title: "نشاطك",
            subtitle: "اجمع نقاط مع كل حجز في Wspace واستبدلها بخصومات على حجوزاتك الجاية",
          ),
          Expanded(
            child: BlocBuilder<PointsCubit, PointsState>(
              builder: (context, state) {
                void retry() => context.read<PointsCubit>().start();
                return switch (state) {
                  PointsLoading() => const Skeletonizer(
                    child: _PointsContent(balance: 0, vouchers: []),
                  ),
                  PointsFailure(isOffline: true) => OfflineModeWidget(
                    onRetry: retry,
                  ),
                  PointsFailure() => ErrorScreen(onRetry: retry),
                  PointsLoaded() => _PointsContent(
                    balance: state.balance,
                    vouchers: state.vouchers,
                  ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PointsContent extends StatelessWidget {
  const _PointsContent({required this.balance, required this.vouchers});

  final int balance;
  final List<Voucher>? vouchers;

  @override
  Widget build(BuildContext context) {
    final canRedeem = RedemptionTier.lowest.isAffordableWith(balance);
    final codes = vouchers;
    return ListView(
      padding: .fromLTRB(16.w, 16.h, 16.w, 24.h),
      children: [
        PointsBalanceCard(
          points: balance,
          action: CustomButton(
            text: "استبدل نقاطك",
            height: 40.h,
            borderRadius: 10.r,
            color: AppColors.white,
            textColor: AppColors.secondaryColor,
            onPressed: canRedeem
                ? () => context.pushNamed(Routes.redeemPointsScreen)
                : null,
          ),
        ),
        if (!canRedeem) ...[
          verticalSpace(8),
          Text(
            "محتاج ${RedemptionTier.lowest.points} نقطة على الأقل عشان تستبدلها بخصم",
            style: AppFonts.bodySmall,
          ),
        ],
        verticalSpace(20),
        const SectionHeading("أكواد الخصم الخاصة بك"),
        if (codes == null)
          const Skeletonizer(child: _NoVouchers())
        else if (codes.isEmpty)
          const _NoVouchers()
        else
          for (final voucher in codes) ...[
            VoucherCard(voucher: voucher),
            verticalSpace(10),
          ],
        verticalSpace(20),
        const SectionHeading("كيف تجمع النقاط ؟"),
        const _HowToEarn(),
      ],
    );
  }
}

class _NoVouchers extends StatelessWidget {
  const _NoVouchers();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .symmetric(vertical: 20.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .circular(16.r),
        border: .all(color: AppColors.lightGrey),
      ),
      child: Column(
        children: [
          Image.asset(AppAssets.noVouchers, height: 56.h),
          verticalSpace(10),
          Text(
            "لا يوجد أكواد خصم متاحة حالياً",
            textAlign: .center,
            style: AppFonts.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _HowToEarn extends StatelessWidget {
  const _HowToEarn();

  @override
  Widget build(BuildContext context) {
    final perBooking = switch (context.watch<AppSettingsCubit>().state) {
      AppSettingsLoaded(:final settings) => settings.pointsPerCompletedBooking,
      _ => AppConstants.defaultPointsPerCompletedBooking,
    };
    return ProfileSectionCard(
      children: [
        EarnPointsTile(
          icon: Icons.task_alt_rounded,
          title: "إتمام طلب",
          subtitle: "كل حجز بتكمله بيزود رصيدك",
          points: perBooking,
        ),
        const EarnPointsTile(
          icon: Icons.star_outline_rounded,
          title: "تقييم المكان",
          subtitle: "قيّم المكان بعد زيارتك",
          points: AppConstants.pointsPerReview,
        ),
        const EarnPointsTile(
          icon: Icons.thumb_up_alt_outlined,
          title: "المتابعة على سوشيال ميديا",
          subtitle: "تابعنا على صفحاتنا",
          points: AppConstants.pointsPerSocialFollow,
        ),
      ],
    );
  }
}
