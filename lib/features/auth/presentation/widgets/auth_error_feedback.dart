import "package:flutter/material.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/widgets/custom_feedback_dialog.dart";

void showAuthErrorFeedback(BuildContext context, String message) {
  showFeedbackDialog(
    context,
    icon: Icons.error_outline,
    color: AppColors.errorRed,
    title: "حدث خطأ",
    message: message,
  );
}
