import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.lightGrey)),
        Padding(
          padding: .symmetric(horizontal: 12.w),
          child: Text("أو", style: AppFonts.bodySmall),
        ),
        const Expanded(child: Divider(color: AppColors.lightGrey)),
      ],
    );
  }
}
