import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";

/// Back Sits On The Right And Skip On The Left (RTL). Back Is Hidden On The
/// First Page And Skip On The Last One. The Bar Keeps Its Height Either Way.
class OnboardingTopBar extends StatelessWidget {
  const OnboardingTopBar({
    super.key,
    required this.showBack,
    required this.showSkip,
    required this.onBack,
    required this.onSkip,
  });

  final bool showBack;
  final bool showSkip;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48.h,
      child: Padding(
        padding: .symmetric(horizontal: 16.w),
        child: Row(
          children: [
            if (showBack)
              _TopBarAction(
                text: "السابق",
                icon: Icons.keyboard_double_arrow_right,
                isIconFirst: true,
                onTap: onBack,
              ),
            const Spacer(),
            if (showSkip)
              _TopBarAction(
                text: "تخطي",
                icon: Icons.keyboard_double_arrow_left,
                isIconFirst: false,
                onTap: onSkip,
              ),
          ],
        ),
      ),
    );
  }
}

class _TopBarAction extends StatelessWidget {
  const _TopBarAction({
    required this.text,
    required this.icon,
    required this.isIconFirst,
    required this.onTap,
  });

  final String text;
  final IconData icon;
  final bool isIconFirst;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, size: 16.sp, color: AppColors.darkGrey);
    final textWidget = Text(
      text,
      style: AppFonts.bodySmall.copyWith(color: AppColors.darkGrey),
    );

    return InkWell(
      onTap: onTap,
      borderRadius: .circular(8.r),
      child: Padding(
        padding: .symmetric(horizontal: 8.w, vertical: 6.h),
        child: Row(
          mainAxisSize: .min,
          children: isIconFirst
              ? [iconWidget, horizontalSpace(4), textWidget]
              : [textWidget, horizontalSpace(4), iconWidget],
        ),
      ),
    );
  }
}
