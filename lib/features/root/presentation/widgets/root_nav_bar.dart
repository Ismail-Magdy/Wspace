import "dart:ui";

import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:wspace/core/helpers/constants/app_constants.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";

class RootNavItem {
  const RootNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final String icon;
  final String activeIcon;
}

/// Floating Gradient Pill. The Active Tab Sits In A Frosted Glass Capsule
/// With Its Filled Icon And Label; The Others Show Only Their Outline Icon.
class RootNavBar extends StatelessWidget {
  const RootNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<RootNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const double _height = 60;
  static const double _shadowAlpha = 0.35;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: .only(bottom: 12.h),
      child: Padding(
        padding: .symmetric(horizontal: 16.w),
        child: Container(
          height: _height.h,
          padding: .symmetric(horizontal: 8.w),
          decoration: BoxDecoration(
            gradient: AppColors.navigationGradient,
            borderRadius: .circular(_height.h),
            boxShadow: [
              BoxShadow(
                color: AppColors.secondaryColor.withValues(alpha: _shadowAlpha),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: .spaceAround,
            children: [
              for (var index = 0; index < items.length; index++)
                _RootNavButton(
                  item: items[index],
                  isActive: index == currentIndex,
                  onTap: () => onTap(index),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RootNavButton extends StatelessWidget {
  const _RootNavButton({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  final RootNavItem item;
  final bool isActive;
  final VoidCallback onTap;

  static const double _glassFillAlpha = 0.22;
  static const double _glassBorderAlpha = 0.55;
  static const double _glassBlur = 12;
  static const double _iconSize = 22;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(30.r);

    return Semantics(
      button: true,
      selected: isActive,
      label: item.label,
      child: GestureDetector(
        onTap: onTap,
        behavior: .opaque,
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            enabled: isActive,
            filter: ImageFilter.blur(sigmaX: _glassBlur, sigmaY: _glassBlur),
            child: AnimatedContainer(
              duration: AppConstants.animationDuration,
              curve: Curves.easeOutCubic,
              padding: .symmetric(
                horizontal: isActive ? 16.w : 10.w,
                vertical: 9.h,
              ),
              decoration: BoxDecoration(
                borderRadius: radius,
                color: AppColors.white.withValues(
                  alpha: isActive ? _glassFillAlpha : 0,
                ),
                border: Border.all(
                  color: AppColors.white.withValues(
                    alpha: isActive ? _glassBorderAlpha : 0,
                  ),
                ),
              ),
              child: Row(
                mainAxisSize: .min,
                children: [
                  AnimatedSwitcher(
                    duration: AppConstants.animationDuration,
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: SvgPicture.asset(
                      isActive ? item.activeIcon : item.icon,
                      key: ValueKey(isActive),
                      width: _iconSize.w,
                      height: _iconSize.w,
                    ),
                  ),
                  AnimatedSize(
                    duration: AppConstants.animationDuration,
                    curve: Curves.easeOutCubic,
                    child: isActive
                        ? Padding(
                            padding: EdgeInsetsDirectional.only(start: 6.w),
                            child: Text(
                              item.label,
                              maxLines: 1,
                              style: AppFonts.labelLarge,
                            ),
                          )
                        : const SizedBox.shrink(),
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
