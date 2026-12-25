import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/theming/app_colors.dart";

class OnboardingDotsIndicator extends StatelessWidget {
  const OnboardingDotsIndicator({
    super.key,
    required this.pageCount,
    required this.currentIndex,
  });

  final int pageCount;
  final int currentIndex;

  static const double _dotSize = 8;
  static const double _activeDotWidth = 24;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: .center,
      children: List.generate(pageCount, (index) {
        final isActive = index == currentIndex;

        return AnimatedContainer(
          duration: AppConstants.animationDuration,
          curve: Curves.easeInOut,
          margin: .symmetric(horizontal: 4.w),
          width: (isActive ? _activeDotWidth : _dotSize).w,
          height: _dotSize.w,
          decoration: BoxDecoration(
            borderRadius: .circular(_dotSize.w),
            color: isActive ? null : AppColors.inactiveIndicator,
            gradient: isActive ? AppColors.primaryGradient : null,
          ),
        );
      }),
    );
  }
}
