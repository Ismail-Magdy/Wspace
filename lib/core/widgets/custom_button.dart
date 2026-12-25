import "package:flutter/cupertino.dart";
import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width,
    this.height,
    this.color,
    this.gradient,
    this.borderColor,
    this.textColor,
    this.borderRadius,
    this.icon,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback? onPressed;

  /// Minimum width. Full width when null.
  final double? width;

  /// Button height. Default height when null.
  final double? height;
  final Color? color;

  /// Painted instead of [color] when set.
  final Gradient? gradient;

  /// Draws An Outline When Set, For Secondary Buttons.
  final Color? borderColor;
  final Color? textColor;
  final double? borderRadius;

  /// Shown Before The Text, Such As A Brand Logo.
  final Widget? icon;

  /// Shows a small indicator and disables the button while true.
  final bool isLoading;

  static const double _disabledOpacity = 0.6;

  @override
  Widget build(BuildContext context) {
    final buttonColor = color ?? AppColors.primaryColor;
    final foregroundColor = textColor ?? AppColors.white;
    final radius = BorderRadius.circular(borderRadius ?? 14.r);
    final hasGradient = gradient != null;
    final isDisabled = isLoading || onPressed == null;

    final button = MaterialButton(
      onPressed: isLoading ? null : onPressed,
      minWidth: width ?? double.infinity,
      height: height ?? 50.h,
      color: hasGradient ? Colors.transparent : buttonColor,
      disabledColor: hasGradient
          ? Colors.transparent
          : buttonColor.withValues(alpha: _disabledOpacity),
      elevation: 0,
      highlightElevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      disabledElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: borderColor == null
            ? BorderSide.none
            : BorderSide(color: borderColor!),
      ),
      child: isLoading
          ? CupertinoActivityIndicator(color: foregroundColor)
          : Row(
              mainAxisSize: .min,
              children: [
                if (icon != null) ...[icon!, horizontalSpace(8)],
                Flexible(
                  child: Text(
                    text,
                    overflow: .ellipsis,
                    style: TextStyle(
                      color: foregroundColor,
                      fontSize: 16.sp,
                      fontWeight: .bold,
                    ),
                  ),
                ),
              ],
            ),
    );

    if (!hasGradient) {
      return button;
    }

    return Opacity(
      opacity: isDisabled ? _disabledOpacity : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: gradient, borderRadius: radius),
        child: button,
      ),
    );
  }
}
