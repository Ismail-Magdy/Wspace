import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/theming/font_weight_helper.dart";
import "package:wspace/features/profile/domain/entities/redemption_tier.dart";

/// The Navy رصيد نقاطك Card: The Balance And Its Progress Toward The Next
/// Discount Tier, With An Optional Action Below.
class PointsBalanceCard extends StatelessWidget {
  const PointsBalanceCard({
    super.key,
    required this.points,
    this.onTap,
    this.action,
  });

  final int points;
  final VoidCallback? onTap;
  final Widget? action;

  static const double _mutedAlpha = 0.7;

  @override
  Widget build(BuildContext context) {
    final target = RedemptionTier.nextFor(points).points;
    final radius = BorderRadius.circular(18.r);

    return Semantics(
      button: onTap != null,
      label: "رصيد نقاطك $points نقطة",
      child: Material(
        color: AppColors.navy,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: .all(14.r),
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "رصيد نقاطك",
                        style: AppFonts.bodyLarge.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeightHelper.bold,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18.sp,
                      color: AppColors.white.withValues(alpha: _mutedAlpha),
                    ),
                  ],
                ),
                verticalSpace(10),
                _BalanceBox(points: points, target: target),
                if (action case final action?) ...[verticalSpace(12), action],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BalanceBox extends StatelessWidget {
  const _BalanceBox({required this.points, required this.target});

  final int points;
  final int target;

  @override
  Widget build(BuildContext context) {
    final progress = (points / target).clamp(0.0, 1.0);
    return Container(
      padding: .fromLTRB(14.w, 10.h, 14.w, 12.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: "$points",
                  style: AppFonts.headlineMedium.copyWith(
                    color: AppColors.navy,
                  ),
                ),
                TextSpan(text: " نقطة", style: AppFonts.bodySmall),
              ],
            ),
          ),
          verticalSpace(8),
          // The Design Fills The Bar From The Left
          Directionality(
            textDirection: .ltr,
            child: Column(
              crossAxisAlignment: .stretch,
              children: [
                ClipRRect(
                  borderRadius: .circular(8.r),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7.h,
                    color: AppColors.navy,
                    backgroundColor: AppColors.lightGrey,
                  ),
                ),
                verticalSpace(4),
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Text("0", style: AppFonts.bodySmall),
                    Text("$target", style: AppFonts.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
