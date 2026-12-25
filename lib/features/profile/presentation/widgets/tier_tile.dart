import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/theming/font_weight_helper.dart";
import "package:wspace/features/profile/domain/entities/redemption_tier.dart";

/// A Discount Tier To Choose. Tiers The Balance Cannot Cover Are Greyed Out
/// And Cannot Be Picked.
class TierTile extends StatelessWidget {
  const TierTile({
    super.key,
    required this.tier,
    required this.isSelected,
    required this.isAffordable,
    required this.onTap,
  });

  final RedemptionTier tier;
  final bool isSelected;
  final bool isAffordable;
  final VoidCallback onTap;

  static const double _disabledOpacity = 0.55;
  static const double _selectedFillAlpha = 0.06;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14.r);
    return Semantics(
      selected: isSelected,
      enabled: isAffordable,
      button: true,
      child: Opacity(
        opacity: isAffordable ? 1 : _disabledOpacity,
        child: Material(
          color: isSelected
              ? AppColors.secondaryColor.withValues(alpha: _selectedFillAlpha)
              : AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: isSelected
                  ? AppColors.secondaryColor
                  : AppColors.lightGrey,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: isAffordable ? onTap : null,
            child: Padding(
              padding: .symmetric(horizontal: 14.w, vertical: 12.h),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    size: 22.sp,
                    color: isSelected
                        ? AppColors.secondaryColor
                        : AppColors.grey,
                  ),
                  horizontalSpace(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          "${tier.discountPercent}% خصم",
                          style: AppFonts.bodyLarge.copyWith(
                            fontWeight: FontWeightHelper.semiBold,
                          ),
                        ),
                        Text("${tier.points} نقطة", style: AppFonts.bodySmall),
                      ],
                    ),
                  ),
                  _PercentBadge(
                    percent: tier.discountPercent,
                    isAffordable: isAffordable,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PercentBadge extends StatelessWidget {
  const _PercentBadge({required this.percent, required this.isAffordable});

  final int percent;
  final bool isAffordable;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44.r,
      height: 44.r,
      alignment: .center,
      decoration: BoxDecoration(
        shape: .circle,
        color: isAffordable ? AppColors.amberSurface : AppColors.lightGrey,
        border: .all(
          color: isAffordable ? AppColors.highlightYellow : AppColors.grey,
          width: 2,
        ),
      ),
      child: Text(
        "$percent%",
        style: AppFonts.bodySmall.copyWith(
          color: isAffordable ? AppColors.warningOrange : AppColors.darkGrey,
          fontWeight: FontWeightHelper.bold,
        ),
      ),
    );
  }
}
