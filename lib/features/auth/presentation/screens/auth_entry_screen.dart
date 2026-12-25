import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_screenutil/flutter_screenutil.dart";
import "package:wspace/core/helpers/constants/app_assets.dart";
import "package:wspace/core/helpers/extensions/navigation_extension.dart";
import "package:wspace/core/helpers/spacing/spacing.dart";
import "package:wspace/core/routing/routes.dart";
import "package:wspace/core/theming/app_colors.dart";
import "package:wspace/core/theming/app_fonts.dart";
import "package:wspace/core/widgets/custom_button.dart";

/// The Gateway For Logged Out Users: Create An Account Or Sign In.
class AuthEntryScreen extends StatelessWidget {
  const AuthEntryScreen({super.key});

  static const double _logoWidth = 70;
  static const double _illustrationHeight = 210;
  static const double _illustrationWidth = 320;
  static const double _descriptionLineHeight = 1.7;

  @override
  Widget build(BuildContext context) {
    final cacheWidth =
        (_illustrationWidth.w * MediaQuery.devicePixelRatioOf(context)).round();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: .symmetric(horizontal: 16.w),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      verticalSpace(112),
                      Image.asset(AppAssets.logo, width: _logoWidth.w),
                      verticalSpace(12),
                      Text(
                        "أهلا بيك في Wspace",
                        textAlign: .center,
                        style: AppFonts.titleLarge,
                      ),
                      verticalSpace(28),
                      Image.asset(
                        AppAssets.onboardingFour,
                        height: _illustrationHeight.h,
                        width: _illustrationWidth.w,
                        cacheWidth: cacheWidth,
                        fit: .contain,
                      ),
                      verticalSpace(40),
                      Text(
                        "احجز مكانك، اشتغل براحتك، وخلي كل حاجة أسهل.",
                        textAlign: .center,
                        style: AppFonts.bodyMedium.copyWith(
                          color: AppColors.darkGrey,
                          height: _descriptionLineHeight,
                        ),
                      ),
                      verticalSpace(64),
                      CustomButton(
                        text: "إنشاء حساب جديد",
                        gradient: AppColors.primaryGradient,
                        height: 46.h,
                        borderRadius: 10.r,
                        onPressed: () => context.pushNamed(Routes.signUpScreen),
                      ),
                      verticalSpace(12),
                      CustomButton(
                        text: "تسجيل دخول",
                        color: AppColors.white,
                        borderColor: AppColors.secondaryColor,
                        textColor: AppColors.secondaryColor,
                        height: 46.h,
                        borderRadius: 10.r,
                        onPressed: () => context.pushNamed(Routes.loginScreen),
                      ),
                      const Spacer(),
                      verticalSpace(32),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
