import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";

/// A Day, Time, Or Duration Choice. Filled With The Brand Gradient When
/// Chosen, Faded And Struck Through When Unavailable.
class SelectableTile extends StatelessWidget {
  const SelectableTile({
    super.key,
    required this.label,
    required this.isSelected,
    required this.isEnabled,
    required this.onTap,
    this.caption,
    this.width,
    this.semanticsHint,
  });

  final String label;
  final String? caption;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onTap;
  final double? width;
  final String? semanticsHint;

  static const Duration _animation = Duration(milliseconds: 180);
  static const double _disabledAlpha = 0.55;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected
        ? AppColors.white
        : isEnabled
        ? AppColors.black
        : AppColors.grey.withValues(alpha: _disabledAlpha);
    final decoration = isEnabled ? null : TextDecoration.lineThrough;

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: isEnabled,
      hint: semanticsHint,
      child: GestureDetector(
        onTap: isEnabled ? onTap : null,
        child: AnimatedContainer(
          duration: _animation,
          width: width,
          padding: .symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            gradient: isSelected ? AppColors.primaryGradient : null,
            color: isSelected
                ? null
                : isEnabled
                ? AppColors.white
                : AppColors.scaffoldBackground,
            borderRadius: .circular(12.r),
            border: .all(
              color: isSelected ? AppColors.primaryColor : AppColors.lightGrey,
            ),
          ),
          child: Column(
            mainAxisSize: .min,
            children: [
              if (caption != null)
                Text(
                  caption!,
                  maxLines: 1,
                  style: AppFonts.bodySmall.copyWith(
                    color: foreground,
                    decoration: decoration,
                  ),
                ),
              Text(
                label,
                maxLines: 1,
                textAlign: .center,
                style: AppFonts.bodyLarge.copyWith(
                  color: foreground,
                  decoration: decoration,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
