import "package:flutter/material.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_button.dart";

/// Shown When The Internet Connection Is Lost.
class OfflineModeWidget extends StatelessWidget {
  const OfflineModeWidget({super.key, this.onRetry});

  /// Shows The Retry Button When Provided.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: .symmetric(horizontal: 32.w),
            child: Column(
              mainAxisSize: .min,
              children: [
                Image.asset(
                  AppAssets.noInternet,
                  width: 220.w,
                  fit: .contain,
                  excludeFromSemantics: true,
                ),
                //
                verticalSpace(28),
                //
                Text(
                  "إنت أوفلاين دلوقتي !",
                  textAlign: .center,
                  style: AppFonts.titleLarge,
                ),
                //
                verticalSpace(10),
                //
                Text(
                  "اتأكد إن الواي فاي أو باقة النت شغالة،\nوبعدين جرّب تاني",
                  textAlign: .center,
                  style: AppFonts.bodyMedium.copyWith(height: 1.6),
                ),
                if (onRetry != null) ...[
                  verticalSpace(28),
                  CustomButton(
                    text: "حاول تاني",
                    onPressed: onRetry,
                    gradient: AppColors.primaryGradient,
                    height: 46.h,
                    borderRadius: 10.r,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
