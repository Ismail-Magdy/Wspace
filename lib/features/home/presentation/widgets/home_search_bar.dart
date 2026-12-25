import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";

/// Looks Like A Search Field But Only Opens The Search Screen.
class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({super.key, required this.onTap});

  final VoidCallback onTap;

  static const String hint = "دوّر على مكان للشغل أو المذاكرة";

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .symmetric(horizontal: 20.w),
      child: Semantics(
        button: true,
        label: hint,
        excludeSemantics: true,
        child: Material(
          color: AppColors.white,
          borderRadius: .circular(14.r),
          child: InkWell(
            borderRadius: .circular(14.r),
            onTap: onTap,
            child: Container(
              height: 50.h,
              padding: .symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                borderRadius: .circular(14.r),
                border: Border.all(color: AppColors.lightGrey),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    color: AppColors.grey,
                    size: 22.sp,
                  ),
                  horizontalSpace(10),
                  Expanded(
                    child: Text(
                      hint,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: AppFonts.bodyMedium,
                    ),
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
