import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";

class RatingBadge extends StatelessWidget {
  const RatingBadge({super.key, required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: .min,
      children: [
        SvgPicture.asset(
          AppAssets.starIcon,
          width: 18.w,
          colorFilter: const ColorFilter.mode(
            AppColors.highlightYellow,
            BlendMode.srcIn,
          ),
        ),
        horizontalSpace(4),
        Text(
          rating.toStringAsFixed(1),
          style: AppFonts.bodyMedium.copyWith(color: AppColors.black),
        ),
      ],
    );
  }
}
