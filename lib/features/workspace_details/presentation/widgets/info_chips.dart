import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/features/workspace_details/presentation/widgets/detail_labels.dart";

/// Amenities Or Room Features As Soft Chips.
class InfoChips extends StatelessWidget {
  const InfoChips({super.key, required this.items});

  final List<LabeledIcon> items;

  static const double _fillAlpha = 0.18;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        for (final item in items)
          Container(
            padding: .symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.highlightYellow.withValues(alpha: _fillAlpha),
              borderRadius: .circular(20.r),
            ),
            child: Row(
              mainAxisSize: .min,
              children: [
                Icon(item.icon, size: 16.sp, color: AppColors.navy),
                horizontalSpace(6),
                Text(
                  item.label,
                  style: AppFonts.bodySmall.copyWith(color: AppColors.navy),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
