import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/curved_header.dart";

/// The Header Of The Profile Screens: Title And Subtitle At The Start, A
/// Round Back Button At The End.
class ProfileTopBar extends StatelessWidget {
  const ProfileTopBar({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return CurvedHeader(
      child: Row(
        crossAxisAlignment: .start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(title, style: AppFonts.titleLarge),
                if (subtitle case final subtitle?) ...[
                  verticalSpace(4),
                  Text(subtitle, style: AppFonts.bodySmall),
                ],
              ],
            ),
          ),
          horizontalSpace(12),
          const _BackButton(),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.lightGrey)),
      child: IconButton(
        tooltip: "رجوع",
        visualDensity: VisualDensity.compact,
        onPressed: () => context.pop(),
        icon: Icon(
          Icons.chevron_left_rounded,
          size: 22.sp,
          color: AppColors.black,
        ),
      ),
    );
  }
}
