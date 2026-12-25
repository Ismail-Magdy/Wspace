import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";

class PolicyNote extends StatelessWidget {
  const PolicyNote({super.key, this.extra});

  /// Added Under The Policy, Such As A Refund Notice.
  final String? extra;

  static const double _tintAlpha = 0.06;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: .all(14.r),
      decoration: BoxDecoration(
        color: AppColors.secondaryColor.withValues(alpha: _tintAlpha),
        borderRadius: .circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: .start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors.secondaryColor,
            size: 20.sp,
          ),
          horizontalSpace(10),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text("سياسة الإلغاء", style: AppFonts.bodyLarge),
                verticalSpace(4),
                Text(
                  AppConstants.bookingCancellationPolicy,
                  style: AppFonts.bodySmall.copyWith(height: 1.6),
                ),
                if (extra != null) ...[
                  verticalSpace(6),
                  Text(
                    extra!,
                    style: AppFonts.bodySmall.copyWith(
                      color: AppColors.secondaryColor,
                      height: 1.6,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
