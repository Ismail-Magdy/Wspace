import "package:flutter/material.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/theming/font_weight_helper.dart";

class AuthLabeledField extends StatelessWidget {
  const AuthLabeledField({
    super.key,
    required this.label,
    required this.child,
    this.helperText,
  });

  final String label;
  final Widget child;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          label,
          style: AppFonts.bodyMedium.copyWith(
            color: AppColors.black,
            fontWeight: FontWeightHelper.semiBold,
          ),
        ),
        verticalSpace(8),
        child,
        if (helperText != null) ...[
          verticalSpace(6),
          Text(helperText!, style: AppFonts.bodySmall),
        ],
      ],
    );
  }
}
