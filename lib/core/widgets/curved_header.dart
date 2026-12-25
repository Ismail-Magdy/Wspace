import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/theming/app_colors.dart";

/// The White Header With Rounded Bottom Corners At The Top Of A Tab. It
/// Reaches Under The Status Bar And Keeps [child] Below It.
class CurvedHeader extends StatelessWidget {
  const CurvedHeader({super.key, required this.child});

  final Widget child;

  static const double _shadowAlpha = 0.06;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: .fromLTRB(
        20.w,
        MediaQuery.paddingOf(context).top + 14.h,
        20.w,
        20.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: .vertical(bottom: Radius.circular(24.r)),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: _shadowAlpha),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
