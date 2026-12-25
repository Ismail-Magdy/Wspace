import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:skeletonizer/skeletonizer.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/widgets/custom_button.dart";
import "package:wspace/core/widgets/error_screen.dart";
import "package:wspace/core/widgets/offline_mode_widget.dart";
import "package:wspace/features/profile/domain/entities/redemption_tier.dart";
import "package:wspace/features/profile/presentation/cubit/redeem_points_cubit.dart";
import "package:wspace/features/profile/presentation/cubit/redeem_points_state.dart";
import "package:wspace/features/profile/presentation/widgets/points_balance_card.dart";
import "package:wspace/features/profile/presentation/widgets/profile_top_bar.dart";
import "package:wspace/features/profile/presentation/widgets/tier_tile.dart";

/// اختار قيمة الخصم: Tiers The Balance Covers Can Be Picked, Then تأكيد Buys
/// The Code.
class RedeemPointsScreen extends StatelessWidget {
  const RedeemPointsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RedeemPointsCubit, RedeemPointsState>(
      listenWhen: (previous, current) =>
          current is RedeemPointsDone ||
          (current is RedeemPointsReady &&
              current.error != null &&
              (previous is! RedeemPointsReady ||
                  previous.errorId != current.errorId)),
      listener: (context, state) {
        switch (state) {
          case RedeemPointsDone(:final voucher):
            context.pushReplacementNamed(
              Routes.redeemSuccessScreen,
              arguments: voucher,
            );
          case RedeemPointsReady(:final error?):
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(error),
                  backgroundColor: AppColors.errorRed,
                ),
              );
          default:
            break;
        }
      },
      builder: (context, state) {
        final ready = state is RedeemPointsReady ? state : null;
        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          body: Column(
            children: [
              const ProfileTopBar(title: "اختار قيمة الخصم اللي تريدها"),
              Expanded(
                child: switch (state) {
                  RedeemPointsFailure(isOffline: true) => OfflineModeWidget(
                    onRetry: context.read<RedeemPointsCubit>().start,
                  ),
                  RedeemPointsFailure() => ErrorScreen(
                    onRetry: context.read<RedeemPointsCubit>().start,
                  ),
                  RedeemPointsReady() => _Tiers(
                    balance: state.balance,
                    selected: state.selected,
                  ),
                  RedeemPointsLoading() || RedeemPointsDone() =>
                    const Skeletonizer(child: _Tiers(balance: 0)),
                },
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: .fromLTRB(20.w, 8.h, 20.w, 12.h),
            child: CustomButton(
              text: "تأكيد",
              gradient: AppColors.primaryGradient,
              height: 48.h,
              borderRadius: 12.r,
              isLoading: ready?.isRedeeming ?? false,
              onPressed: ready != null && ready.canConfirm
                  ? context.read<RedeemPointsCubit>().confirm
                  : null,
            ),
          ),
        );
      },
    );
  }
}

class _Tiers extends StatelessWidget {
  const _Tiers({required this.balance, this.selected});

  final int balance;
  final RedemptionTier? selected;

  @override
  Widget build(BuildContext context) {
    final tiers = RedemptionTier.all;
    return ListView(
      padding: .fromLTRB(16.w, 16.h, 16.w, 24.h),
      children: [
        PointsBalanceCard(points: balance),
        verticalSpace(16),
        for (final tier in tiers) ...[
          TierTile(
            tier: tier,
            isSelected: tier == selected,
            isAffordable: tier.isAffordableWith(balance),
            onTap: () => context.read<RedeemPointsCubit>().select(tier),
          ),
          verticalSpace(10),
        ],
      ],
    );
  }
}
