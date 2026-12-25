import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/widgets/custom_button.dart";

const double _authButtonHeight = 46;
const double _authButtonRadius = 10;
const double _googleBorderAlpha = 0.35;

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      text: text,
      gradient: AppColors.primaryGradient,
      height: _authButtonHeight.h,
      borderRadius: _authButtonRadius.r,
      isLoading: isLoading,
      onPressed: onPressed,
    );
  }
}

/// Opens The Native Google Account Picker. No Custom Account UI Is Built.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      text: "تسجيل الدخول باستخدام Google",
      icon: SvgPicture.asset(AppAssets.googleLogo, width: 20.w),
      color: AppColors.white,
      borderColor: AppColors.secondaryColor.withValues(
        alpha: _googleBorderAlpha,
      ),
      textColor: AppColors.darkGrey,
      height: _authButtonHeight.h,
      borderRadius: _authButtonRadius.r,
      isLoading: isLoading,
      onPressed: onPressed,
    );
  }
}
