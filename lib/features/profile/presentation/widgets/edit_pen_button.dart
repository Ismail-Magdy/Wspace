import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/theming/app_colors.dart";

/// The Small Pen That Opens Editing For A Row.
class EditPenButton extends StatelessWidget {
  const EditPenButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
  });

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      onPressed: onPressed,
      icon: SvgPicture.asset(
        AppAssets.penIcon,
        width: 16.r,
        height: 16.r,
        colorFilter: const ColorFilter.mode(
          AppColors.primaryColor,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}
