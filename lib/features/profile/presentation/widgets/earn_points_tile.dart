import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/theming/font_weight_helper.dart";
import "package:wspace/features/profile/presentation/widgets/profile_section_card.dart";

/// One Way To Earn Points, With Its Reward In An Amber Pill.
class EarnPointsTile extends StatelessWidget {
  const EarnPointsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.points,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final int points;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .symmetric(vertical: 12.h),
      child: Row(
        children: [
          TileIcon(icon: icon),
          horizontalSpace(12),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  title,
                  style: AppFonts.bodyLarge.copyWith(
                    fontWeight: FontWeightHelper.semiBold,
                  ),
                ),
                verticalSpace(2),
                Text(subtitle, style: AppFonts.bodySmall),
              ],
            ),
          ),
          horizontalSpace(8),
          Container(
            padding: .symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: AppColors.amberSurface,
              borderRadius: .circular(20.r),
              border: .all(color: AppColors.amberBorder),
            ),
            child: Text(
              "+$points نقطة",
              style: AppFonts.bodySmall.copyWith(
                color: AppColors.warningOrange,
                fontWeight: FontWeightHelper.semiBold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
