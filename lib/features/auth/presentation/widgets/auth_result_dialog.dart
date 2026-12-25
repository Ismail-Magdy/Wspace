import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/features/auth/presentation/widgets/auth_buttons.dart";

/// The Mail Card Shared By The Password Reset And Email Verification Notices.
class AuthResultDialog extends StatelessWidget {
  const AuthResultDialog({
    super.key,
    required this.title,
    required this.message,
    required this.onConfirm,
    this.isConfirmLoading = false,
    this.footer,
  });

  final String title;
  final String message;
  final VoidCallback onConfirm;
  final bool isConfirmLoading;
  final Widget? footer;

  static const double _imageSize = 80;
  static const double _messageLineHeight = 1.7;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: AppColors.white,
      insetPadding: .symmetric(horizontal: 32.w),
      shape: RoundedRectangleBorder(borderRadius: .circular(20.r)),
      child: Padding(
        padding: .fromLTRB(20.w, 24.h, 20.w, 20.h),
        child: Column(
          mainAxisSize: .min,
          children: [
            Image.asset(
              AppAssets.sentEmail,
              width: _imageSize.w,
              height: _imageSize.w,
            ),
            verticalSpace(16),
            Text(title, textAlign: .center, style: AppFonts.titleMedium),
            verticalSpace(8),
            Text(
              message,
              textAlign: .center,
              style: AppFonts.bodySmall.copyWith(
                color: AppColors.darkGrey,
                height: _messageLineHeight,
              ),
            ),
            verticalSpace(20),
            AuthPrimaryButton(
              text: "موافق",
              isLoading: isConfirmLoading,
              onPressed: onConfirm,
            ),
            if (footer != null) ...[verticalSpace(8), footer!],
          ],
        ),
      ),
    );
  }
}
