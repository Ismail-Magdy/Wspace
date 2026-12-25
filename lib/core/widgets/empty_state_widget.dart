import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";

/// The Empty Case Of Any List: An Icon In A Soft Circle And A Clear Message.
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.message,
    this.subtitle,
  });

  final IconData icon;
  final String message;
  final String? subtitle;

  static const double _circleAlpha = 0.1;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .symmetric(horizontal: 32.w, vertical: 24.h),
      child: Column(
        mainAxisSize: .min,
        children: [
          Container(
            padding: .all(22.r),
            decoration: BoxDecoration(
              shape: .circle,
              color: AppColors.primaryColor.withValues(alpha: _circleAlpha),
            ),
            child: Icon(icon, size: 44.sp, color: AppColors.primaryColor),
          ),
          //
          verticalSpace(18),
          //
          Text(message, textAlign: .center, style: AppFonts.titleMedium),
          if (subtitle != null) ...[
            verticalSpace(6),
            Text(subtitle!, textAlign: .center, style: AppFonts.bodyMedium),
          ],
        ],
      ),
    );
  }
}
